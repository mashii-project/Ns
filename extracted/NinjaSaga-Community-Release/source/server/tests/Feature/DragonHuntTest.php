<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\Inventory;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\DragonHunt;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Tests\TestCase;

/** Dragon Hunt and Dragon Gacha on 3.3's own dragons, Dragon Balls, Seal Reel and Dragon Coins. */
class DragonHuntTest extends TestCase
{
    use RefreshDatabase;

    private function give($c, string $code, int $n = 1): void
    {
        [$cat, $num] = Inventory::parse($code);
        $c->inventory()->add($cat, $num, $n);
    }

    private function have($c, string $code): int
    {
        [$cat, $num] = Inventory::parse($code);

        return $c->fresh()->inventory()->count($cat, $num);
    }

    /** The battle started long enough ago for its finish. */
    private function fought($c): void
    {
        $live = BattleGuard::peek($c);
        $live['t'] -= 30;
        Cache::put('battle:' . $c->id, $live, 600);
    }

    private function finish(User $user, $c, bool $sealed): array
    {
        $ctx = new Context('ItemDAO.getBossReward', ['key', 'sig', 'enemy338', 0, ['', 3, 0, 40, 'b', $sealed ? 1 : 0]], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        return DragonHunt::bossReward($ctx, $c->fresh(), ['enemy338'], true);
    }

    public function test_a_full_set_of_dragon_balls_opens_a_sealing_battle(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Dragon Seeker', ['level' => 40]);
        $menu = fn () => Panels::get('dragon_hunt', $c->fresh(), $user->fresh());

        $ns = $menu()->view('ns')['ns'];
        $this->assertSame(['Evil Clown Dragon', 'Snow Blue Dragon', 'Thunder Triple Dragon', 'Earth Dragon Turtle', 'Inferno Chains Dragon'],
            array_column($ns['dragons'], 'name'));
        $this->assertFalse($ns['dragons'][0]['ready']);
        $this->assertThrows(fn () => $menu()->act('fight', '0.0'), GameError::class);   // no Dragon Balls

        foreach (range(775, 781) as $n) {
            $this->give($c, "item$n");
        }
        Wallet::addTokens($user->id, 200, 'test');
        $this->assertTrue($menu()->view('ns')['ns']['dragons'][0]['ready']);
        $out = $menu()->act('fight', '0.2');   // Easy: 100 tokens, a 25% capture range
        $this->assertSame(100, Wallet::tokens($user->id));
        $this->assertSame(['enemy338'], $out['battle']['enemies']);
        $this->assertSame('easy', $out['battle']['special']['mode']);
        $this->assertSame(25, $out['battle']['special']['less'] - $out['battle']['special']['over']);
        $this->assertSame(0, $this->have($c, 'item775'));
        $this->assertSame('dragon', BattleGuard::peek($c)['kind']);

        // sealed with a Seal Reel: the dragon's pet
        BattleGuard::tag($c, 'seal');
        $this->fought($c);
        $reward = $this->finish($user, $c, true);
        $this->assertContains('pet_104', $reward['reward_get']);
        $this->assertTrue(CharacterPet::where(['character_id' => $c->id, 'pet_id' => 104])->exists());
        $this->assertNull(BattleGuard::peek($c));
    }

    public function test_a_dragon_beaten_without_a_seal_drops_a_dragon_coin(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Coin Hunter', ['level' => 40]);
        foreach (range(775, 781) as $n) {
            $this->give($c, "item$n");
        }
        Panels::get('dragon_hunt', $c, $user)->act('fight', '0.0');   // Hard: free
        $this->fought($c);
        // the client says sealed, but no Seal Reel went through: not a capture
        $reward = $this->finish($user, $c, true);
        $this->assertContains('item_773', $reward['reward_get']);
        $this->assertSame(1, $this->have($c, 'item773'));
        $this->assertFalse(CharacterPet::where(['character_id' => $c->id, 'pet_id' => 104])->exists());
    }

    public function test_dragon_gacha_draws_for_coins_or_tokens(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Lucky Drawer', ['level' => 40]);
        $gacha = fn () => Panels::get('dragon_gacha', $c->fresh(), $user->fresh());

        $this->assertThrows(fn () => $gacha()->act('draw', 'coins.1'), GameError::class);
        $this->give($c, 'item773', 2);
        $out = $gacha()->act('draw', 'coins.2');
        $this->assertCount(2, $out['client']['rewards']);
        // both coins were taken (a draw can win a Dragon Coin back, so the bag is not always empty)
        $this->assertSame(['item773', 'item773'], $out['removed']);
        $this->assertLessThanOrEqual(2, $this->have($c, 'item773'));

        Wallet::addTokens($user->id, 300, 'test');
        $out = $gacha()->act('draw', 'tokens.6');
        $this->assertCount(6, $out['client']['rewards']);
        $this->assertSame(175, Wallet::tokens($user->id));   // six draws cost 125
        $this->assertThrows(fn () => $gacha()->act('draw', 'tokens.3'), GameError::class);
        $this->assertCount(39, $gacha()->view('ns')['ns']['top']);
    }
}
