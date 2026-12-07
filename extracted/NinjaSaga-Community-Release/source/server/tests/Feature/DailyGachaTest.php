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

/** Daily Gacha as Ninja Sage's DailyGacha screen uses it (GjUi tab "ns"). */
class DailyGachaTest extends TestCase
{
    use RefreshDatabase;

    private function running(): void
    {
        GameDb::table('game_events')->insert([
            'key' => 'gj.gacha', 'name' => 'Daily Gacha', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    public function test_ns_screen_data_draws_and_bonus(): void
    {
        $this->running();
        $user = User::factory()->create();
        $c = $this->character($user, 'Gacha Tester', ['level' => 30]);
        Wallet::addTokens($user->id, 2000, 'test');
        $gacha = fn () => Panels::get('gacha', $c->fresh(), $user->fresh());

        $ns = $gacha()->view('ns')['ns'];
        $this->assertSame(1, $ns['coins']);   // one free spin a day without the Ninja Emblem
        $this->assertSame([60, 120, 300], $ns['price']);
        $this->assertNotEmpty($ns['top']);
        $this->assertCount(7, $ns['bonus']);
        $this->assertSame(10, $ns['bonus'][0]['req']);

        // three free spins need three coins
        $this->assertThrows(fn () => $gacha()->act('spin', 'free3'), GameError::class);
        $gacha()->act('spin', 'free');
        $this->assertSame(0, $gacha()->view('ns')['ns']['coins']);

        // six draws for tokens (the free spin may have won tokens already)
        $before = Wallet::tokens($user->id);
        $won = $gacha()->act('spin', '6')['granted']['tokens'];   // a common prize can be tokens
        $this->assertSame($before - 300 + $won, Wallet::tokens($user->id));
        $ns = $gacha()->view('ns')['ns'];
        $this->assertSame(7, $ns['spins']);
        foreach ($ns['personal'] as $row) {
            $this->assertContains($row['currency'], ['coins', 'tokens']);
        }

        // ten draws open the first bonus
        $gacha()->act('spin', '3');
        $gacha()->act('bonus', '10');
        $this->assertTrue($gacha()->view('ns')['ns']['bonus'][0]['claimed']);
        $this->assertThrows(fn () => $gacha()->act('bonus', '10'), GameError::class);
        $this->assertThrows(fn () => $gacha()->act('spin', '10'), GameError::class);   // not a Ninja Sage draw
    }

    public function test_seasonal_gacha_coins_drop_in_its_season_event(): void
    {
        foreach (['gj.gacha_halloween' => 'Halloween Gacha', 'gj.ev_halloween' => 'Night of the Pumpkin King'] as $key => $name) {
            GameDb::table('game_events')->insert([
                'key' => $key, 'name' => $name, 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
                'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
            ]);
        }
        Calendar::forget();
        $user = User::factory()->create();
        $c = $this->character($user, 'Pumpkin Fan', ['level' => 30]);
        $gacha = fn () => Panels::get('gacha_halloween', $c->fresh(), $user->fresh());

        $this->assertSame(0, $gacha()->view('ns')['ns']['coins']);
        $this->assertThrows(fn () => $gacha()->act('spin', 'free'), GameError::class);
        \App\Game\Ui\Panels\DailyGacha::battleCoins($user->id, 'ev_halloween', 2);   // the boss always drops one
        \App\Game\Ui\Panels\DailyGacha::battleCoins($user->id, 'ev_christmas', 2);   // another season's: none here
        $this->assertSame(1, $gacha()->view('ns')['ns']['coins']);
        $gacha()->act('spin', 'free');
        $this->assertSame(0, $gacha()->view('ns')['ns']['coins']);
    }
}
