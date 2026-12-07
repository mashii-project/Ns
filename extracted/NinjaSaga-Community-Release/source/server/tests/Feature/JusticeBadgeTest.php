<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\Inventory;
use App\Game\Ui\Panels;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Justice Badge: Ninja Sage's exchange of the Eudemon Garden's badges (ported item22110). */
class JusticeBadgeTest extends TestCase
{
    use RefreshDatabase;

    public function test_badges_are_exchanged_for_ninja_sage_rewards(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Badge Keeper', ['level' => 30]);
        [$cat, $num] = Inventory::parse('item22110');
        $this->assertSame('material', $cat);
        $c->inventory()->add($cat, $num, 45);
        $panel = fn () => Panels::get('justice', $c->fresh(), $user->fresh());

        $ns = $panel()->view('ns')['ns'];
        $this->assertSame(45, $ns['badges']);
        $this->assertSame([20, 15, 25, 30], array_column($ns['rows'], 'price'));
        $this->assertSame('100 SS', $ns['rows'][3]['label']);

        $out = $panel()->act('exchange', '3');   // 100 SS for 30 badges
        $this->assertSame(100, (int) $c->fresh()->senjutsu_spirit);
        $this->assertCount(30, $out['removed']);
        $this->assertSame(15, $c->fresh()->inventory()->count($cat, $num));

        $gold = (int) $c->fresh()->gold;
        $panel()->act('exchange', '1');          // 50,000 gold for 15
        $this->assertSame($gold + 50000, (int) $c->fresh()->gold);
        $this->assertThrows(fn () => $panel()->act('exchange', '0'), GameError::class);   // no badges left
    }

    public function test_the_first_fifteen_badges_of_a_day_are_certain(): void
    {
        config(['game.justice_badge' => [15, 0]]);
        $user = User::factory()->create();
        $c = $this->character($user, 'Daily Hunter', ['level' => 30]);
        $got = 0;
        for ($i = 0; $i < 20; $i++) {
            $got += count(\App\Game\Ui\Panels\JusticeBadge::drop($c));
        }
        $this->assertSame(15, $got);
    }
}
