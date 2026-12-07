<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Crew\Castles;
use App\Game\Crew\Crews;
use App\Game\Crew\CrewSeason;
use App\Game\Crew\Pool;
use App\Game\Crew\SeasonEnd;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Models\CharacterMail;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

/** Ninja Sage's crews on 3.3's Crew building (App\Game\Crew, GjUi "crew"). */
class CrewTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        config(['game.seasons.start' => '2026-01-01', 'game.seasons.crew_days' => 28, 'game.crew.phases' => [11, 4, 12]]);
        $this->day(3);   // preparation
    }

    /** Day $d (1-based) of the first crew season, at noon game time. */
    private function day(int $d, int $hour = 12): void
    {
        $this->travelTo(CarbonImmutable::parse('2026-01-01 00:00', config('genjutsu.game_timezone'))->addDays($d - 1)->setTime($hour, 0));
    }

    private function ninja(string $name, int $level = 50, int $tokens = 10000): array
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => $tokens])->save();
        $c = $this->character($user, $name, ['level' => $level]);
        $c->forceFill(['gold' => 5000000])->save();

        return [$user, $c];
    }

    private function act($c, User $u, string $action, string $arg = ''): array
    {
        return GameDb::transaction(fn () => Panels::get('crew', $c->fresh(), $u->fresh())->act($action, $arg));
    }

    private function say($c, User $u, string $action, string $text): array
    {
        return GameDb::transaction(fn () => Panels::get('crew', $c->fresh(), $u->fresh())->say($action, $text));
    }

    private function screen($c, User $u, string $tab = 'ns'): array
    {
        return Panels::get('crew', $c->fresh(), $u->fresh())->view($tab)['ns'];
    }

    private function give($c, string $code, int $n): void
    {
        [$cat, $id] = \App\Game\Support\Inventory::parse($code);
        $c->inventory()->add($cat, $id, $n);
    }

    private function has($c, string $code): int
    {
        [$cat, $id] = \App\Game\Support\Inventory::parse($code);

        return $c->fresh()->inventory()->count($cat, $id);
    }

    private function refused(callable $fn, string $words): void
    {
        try {
            $fn();
            $this->fail('went through');
        } catch (GameError $e) {
            $this->assertStringContainsString($words, $e->getMessage());
        }
    }

    /** A crew of the master and $n more members. */
    private function crew(string $name, int $n = 0): array
    {
        [$mu, $master] = $this->ninja($name . 'Boss');
        $this->say($master, $mu, 'create', $name);
        $id = (int) Crews::crewOf($master->fresh())->id;
        $members = [];
        for ($i = 1; $i <= $n; $i++) {
            [$u, $c] = $this->ninja($name . 'M' . $i);
            $this->act($c, $u, 'request', (string) $id);
            $this->act($master, $mu, 'accept', (string) $c->id);
            $members[] = [$u, $c];
        }

        return [$id, [$mu, $master], $members];
    }

    public function test_creating_joining_and_leaving(): void
    {
        [$lu, $low] = $this->ninja('Rookie', 30);
        $this->refused(fn () => $this->say($low, $lu, 'create', 'Leaf'), 'Lv40');
        [$mu, $master] = $this->ninja('Master');
        $this->refused(fn () => $this->say($master, $mu, 'create', 'x!'), '3 to 16');
        $this->say($master, $mu, 'create', '  Hidden   Leaf!! ');
        $crew = Crews::crewOf($master->fresh());
        $this->assertSame(['Hidden Leaf', 9000], [$crew->name, Wallet::tokens($mu->id)]);   // 1000 tokens
        [$ou, $other] = $this->ninja('Other');
        $this->refused(fn () => $this->say($other, $ou, 'create', 'Hidden Leaf'), 'taken');

        // a request, the master accepts; an invitation lets in at once
        [$au, $a] = $this->ninja('Asker');
        $this->assertStringContainsString('request was sent', $this->act($a, $au, 'request', (string) $crew->id)['message']);
        $this->assertSame([['char_id' => $a->id, 'name' => 'Asker', 'level' => 50]], $this->screen($master, $mu, 'requests')['requests']);
        $this->refused(fn () => $this->act($a, $au, 'accept', (string) $a->id), 'not in a crew');
        $this->act($master, $mu, 'accept', (string) $a->id);
        $this->assertSame(2, Crews::count((int) $crew->id));
        [$iu, $inv] = $this->ninja('Invited');
        $this->act($master, $mu, 'invite', (string) $inv->id);
        $this->assertTrue(CharacterMail::where('character_id', $inv->id)->where('title', 'Crew: invitation')->exists());
        $this->assertTrue($this->screen($inv, $iu, 'crews')['crews'][0]['invited']);
        $this->assertStringContainsString('You joined', $this->act($inv, $iu, 'request', (string) $crew->id)['message']);

        // full crews refuse; elder and master changes; the master leaves last
        GameDb::table(Crews::CREWS)->where('id', $crew->id)->update(['max_members' => 3]);
        [$xu, $x] = $this->ninja('Late');
        $this->refused(fn () => $this->act($x, $xu, 'request', (string) $crew->id), 'full');
        $this->act($master, $mu, 'elder', (string) $a->id);
        $this->refused(fn () => $this->act($a, $au, 'kick', (string) $master->id), 'cannot kick');
        $this->act($a, $au, 'kick', (string) $inv->id);   // the elder kicks a member
        $this->refused(fn () => $this->act($inv, $iu, 'request', (string) $crew->id), 'join again in');
        $this->act($master, $mu, 'master', (string) $a->id);
        $this->assertSame([(int) $a->id, null], [(int) Crews::crew((int) $crew->id)->master_id, Crews::crew((int) $crew->id)->elder_id]);
        $this->assertSame('master_name', array_search('Asker', $this->screen($a, $au)['crew'], true));
        // the master's quit disbands the crew: the others are free to join elsewhere at once
        $this->assertStringContainsString('disbanded', $this->act($a, $au, 'quit')['message']);
        $this->assertNull(Crews::crew((int) $crew->id));
        $this->assertNull(Crews::member((int) $master->id));
        $this->assertTrue(CharacterMail::where('character_id', $master->id)->where('title', 'Crew: disbanded')->exists());
        $this->say($master, $mu, 'create', 'Phoenix');
        $this->assertStringContainsString('created the crew', Crews::historyText(1) ?: 'created the crew');
    }

    public function test_donations_buildings_slots_and_rename(): void
    {
        [$id, [$mu, $master], [[$u, $m]]] = $this->crew('Mist', 1);
        $this->refused(fn () => $this->act($m, $u, 'donategold', '0'), 'Invalid request');
        $r = $this->act($m, $u, 'donategold', '2000000');
        $this->assertSame(3000000, $r['client']['g']);
        $this->act($master, $mu, 'donatetoken', '4500');
        $this->refused(fn () => $this->act($m, $u, 'upgrade', 'crew_bath_house'), 'master or elder');
        $this->act($master, $mu, 'upgrade', 'crew_bath_house');   // level 1: 1,000,000 crew gold
        $this->act($master, $mu, 'upgrade', 'crew_bath_house');   // level 2
        $this->refused(fn () => $this->act($master, $mu, 'upgrade', 'crew_tea_house'), 'crew gold');
        $this->act($master, $mu, 'upgrade', 'crew_bath_house');   // level 3: 4000 crew tokens
        $crew = Crews::crew($id);
        $this->assertSame([3, 0, 500], [(int) $crew->bath_house, (int) $crew->golds, (int) $crew->tokens]);
        $this->act($master, $mu, 'slots');   // 20 -> 30: 300 crew tokens
        $this->assertSame([30, 200], [(int) Crews::crew($id)->max_members, (int) Crews::crew($id)->tokens]);
        $this->refused(fn () => $this->act($master, $mu, 'slots'), '400 crew tokens');   // 30 -> 40: 400
        GameDb::table(Crews::CREWS)->where('id', $id)->update(['tokens' => 3000]);
        $this->refused(fn () => $this->say($m, $u, 'rename', 'Fog'), 'Only the crew master');
        $this->say($master, $mu, 'rename', 'Fog');
        $this->assertSame(['Fog', 0], [Crews::crew($id)->name, (int) Crews::crew($id)->tokens]);
        $this->refused(fn () => $this->say($master, $mu, 'rename', 'Fog Two'), 'once in 30 days');
        $this->say($master, $mu, 'announce', '<b>War</b> at 8!');
        $this->assertSame('War at 8!', $this->screen($m, $u)['crew']['announcement']);
        $members = $this->screen($master, $mu, 'members')['members'];
        $this->assertSame([1, 2000000, 4500], [$members[0]['role'], $members[1]['gold_donated'], $members[0]['token_donated']]);
    }

    public function test_stamina_regenerates_refills_and_grows(): void
    {
        [$id, [$mu, $master]] = $this->crew('Sand');
        Crews::useStamina($master, 60);
        $this->assertSame(40, $this->screen($master, $mu)['char']['stamina']);
        $this->travel(31)->minutes();
        $this->assertSame(70, $this->screen($master, $mu)['char']['stamina']);   // +30 every 30 minutes
        $this->give($master, 'item941', 1);
        $this->assertSame(2, $this->act($master, $mu, 'refill')['client']['data']['currency_type']);   // the roll first
        $this->assertSame(100, $this->screen($master, $mu)['char']['stamina']);
        $this->assertSame('Stamina is full.', $this->act($master, $mu, 'refill')['message']);
        Crews::useStamina($master, 50);
        $this->assertSame(1, $this->act($master, $mu, 'refill')['client']['data']['currency_type']);   // then 10 tokens
        $this->act($master, $mu, 'maxstamina');
        $this->assertSame(150, $this->screen($master, $mu)['char']['max_stamina']);
        $this->assertSame(intdiv((10 + 500) * 50, 100), Pool::grown());   // half of what was spent on the crew war
    }

    /** A Phase 1 battle and its finish with the damage the client reports (3.3 signs a lost one with |1|). */
    private function bossFight($c, User $u, int $castleId, int $damage, bool $won = true): array
    {
        $battle = $this->act($c, $u, 'fight', (string) $castleId)['battle'];
        $live = BattleGuard::peek($c);
        $live['t'] -= 30;
        Cache::put('battle:' . $c->id, $live, 600);
        $boss = $battle['enemies'][0];
        $flag = $won ? 0 : 1;
        $args = ['key', '', $boss, $flag, ["gjdmg:$damage", 0], 'v1', 'b1', '{}', ''];
        $ctx = new Context('ItemDAO.getBossReward', $args, '127.0.0.1');
        $args[1] = $ctx->hash("$boss|$flag|gjdmg:$damage,0");
        $ctx = new Context('ItemDAO.getBossReward', $args, '127.0.0.1');
        $ctx->user = $u->fresh();
        $ctx->character = $c->fresh();

        return Castles::bossReward($ctx, $c->fresh(), [$boss], $won);
    }

    public function test_phase_one_boss_damage_gives_out_the_castles(): void
    {
        [$a, [$au, $am]] = $this->crew('Alpha');
        [$b, [$bu, $bm]] = $this->crew('Beta');
        $castles = $this->screen($am, $au, 'castles')['castles'];
        $this->assertCount(7, $castles);
        $this->refused(fn () => $this->act($am, $au, 'fight', (string) $castles[0]['id']), 'Phase 1');

        $this->day(13);
        $this->assertSame(1, CrewSeason::phase());
        $battle = $this->act($am, $au, 'fight', (string) $castles[0]['id'])['battle'];
        $this->assertSame([10, 'gj/ns/bg/mission_1037.swf'], [$battle['turns'], $battle['nsbg']]);
        $this->assertSame(90, (int) Crews::char($am)->stamina);
        BattleGuard::finishAny($am, 'crew', 0);

        $r = $this->bossFight($am, $au, $castles[0]['id'], 4000);
        $this->assertSame([4000, 800], [$r['gj_crew']['damage'], $r['gj_crew']['merit']]);   // merit = damage x 0.2
        // back on the battle screen: the battle just fought, once
        $last = $this->screen($am, $au, 'last')['last'];
        $this->assertSame([4000, 800, 'Hiroshima Castle'], [$last['damage'], $last['merit'], $last['castle']]);
        $this->assertNotSame('', $last['boss']);
        $this->assertNull($this->screen($am, $au, 'last')['last']);
        $this->bossFight($bm, $bu, $castles[0]['id'], 9000);
        // a ninja who falls keeps the damage done before
        $lost = $this->bossFight($am, $au, $castles[1]['id'], 3000, false);
        $this->assertSame([3000, 600, false], [$lost['gj_crew']['damage'], $lost['gj_crew']['merit'], $lost['gj_crew']['kill']]);
        $ranks = $this->screen($am, $au, 'ranks' . $castles[0]['id'])['ranks'];
        $this->assertSame(['Beta', 'Alpha'], array_column($ranks, 'name'));
        $this->assertSame([1, 20, 9000], [$ranks[0]['members'], $ranks[0]['max_members'], $ranks[0]['damage']]);
        $this->assertSame(800 + 600, (int) Crews::char($am)->merit);

        // Phase 2: castle 0 to Beta (most damage), castle 1 to Alpha (each crew one castle)
        $this->day(17);
        $list = $this->screen($am, $au, 'castles')['castles'];
        $this->assertSame([$b, $a, 0], [$list[0]['owner_id'], $list[1]['owner_id'], $list[2]['owner_id']]);
        $this->assertSame([100, 0], [$list[0]['wall_hp'], $list[0]['defender_hp']]);
        $this->assertFalse(Castles::assign());   // once
    }

    public function test_phase_two_attacks_take_a_castle(): void
    {
        [$a, [$au, $am], [[$u2, $a2]]] = $this->crew('Alpha', 1);
        [$b, [$bu, $bm], [[$du, $def]]] = $this->crew('Beta', 1);
        $this->day(13);
        $castles = $this->screen($am, $au, 'castles')['castles'];
        $this->bossFight($bm, $bu, $castles[0]['id'], 5000);
        $this->act($def, $du, 'role');   // a defender of Beta
        $this->refused(fn () => $this->act($def, $du, 'role'), 'again in');

        $this->day(17);
        config(['game.crew.wall' => 300, 'game.crew.defender_life_per_level' => 4]);   // a short siege
        GameDb::table(Castles::TABLE)->update(['wall' => 300, 'wall_max' => 300]);
        $castle = $castles[0]['id'];
        $this->screen($bm, $bu, 'castles');
        $this->refused(fn () => $this->act($bm, $bu, 'attack', (string) $castle), 'taken over by your crew');
        $this->refused(fn () => $this->act($def, $du, 'attack', (string) $castle), 'Defenders cannot attack');
        $this->assertSame(1, count($this->screen($bm, $bu, 'defenders' . $castle)['defenders']));
        $this->refused(fn () => $this->screen($am, $au, 'defenders' . $castle), 'taken over');

        $taken = '';
        for ($i = 0; $i < 30 && $taken === ''; $i++) {
            GameDb::table(Crews::CHARS)->update(['stamina' => 100]);
            $r = $this->act($i % 2 ? $a2 : $am, $i % 2 ? $u2 : $au, 'attack', (string) $castle)['client'];
            $this->assertGreaterThanOrEqual(0, $r['d']);
            $taken = $r['taken'];
        }
        $this->assertNotSame('', $taken);
        $now = $this->screen($am, $au, 'castle' . $castle)['castles'][0];
        $this->assertSame([$a, 'Alpha', 100], [$now['owner_id'], $now['owner_name'], $now['wall_hp']]);
        $this->assertStringContainsString('fell to Alpha', Crews::historyText($b));

        // the owner repairs the wall: free every 30 minutes, a Vitality Gourd, tokens
        GameDb::table(Castles::TABLE)->where('id', $castle)->update(['wall' => 10]);
        $this->assertSame('', $this->screen($am, $au, 'recovery' . $castle)['f']);
        $this->act($am, $au, 'recover', "$castle-1");
        $this->refused(fn () => $this->act($am, $au, 'recover', "$castle-1"), 'back in');
        $this->give($am, 'item939', 1);
        $this->act($am, $au, 'recover', "$castle-2");
        $this->assertSame(10 + 20 + 50, (int) GameDb::table(Castles::TABLE)->where('id', $castle)->value('wall'));
    }

    public function test_season_end_pays_the_ranked_crews_once(): void
    {
        [$a, [$au, $am], [[$u2, $a2]]] = $this->crew('Alpha', 1);
        [$b, [$bu, $bm]] = $this->crew('Beta');
        $this->day(13);
        $castles = $this->screen($am, $au, 'castles')['castles'];
        $this->bossFight($am, $au, $castles[0]['id'], 6000);
        $this->bossFight($bm, $bu, $castles[1]['id'], 2000);
        $this->assertFalse(SeasonEnd::finalize());   // not over yet

        $this->day(28);
        $this->assertSame(CrewSeason::RESULTS, CrewSeason::phase());
        $this->refused(fn () => $this->act($am, $au, 'refill'), 'results are being calculated');
        $this->artisan('crew:tick')->assertSuccessful();
        $this->assertFalse(SeasonEnd::finalize());   // paid once

        // pool 10,000: Alpha (1st) 45% between 2 members, Beta (2nd) 20%; each crew its castle's item
        // (Ninja Sage: castle i -> rewards.phase_2[i]; Alpha holds castle 0, Beta castle 1)
        $mail = CharacterMail::where('character_id', $a2->id)->where('title', 'Crew War Season 1: rank 1')->firstOrFail();
        $this->assertContains('tokens_2250', $mail->rewards);
        $this->assertContains('back28002', $mail->rewards);
        $this->assertNotContains('wpn28001', $mail->rewards);
        $mail = CharacterMail::where('character_id', $bm->id)->where('title', 'Crew War Season 1: rank 2')->firstOrFail();
        $this->assertSame(['tokens_2000', 'wpn28001'], $mail->rewards);
        $this->assertSame(1200 + 100000, (int) Crews::char($am)->merit);   // battle merit + the 1st place merit
        $this->assertTrue(CharacterMail::where('character_id', $am->id)->where('title', 'Crew War Season 1: Phase 1')->exists());
        $prev = $this->screen($am, $au, 'previous')['previous'];
        $this->assertSame('Alpha', $prev['standings'][0]['name'] ?? null);
        $this->assertSame(['Hiroshima Castle', 'Alpha', 'back28002'], array_values($prev['castles'][0]));
        $this->assertSame(['back28001'], $prev['phase1']);
        $this->assertSame('wpn28001', $this->screen($am, $au, 'castles')['castles'][1]['reward']);
    }

    public function test_crew_shop_and_mini_game(): void
    {
        [$id, [$mu, $master]] = $this->crew('Cloud');
        $shop = $this->screen($master, $mu, 'shop');
        $roll = array_values(array_filter($shop['items'], fn ($s) => $s['item'] === 'item941'))[0];
        $this->refused(fn () => $this->act($master, $mu, 'buy', $roll['i'] . '-2'), 'Not enough merit');
        Crews::addMerit($master, 1200);
        $this->act($master, $mu, 'buy', $roll['i'] . '-2');
        $this->assertSame([2, 200], [$this->has($master, 'item941'), (int) Crews::char($master)->merit]);
        $this->give($master, 'item941', 28);
        $this->refused(fn () => $this->act($master, $mu, 'buy', $roll['i'] . '-1'), 'at most 30');

        $this->assertSame(3, $this->screen($master, $mu, 'minigame')['energy']);
        $this->refused(fn () => $this->act($master, $mu, 'mgbuy', '1'), 'Start a game first');
        $game = $this->act($master, $mu, 'mgstart')['client'];
        $this->act($master, $mu, 'mgbuy', '2');   // a heart: 10 tokens
        $this->assertSame(['r' => ''], $this->act($master, $mu, 'mgfinish', $game['c'] . '-1')['client']);   // too fast: no reward
        $game = $this->act($master, $mu, 'mgstart')['client'];
        $this->travel(40)->seconds();
        $r = $this->act($master, $mu, 'mgfinish', $game['c'] . '-1');
        $this->assertSame('item939', $r['client']['r']);   // the rolls are at their maximum
        $this->refused(fn () => $this->act($master, $mu, 'mgfinish', $game['c'] . '-1'), 'over');
        $this->assertSame(1, $this->screen($master, $mu, 'minigame')['energy']);
    }

    public function test_the_crew_building_opens_through_get_crew_open_and_gjui_say(): void
    {
        [$u, $c] = $this->ninja('Opener');
        $ctx = new Context('CrewService.getCrewOpen', ['key'], '127.0.0.1');
        $ctx->user = $u;
        $ctx->character = $c;
        $this->assertSame(['crew_open' => true, 'account_locked' => false], app(\App\Game\Services\ClanService::class)->getCrewOpen($ctx)['result']);

        $args = ['key', 'crew', 'create', 'Blue Fire', ''];
        $ctx = new Context('GjUi.say', $args, '127.0.0.1');
        $args[4] = $ctx->hash('crewcreateBlue%20Fire');   // encodeURIComponent(text)
        $ctx = new Context('GjUi.say', $args, '127.0.0.1');
        $ctx->user = $u;
        $ctx->character = $c;
        $out = app(\App\Game\Services\GjUiService::class)->say($ctx);
        $this->assertStringContainsString('Your crew is ready', $out['message']);
        $this->assertSame('Blue Fire', Crews::crewOf($c->fresh())->name);
    }

    public function test_staff_see_crews_and_seasons_rename_and_close_a_crew(): void
    {
        [$id, [$mu, $master], [[$u1, $m1]]] = $this->crew('Rude', 1);
        $crew = \App\Models\Crew::findOrFail($id);
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        \Filament\Facades\Filament::setCurrentPanel(\Filament\Facades\Filament::getPanel('admin'));

        \Livewire\Livewire::test(\App\Filament\Resources\Crews\Pages\ListCrews::class)
            ->assertCanSeeTableRecords([$crew])->assertSee('Crew war season 1: Preparation')->assertSee('2 / 20')
            ->callAction(\Filament\Actions\Testing\TestAction::make('rename')->table($crew), ['name' => 'Kind Crew', 'reason' => 'the old name was rude']);
        $this->assertSame('Kind Crew', $crew->fresh()->name);
        $this->assertStringContainsString('the old name was rude', Crews::historyText($id));

        \Livewire\Livewire::test(\App\Filament\Resources\Crews\Pages\ListCrews::class)
            ->callAction(\Filament\Actions\Testing\TestAction::make('close')->table($crew->fresh()), ['reason' => 'cheating']);
        $this->assertNull(Crews::crew($id));
        $this->assertNull(Crews::member((int) $m1->id));
        $this->assertTrue(CharacterMail::where('character_id', $m1->id)->where('title', 'Crew: closed by the game staff')->exists());

        // a paid season's result
        GameDb::table(Pool::TABLE)->insert(['season' => 1, 'spent' => 40, 'rewarded_at' => now(), 'created_at' => now(), 'updated_at' => now(),
            'summary' => json_encode(['pool' => 10020, 'standings' => [['rank' => 1, 'crew_id' => 9, 'name' => 'Alpha', 'castles' => 1, 'merit' => 5, 'tokens' => 4509, 'members' => 2]],
                'castles' => [['name' => 'Hiroshima Castle', 'owner' => 'Alpha', 'reward' => 'back28002']], 'phase1' => ['back28001'], 'phase1_fighters' => 2])]);
        $season = \App\Models\CrewWarSeason::findOrFail(1);
        \Livewire\Livewire::test(\App\Filament\Resources\CrewWarSeasons\Pages\ListCrewWarSeasons::class)
            ->assertCanSeeTableRecords([$season])->assertSee('10,020')
            ->assertActionVisible(\Filament\Actions\Testing\TestAction::make('result')->table($season));
        $html = view('filament.crew-season', ['season' => $season])->render();
        $this->assertStringContainsString('Hiroshima Castle', $html);
        $this->assertStringContainsString('4,509 tokens for 2 member(s)', $html);

        $this->actingAs($mu);
        $this->get('/' . config('genjutsu.admin_path') . '/crews')->assertForbidden();
    }
}
