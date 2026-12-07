<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\PetCombination;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** 3.3's dragon Pet Combination on Ninja Sage's screen: requirements, gold, success, failure, boost. */
class PetCombinationTest extends TestCase
{
    use RefreshDatabase;

    private function dragon($c, int $petId, int $level = 20, int $mp = 100): CharacterPet
    {
        return CharacterPet::create(['character_id' => $c->id, 'pet_id' => $petId, 'name' => 'Dragon' . $petId, 'level' => $level,
            'xp' => 0, 'maturity' => $mp, 'equipped' => false, 'skills' => '']);
    }

    private function act(string $action, string $arg, $c, User $user): array
    {
        return GameDb::transaction(fn () => Panels::get('petcombo', $c->fresh(), $user->fresh())->act($action, $arg));
    }

    public function test_the_combination_follows_the_dragon_data(): void
    {
        $this->assertSame([1, 50000], [PetCombination::tier(GameData::pet('pet104')), PetCombination::gold(GameData::pet('pet104'))]);
        $this->assertSame([2, 100000], [PetCombination::tier(GameData::pet('pet117')), PetCombination::gold(GameData::pet('pet117'))]);
        foreach (range(1, 30) as $i) {
            $tier = PetCombination::tier(GameData::pet('pet' . PetCombination::result(1)));
            $this->assertContains($tier, [1, 2]);   // a basic dragon or a combined one
        }

        $user = User::factory()->create();
        $user->forceFill(['tokens' => 600])->save();
        $c = $this->character($user, 'Tamer', ['level' => 40, 'gold' => 500000]);
        $a = $this->dragon($c, 104);
        $b = $this->dragon($c, 117);
        $young = $this->dragon($c, 105, 19);
        CharacterPet::create(['character_id' => $c->id, 'pet_id' => 5, 'name' => 'Suki', 'level' => 30, 'xp' => 0, 'maturity' => 100, 'equipped' => false, 'skills' => '']);

        $view = Panels::get('petcombo', $c, $user)->view('ns')['ns'];
        $this->assertSame([$a->id, $b->id, $young->id], array_column($view['pets'], 'pet_id'));   // only dragons
        $this->assertSame(50, $view['rate']);
        $this->assertCount(9, $view['ranks']['rank_i']);   // every basic dragon on the reward list
        $this->assertStringContainsString('Cooldown: 5', $view['pets'][0]['skill_tips'][1]);   // Poisonous Fog Attack

        try {
            $this->act('combine', $a->id . '-' . $young->id, $c, $user);
            $this->fail('A young dragon was combined.');
        } catch (GameError $e) {
            $this->assertStringContainsString('not mature enough', $e->getMessage());
        }

        $this->act('boost', '', $c, $user);
        $this->assertSame(100, (int) $user->fresh()->tokens);
        $this->assertSame(80, Panels::get('petcombo', $c->fresh(), $user->fresh())->view('ns')['ns']['rate']);

        // tries until one works; a failure halves the MP, so give it back each time
        $done = null;
        for ($i = 0; $i < 40 && $done === null; $i++) {
            $before = (int) $c->fresh()->gold;
            $r = $this->act('combine', $a->id . '-' . $b->id, $c, $user);
            $this->assertSame($before - 150000, (int) $c->fresh()->gold);
            if ($r['client']['success']) {
                $done = $r;
            } else {
                $this->assertSame(50, (int) $a->fresh()->maturity);
                $c->forceFill(['gold' => 500000])->save();
                CharacterPet::whereKey([$a->id, $b->id])->update(['maturity' => 100]);
            }
        }
        $this->assertNotNull($done);
        $this->assertSame([$a->id, $b->id], $done['client']['removed']);
        $this->assertNull(CharacterPet::find($a->id));
        $new = (int) substr($done['client']['pet'], 3);
        $this->assertContains(PetCombination::tier(GameData::pet('pet' . $new)), [2, 3]);
        $this->assertSame(1, CharacterPet::where('character_id', $c->id)->where('pet_id', $new)->count());
        $this->assertCount(1, $done['granted']['pets']);
    }
}
