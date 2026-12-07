<?php

namespace Tests\Feature;

use App\Game\Support\Deals;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** Special Deals (GjDeals.getDeals): what the client gets to show a deal's items. */
class SpecialDealsTest extends TestCase
{
    use RefreshDatabase;

    public function test_a_pet_in_a_deal_has_its_name_and_picture(): void
    {
        $c = $this->character(User::factory()->create(), 'Shopper');
        $pet = Deals::itemView('pet20041', $c);

        $this->assertSame('Pirate Bird', $pet['name']);   // it showed "pet20041" and no picture
        $this->assertSame(['pets', 'pet_20041'], [$pet['dir'], $pet['swf']]);
        $this->assertSame('Kinjutsu: Fire Shower', Deals::itemView('skill22205', $c)['name']);
    }
}
