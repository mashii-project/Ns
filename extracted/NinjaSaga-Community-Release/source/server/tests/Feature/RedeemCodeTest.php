<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\Rewards;
use App\Models\CharacterMail;
use App\Models\GiftCode;
use App\Models\User;
use App\Support\GiftCodes;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Website Redeem Code page: a gift code's rewards arrive by in-game mail, once per account. */
class RedeemCodeTest extends TestCase
{
    use RefreshDatabase;

    public function test_clothing_and_hair_rewards_follow_the_characters_gender(): void
    {
        $user = User::factory()->create();
        $boy = $this->character($user, 'BoyNinja');
        $girl = $this->character($user, 'GirlNinja');
        $girl->forceFill(['gender' => 1, 'hair' => '01_1', 'face' => '01_1'])->save();

        // one reward id (a boy Ninja Sage costume + hair) gives each character its own version
        foreach ([$boy, $girl] as $c) {
            Rewards::grant($c, ['set24802', 'hair24722', 'set2808'], 'test');
        }
        $this->assertTrue($boy->inventory()->has('set', 24802) && $boy->inventory()->has('hair', 24722) && $boy->inventory()->has('set', 2808));
        $this->assertTrue($girl->inventory()->has('set', 24803) && $girl->inventory()->has('hair', 24723) && $girl->inventory()->has('set', 2809));
        $this->assertFalse($girl->inventory()->has('set', 24802));
    }

    public function test_codes_are_redeemed_once_by_mail(): void
    {
        $user = User::factory()->create();
        $ninja = $this->character($user, 'Rock', ['level' => 12]);
        $ninja->forceFill(['gender' => 1])->save();
        GiftCode::create(['name' => 'Stream', 'code1' => 'ABCD2345', 'code2' => 'EFGH6789JKMN2345',
            'rewards' => ['gold_5000', 'set1286|set1287'], 'enabled' => true]);

        $this->actingAs($user)->get('/redeem')->assertOk()->assertSee('Redeem Code')->assertSee('Rock (Lv 12)');
        $this->post('/redeem', ['code' => 'abcd2345-efgh 6789 jkmn 2345', 'char' => $ninja->id])
            ->assertRedirect('/redeem')->assertSessionHas('status');
        $mail = CharacterMail::where('character_id', $ninja->id)->firstOrFail();
        $this->assertSame(['gold_5000', 'set1287'], $mail->rewards);   // girl's set

        $this->post('/redeem', ['code' => 'ABCD2345EFGH6789JKMN2345', 'char' => $ninja->id])
            ->assertSessionHasErrors(['code' => 'You have already used this code.']);
        $this->assertSame(1, CharacterMail::count());
    }

    public function test_wrong_codes_and_other_players_ninjas_are_refused(): void
    {
        $user = User::factory()->create();
        $mine = $this->character($user, 'Rock');
        $theirs = $this->character(User::factory()->create(), 'Lee');
        GiftCode::create(['name' => 'Stream', 'code1' => 'ABCD2345', 'code2' => 'EFGH6789JKMN2345', 'rewards' => ['gold_5000'], 'enabled' => true]);

        $this->actingAs($user)->post('/redeem', ['code' => 'ABCD2345EFGH6789JKMN2345', 'char' => $theirs->id])->assertSessionHas('error');
        $this->post('/redeem', ['code' => 'ABCD', 'char' => $mine->id])->assertSessionHasErrors('code');
        $this->post('/redeem', ['code' => 'WRONG000WRONGWRONGWRONG0', 'char' => $mine->id])->assertSessionHasErrors(['code' => 'This code is not valid. Please check it and try again.']);
        for ($i = 0; $i < 9; $i++) {   // the page itself takes 10 posts a minute
            try {
                GiftCodes::redeem($user, $mine, 'WRONG000', 'WRONGWRONGWRONG0', true);
            } catch (GameError) {
            }
        }
        $this->post('/redeem', ['code' => 'ABCD2345EFGH6789JKMN2345', 'char' => $mine->id])
            ->assertSessionHasErrors(['code' => 'Too many wrong codes. Please try again later.']);
        $this->assertSame(0, CharacterMail::count());
    }
}
