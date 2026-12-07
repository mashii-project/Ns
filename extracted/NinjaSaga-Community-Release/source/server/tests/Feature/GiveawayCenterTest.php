<?php

namespace Tests\Feature;

use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Ui\Panels\Giveaway;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Giveaway Center: weekly raffles, the "?" cards a winner's level turns into a real prize. */
class GiveawayCenterTest extends TestCase
{
    use RefreshDatabase;

    public function test_the_week_has_mystery_cards_and_currency_prizes(): void
    {
        $prizes = Giveaway::prizes(Giveaway::week());
        $this->assertSame(['mystery_costume'], $prizes[0]['rewards']);
        $this->assertSame(['mystery_skill'], $prizes[1]['rewards']);
        $this->assertSame(['mystery_weapon'], $prizes[3]['rewards']);
        $this->assertSame('Mystery Weapon', $prizes[3]['title']);
        $this->assertSame(['gold300000'], $prizes[4]['rewards']);
        $this->assertSame('Mystery Jutsu', Giveaway::rewardName('mystery_skill'));
    }

    public function test_a_mystery_prize_fits_its_winner(): void
    {
        $c = $this->character(User::factory()->create(), 'Winner', ['level' => 25]);
        for ($i = 0; $i < 15; $i++) {
            [$wpn] = Giveaway::resolve(['mystery_weapon'], $c);
            $this->assertStringStartsWith('wpn', $wpn);
            $this->assertLessThanOrEqual(25, (int) GameData::weapon($wpn)['level']);
            $this->assertFalse(GameData::blocked('weapon', (int) substr($wpn, 3)));

            [$skill] = Giveaway::resolve(['mystery_skill'], $c);
            $this->assertStringStartsWith('skill', $skill);
            $this->assertLessThanOrEqual(25, (int) GameData::skill($skill)['level']);
        }
        // never one it owns: own every usable weapon but one
        $usable = array_filter(\App\Game\Support\NsPools::ported('weapons'), fn ($x) => (int) ($x['level'] ?? 1) <= 25);
        $keep = array_key_first($usable);
        foreach (array_keys($usable) as $id) {
            if ($id !== $keep) {
                GameDb::table('character_items')->insert(['character_id' => $c->id, 'category' => 'weapon', 'item_id' => (int) substr($id, 3),
                    'quantity' => 1, 'created_at' => now(), 'updated_at' => now()]);
            }
        }
        $this->assertSame([$keep], Giveaway::resolve(['mystery_weapon'], $c));
        $this->assertSame(['token500'], Giveaway::resolve(['token500'], $c));
    }

    public function test_a_girl_gets_her_own_costume_and_hairstyle(): void
    {
        $c = $this->character(User::factory()->create(), 'Kunoichi', ['level' => 80]);
        $c->forceFill(['gender' => 1])->save();   // the helper's own gender 0 wins over its stats
        $rewards = Giveaway::resolve(['mystery_costume'], $c);
        $this->assertStringStartsWith('set', $rewards[0]);
        $this->assertNotNull(GameData::bodySet($rewards[0], 1));
        if (isset($rewards[1])) {
            $this->assertSame(1, (int) GameData::hair($rewards[1])['gender']);
        }
    }

    public function test_the_draw_mails_the_real_prize(): void
    {
        $c = $this->character(User::factory()->create(), 'Lucky', ['level' => 30]);
        GameDb::table('gj_giveaway_entries')->insert(['period' => Giveaway::week() - 1, 'slot' => 3, 'user_id' => $c->user_id,
            'character_id' => $c->id, 'tickets' => 1, 'created_at' => now()]);
        $this->assertGreaterThanOrEqual(1, Giveaway::draw());

        $mail = GameDb::table('character_mails')->where('character_id', $c->id)->where('title', 'You won the giveaway!')->first();
        $this->assertNotNull($mail);
        $rewards = json_decode((string) $mail->rewards, true);
        $this->assertStringStartsWith('wpn', $rewards[0]);
        $this->assertStringContainsString('Picked for you: ' . GameData::weapon($rewards[0])['name'], (string) $mail->body);
        $draw = GameDb::table('gj_giveaway_draws')->where(['period' => Giveaway::week() - 1, 'slot' => 3])->first();
        $this->assertSame(['mystery_weapon'], json_decode((string) $draw->prize, true));
        $this->assertSame($rewards, json_decode((string) $draw->winners, true)[0]['prize']);
    }
}
