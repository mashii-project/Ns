<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Support\BattleGuard;
use App\Models\CharacterMail;
use Illuminate\Support\Facades\Cache;
use App\Game\Events\Calendar;
use App\Game\Events\EventSeeder;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\SeasonEvent;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Season events with Ninja Sage's own data (gamedata ns/events.json) as its event menus use them. */
class SeasonEventTest extends TestCase
{
    use RefreshDatabase;

    public function test_halloween_runs_on_ninja_sage_bosses_milestones_and_reward_list(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_halloween', 'name' => 'Night of the Pumpkin King', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Pumpkin Hunter', ['level' => 40]);
        $menu = fn () => Panels::get('ev_halloween', $c->fresh(), $user->fresh());

        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(['Pumpkin Minion', 'Skeleton Ninja', 'Zombie Samurai', 'Headless Pumpkin Horseman', 'Cursed Pumpkin King'],
            array_column($ns['bosses'], 'name'));
        $this->assertTrue($ns['bosses'][4]['locked']);   // the Pumpkin King waits for 25 wins
        $this->assertSame([40, 45], $ns['bosses'][0]['level']);
        $this->assertCount(8, $ns['milestones']);
        $this->assertSame('Kinjutsu: Phantom Harvest', $ns['training'][0]['name']);
        $this->assertThrows(fn () => $menu()->act('fight', '4'), GameError::class);

        // wins through the event battle reward: a kill, a battle and Event Points each
        $play = EventSeeder::play('gj.ev_halloween');
        for ($i = 0; $i < 25; $i++) {
            SeasonEvent::battleDrops($c->fresh(), $user->fresh(), $play, $i % 4);
        }
        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(25, $ns['battles']);
        $this->assertSame(7, $ns['bosses'][0]['kills']);
        $this->assertFalse($ns['bosses'][4]['locked']);
        $this->assertGreaterThan(0, $ns['points']);

        // the 10-battle milestone, once
        $menu()->act('milestone', '10');
        $this->assertTrue($menu()->view('ns')['ns']['milestones'][0]['claimed']);
        $this->assertThrows(fn () => $menu()->act('milestone', '10'), GameError::class);
        $this->assertThrows(fn () => $menu()->act('milestone', '50'), GameError::class);

        // the Reward List costs Event Points
        $points = $ns['points'];
        $hair = $ns['preview']['hair'][0];
        if ($points >= $hair['price']) {
            $menu()->act('preview', 'hair.0');
            $this->assertSame($points - $hair['price'], $menu()->view('ns')['ns']['points']);
        } else {
            $this->assertThrows(fn () => $menu()->act('preview', 'hair.0'), GameError::class);
        }

        // training jutsu at Ninja Sage's price
        Wallet::addTokens($user->id, 5000, 'test');
        $menu()->act('learn', '0');
        $this->assertSame(5000 - 4999, Wallet::tokens($user->id));
        $this->assertTrue($menu()->view('ns')['ns']['training'][0]['owned']);
    }

    public function test_easter_anniversary_and_world_master_games_run_on_ninja_sage_data(): void
    {
        $expect = [
            'ev_easter' => [['Black Turtle', 'Azure Dragon', 'White Tiger', 'Vermillion Bird', 'Kirin'], 'gj/ns/bg/mission_1052.swf', 'Kinjutsu: Kirin Dash'],
            'ev_anniversary' => [['Ebisu', 'Daikokuten', 'Fukurokuju', 'Jurojin', 'Hotei', 'Bishamonten', 'Benzaiten', 'Taikoman'], 'gj/ns/bg/mission_1047.swf', 'Kinjutsu: Throwing Shield'],
            'ev_wmg' => [['Grand Master Titan', 'Abbys Leviathan', 'Wrestling Gorilla'], 'gj/ns/bg/mission_1055.swf', null],
        ];
        $user = User::factory()->create();
        $c = $this->character($user, 'Festival Fighter', ['level' => 50]);
        foreach ($expect as $key => [$bosses, $bg, $jutsu]) {
            GameDb::table('game_events')->insert([
                'key' => 'gj.' . $key, 'name' => $key, 'recurrence' => 'weekly',
                'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
                'created_at' => now(), 'updated_at' => now(),
            ]);
            Calendar::forget();
            $menu = Panels::get($key, $c->fresh(), $user->fresh());
            $ns = $menu->view('ns')['ns'];
            $this->assertSame($bosses, array_column($ns['bosses'], 'name'), $key);
            $this->assertCount(8, $ns['milestones'], $key);
            $this->assertSame('gj/ns/menus/' . $key . '.jpg', $ns['skin'], $key);
            // Ninja Sage's training, or one of the theme's jutsu when it has none (World Master Games)
            $jutsu === null ? $this->assertNotEmpty($ns['training'], $key) : $this->assertSame($jutsu, $ns['training'][0]['name'], $key);
            // the first boss fights on Ninja Sage's own background
            $this->assertSame($bg, $menu->act('fight', '0')['battle']['nsbg'], $key);
        }
    }

    public function test_ramadhan_is_a_seven_turn_damage_battle(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_ramadhan', 'name' => 'Ramadhan Kareem', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Spectre Hunter', ['level' => 50]);
        $menu = fn () => Panels::get('ev_ramadhan', $c->fresh(), $user->fresh());

        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(['Ghost Spectre'], array_column($ns['bosses'], 'name'));
        $this->assertStringContainsString('7 turns', $ns['bosses'][0]['line']);
        $this->assertFalse($ns['bosses'][0]['locked']);

        // the finish: the damage the client reports in the event array, under the request's signature
        $finish = function (bool $signed) use ($c, $user) {
            $battle = $menu = Panels::get('ev_ramadhan', $c->fresh(), $user->fresh())->act('fight', '0')['battle'];
            $this->assertSame([7, true, 'gj/ns/bg/mission_1049.swf'], [$battle['turns'], $battle['solo'], $battle['nsbg']]);
            $live = BattleGuard::peek($c);
            $live['t'] -= 30;
            Cache::put('battle:' . $c->id, $live, 600);
            $args = ['key', '', 'enemy20134', 0, ['gjdmg:14000', 0], 'v1', 'b1', '{}', ''];
            $ctx = new Context('ItemDAO.getBossReward', $args, '127.0.0.1');
            $args[1] = $signed ? $ctx->hash('enemy20134|0|gjdmg:14000,0') : 'forged';
            $ctx = new Context('ItemDAO.getBossReward', $args, '127.0.0.1');
            $ctx->user = $user;
            $ctx->character = $c->fresh();

            return EventBattles::bossReward($ctx, $c->fresh(), ['enemy20134'], true);
        };
        $finish(true);   // 14,000 damage: the top tier
        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(50, $ns['points']);
        $this->assertStringContainsString('Your best: 14,000', $ns['bosses'][0]['line']);
        // the free outfit and pet come by mail with the first win, once
        $finish(false);   // a report the signature does not cover counts no damage: the lowest points
        $this->assertSame(60, $menu()->view('ns')['ns']['points']);
        $this->assertSame(1, CharacterMail::where('character_id', $c->id)->where('title', 'Event gift')->count());
        $this->assertSame(2, $menu()->view('ns')['ns']['battles']);
    }

    public function test_phantom_kyunoki_fights_3_3s_kyunoki_with_its_milestones(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_kyunoki', 'name' => 'Phantom Kyunoki', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Seal Keeper', ['level' => 50]);
        $ns = Panels::get('ev_kyunoki', $c, $user)->view('ns')['ns'];

        // one battle against the head and both hands (3.3's own Kyunoki), never locked
        $this->assertCount(1, $ns['bosses']);
        $this->assertSame(['enemy258', 'enemy256', 'enemy257'], $ns['bosses'][0]['enemies']);
        $this->assertFalse($ns['bosses'][0]['locked']);
        $this->assertSame('', $ns['skin']);
        // Ninja Sage's milestones, its set and seal jutsu being 3.3's own items
        $this->assertSame([50, 100, 200, 300], array_column($ns['milestones'], 'req'));
        $this->assertSame('set1312', $ns['milestones'][1]['items'][0]['code']);
        $this->assertSame('skill484', $ns['milestones'][2]['items'][0]['code']);
        $this->assertSame("Kinjutsu: Kyunoki's Falling Omen", $ns['training'][0]['name']);
    }

    public function test_christmas_new_year_gift_is_free_and_once(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_christmas', 'name' => "Yuki Onna's Eternal Winter", 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Snow Walker', ['level' => 30]);
        $menu = fn () => Panels::get('ev_christmas', $c->fresh(), $user->fresh());

        \Illuminate\Support\Carbon::setTestNow(\Carbon\CarbonImmutable::parse('2026-12-20 12:00', config('genjutsu.game_timezone')));
        $gift = $menu()->view('ns')['ns']['new_year'];
        $this->assertCount(2, $gift['items']);
        $this->assertSame(2027, $gift['year']);
        $this->assertFalse($gift['claimed']);
        $this->assertThrows(fn () => $menu()->act('new_year', ''), GameError::class);   // only on New Year's Day

        \Illuminate\Support\Carbon::setTestNow(\Carbon\CarbonImmutable::parse('2027-01-01 09:00', config('genjutsu.game_timezone')));
        $menu()->act('new_year', '');
        $this->assertTrue($menu()->view('ns')['ns']['new_year']['claimed']);
        $this->assertThrows(fn () => $menu()->act('new_year', ''), GameError::class);
        \Illuminate\Support\Carbon::setTestNow();
    }

    public function test_christmas_minigame_round_hearts_and_rank_rewards(): void
    {
        foreach (['gj.ev_christmas' => "Yuki Onna's Eternal Winter", 'gj.gacha_christmas' => 'Christmas Gacha'] as $k => $name) {
            GameDb::table('game_events')->insert([
                'key' => $k, 'name' => $name, 'recurrence' => 'weekly',
                'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
                'created_at' => now(), 'updated_at' => now(),
            ]);
        }
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Slime Hunter', ['level' => 30]);
        $menu = fn () => Panels::get('ev_christmas', $c->fresh(), $user->fresh());
        $roundStarted = function (int $ago) use ($c) {
            $run = \App\Game\Events\EventBattles::occurrenceId(Calendar::current('gj.ev_christmas'));
            \App\Game\Support\State::update($c->id, "season.gj.ev_christmas.$run", fn ($s) => ['mg' => time() - $ago] + (array) $s, []);
        };

        $mg = $menu()->view('ns')['ns']['minigame'];
        $this->assertSame(5, $mg['energy']);
        $menu()->act('mg_start', '');
        $this->assertSame(4, $menu()->view('ns')['ns']['minigame']['energy']);
        $this->assertThrows(fn () => $menu()->act('mg_finish', '30'), GameError::class);   // before the round is over

        $menu()->act('mg_start', '');
        $roundStarted(61);
        $result = $menu()->act('mg_finish', '45');   // rank C: 2 coins, 3 Ninja Essence
        $this->assertSame('C', $result['client']['rank']);
        $this->assertSame(2, (int) \App\Game\Support\State::userGet($user->id, 'gacha_christmas:coins', 0));
        $this->assertThrows(fn () => $menu()->act('mg_finish', '45'), GameError::class);   // once a round

        $menu()->act('mg_start', '');
        $roundStarted(61);
        $this->assertThrows(fn () => $menu()->act('mg_finish', '500'), GameError::class);  // no round reaches that
    }

    public function test_training_upgrade_needs_and_replaces_the_jutsu_before_it(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.ev_underworld', 'name' => 'Confronting Death', 'recurrence' => 'weekly',
            'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]), 'params' => json_encode([]), 'enabled' => true,
            'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Death Seeker', ['level' => 40]);
        Wallet::addTokens($user->id, 9000, 'test');
        $menu = fn () => Panels::get('ev_underworld', $c->fresh(), $user->fresh());

        $this->assertSame(['Erebos Beam', 'Advance Erebos Beam'], array_column($menu()->view('ns')['ns']['training'], 'name'));
        $this->assertThrows(fn () => $menu()->act('learn', '1'), GameError::class);   // the upgrade before the jutsu

        $menu()->act('learn', '0');
        $c->forceFill(['equipped_skills' => '22313'])->save();
        $result = $menu()->act('learn', '1');
        $this->assertSame(['skill22313'], $result['removed']);
        $c = $c->fresh();
        $this->assertFalse($c->inventory()->has('skill', 22313));
        $this->assertTrue($c->inventory()->has('skill', 22314));
        $this->assertSame([], $c->equippedSkillIds());
        // both count as known: the upgrade took the first one's place
        $this->assertSame([true, true], array_column($menu()->view('ns')['ns']['training'], 'owned'));
        $this->assertThrows(fn () => $menu()->act('learn', '0'), GameError::class);
    }
}
