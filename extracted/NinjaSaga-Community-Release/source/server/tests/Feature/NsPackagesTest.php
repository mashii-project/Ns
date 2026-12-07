<?php

namespace Tests\Feature;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\SideButtons;
use App\Game\Support\GameDb;
use App\Game\Support\Wallet;
use App\Game\Ui\Panels;
use App\Models\Character;
use App\Models\TokenPackage;
use App\Models\User;
use App\Support\StorePackages;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/**
 * Ninja Sage's package and shop screens: Design Contest (tokens / gold), Chunin Packages (tokens, and
 * the Chakra Ancestor Package in the Store) and the package sale, whose packages the Store sells while
 * its calendar event runs.
 */
class NsPackagesTest extends TestCase
{
    use RefreshDatabase;

    private function running(string $key): void
    {
        GameDb::table('game_events')->insert([
            'key' => $key, 'name' => $key, 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode([]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        Calendar::forget();
    }

    public function test_design_contest_sells_the_winners_gear_once(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Designer', ['level' => 60]);
        $shop = fn () => Panels::get('contest', $c->fresh(), $user->fresh());

        $view = $shop()->view('');
        $this->assertSame([17, 16], [count($view['weapons']), count($view['backs'])]);
        $this->assertSame(['wpn22078', 2000, 'token', false], [$view['weapons'][0]['id'], $view['weapons'][0]['price'], $view['weapons'][0]['currency'], $view['weapons'][0]['owned']]);

        $this->assertThrows(fn () => $shop()->act('buy', 'wpn22078'), GameError::class);   // no tokens
        Wallet::addTokens($user->id, 2500, 'test');
        $out = $shop()->act('buy', 'wpn22078');
        $this->assertContains('wpn22078', $out['granted']['add_item_id']);
        $this->assertSame(500, Wallet::tokens($user->id));
        $this->assertTrue($shop()->view('')['weapons'][0]['owned']);
        $this->assertThrows(fn () => $shop()->act('buy', 'wpn22078'), GameError::class);   // owned
        $this->assertThrows(fn () => $shop()->act('buy', 'wpn1'), GameError::class);       // not in the shop
    }

    public function test_chunin_packages_for_a_genin_at_the_level_cap(): void
    {
        $user = User::factory()->create();
        $c = $this->character($user, 'Genin', ['level' => 19]);
        $panel = fn () => Panels::get('chunin', $c->fresh(), $user->fresh());
        $this->assertFalse($panel()->available());
        GameDb::table('characters')->where('id', $c->id)->update(['level' => 20]);
        $this->assertTrue($panel()->available());
        $this->assertArrayHasKey('kageskillBtn', SideButtons::forCharacter($c->fresh(), $user->fresh()));

        // the Chunin Package: 2000 tokens, once
        Wallet::addTokens($user->id, 4500, 'test');
        $out = $panel()->act('buy', 'chunin');
        $this->assertSame(['skill399', 'wpn864', 'back536'], $out['granted']['add_item_id']);
        $this->assertSame(2500, Wallet::tokens($user->id));
        $this->assertTrue($panel()->view('')['chunin']['owned']);
        $this->assertThrows(fn () => $panel()->act('buy', 'chunin'), GameError::class);

        // the Chakra Ancestor Package is the Store's once it is synced
        $this->assertSame(0, $panel()->view('')['ancestor']['id']);
        StorePackages::sync();
        $ancestor = $panel()->view('')['ancestor'];
        $this->assertSame(['$2.50', ['hair677', 'set2216', 'back605', 'wpn1341']], [$ancestor['price'], $ancestor['items']]);
        $this->assertSame('ns.ancestor', TokenPackage::find($ancestor['id'])->code);

        // a Chunin no longer sees it
        GameDb::table('characters')->where('id', $c->id)->update(['rank' => Character::RANK_CHUNIN]);
        $this->assertFalse($panel()->available());
    }

    public function test_install_adds_the_starter_packages_once_next_to_the_game_screens_packages(): void
    {
        StorePackages::sync();   // what an install left before: only the game screens' packages
        $this->artisan('events:seed')->assertSuccessful();
        $this->assertSame(8, TokenPackage::whereNull('code')->count());
        $best = TokenPackage::where('name', '98,800 Tokens')->firstOrFail();
        $this->assertSame([98800, 6250, 'Best value'], [(int) $best->tokens, (int) $best->price_cents, $best->badge]);

        $count = TokenPackage::count();
        $this->artisan('events:seed')->assertSuccessful();   // a second run adds nothing
        $this->assertSame($count, TokenPackage::count());
    }

    public function test_the_package_sale_runs_with_its_event_in_game_and_in_the_store(): void
    {
        StorePackages::sync();
        $this->assertSame(1, StorePackages::sync() + 1);   // a second sync adds nothing
        $user = User::factory()->create();
        $c = $this->character($user, 'Buyer', ['level' => 50]);
        GameDb::table('characters')->where('id', $c->id)->update(['gender' => 1]);
        $sale = fn () => Panels::get('packages', $c->fresh(), $user->fresh());
        $first = TokenPackage::where('code', StorePackages::saleCode(0))->firstOrFail();
        $this->assertSame([4500, true, ['hair24596', 'set24676', 'back22332'], 'gj.ns_packages'], [$first->tokens, $first->grants_emblem, $first->bonus_rewards, $first->event]);

        // no sale running: not in game, not in the store
        $this->assertFalse($sale()->available());
        $this->assertFalse($first->onSale());
        $this->assertFalse(TokenPackage::forSale()->whereKey($first->id)->exists());
        $this->actingAs($user)->get(route('site.store.checkout', ['package' => $first->id, 'server' => 'classic']))->assertNotFound();

        $this->running('gj.ns_packages');
        $this->assertTrue($sale()->available());
        $this->assertTrue(TokenPackage::forSale()->whereKey($first->id)->exists());
        $this->actingAs($user)->get(route('site.store.checkout', ['package' => $first->id, 'server' => 'classic']))->assertOk();
        $this->assertArrayHasKey('GodSnapBtn', SideButtons::forCharacter($c->fresh(), $user->fresh()));

        $view = $sale()->view('');
        $this->assertCount(4, $view['packages']);
        $p = $view['packages'][0];
        $this->assertSame([$first->id, 'Adventurer Starter Kit', '$6.25'], [$p['id'], $p['name'], $p['price']]);
        // the Store's quote: a first purchase gets the first top-up bonus on the tokens; her own gender's hair and costume
        $this->assertSame(['token5175', 'emblem', 'hair24597', 'set24677', 'back22332'], $p['rewards']);
        $this->assertSame(['5,175 Tokens', 'Permanent Ninja Emblem'], array_slice($p['names'], 0, 2));
        $this->assertSame(['hair24596', 'hair24597'], [$p['outfits'][0]['hair'][0], $p['outfits'][1]['hair'][0]]);
        $this->assertSame(['skill22264', 'skill22265', 'skill22266'], $view['packages'][3]['outfits'][1]['skill']);
    }
}
