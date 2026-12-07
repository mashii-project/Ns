<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Services\EudemonService;
use App\Game\Support\GameDb;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\Blacksmith;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The Blacksmith House (Ninja Sage's Blacksmith on 3.3's weapons and magatama) and where magatama come from. */
class BlacksmithTest extends TestCase
{
    use RefreshDatabase;

    private function forge(string $arg, $c, User $user): array
    {
        return GameDb::transaction(fn () => Panels::get('blacksmith', $c->fresh(), $user->fresh())->act('forge', $arg));
    }

    private function refused(string $arg, $c, User $user, string $words): void
    {
        try {
            $this->forge($arg, $c, $user);
            $this->fail("Forged $arg.");
        } catch (GameError $e) {
            $this->assertStringContainsString($words, $e->getMessage());
        }
    }

    public function test_recipes_are_3_3_weapons_and_magatama(): void
    {
        $data = Blacksmith::data();
        $this->assertCount(64, $data['recipes']);
        $this->assertSame(['item904', 'item905', 'item906', 'item907', 'item908', 'item909'], $data['magatama']);
        $this->assertSame(['weapon' => 'wpn609', 'req' => 'wpn3', 'mats' => ['item904' => 1], 'gold' => 1000, 'tokens' => 100], $data['recipes'][0]);

        $user = User::factory()->create();
        $c = $this->character($user, 'Smith', ['level' => 20, 'gold' => 5000]);
        $c->inventory()->add('weapon', 3);
        $c->inventory()->add('material', 904, 4);
        $view = Panels::get('blacksmith', $c, $user)->view('ns')['ns'];
        $this->assertSame([4, 0, 0, 0, 0, 0], $view['magatama']);
        $first = $view['recipes'][0];
        $this->assertSame(['Sai Ex', 'Sai', 1, false], [$first['weapon']['name'], $first['req']['name'], $first['req']['owned'], $first['owned']]);
        $this->assertSame([1, 0, 0, 0, 0, 0], $first['mats']);
    }

    public function test_forging_with_magatama_and_gold_or_with_tokens(): void
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => 250])->save();
        $c = $this->character($user, 'Smith', ['level' => 20, 'gold' => 1500]);
        $inv = $c->inventory();

        $this->refused('wpn609-gold', $c, $user, 'required weapon');
        $inv->add('weapon', 3);
        $this->refused('wpn609-gold', $c, $user, 'enough magatama');
        $inv->add('material', 904, 2);
        $c->forceFill(['equipped_weapon' => 3])->save();
        $this->refused('wpn609-gold', $c, $user, 'Take off');
        $c->forceFill(['equipped_weapon' => 1])->save();

        $r = $this->forge('wpn609-gold', $c, $user);
        $this->assertSame(['item904', 'wpn3'], $r['removed']);
        $this->assertSame(500, (int) $c->fresh()->gold);
        $fresh = $c->fresh()->inventory();
        $this->assertSame([1, 0, 1], [$fresh->count('material', 904), $fresh->count('weapon', 3), $fresh->count('weapon', 609)]);

        // tokens instead of magatama and gold (Blood Drinker from a Spring Kunai: 100 tokens)
        $fresh->add('weapon', 24);
        $r = $this->forge('wpn119-tokens', $c, $user);
        $this->assertSame(['wpn24'], $r['removed']);
        $this->assertSame([150, 500], [(int) $user->fresh()->tokens, (int) $c->fresh()->gold]);
        $this->assertSame(1, $c->fresh()->inventory()->count('weapon', 119));

        $this->refused('wpn1-gold', $c, $user, 'cannot be forged');
    }

    public function test_the_eudemon_garden_gives_magatama_by_room_rank(): void
    {
        foreach (range(1, 40) as $i) {
            $one = EudemonService::magatama(1);
            $this->assertSame('item904', $one[0]);
            $this->assertLessThanOrEqual(2, count($one));
            $five = EudemonService::magatama(5);
            $this->assertSame('item908', $five[0]);
            $this->assertEmpty(array_diff($five, ['item908', 'item909']));
        }
    }
}
