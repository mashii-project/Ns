<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Jutsu Market as Ninja Sage's LimitedStore screen uses it (GjUi tabs "ns" and "nslist"). */
class JutsuMarketTest extends TestCase
{
    use RefreshDatabase;

    public function test_ns_screen_buy_refresh_and_list(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.market', 'name' => 'Limited Store', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Market Tester', ['level' => 60]);
        Wallet::addTokens($user->id, 5000, 'test');
        $market = fn () => Panels::get('market', $c->fresh(), $user->fresh());

        $ns = $market()->view('ns')['ns'];
        $this->assertCount(3, $ns['items']);
        $this->assertFalse($ns['emblem']);
        $this->assertSame(1, $ns['free_refreshes']);
        $this->assertSame(0, $ns['refresh']);
        $item = $ns['items'][0];
        [$free, $emblem] = $item['prices'];
        $this->assertSame((int) (round($free * 0.8 / 10) * 10), $emblem);
        $this->assertFalse($item['owned']);

        // a free user pays the free price; the jutsu is ticked
        $market()->act('buy', $item['code']);
        $this->assertSame(5000 - $free, Wallet::tokens($user->id));
        $this->assertTrue($market()->view('ns')['ns']['items'][0]['owned']);
        $this->assertThrows(fn () => $market()->act('buy', $item['code']), GameError::class);

        // the list counts it as known
        $list = $market()->view('nslist')['ns']['list'];
        $this->assertNotEmpty($list);
        $this->assertTrue(collect($list)->firstWhere('code', $item['code'])['owned']);

        // the free refresh, then tokens; new jutsu each time
        $market()->act('refresh', '');
        $ns = $market()->view('ns')['ns'];
        $this->assertSame(0, $ns['free_refreshes']);
        $this->assertSame(50, $ns['refresh']);
        $this->assertNotContains($item['code'], array_column($ns['items'], 'code'));
        $market()->act('refresh', '');
        $this->assertSame(5000 - $free - 50, Wallet::tokens($user->id));
    }

    public function test_the_package_kinjutsu_players_asked_for_are_sold_at_their_own_price(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.market', 'name' => 'Limited Store', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Susanoo Fan', ['level' => 30]);   // 1,260 CP: Perfect Susanoo costs 1,000
        Wallet::addTokens($user->id, 5000, 'test');

        $skills = \App\Game\Ui\Panels\JutsuMarket::skills();
        foreach (['skill691', 'skill815', 'skill672', 'skill690', 'skill813', 'skill814'] as $id) {
            $this->assertArrayHasKey($id, $skills);
        }
        // in the list of every jutsu the market can show
        $codes = array_column(Panels::get('market', $c->fresh(), $user->fresh())->view('nslist')['ns']['list'], 'code');
        $this->assertContains('skill815', $codes);

        // offered: the package price, not one by its level (level 1 would be the cheapest)
        \App\Game\Support\State::put($c->id, 'market:' . now(config('genjutsu.game_timezone'))->toDateString(),
            ['offers' => ['skill815', 'skill691', 'skill672'], 'bought' => [], 'refreshes' => 0]);
        $items = collect(Panels::get('market', $c->fresh(), $user->fresh())->view('ns')['ns']['items'])->keyBy('code');
        $this->assertSame([2999, 2400], $items['skill815']['prices']);
        $this->assertSame([2499, 2000], $items['skill691']['prices']);
        Panels::get('market', $c->fresh(), $user->fresh())->act('buy', 'skill815');
        $this->assertTrue($c->fresh()->inventory()->has('skill', 815));
        $this->assertSame(5000 - 2999, Wallet::tokens($user->id));
    }

    public function test_a_jutsu_the_ninja_lacks_the_cp_for_is_neither_offered_nor_sold(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.market', 'name' => 'Limited Store', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
        $user = User::factory()->create();
        // level 5: 260 CP; Perfect Susanoo needs 1,000 and Throwing Shield 400
        $c = $this->character($user, 'Little Aiko', ['level' => 5]);
        Wallet::addTokens($user->id, 5000, 'test');
        $this->assertSame(260, \App\Game\Ui\Panels\JutsuMarket::maxCp($c));
        $codes = array_column(Panels::get('market', $c->fresh(), $user->fresh())->view('nslist')['ns']['list'], 'code');
        $this->assertNotContains('skill815', $codes);
        $this->assertNotContains('skill690', $codes);
        // an offer from before the check is refused at the till, nothing is paid
        \App\Game\Support\State::put($c->id, 'market:' . now(config('genjutsu.game_timezone'))->toDateString(),
            ['offers' => ['skill815'], 'bought' => [], 'refreshes' => 0]);
        $this->assertThrows(fn () => Panels::get('market', $c->fresh(), $user->fresh())->act('buy', 'skill815'), GameError::class, '1000 CP');
        $this->assertSame(5000, Wallet::tokens($user->id));
        // 5 Water points: 410 CP, Throwing Shield can be used
        $c->forceFill(['water' => 5])->save();
        $codes = array_column(Panels::get('market', $c->fresh(), $user->fresh())->view('nslist')['ns']['list'], 'code');
        $this->assertContains('skill690', $codes);
    }
}
