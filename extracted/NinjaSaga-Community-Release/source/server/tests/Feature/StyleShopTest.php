<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Services\StyleService;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The Style Shop's hair list (SystemData.getHairData). */
class StyleShopTest extends TestCase
{
    use RefreshDatabase;

    public function test_ported_reward_hair_styles_go_out_as_rarity_5_so_an_owner_finds_them(): void
    {
        $user = User::factory()->create();
        $ctx = new Context('SystemData.getHairData', ['key', 'en'], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $this->character($user, 'Stylist');
        $hairs = collect((new StyleService())->getHairData($ctx)['hair_data'])->keyBy('id');

        $this->assertSame(5, $hairs['hair20064']['rarity']);   // Phoenix Hairstyle: a ported reward style (6 in the data)
        $this->assertFalse($hairs['hair20064']['vendor']);      // still not sold
        $this->assertSame(5, $hairs['hair17']['rarity']);       // 3.3's own limited style stays 5
        $this->assertSame(1, $hairs['hair1']['rarity']);        // a shop style stays 1
        $this->assertFalse($hairs->contains(fn ($h) => $h['rarity'] === 6));
    }
}
