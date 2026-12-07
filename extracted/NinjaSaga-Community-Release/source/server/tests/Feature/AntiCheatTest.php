<?php

namespace Tests\Feature;

use App\Filament\Resources\AccountBans\Pages\ListAccountBans;
use App\Filament\Resources\CheatSignals\Pages\ListCheatSignals;
use App\Game\Amf\Context;
use App\Game\Seasons\Audit;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Models\AccountBan;
use App\Models\Character;
use App\Models\CheatSignal;
use App\Models\GameSession;
use App\Models\SeasonEntry;
use App\Models\User;
use App\Support\AntiCheat;
use Carbon\CarbonImmutable;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Anti-cheat: what the server catches becomes a weighted signal, enough of it in a day bans by
 * graded steps, flags only show staff, every ban can be appealed, and bans reach the season check.
 */
class AntiCheatTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        config(['genjutsu.anticheat.enabled' => true, 'genjutsu.anticheat.ban_score' => 9]);
    }

    private function ninja(?User $user = null): Character
    {
        return $this->character($user ?? User::factory()->create(), 'Ninja' . random_int(1000, 9999), ['level' => 40]);
    }

    /** A rewarded battle won as soon as it started: impossible for the real game. */
    private function speedWin(Character $c): bool
    {
        $id = BattleGuard::start($c, 'mission', '7');

        return BattleGuard::finish($c, 'mission', '7', $id, 4.0);
    }

    public function test_impossible_battles_add_up_to_graded_bans(): void
    {
        $c = $this->ninja();
        $user = User::find($c->user_id);
        GameSession::open($user, '10.0.0.1');

        $this->assertFalse($this->speedWin($c));
        $this->assertFalse($this->speedWin($c));
        $this->assertFalse($user->fresh()->isBanned());
        $this->assertSame(6, AntiCheat::score($user->id));
        $this->assertFalse($this->speedWin($c));   // third one: 9 points in a day

        $user->refresh();
        $ban = AccountBan::where('user_id', $user->id)->firstOrFail();
        $this->assertTrue($user->isBanned());
        $this->assertSame([1, true, '1 day'], [(int) $ban->level, $ban->automatic, $ban->length()]);
        $this->assertSame(['battle_too_fast' => 3], $ban->evidence['signals']);
        $this->assertSame(0, GameSession::where('user_id', $user->id)->count());
        $this->assertSame(3, CheatSignal::where('ban_id', $ban->id)->count());
        $this->assertSame(0, AntiCheat::score($user->id));   // used by that ban

        // the ban runs out by itself; the next one is a week, then permanent
        $this->travel(25)->hours();
        AntiCheat::scan();
        $this->assertFalse($user->fresh()->isBanned());
        $this->assertSame(2, AntiCheat::nextLevel($user->fresh()));
        $second = AntiCheat::ban($user->fresh(), null, 'Again', true);
        $this->assertSame('7 days', $second->length());
        // an accepted appeal does not count as a step
        AntiCheat::appeal($second, 'I was not cheating, it was my brother on my account.');
        AntiCheat::decideAppeal($second, true, 'Sorry, lifted.', 1);
        $this->assertFalse($user->fresh()->isBanned());
        $this->assertSame(2, AntiCheat::nextLevel($user->fresh()));
        AntiCheat::ban($user->fresh(), 3, 'Bot', false);
        $this->assertNull($user->fresh()->banned_until);   // permanent
    }

    public function test_real_play_is_kept_and_retries_are_not_signals(): void
    {
        $c = $this->ninja();
        $id = BattleGuard::start($c, 'mission', '3');
        $this->assertTrue(BattleGuard::finish($c, 'mission', '3', $id, 0.0));
        $this->assertSame(1, GameDb::table('battle_finishes')->where('character_id', $c->id)->count());
        // the same finish sent again after a network error
        $this->assertFalse(BattleGuard::finish($c, 'mission', '3', $id, 0.0));
        $this->assertSame(0, CheatSignal::count());
        // a finish nobody started
        $this->assertNull(BattleGuard::finishAny($c, 'boss'));
        $this->assertSame(['battle_no_start', 1], [CheatSignal::value('kind'), (int) CheatSignal::value('weight')]);

        // more rewarded battles in an hour than allowed: one signal for that hour
        config(['genjutsu.battle.max_per_hour' => 30]);
        for ($i = 0; $i < 33; $i++) {
            BattleGuard::finish($c, 'mission', "h$i", BattleGuard::start($c, 'mission', "h$i"), 0.0);
        }
        $this->assertSame(1, CheatSignal::where('kind', 'battle_hourly')->count());
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $staff = $this->ninja($admin);
        for ($i = 0; $i < 4; $i++) {
            $this->speedWin($staff);
        }
        $this->assertFalse($staff->user->fresh()->isBanned());   // staff are only flagged
    }

    public function test_forged_requests_count_and_patterns_only_flag(): void
    {
        $c = $this->ninja();
        $user = User::find($c->user_id);
        $ctx = new Context('ClanService.attack', [], '10.0.0.2');
        $ctx->session = GameSession::open($user, '10.0.0.2');
        $ctx->user = $user;
        $ctx->character = $c;
        $this->assertTrue($ctx->signed('abc', $ctx->hash('abc')));
        $this->assertFalse($ctx->signed('abc', 'forged'));
        $this->assertFalse($ctx->signed('Kâğıt', 'forged'));   // non-ASCII text: a flag only
        $this->assertSame([1, 0], CheatSignal::where('kind', 'bad_checksum')->orderBy('id')->pluck('weight')->map(fn ($w) => (int) $w)->all());

        // 80 battles in a day, every 15 minutes to the second, around the clock
        $start = CarbonImmutable::now()->subHours(23);
        for ($i = 0; $i < 80; $i++) {
            GameDb::table('battle_finishes')->insert(['character_id' => $c->id, 'kind' => 'mission', 'seconds' => 40, 'created_at' => $start->addMinutes($i * 17)]);
        }
        AntiCheat::scan();
        $this->assertSame(['nonstop_play', 'regular_timing'], CheatSignal::whereIn('kind', ['nonstop_play', 'regular_timing'])->orderBy('kind')->pluck('kind')->all());
        $this->assertSame(0, (int) CheatSignal::whereIn('kind', ['nonstop_play', 'regular_timing'])->sum('weight'));
        AntiCheat::scan();   // once a day
        $this->assertSame(2, CheatSignal::whereIn('kind', ['nonstop_play', 'regular_timing'])->count());
        $this->assertFalse($user->fresh()->isBanned());
    }

    public function test_a_banned_player_sees_the_ban_and_appeals_it(): void
    {
        $user = User::factory()->create(['username' => 'kabuto', 'password' => 'Glasses123']);
        AntiCheat::ban($user, 1, 'Speed tools', true, ['signals' => ['battle_too_fast' => 3]]);

        $login = $this->post('/login', ['username' => 'kabuto', 'password' => 'Glasses123']);
        $ban = session('ban');
        $this->assertSame('Speed tools', $ban['reason']);
        $this->assertStringContainsString('SGT', (string) $ban['until']);
        $this->get('/login')->assertSee('Appeal this ban');      // the page the login redirects to
        $this->get('/login')->assertDontSee('Appeal this ban');   // only right after the right password
        $this->get($ban['appeal'])->assertOk()->assertSee('Ban Appeal')->assertSee('1 day')->assertSee('Speed tools');
        $this->get(preg_replace('/signature=\w+/', 'signature=bad', $ban['appeal']))->assertForbidden();

        $this->post($ban['appeal'], ['message' => 'I did not use anything, please check my account again.'])->assertRedirect();
        $record = AccountBan::firstOrFail();
        $this->assertSame('open', $record->appeal_status);
        $this->get($ban['appeal'])->assertSee('Appeal open');

        // staff accept it in the admin panel: the player can sign in again
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListAccountBans::class)->assertCanSeeTableRecords([$record])
            ->callAction(TestAction::make('acceptAppeal')->table($record), ['reply' => 'Checked, you are clean.'])->assertHasNoActionErrors();
        $this->assertFalse($user->fresh()->isBanned());
        Livewire::test(ListCheatSignals::class)->assertOk();
        auth()->logout();
        $this->post('/login', ['username' => 'kabuto', 'password' => 'Glasses123'])->assertRedirect(route('site.play'));
    }

    public function test_a_ban_during_a_season_takes_the_player_out_of_its_standings(): void
    {
        config(['genjutsu.game_timezone' => 'Asia/Kuala_Lumpur', 'game.seasons.start' => '2026-10-01']);
        $this->travelTo(CarbonImmutable::parse('2026-11-20 12:00', 'Asia/Kuala_Lumpur'));
        $cheater = $this->ninja();
        GameDb::table('character_pvp')->insert(['character_id' => $cheater->id, 'season' => 1, 'season_points' => 500,
            'season_win' => 50, 'season_lose' => 0, 'updated_at' => now()]);
        $ban = AntiCheat::ban(User::find($cheater->user_id), 1, 'Speed tools', true);
        $this->travelTo(CarbonImmutable::parse('2026-11-30 01:00', 'Asia/Kuala_Lumpur'));   // the 24 h ban is long over
        $this->assertFalse(User::find($cheater->user_id)->isBanned());

        Audit::run('pvp');
        $this->assertNull(SeasonEntry::where('subject_id', $cheater->id)->value('final_rank'));
        AntiCheat::lift($ban, 1, 'Mistake');   // a ban staff lifted does not count
        Audit::check(\App\Models\SeasonAudit::firstOrFail());
        $this->assertSame(1, SeasonEntry::where('subject_id', $cheater->id)->value('final_rank'));
    }
}
