<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Services\ShopService;
use App\Game\Support\GameDb;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Shop items only expire when 3.3 rents them (expiry_hour). The battle pills' expiry_day is their
 * effect length in turns, so a Fire Gan bought with tokens stays until it is used.
 */
class ShopExpiryTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_battle_pill_bought_with_tokens_does_not_expire(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 100])->save();
        $c = $this->character($user, 'PillBuyer', ['level' => 20]);
        $ctx = new Context('CharacterDAO.buyItem', ['key', 'item64', 2], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        $this->assertSame(1, (new ShopService())->buyItem($ctx)['status']);
        $row = GameDb::table('character_items')->where(['character_id' => $c->id, 'category' => 'item', 'item_id' => 64])->first();
        $this->assertNotNull($row);
        $this->assertSame(2, (int) $row->quantity);
        $this->assertNull($row->expires_at);
        $this->assertSame(70, (int) $user->fresh()->tokens);
    }
}
