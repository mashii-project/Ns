<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\DivineTree;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Divine Tree (Ninja Sage DivineTree): plant, water, harvest, milestones, the battle bonus. */
class DivineTreeTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_tree_grows_with_water_and_is_harvested(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Gardener', ['level' => 30]);
        $tree = fn () => Panels::get('divine', $c->fresh(), $user->fresh());

        $ns = $tree()->view('ns')['ns'];
        $this->assertSame([0, 2, 6], [$ns['level'], $ns['chances'], count($ns['trees'])]);
        $this->assertThrows(fn () => $tree()->act('water', ''), GameError::class);   // nothing planted

        $tree()->act('plant', '4');   // Nightpine Berrycrest: 200,000 gold
        $this->assertSame(['tree_nightpineberrycrest', 1, 50], [$tree()->view('ns')['ns']['tree'], 1, $tree()->view('ns')['ns']['need']]);
        $this->assertThrows(fn () => $tree()->act('plant', '0'), GameError::class);

        // two free waterings, then water for tokens
        $tree()->act('water', '');
        $tree()->act('water', '');
        $this->assertSame(0, $tree()->view('ns')['ns']['chances']);
        $this->assertThrows(fn () => $tree()->act('water', ''), GameError::class);
        Wallet::addTokens($user->id, 100, 'test');
        while ($tree()->view('ns')['ns']['level'] < 3) {
            $tree()->act('buy', '');
            $tree()->act('water', '');
        }
        $this->assertLessThan(100, Wallet::tokens($user->id));
        $this->assertThrows(fn () => $tree()->act('water', ''), GameError::class);   // grown: harvest it

        $gold = (int) $c->fresh()->gold;
        $out = $tree()->act('harvest', '');
        $this->assertSame(200000, $out['granted']['gold']);
        $this->assertSame($gold + 200000, (int) $c->fresh()->gold);
        $this->assertSame([0, 1], [$tree()->view('ns')['ns']['level'], DivineTree::harvests($c->id)]);
    }

    public function test_milestones_and_the_battle_bonus_follow_the_harvests(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Harvester', ['level' => 30]);
        $tree = fn () => Panels::get('divine', $c->fresh(), $user->fresh());

        $this->assertThrows(fn () => $tree()->act('claim', '0'), GameError::class);   // 2 harvests needed
        State::put($c->id, 'divine.harvests', 10);
        $this->assertSame(100000, $tree()->act('claim', '0')['granted']['gold']);
        $this->assertThrows(fn () => $tree()->act('claim', '0'), GameError::class);   // once
        $tree()->act('claim', '3');   // Nature Necklace at 10 harvests
        $this->assertTrue($c->fresh()->inventory()->has('accessory', 22118));
        $this->assertThrows(fn () => $tree()->act('claim', '4'), GameError::class);   // 14 harvests

        $this->assertSame(2, DivineTree::bonus($c));
        $this->assertSame(1020, DivineTree::boost($c, 1000));
        State::put($c->id, 'divine.harvests', 20);
        $this->assertSame(1050, DivineTree::boost($c, 1000));

        $board = $tree()->view('nsboard')['ns'];
        $this->assertSame([1, 20], [$board['rank'], $board['top'][0]['harvest']]);
    }
}
