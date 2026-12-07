<?php

namespace Tests\Feature;

use App\Game\Support\Leveling;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The equipped pet's 20% share of every xp the ninja gets (Character.updateXP), saved on the server. */
class PetXpTest extends TestCase
{
    use RefreshDatabase;

    public function test_every_xp_gain_gives_the_equipped_pet_its_share(): void
    {
        $c = $this->character(User::factory()->create(), 'Tamer', ['level' => 14, 'rank' => 2, 'xp' => Leveling::xpForLevel(14)]);
        $pet = CharacterPet::create(['character_id' => $c->id, 'pet_id' => 20033, 'name' => 'Mini Kappa', 'level' => 1, 'xp' => 0, 'maturity' => 0, 'equipped' => true, 'skills' => '0']);
        $idle = CharacterPet::create(['character_id' => $c->id, 'pet_id' => 20019, 'name' => 'Kinton', 'level' => 1, 'xp' => 0, 'maturity' => 0, 'equipped' => false, 'skills' => '0']);

        Leveling::addXp($c, 2220);   // a Eudemon win, not a mission

        $this->assertSame(444, (int) $pet->fresh()->xp);
        $this->assertSame(Leveling::levelForXp(444, 0.2), (int) $pet->fresh()->level);
        $this->assertGreaterThan(1, (int) $pet->fresh()->level);
        $this->assertSame(0, (int) $idle->fresh()->xp);
    }

    public function test_the_pet_never_passes_its_owner(): void
    {
        $c = $this->character(User::factory()->create(), 'Tamer', ['level' => 5, 'rank' => 1, 'xp' => Leveling::xpForLevel(5)]);
        $pet = CharacterPet::create(['character_id' => $c->id, 'pet_id' => 20033, 'name' => 'Mini Kappa', 'level' => 1, 'xp' => 0, 'maturity' => 0, 'equipped' => true, 'skills' => '0']);

        Leveling::addXp($c, 1000000);

        $this->assertLessThanOrEqual(5, (int) $pet->fresh()->level);
    }
}
