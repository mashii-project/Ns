<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Support\ClanSeason;
use App\Game\Support\GameDb;
use App\Game\Support\MarketCoins;
use App\Game\Ui\Panels;
use App\Game\Ui\Panels\Market;
use App\Filament\Resources\MarketListings\Pages\ListMarketListings;
use App\Models\CharacterMail;
use App\Models\MarketListing;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Livewire\Livewire;
use Tests\TestCase;

/** 3.3's Market: Clan Tournament gear sold for Market Coins, the Bank, and where that gear comes from. */
class MarketTest extends TestCase
{
    use RefreshDatabase;

    private function act(string $action, string $arg, $c, User $user): array
    {
        return GameDb::transaction(fn () => Panels::get('trade', $c->fresh(), $user->fresh())->act($action, $arg));
    }

    private function refused(string $action, string $arg, $c, User $user, string $words): void
    {
        try {
            $this->act($action, $arg, $c, $user);
            $this->fail("$action $arg went through.");
        } catch (GameError $e) {
            $this->assertStringContainsString($words, $e->getMessage());
        }
    }

    private function ninja(string $name, int $gender = 0, int $tokens = 0): array
    {
        $user = User::factory()->create();
        $user->forceFill(['tokens' => $tokens])->save();

        $c = $this->character($user, $name, ['level' => 30]);
        $c->forceFill(['gender' => $gender])->save();

        return [$user, $c];
    }

    private function listing(): object
    {
        return GameDb::table('gj_market_listings')->orderByDesc('id')->first();
    }

    public function test_only_clan_tournament_gear_is_tradable(): void
    {
        foreach (['wpn921', 'set1412', 'set1413', 'back364', 'wpn1078'] as $code) {
            $this->assertTrue(Market::tradable($code), $code);
        }
        foreach (['wpn1', 'set1', 'back1', 'item904', 'hair5'] as $code) {
            $this->assertFalse(Market::tradable($code), $code);
        }
    }

    public function test_selling_buying_the_fee_and_the_bank(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        [$bu, $buyer] = $this->ninja('Buyer', 1, 1200);
        $seller->inventory()->add('set', 1412);

        $this->act('tocoin', '1000', $buyer, $bu);
        $this->assertSame([1000, 200], [MarketCoins::balance($bu->id), (int) $bu->fresh()->tokens]);

        $r = $this->act('sell', 'set1412-500', $seller, $su);
        $this->assertSame(['set1412'], $r['removed']);
        $this->assertFalse($seller->fresh()->inventory()->has('set', 1412));
        $id = $this->listing()->id;

        // the client's screen: the clothing in the buyer's own version for the icon and the try-on
        $screen = Panels::get('trade', $buyer->fresh(), $bu->fresh())->view('screen')['ns'];
        $this->assertSame(['set1412', 'set1413', 'set', 500, false], [$screen['listings'][0]['item'], $screen['listings'][0]['look'],
            $screen['listings'][0]['cat'], $screen['listings'][0]['price'], $screen['listings'][0]['mine']]);
        $this->assertSame([1000, 10, 10, 99999], [$screen['coins'], $screen['fee'], $screen['price_min'], $screen['price_max']]);

        $cards = Panels::get('trade', $buyer->fresh(), $bu->fresh())->view('list')['cards'];
        $this->assertSame('buy', $cards[0]['button']['action']);
        $this->assertSame('Yours', Panels::get('trade', $seller->fresh(), $su->fresh())->view('list')['cards'][0]['button']['label']);

        $r = $this->act('buy', (string) $id, $buyer, $bu);
        $this->assertTrue($r['mcoin']);
        $this->assertSame([500, 450], [MarketCoins::balance($bu->id), MarketCoins::balance($su->id)]);   // 10% kept
        $this->assertTrue($buyer->fresh()->inventory()->has('set', 1413));   // her own version of the clothing
        $this->assertSame(['sold', 50], [$this->listing()->status, (int) $this->listing()->fee]);
        $this->assertTrue(CharacterMail::where('character_id', $seller->id)->where('title', 'Market: item sold')->exists());
        $this->refused('buy', (string) $id, $buyer, $bu, 'no longer on sale');

        $this->act('totoken', '450', $seller, $su);
        $this->assertSame([0, 450], [MarketCoins::balance($su->id), (int) $su->fresh()->tokens]);
        $this->assertSame('Sold to Buyer for 500.', explode("\n", Panels::get('trade', $seller->fresh(), $su->fresh())->view('mine')['cards'][0]['text'])[0]);
    }

    public function test_what_the_market_refuses(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        [$bu, $buyer] = $this->ninja('Buyer');
        [$lu, $low] = $this->ninja('Rookie');
        $low->forceFill(['level' => 9])->save();
        $this->refused('tocoin', '1', $low, $lu, 'opens at level 10');

        $seller->inventory()->add('weapon', 1);
        $seller->inventory()->add('weapon', 921);
        $seller->inventory()->add('back', 364);
        $this->refused('sell', 'wpn1-100', $seller, $su, 'Only Clan Tournament gear');
        $this->refused('sell', 'wpn921-0', $seller, $su, 'Invalid request');
        $this->refused('sell', 'wpn921-100000', $seller, $su, 'Choose a price');
        $seller->forceFill(['equipped_weapon' => 921])->save();
        $this->refused('sell', 'wpn921-100', $seller, $su, 'Take it off');
        $seller->forceFill(['equipped_weapon' => 1])->save();

        config(['game.market.max_listings' => 1]);
        $this->act('sell', 'wpn921-300', $seller, $su);
        $this->refused('sell', 'back364-300', $seller, $su, 'already have 1 items on sale');
        $id = $this->listing()->id;
        $this->refused('buy', (string) $id, $seller, $su, 'your own item');
        $this->refused('buy', (string) $id, $buyer, $bu, 'Not enough Market Coin');

        DB::table('login_events')->insert([
            ['user_id' => $su->id, 'result' => 'ok', 'device' => 'dev-1', 'staff' => false, 'created_at' => now()],
            ['user_id' => $bu->id, 'result' => 'ok', 'device' => 'dev-1', 'staff' => false, 'created_at' => now()],
        ]);
        MarketCoins::change($bu->id, 1000, 'test');
        $this->refused('buy', (string) $id, $buyer, $bu, 'same device');
        config(['game.market.block_shared_device' => false]);
        $this->act('buy', (string) $id, $buyer, $bu);
        $this->assertSame(1, $buyer->fresh()->inventory()->count('weapon', 921));
    }

    public function test_cancelled_and_unsold_items_come_back(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        $seller->inventory()->add('back', 364);
        $seller->inventory()->add('weapon', 921);

        $this->act('sell', 'back364-200', $seller, $su);
        $this->act('cancel', (string) $this->listing()->id, $seller, $su);
        $this->assertTrue($seller->fresh()->inventory()->has('back', 364));
        $this->assertSame('cancelled', $this->listing()->status);

        $this->act('sell', 'wpn921-200', $seller, $su);
        $this->travel(8)->days();
        $this->assertSame(1, Market::expire());
        $this->assertSame('expired', $this->listing()->status);
        $mail = CharacterMail::where('character_id', $seller->id)->where('title', 'Market: back from the market')->firstOrFail();
        $this->assertSame(['wpn921'], $mail->rewards);
    }

    public function test_bad_numbers_timed_items_fee_rounding_and_banned_sellers(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        [$bu, $buyer] = $this->ninja('Buyer', 0, 100);
        foreach (['wpn921-9', 'wpn921--5', 'wpn921-1e5', 'wpn921-00', 'wpn921-'] as $arg) {
            $this->refused('sell', $arg, $seller, $su, $arg === 'wpn921-9' ? 'Choose a price' : 'Invalid request');
        }
        foreach (['-5', '0', '1e3', '', 'abc', '5.5'] as $arg) {
            $this->refused('tocoin', $arg, $buyer, $bu, 'Invalid request');
            $this->refused('buy', $arg, $buyer, $bu, 'Invalid request');
        }

        // a piece with a time limit stays in the bag (a listing would make it permanent)
        GameDb::table('character_items')->insert(['character_id' => $seller->id, 'category' => 'back', 'item_id' => 364, 'quantity' => 1,
            'expires_at' => now()->addDays(3), 'created_at' => now(), 'updated_at' => now()]);
        $this->refused('sell', 'back364-50', $seller, $su, 'time limit');
        $items = Panels::get('trade', $seller->fresh(), $su->fresh())->view('screen')['ns']['items'];
        $this->assertSame([1, 0], [$items[0]['qty'], $items[0]['free']]);

        // the fee is rounded up: 15 coins pay 2, the seller gets 13
        $seller->inventory()->add('weapon', 921);
        $this->act('tocoin', '100', $buyer, $bu);
        $this->act('sell', 'wpn921-15', $seller, $su);
        $this->act('buy', (string) $this->listing()->id, $buyer, $bu);
        $this->assertSame([85, 13, 2], [MarketCoins::balance($bu->id), MarketCoins::balance($su->id), (int) $this->listing()->fee]);

        // a banned seller's items are not on sale while the ban lasts
        $buyer->inventory()->add('weapon', 921);
        $this->act('sell', 'wpn921-20', $buyer, $bu);
        $id = $this->listing()->id;
        $bu->forceFill(['banned_at' => now(), 'banned_until' => now()->addDay()])->save();
        $this->assertSame([], Panels::get('trade', $seller->fresh(), $su->fresh())->view('screen')['ns']['listings']);
        $this->refused('buy', (string) $id, $seller, $su, 'no longer on sale');
        $bu->forceFill(['banned_until' => now()->subMinute()])->save();
        $this->assertCount(1, Panels::get('trade', $seller->fresh(), $su->fresh())->view('screen')['ns']['listings']);
    }

    public function test_staff_take_an_item_off_and_it_goes_back_by_mail(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        $seller->inventory()->add('weapon', 921);
        $this->act('sell', 'wpn921-300', $seller, $su);
        $id = $this->listing()->id;

        $this->assertTrue(Market::takeOff($id, 'price far above the usual'));
        $this->assertFalse(Market::takeOff($id));
        $this->assertSame('removed', $this->listing()->status);
        $mail = CharacterMail::where('character_id', $seller->id)->where('title', 'Market: item taken off')->firstOrFail();
        $this->assertSame(['wpn921'], $mail->rewards);
        $this->assertStringContainsString('price far above the usual', $mail->body);
        $this->assertStringStartsWith('Taken off by the staff', Panels::get('trade', $seller->fresh(), $su->fresh())->view('mine')['cards'][0]['text']);
    }

    public function test_admin_market_page_lists_items_and_takes_one_off(): void
    {
        [$su, $seller] = $this->ninja('Seller');
        $seller->inventory()->add('weapon', 921);
        $this->act('sell', 'wpn921-300', $seller, $su);
        $listing = MarketListing::firstOrFail();

        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListMarketListings::class)
            ->assertCanSeeTableRecords([$listing])->assertSee(Market::name('wpn921'))->assertSee('Seller')
            ->callAction(TestAction::make('takeOff')->table($listing), ['reason' => 'test listing']);

        $this->assertSame('removed', $listing->fresh()->status);
        $this->assertTrue(CharacterMail::where('character_id', $seller->id)->where('title', 'Market: item taken off')->exists());

        $player = User::factory()->create();
        $this->actingAs($player);
        $this->get('/' . config('genjutsu.admin_path') . '/market-listings')->assertForbidden();
    }

    public function test_the_market_does_not_take_the_limited_store_key(): void
    {
        $this->assertSame(\App\Game\Ui\Panels\JutsuMarket::class, config('gjui.panels.market'));
        $this->assertSame(Market::class, config('gjui.panels.trade'));
    }

    public function test_clan_seasons_give_the_tournament_gear_in_turn(): void
    {
        $this->assertSame(['set1412', 'wpn921', 'back364'], ClanSeason::gearFor(1, 1));
        $this->assertSame(['set1414', 'wpn921', 'back364'], ClanSeason::gearFor(1, 2));
        $this->assertSame(['set1416', 'back364'], ClanSeason::gearFor(1, 3));
        $this->assertSame(['set1418'], ClanSeason::gearFor(1, 10));
        $this->assertSame([], ClanSeason::gearFor(1, 11));
        $this->assertSame('set1422', ClanSeason::gearFor(2, 1)[0]);            // Season 37
        $this->assertSame(ClanSeason::gearFor(1, 1), ClanSeason::gearFor(26, 1));   // round again from 36
        foreach (range(1, 25) as $season) {
            $this->assertCount(3, ClanSeason::gearFor($season, 1), "season $season");
        }
    }
}
