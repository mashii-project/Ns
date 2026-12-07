<?php

namespace Tests\Feature;

use App\Filament\Resources\Resellers\Pages\ListResellers;
use App\Models\GiftCode;
use App\Models\PaymentOrder;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\TokenPackage;
use App\Models\User;
use App\Models\UserTrace;
use App\Payments\Fulfillment;
use App\Resellers\CodeVault;
use App\Resellers\Stock;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Resellers end to end (gift cards since 2026-11-22): applying, the cart with the sales discount,
 * cards sealed at rest and shown to their reseller only, redemption by players (and not by the
 * reseller or its side accounts), the resellers in the Store, and staff tools.
 */
class ResellerTest extends TestCase
{
    use RefreshDatabase;

    private TokenPackage $package;

    protected function setUp(): void
    {
        parent::setUp();
        Mail::fake();
        Cache::flush();
        config([
            'resellers.enabled' => true,
            'resellers.sales_tiers' => [0 => 10, 25 => 15, 75 => 20, 200 => 25, 500 => 30],
            'resellers.max_discount' => 30,
            'resellers.first_stock_limit' => 50,
            'payments.nowpayments' => ['enabled' => true, 'api_key' => 'k', 'ipn_secret' => 's', 'sandbox' => true],
            'payments.card.enabled' => false,
        ]);
        $this->package = TokenPackage::create(['name' => '7,800 Tokens', 'tokens' => 7800, 'price_cents' => 1000, 'is_active' => true]);
    }

    private function seasonedUser(array $attrs = []): User
    {
        $user = User::factory()->create($attrs + ['email_verified_at' => now()]);
        $user->forceFill(['created_at' => now()->subDays(400)])->save();
        $this->character($user, 'Seller' . $user->id, ['level' => 70]);

        return $user;
    }

    /** An approved, listed reseller selling in Turkey with $cards gift cards of the package. */
    private function reseller(int $cards = 3): Reseller
    {
        $user = $this->seasonedUser();
        $reseller = Reseller::create([
            'user_id' => $user->id, 'status' => Reseller::APPROVED, 'display_name' => 'Kunai Shop', 'countries' => ['TR'],
            'contact' => 'kunai@example.com', 'plan' => 'Selling to my guild.', 'score' => 80,
            'public_contact' => 'WhatsApp +90 555 000 00 00', 'payment_info' => 'Papara, bank transfer',
        ]);
        if ($cards > 0) {
            $order = Stock::order($reseller, [[$this->package, $cards]], '10.0.0.1');
            $this->assertTrue(Fulfillment::complete($order));
        }

        return $reseller;
    }

    private function buyer(): User
    {
        $buyer = User::factory()->create();
        $this->character($buyer, 'Buyer' . $buyer->id, ['level' => 12]);

        return $buyer;
    }

    private function plain(ResellerCode $code): string
    {
        return CodeVault::open($code->code_enc);
    }

    private function redeem(User $user, string $plain, string $ip)
    {
        $c = \App\Models\Character::where('user_id', $user->id)->firstOrFail();

        return $this->actingAs($user)->withServerVariables(['REMOTE_ADDR' => $ip])
            ->post(route('site.redeem.store'), ['code' => substr($plain, 0, 8) . '-' . substr($plain, 8), 'char' => $c->id]);
    }

    public function test_applications_are_scored_and_decided(): void
    {
        $this->actingAs($fresh = User::factory()->create())->get(route('site.resellers'))->assertOk()
            ->assertSee('How it works')->assertSee('gift cards');
        $form = ['countries' => ['TR'], 'contact' => 'me@x.io', 'public_contact' => 'Discord: fresh#1', 'payment_info' => 'GoPay', 'plan' => str_repeat('I will sell to friends. ', 3), 'rules' => '1'];
        $this->post(route('site.resellers.apply'), ['display_name' => 'Fresh'] + $form)->assertRedirect(route('site.resellers'));
        $this->assertSame(Reseller::REJECTED, Reseller::where('user_id', $fresh->id)->value('status'));   // brand-new account: low score
        $this->get(route('site.resellers'))->assertSee('declined automatically by our system')->assertSee('Discord');

        $old = $this->seasonedUser();
        \App\Models\PaymentOrder::fromPackage($this->package, $old, 'classic', ['price_cents' => 1000, 'list_price_cents' => null, 'tokens' => 7800, 'bonus_tokens' => 0, 'promotion' => null], PaymentOrder::METHOD_CRYPTO, null, null)
            ->forceFill(['status' => PaymentOrder::STATUS_COMPLETED])->save();
        $this->actingAs($old)->post(route('site.resellers.apply'), ['display_name' => 'Old Hand', 'countries' => ['TR', 'ID']] + $form);
        $r = Reseller::where('user_id', $old->id)->firstOrFail();
        $this->assertSame([Reseller::APPROVED, 'Discord: fresh#1', 'GoPay'], [$r->status, $r->public_contact, $r->payment_info]);
        $this->assertNotSame('me@x.io', \DB::table('resellers')->where('id', $r->id)->value('contact'));   // staff contact: encrypted
        $this->get(route('site.resellers.panel'))->assertOk()->assertSee('Buy gift cards')->assertSee('10%');

        // contact for buyers and payment methods are needed; rules must be accepted
        $this->actingAs($this->seasonedUser())->post(route('site.resellers.apply'), ['display_name' => 'No Rules', 'countries' => ['TR'], 'contact' => 'x@x.io', 'plan' => str_repeat('x', 40)])
            ->assertSessionHasErrors(['rules', 'public_contact', 'payment_info']);
        $this->actingAs($old)->post(route('site.resellers.apply'), ['display_name' => 'Again'] + $form)->assertNotFound();
    }

    public function test_a_cart_of_any_size_buys_gift_cards_with_the_sales_discount(): void
    {
        Http::fake([
            '*/merchant/coins' => Http::response(['selectedCurrencies' => ['USDTTRC20']]),
            '*/full-currencies' => Http::response(['currencies' => [['code' => 'USDTTRC20', 'name' => 'Tether', 'network' => 'trx', 'enable' => true]]]),
            '*/v1/payment' => Http::response(['payment_id' => '81', 'payment_status' => 'waiting', 'pay_address' => 'TQaddr', 'pay_amount' => 160.4]),
        ]);
        $reseller = $this->reseller(0);
        $small = TokenPackage::create(['name' => '1,000 Tokens', 'tokens' => 1000, 'price_cents' => 200, 'is_active' => true]);
        $limited = TokenPackage::create(['name' => 'Halloween Pack', 'tokens' => 5000, 'price_cents' => 800, 'is_active' => true, 'event' => 'gj.ev_halloween']);
        \App\Game\Events\Calendar::forget();

        // limited-time packages are never in the reseller's cart
        $this->assertFalse(Stock::packages()->contains('id', $limited->id));
        $this->actingAs($reseller->user)->post(route('site.resellers.stock'), ['qty' => [$limited->id => 5], 'pay' => 'crypto:usdttrc20'])
            ->assertSessionHasErrors('qty');
        // no minimum: one card is fine; above the limit of unsold cards is not
        $this->post(route('site.resellers.stock'), ['qty' => [$this->package->id => 51], 'pay' => 'crypto:usdttrc20'])->assertSessionHasErrors('qty');

        // a cart of two packages, a staff code on top of the 10% for a new reseller
        $dc = \App\Models\ResellerDiscountCode::create(['code' => 'EXTRA10', 'percent' => 10, 'reseller_id' => $reseller->id, 'max_uses' => 1]);
        $this->post(route('site.resellers.stock'), ['qty' => [$this->package->id => 2, $small->id => 1], 'pay' => 'crypto:usdttrc20', 'discount_code' => 'extra-10'])->assertRedirect();
        $order = PaymentOrder::where('kind', 'reseller')->firstOrFail();
        $this->assertSame([1760, 2200, 0], [(int) $order->price_cents, (int) $order->list_price_cents, (int) $order->tokens]);   // 22.00 at 20% off
        Http::assertSent(fn ($r) => str_ends_with($r->url(), '/v1/payment') && $r['price_amount'] == 17.6);

        $before = (int) $reseller->user->fresh()->tokens;
        Fulfillment::complete($order);
        $this->assertSame(3, Stock::held($reseller));
        $this->assertSame(1, (int) $dc->fresh()->uses);
        $this->assertSame($before, (int) $reseller->user->fresh()->tokens);   // gift cards, not tokens
        $cards = ResellerCode::orderBy('id')->get();
        $this->assertSame([$this->package->id, $this->package->id, $small->id], $cards->pluck('token_package_id')->map(fn ($v) => (int) $v)->all());
        $gift = GiftCode::findOrFail($cards[2]->gift_code_id);
        $this->assertSame(['token1000'], (array) $gift->rewards);
        $this->assertSame($this->plain($cards[2]), $gift->code1 . $gift->code2);
        $this->assertStringNotContainsString($this->plain($cards[2]), (string) \DB::table('reseller_codes')->where('id', $cards[2]->id)->value('code_enc'));

        // the discount grows with sales, and never passes the highest
        $reseller->forceFill(['sales_count' => 80])->save();
        $this->assertSame([20, [200, 25]], [Stock::discount($reseller), Stock::nextTier($reseller)]);
        $reseller->forceFill(['sales_count' => 900])->save();
        $this->assertSame([30, 40, null], [Stock::discount($reseller), Stock::percentOff($reseller, 25), Stock::nextTier($reseller)]);
    }

    public function test_the_reseller_sees_the_cards_and_players_redeem_them(): void
    {
        config(['game.monthly_package.min_tokens' => 5000]);   // the 7,800 card comes with a free package
        $reseller = $this->reseller(2);
        [$one, $two] = ResellerCode::orderBy('id')->get()->all();

        // only its reseller opens a card; the panel lists them and the file has every unsold one
        $this->actingAs($reseller->user)->get(route('site.resellers.panel'))->assertOk()->assertSee('Your gift cards')->assertSee('Unsold (2)');
        $shown = $this->getJson(route('site.resellers.reveal', $one->id))->assertOk()->json('code');
        $this->assertSame(substr($this->plain($one), 0, 8) . '-' . substr($this->plain($one), 8), $shown);
        $file = $this->get(route('site.resellers.export'))->assertOk()->getContent();
        $this->assertStringContainsString($shown, $file);
        $this->actingAs($this->reseller(0)->user)->getJson(route('site.resellers.reveal', $one->id))->assertNotFound();

        // the reseller cannot redeem its own card
        $this->redeem($reseller->user, $this->plain($one), '10.0.0.1')->assertSessionHasErrors('code');
        $this->assertSame(ResellerCode::STOCK, $one->fresh()->status);

        // a player redeems it: sold, counted for the discount, a free monthly package to choose
        $buyer = $this->buyer();
        $this->redeem($buyer, $this->plain($one), '198.51.100.7')->assertRedirect(route('site.store.package'));
        $one->refresh();
        $this->assertSame([ResellerCode::SOLD, $buyer->id], [$one->status, (int) $one->buyer_id]);
        $this->assertSame(1, (int) $reseller->fresh()->sales_count);
        $this->assertSame(1, \App\Game\Support\MonthlyPackage::unassigned($buyer));

        // a redemption from the reseller's own network is not counted as a sale
        UserTrace::create(['user_id' => $reseller->user_id, 'ip' => '10.9.9.9', 'device' => '', 'hits' => 1, 'first_seen_at' => now(), 'last_seen_at' => now()]);
        $alt = $this->buyer();
        $this->redeem($alt, $this->plain($two), '10.9.9.9');
        $this->assertSame(ResellerCode::SOLD, $two->fresh()->status);
        $this->assertSame(1, (int) $reseller->fresh()->sales_count);
        $this->assertSame(1, ResellerAudit::where('event', 'redeemed_near_reseller')->count());
    }

    public function test_buyers_find_listed_resellers_in_the_store(): void
    {
        $reseller = $this->reseller(1);
        $hidden = $this->reseller(0);
        $hidden->forceFill(['display_name' => 'Romana', 'listed' => false])->save();

        $page = $this->actingAs($this->buyer())->withHeaders(['CF-IPCountry' => 'TR'])->get(route('site.store.checkout', $this->package))->assertOk();
        $page->assertSee('Local reseller')->assertSee('Kunai Shop')->assertSee('WhatsApp +90 555 000 00 00')->assertSee('Papara, bank transfer')
            ->assertSee('Sells in your country')->assertSee('Has this card now')->assertDontSee('Romana');
        // a reseller does not see itself
        $this->actingAs($reseller->user)->get(route('site.store.checkout', $this->package))->assertDontSee('Kunai Shop');
    }

    public function test_a_ban_revokes_the_unsold_cards(): void
    {
        $reseller = $this->reseller(3);
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(ListResellers::class)
            ->callAction(TestAction::make('ban')->table($reseller), ['reason' => 'Sold cards twice.', 'account' => true])->assertHasNoActionErrors();

        $this->assertSame(Reseller::BANNED, $reseller->fresh()->status);
        $this->assertTrue($reseller->user->fresh()->isBanned());
        $this->assertSame(0, Stock::held($reseller));
        $this->assertSame(3, ResellerCode::where('status', ResellerCode::REVOKED)->count());
        $this->assertSame(0, GiftCode::where('enabled', true)->where('batch_id', 'like', 'reseller:%')->count());   // the codes stop working

        // staff hide a test reseller from the Store
        $other = $this->reseller(0);
        Livewire::test(ListResellers::class)->callAction(TestAction::make('listed')->table($other))->assertHasNoActionErrors();
        $this->assertFalse($other->fresh()->listed);

        // The audit log cannot be changed.
        $this->expectException(\LogicException::class);
        ResellerAudit::firstOrFail()->update(['event' => 'nothing']);
    }

    public function test_profile_photos_are_checked_and_redrawn(): void
    {
        Storage::fake('public');
        $user = User::factory()->create();
        $png = UploadedFile::fake()->image('me.png', 800, 600);

        $this->actingAs($user)->post(route('site.settings.avatar'), ['photo' => $png])->assertSessionHasNoErrors();
        $user->refresh();
        $this->assertMatchesRegularExpression('/^[0-9a-f-]{36}\.webp$/', $user->avatar);
        Storage::disk('public')->assertExists('avatars/' . $user->avatar);
        $this->assertSame([512, 512], array_slice(getimagesizefromstring(Storage::disk('public')->get('avatars/' . $user->avatar)), 0, 2));
        $this->assertStringContainsString('/avatars/' . $user->avatar, $user->avatarUrl());

        // Not a picture (whatever its name), too big, or someone else's picture.
        $fake = UploadedFile::fake()->createWithContent('evil.png', '<?php echo "hi"; ?>');
        $this->post(route('site.settings.avatar'), ['photo' => $fake])->assertSessionHasErrors('photo');
        $huge = UploadedFile::fake()->image('huge.png', 2400, 2400);
        $this->post(route('site.settings.avatar'), ['photo' => $huge])->assertSessionHasErrors('photo');
        $this->actingAs(User::factory()->create())->post(route('site.settings.avatar'), ['photo' => $png])->assertSessionHasErrors('photo');
    }

    public function test_reseller_pages_are_off_while_resellers_are_off(): void
    {
        config(['resellers.enabled' => false]);
        $this->actingAs(User::factory()->create())->get(route('site.resellers'))->assertNotFound();
        $this->get(route('site.store.checkout', $this->package))->assertOk()->assertDontSee('Local reseller');
    }
}
