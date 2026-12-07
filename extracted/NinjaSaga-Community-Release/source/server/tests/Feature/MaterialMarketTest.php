<?php

namespace Tests\Feature;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventForge;
use App\Game\Events\EventSeeder;
use App\Game\Services\ForgeService;
use App\Game\Support\GameData;
use App\Game\Support\Inventory;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The seal scrolls of the Hunting House bosses buy themed gear in the Christmas / Halloween Material Markets. */
class MaterialMarketTest extends TestCase
{
    use RefreshDatabase;

    protected function tearDown(): void
    {
        CarbonImmutable::setTestNow();
        \Illuminate\Support\Carbon::setTestNow();
        parent::tearDown();
    }

    private function on(string $date): void
    {
        $at = CarbonImmutable::parse($date . ' 12:00', (string) config('genjutsu.game_timezone'));
        CarbonImmutable::setTestNow($at);
        \Illuminate\Support\Carbon::setTestNow($at);
        Calendar::forget();
    }

    private function forge(User $user, $c, string $id): array
    {
        $ctx = new Context('ItemDAO.forgeObject', ['key', $id], '127.0.0.1');
        $ctx->user = $user;
        $ctx->character = $c->fresh();

        return (new ForgeService)->forgeObject($ctx);
    }

    public function test_every_prize_exists_and_is_not_staff_gear(): void
    {
        foreach (['market.christmas', 'market.halloween'] as $key) {
            foreach (array_keys((array) EventSeeder::play($key)['forge']) as $id) {
                [$cat, $num] = Inventory::parse($id) ?? [null, null];
                $this->assertNotNull($cat, "$key: $id");
                $this->assertFalse(GameData::blocked($cat, (int) $num), "$key: $id");
            }
        }
    }

    public function test_district_3_seal_scrolls_buy_christmas_gear_in_december(): void
    {
        EventSeeder::seed();
        $user = User::factory()->create();
        $c = $this->character($user, 'Santa Ninja', ['level' => 80]);

        $this->on('2027-11-20');
        $this->assertNull(EventForge::recipe('wpn942'));   // no market outside the season

        $this->on('2027-12-20');
        $this->assertSame('643:70', EventForge::recipe('wpn942'));
        $this->assertContains('item643', collect(EventForge::events())->firstWhere('panel', 'hunting_house')['materials']);
        $this->assertThrows(fn () => $this->forge($user, $c, 'wpn947'), GameError::class);   // not enough scrolls
        $c->inventory()->add('material', 643, 200);
        $this->forge($user, $c, 'wpn947');
        $this->assertTrue($c->fresh()->inventory()->has('weapon', 947));
        // the Christmas Tree Sword line, each from the one before
        $this->assertThrows(fn () => $this->forge($user, $c, 'wpn951'), GameError::class);   // no Christmas Tree Sword yet
        foreach (['wpn952', 'wpn951', 'wpn950', 'wpn942'] as $id) {
            $this->forge($user, $c, $id);
        }
        $inv = $c->fresh()->inventory();
        $this->assertTrue($inv->has('weapon', 942));
        $this->assertFalse($inv->has('weapon', 950));
        $this->assertSame(200 - 40 - 15 - 30 - 45 - 70, $inv->count('material', 643));
    }

    public function test_hunting_seal_scrolls_buy_halloween_gear_in_october(): void
    {
        EventSeeder::seed();
        $user = User::factory()->create();
        $c = $this->character($user, 'Pumpkin Ninja', ['level' => 70]);

        $this->on('2027-10-20');
        $this->assertSame('641:60', EventForge::recipe('back251'));
        $c->inventory()->add('material', 641, 60);
        $this->forge($user, $c, 'back251');
        $this->assertTrue($c->fresh()->inventory()->has('back', 251));
        $this->assertSame(0, $c->fresh()->inventory()->count('material', 641));
    }
}
