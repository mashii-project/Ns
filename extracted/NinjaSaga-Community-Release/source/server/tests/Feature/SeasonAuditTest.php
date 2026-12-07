<?php

namespace Tests\Feature;

use App\Game\Seasons\Audit;
use App\Game\Support\ClanSeason;
use App\Game\Support\GameDb;
use App\Models\Character;
use App\Models\NewsPost;
use App\Models\SeasonAppeal;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use App\Models\SeasonFinding;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

/**
 * Season check: an ended season is frozen and checked by the rules, players see their report and
 * can appeal for 24 hours, then the final ranking is paid by mail once.
 */
class SeasonAuditTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        config(['genjutsu.game_timezone' => 'Asia/Kuala_Lumpur', 'game.seasons.start' => '2026-10-01']);
    }

    private function at(string $time): void
    {
        $this->travelTo(CarbonImmutable::parse($time, 'Asia/Kuala_Lumpur'));
    }

    /** A player with one character; $device marks the browser they play on. */
    private function player(string $name, ?string $device = null, array $stats = []): Character
    {
        $user = User::factory()->create();
        if ($device !== null) {
            DB::table('user_traces')->insert(['user_id' => $user->id, 'ip' => '10.0.0.' . $user->id, 'device' => $device, 'hits' => 1,
                'first_seen_at' => now(), 'last_seen_at' => now()]);
        }

        return $this->character($user, $name, $stats + ['level' => 60]);
    }

    private function arenaRow(Character $c, int $points, int $wins, int $losses): void
    {
        GameDb::table('character_pvp')->insert(['character_id' => $c->id, 'season' => 1, 'season_points' => $points,
            'season_win' => $wins, 'season_lose' => $losses, 'play' => $wins + $losses, 'win' => $wins, 'lose' => $losses, 'updated_at' => now()]);
    }

    private function mails(Character $c): int
    {
        return GameDb::table('character_mails')->where('character_id', $c->id)->count();
    }

    /** Arena season 1 (1 Oct to 30 Nov 2026): an honest leader, a farmer with an alt on the same device, a banned player. */
    private function arenaSeason(): array
    {
        $this->at('2026-11-20 12:00');
        $honest = $this->player('Honest', 'dev-honest');
        $farmer = $this->player('Farmer', 'dev-shared');
        $alt = $this->player('FarmerAlt', 'dev-shared');
        $cheater = $this->player('Cheater', 'dev-cheat');
        $this->arenaRow($honest, 300, 30, 0);
        $this->arenaRow($farmer, 320, 32, 0);
        $this->arenaRow($alt, 0, 0, 20);
        $this->arenaRow($cheater, 400, 40, 0);
        User::find($cheater->user_id)->forceFill(['banned_at' => now()])->save();
        for ($i = 0; $i < 5; $i++) {
            GameDb::table('pvp_battles')->insert(['match_key' => "farm$i", 'type' => 'quick', 'mode' => 1, 'team_a' => json_encode([$farmer->id]),
                'team_b' => json_encode([$alt->id]), 'winners' => json_encode([$farmer->id]), 'left' => '[]', 'seconds' => 90, 'rated' => true,
                'season' => 1, 'points' => json_encode([$farmer->id => 10, $alt->id => 0]), 'created_at' => now()]);
        }
        GameDb::table('pvp_battles')->insert(['match_key' => 'fair', 'type' => 'quick', 'mode' => 1, 'team_a' => json_encode([$honest->id]),
            'team_b' => json_encode([$farmer->id]), 'winners' => json_encode([$honest->id]), 'left' => '[]', 'seconds' => 120, 'rated' => true,
            'season' => 1, 'points' => json_encode([$honest->id => 10, $farmer->id => -5]), 'created_at' => now()]);

        return [$honest, $farmer, $alt, $cheater];
    }

    public function test_an_arena_season_is_frozen_checked_and_then_paid_once(): void
    {
        [$honest, $farmer, $alt, $cheater] = $this->arenaSeason();

        $this->at('2026-11-30 01:00');   // season 1 ended at midnight, the break runs
        $this->assertSame(['Arena League Season 1: frozen, rewards after the check'], Audit::run('pvp'));
        $audit = SeasonAudit::where(['kind' => 'pvp', 'ref' => '1'])->firstOrFail();
        $this->assertSame('checking', $audit->status);
        $entry = fn (Character $c) => SeasonEntry::where('audit_id', $audit->id)->where('subject_id', $c->id)->first();

        $farm = SeasonFinding::where('entry_id', $entry($farmer)->id)->firstOrFail();
        $this->assertSame(['same_device_pvp', 50, 5, 'FarmerAlt'], [$farm->rule, (int) $farm->points, $farm->evidence['count'], $farm->evidence['items'][0]['opponent']]);
        $this->assertSame([1, 2, 3, null], [$entry($honest)->final_rank, $entry($farmer)->final_rank, $entry($alt)->final_rank, $entry($cheater)->final_rank]);
        $this->assertTrue($entry($cheater)->excluded);
        $this->assertSame(270, $entry($farmer)->finalPoints());
        // the game's Last Season tab already shows the checked standings; nobody has rewards yet
        $this->assertSame(1, (int) GameDb::table('pvp_season_results')->where(['season' => 1, 'character_id' => $honest->id])->value('rank'));
        $this->assertSame(0, GameDb::table('character_mails')->count());
        $this->assertTrue(NewsPost::where('source_key', 'classic:season:pvp:1:check')->exists());

        $this->at('2026-12-01 02:00');   // the check is over
        $this->assertSame(['Arena League Season 1: rewards sent'], Audit::run('pvp'));
        $this->assertSame([1, 1, 1, 0], [$this->mails($honest), $this->mails($farmer), $this->mails($alt), $this->mails($cheater)]);
        $this->assertNotNull(GameDb::table('pvp_seasons')->where('season', 1)->value('paid_at'));
        $this->assertTrue(NewsPost::where('source_key', 'classic:season:pvp:1:paid')->exists());
        $this->assertSame([], Audit::run('pvp'));   // once
        $this->assertSame(3, GameDb::table('character_mails')->count());
    }

    public function test_a_clan_season_is_frozen_before_a_clan_restarts_and_its_members_are_paid_after_the_check(): void
    {
        $this->at('2026-10-20 12:00');
        $master = $this->player('Leader', 'dev-a');
        $farmer = $this->player('ClanFarmer', 'dev-shared');
        $banned = $this->player('BannedMember', 'dev-b');
        $rival = $this->player('RivalLeader', 'dev-shared');   // the farmer's alt leads the other clan
        $a = GameDb::table('clans')->insertGetId(['name' => 'Alpha', 'master_id' => $master->id, 'season' => 1, 'reputation' => 5000, 'created_at' => now(), 'updated_at' => now()]);
        $b = GameDb::table('clans')->insertGetId(['name' => 'Beta', 'master_id' => $rival->id, 'season' => 1, 'reputation' => 3000, 'created_at' => now(), 'updated_at' => now()]);
        foreach ([[$master, $a, 2000], [$farmer, $a, 2500], [$banned, $a, 500], [$rival, $b, 3000]] as [$c, $clan, $gain]) {
            GameDb::table('clan_members')->insert(['character_id' => $c->id, 'clan_id' => $clan, 'season' => 1, 'reputation_gain' => $gain, 'joined_at' => now()]);
        }
        User::find($banned->user_id)->forceFill(['banned_at' => now()])->save();
        GameDb::table('clan_battles')->insert([
            ['character_id' => $farmer->id, 'clan_id' => $a, 'target_clan_id' => $b, 'defenders' => (string) $rival->id, 'result' => 1, 'reputation' => 2500, 'season' => 1, 'created_at' => now(), 'finished_at' => now()],
            ['character_id' => $banned->id, 'clan_id' => $a, 'target_clan_id' => $b, 'defenders' => '', 'result' => 1, 'reputation' => 500, 'season' => 1, 'created_at' => now(), 'finished_at' => now()],
        ]);

        $this->at('2026-10-29 03:00');   // season 2 runs; the first clan opened freezes season 1
        $this->assertSame(1, ClanSeason::archiveUpTo(1));
        $audit = SeasonAudit::where(['kind' => 'clan', 'ref' => '1'])->firstOrFail();
        $alpha = SeasonEntry::where(['audit_id' => $audit->id, 'subject_id' => $a])->first();
        $this->assertSame([2000, 2], [$alpha->finalPoints(), $alpha->final_rank]);   // 2500 farmed and 500 by a banned member removed
        $this->assertSame(['Beta', 'Alpha'], GameDb::table('clan_season_results')->where('season', 1)->where('rank', '>', 0)->orderBy('rank')->pluck('name')->all());
        $this->assertSame(0, GameDb::table('character_mails')->count());
        $this->assertSame(0, ClanSeason::archiveUpTo(1));   // frozen once

        $this->at('2026-10-30 04:00');
        Audit::run('clan');
        $this->assertSame([1, 1, 0, 1], [$this->mails($master), $this->mails($farmer), $this->mails($banned), $this->mails($rival)]);
        $this->assertStringContainsString('rank 2', (string) GameDb::table('character_mails')->where('character_id', $master->id)->value('title'));
    }

    public function test_a_hunting_season_loses_the_party_bonus_won_with_an_alt(): void
    {
        $this->at('2026-10-20 12:00');
        $top = $this->player('Hunter', 'dev-h');
        $booster = $this->player('Booster', 'dev-shared', ['level' => 80]);
        $alt = $this->player('BoosterAlt', 'dev-shared', ['level' => 20]);
        foreach ([[$top, 100], [$booster, 110], [$alt, 96]] as [$c, $score]) {
            GameDb::table('pve_scores')->insert(['season' => '2026-10', 'character_id' => $c->id, 'score' => $score, 'battles' => 2, 'created_at' => now(), 'updated_at' => now()]);
        }
        foreach (['p1', 'p2'] as $key) {
            GameDb::table('pve_battles')->insert(['season' => '2026-10', 'match_key' => $key, 'quest' => 3, 'members' => json_encode([$booster->id, $alt->id]),
                'scores' => json_encode([$booster->id => 60, $alt->id => 48]), 'bonus' => 1.2, 'created_at' => now()]);
        }

        $this->at('2026-11-01 01:00');
        Audit::run('pve');
        $audit = SeasonAudit::where(['kind' => 'pve', 'ref' => '2026-10'])->firstOrFail();
        $this->assertSame('Cooperative Hunting October 2026', $audit->name);
        $rank = fn (Character $c) => SeasonEntry::where(['audit_id' => $audit->id, 'subject_id' => $c->id])->value('final_rank');
        // 10 bonus points per battle for each of the pair
        $this->assertSame([1, 2, 3], [$rank($top), $rank($booster), $rank($alt)]);
        $this->assertSame(20, (int) SeasonEntry::where(['audit_id' => $audit->id, 'subject_id' => $booster->id])->value('deducted'));

        $this->at('2026-11-02 02:00');
        Audit::run('pve');
        $this->assertSame([1, 1, 1], [$this->mails($top), $this->mails($booster), $this->mails($alt)]);
        $this->assertNotNull(GameDb::table('pve_seasons')->where('season', '2026-10')->value('paid_at'));
    }

    public function test_the_season_check_page_shows_each_players_report_and_takes_appeals(): void
    {
        [$honest, $farmer, $alt, $cheater] = $this->arenaSeason();
        $this->at('2026-11-30 01:00');
        Audit::run('pvp');

        $this->get('/season-check')->assertOk()->assertSee('Arena League Season 1')->assertSee('Log in to see your report')
            ->assertSee('Honest')->assertSee('FarmerAlt')->assertDontSee('Cheater');

        $this->actingAs(User::find($farmer->user_id));
        $this->get('/season-check')->assertOk()->assertSee('Wins against an account on the same device')->assertSee('−50', false)
            ->assertSee('against FarmerAlt')->assertSee('Appeal this report');
        $entry = SeasonEntry::where('subject_id', $farmer->id)->firstOrFail();
        $this->post("/season-check/{$entry->id}/appeal", ['message' => 'My brother plays on our family computer.'])->assertRedirect();
        $this->assertSame('open', SeasonAppeal::where('entry_id', $entry->id)->value('status'));
        $this->get('/season-check')->assertSee('Appeal open')->assertDontSee('Appeal this report');

        $this->actingAs(User::find($honest->user_id));
        $this->get('/season-check')->assertSee('No suspicious cases.');
        $this->post("/season-check/{$entry->id}/appeal", ['message' => 'This is not mine at all, but let me try.'])->assertSessionHasErrors('message');
    }

    public function test_staff_check_again_overturn_findings_and_answer_appeals_in_the_admin(): void
    {
        [, $farmer] = $this->arenaSeason();
        $this->at('2026-11-30 01:00');
        Audit::run('pvp');
        $audit = SeasonAudit::firstOrFail();
        $finding = SeasonFinding::where('rule', 'same_device_pvp')->firstOrFail();
        $appeal = Audit::appeal($finding->entry, User::find($farmer->user_id), 'We are two brothers, please check.');

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        \Filament\Facades\Filament::setCurrentPanel(\Filament\Facades\Filament::getPanel('admin'));

        \Livewire\Livewire::test(\App\Filament\Resources\SeasonAudits\Pages\ListSeasonAudits::class)
            ->assertCanSeeTableRecords([$audit])
            ->callAction(\Filament\Actions\Testing\TestAction::make('recheck')->table($audit))->assertHasNoActionErrors();
        \Livewire\Livewire::test(\App\Filament\Resources\SeasonAppeals\Pages\ListSeasonAppeals::class)
            ->callAction(\Filament\Actions\Testing\TestAction::make('reject')->table($appeal), ['reply' => 'Both accounts log in from one browser.'])
            ->assertHasNoActionErrors();
        $this->assertSame('rejected', $appeal->fresh()->status);
        $finding = SeasonFinding::where('rule', 'same_device_pvp')->firstOrFail();   // recheck made it again
        \Livewire\Livewire::test(\App\Filament\Resources\SeasonFindings\Pages\ListSeasonFindings::class)
            ->callAction(\Filament\Actions\Testing\TestAction::make('overturn')->table($finding), ['note' => 'Proven siblings'])
            ->assertHasNoActionErrors();
        $this->assertSame(['overturned', 'Proven siblings'], [$finding->fresh()->status, $finding->fresh()->note]);
        \Livewire\Livewire::test(\App\Filament\Resources\SeasonAudits\Pages\ListSeasonAudits::class)
            ->callAction(\Filament\Actions\Testing\TestAction::make('payNow')->table($audit))->assertHasNoActionErrors();
        $this->assertSame('paid', $audit->fresh()->status);
    }

    public function test_the_game_logs_what_the_rules_read(): void
    {
        $this->at('2026-11-10 12:00');
        // Cooperative Hunting: the party, each one's score and the level gap bonus
        $high = $this->player('High', null, ['level' => 80]);
        $low = $this->player('Low', null, ['level' => 20]);
        $quest = (int) array_key_first((array) \App\Game\Pve\Pve::cfg()['bosses']) * 10;
        $out = \App\Game\Pve\Pve::finish('pve-log-1', $quest, [$high->id, $low->id], [$high->id, $low->id], true);
        $row = GameDb::table('pve_battles')->where('match_key', 'pve-log-1')->first();
        $this->assertSame(['2026-11', 1.2], [$row->season, (float) $row->bonus]);
        $this->assertSame((array) $out['score'], array_map('intval', (array) json_decode($row->scores, true)));

        // Arena: what each rating changed by
        $a = $this->player('ArenaA');
        $b = $this->player('ArenaB');
        \App\Game\Support\PvpRecords::record(['matchKey' => 'pvp-log-1', 'type' => 'quick', 'teams' => ['a' => [$a->id], 'b' => [$b->id]],
            'winners' => [$a->id], 'seconds' => 200]);
        $points = (array) json_decode((string) GameDb::table('pvp_battles')->where('match_key', 'pvp-log-1')->value('points'), true);
        $this->assertSame([(string) $a->id => 10, (string) $b->id => 0], array_map('intval', $points));   // a loss never goes below 0
    }

    public function test_appeals_are_heard_during_the_check_and_after_it(): void
    {
        [$honest, $farmer] = $this->arenaSeason();
        $this->at('2026-11-30 01:00');
        Audit::run('pvp');
        $audit = SeasonAudit::firstOrFail();
        $entry = SeasonEntry::where(['audit_id' => $audit->id, 'subject_id' => $farmer->id])->firstOrFail();
        $farmerUser = User::find($farmer->user_id);

        $fails = function (callable $fn, string $text): void {
            try {
                $fn();
                $this->fail('expected: ' . $text);
            } catch (ValidationException $e) {
                $this->assertStringContainsString($text, $e->getMessage());
            }
        };
        $fails(fn () => Audit::appeal($entry, User::find($honest->user_id), 'mine'), 'not yours');
        $honestEntry = SeasonEntry::where(['audit_id' => $audit->id, 'subject_id' => $honest->id])->firstOrFail();
        $fails(fn () => Audit::appeal($honestEntry, User::find($honest->user_id), 'why'), 'nothing to appeal');

        $appeal = Audit::appeal($entry, $farmerUser, 'That account is my brother, we share the family PC.');
        $fails(fn () => Audit::appeal($entry, $farmerUser, 'again'), 'already appealed');
        $this->assertSame(1, (int) $audit->fresh()->summary['appeals']);

        // accepted while the check runs: the points count again and the ranking is made again
        Audit::decide($appeal, true, 'Checked: two people. Sorry!', 1);
        $this->assertSame([1, 320], [$entry->fresh()->final_rank, $entry->fresh()->finalPoints()]);
        $this->assertSame('overturned', SeasonFinding::where('entry_id', $entry->id)->value('status'));
        Audit::check($audit->fresh());   // a later run keeps the staff decision
        $this->assertSame(1, $entry->fresh()->final_rank);

        // after the rewards went out nobody loses theirs: an accepted appeal gets the rewards of the right rank
        $this->at('2026-12-01 02:00');
        Audit::run('pvp');
        $finding = SeasonFinding::create(['audit_id' => $audit->id, 'entry_id' => $honestEntry->id, 'rule' => 'same_device_pvp', 'weight' => 3, 'points' => 300, 'status' => 'active']);
        Audit::rank($audit->fresh());   // (as a late finding would; the audit is paid, ranks stay)
        $before = $this->mails($honest);
        Audit::overturn($finding, 'Wrong device match', 1);
        $this->assertSame($before, $this->mails($honest));   // its rewards did not change: no second mail
        $this->assertSame('rejected', tap(SeasonAppeal::create(['audit_id' => $audit->id, 'entry_id' => $honestEntry->id, 'user_id' => $honest->user_id,
            'message' => 'x', 'status' => 'open']), fn ($a) => Audit::decide($a, false, 'No.', 1))->fresh()->status);
    }
}
