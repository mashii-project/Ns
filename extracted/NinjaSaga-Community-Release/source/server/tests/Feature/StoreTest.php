<?php

namespace Tests\Feature;

use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\PaymentOrder;
use App\Models\TokenLedgerEntry;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\Fulfillment;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class StoreTest extends TestCase
{
    use RefreshDatabase;

    private const SECRET = 'ipn-test-secret';

    private const API = 'api-sandbox.nowpayments.io/v1/';

    protected function setUp(): void
    {
        parent::setUp();
        Mail::fake();
        Cache::flush();
        config([
            'payments.currency' => 'usd',
            'payments.nowpayments' => ['enabled' => true, 'api_key' => 'test-key', 'ipn_secret' => self::SECRET, 'sandbox' => true],
            'payments.card.enabled' => false,
        ]);
    }

    private function package(array $attrs = []): TokenPackage
    {
        return TokenPackage::create($attrs + ['name' => '7,800 Tokens', 'tokens' => 7800, 'price_cents' => 625, 'is_active' => true]);
    }

    /** The package as listed (no sale, no first top-up bonus). */
    private function plainQuote(TokenPackage $p): array
    {
        return ['price_cents' => (int) $p->price_cents, 'list_price_cents' => null, 'tokens' => (int) $p->tokens, 'bonus_tokens' => 0, 'promotion' => null];
    }

    private function signed(array $payload): array
    {
        $sorted = $payload;
        $sort = function (array &$a) use (&$sort) { ksort($a); foreach ($a as &$v) { if (is_array($v)) { $sort($v); } } };
        $sort($sorted);

        return [json_encode($payload), hash_hmac('sha512', json_encode($sorted, JSON_UNESCAPED_SLASHES), self::SECRET)];
    }

    private function ipn(array $payload, ?string $sig = null)
    {
        [$body, $good] = $this->signed($payload);

        return $this->call('POST', '/payments/nowpayments/ipn', [], [], [], [
            'CONTENT_TYPE' => 'application/json',
            'HTTP_X_NOWPAYMENTS_SIG' => $sig ?? $good,
        ], $body);
    }

    private function cryptoOrder(User $user, TokenPackage $package, array $attrs = []): PaymentOrder
    {
        $order = PaymentOrder::fromPackage($pk = $package, $user, 'classic', $this->plainQuote($pk), PaymentOrder::METHOD_CRYPTO, null, '127.0.0.1');
        $order->forceFill($attrs + ['provider' => 'nowpayments'])->save();

        return $order;
    }

    /** NOWPayments' coin list: BTC and USDT (Tron) switched on, XRP not. */
    private function coinList(): array
    {
        return [
            self::API . 'merchant/coins' => Http::response(['selectedCurrencies' => ['BTC', 'USDTTRC20']]),
            self::API . 'full-currencies' => Http::response(['currencies' => [
                ['code' => 'BTC', 'name' => 'Bitcoin', 'network' => 'btc', 'enable' => true, 'extra_id_exists' => false, 'logo_url' => '/images/coins/btc.svg'],
                ['code' => 'USDTTRC20', 'name' => 'Tether USD (Tron)', 'network' => 'trx', 'enable' => true, 'extra_id_exists' => false, 'logo_url' => '/images/coins/usdttrc20.svg'],
                ['code' => 'XRP', 'name' => 'Ripple', 'network' => 'xrp', 'enable' => true, 'extra_id_exists' => true, 'logo_url' => '/images/coins/xrp.svg'],
            ]]),
        ];
    }

    public function test_store_lists_packages_for_signed_in_players(): void
    {
        $this->package();
        $this->get('/store')->assertRedirect(route('site.login'));

        $this->actingAs(User::factory()->create())->get('/store')->assertOk()->assertSee('7,800 Tokens')->assertSee('6.25')
            ->assertSee('paid right here on the site')->assertDontSee('NOWPayments');
    }

    public function test_crypto_is_paid_on_our_own_page(): void
    {
        Http::fake($this->coinList() + [
            self::API . 'payment' => Http::response([
                'payment_id' => '5077125051', 'payment_status' => 'waiting', 'pay_address' => 'TQ4vbVxA1xB2xC3xD4xE5xF6xG7xH8xJ9', 'pay_amount' => 6.310021,
                // as NOWPayments sends it: UTC with a Z, while the app runs on its own time zone
                'pay_currency' => 'usdttrc20', 'network' => 'trx', 'expiration_estimate_date' => now()->utc()->addMinutes(20)->format('Y-m-d\TH:i:s.v\Z'),
            ]),
        ]);
        $package = $this->package();
        $user = User::factory()->create();

        $this->actingAs($user)->get(route('site.store.checkout', $package))->assertOk()
            ->assertSee('Crypto')->assertSee('USDT')->assertSee('Tron')->assertDontSee('Ripple')->assertDontSee('NOWPayments');

        $response = $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'crypto', 'coin' => 'usdttrc20', 'agree' => '1']);
        $order = PaymentOrder::firstOrFail();
        $response->assertRedirect(route('site.store.order', $order->public_id));

        $this->assertSame(PaymentOrder::STATUS_PENDING, $order->status);
        $this->assertSame(['5077125051', 'usdttrc20', '6.310021', 'TQ4vbVxA1xB2xC3xD4xE5xF6xG7xH8xJ9', 'trx'],
            [$order->provider_payment_id, $order->pay_currency, $order->pay_amount, $order->pay_address, $order->pay_network]);
        $this->assertEqualsWithDelta(20 * 60, now()->diffInSeconds($order->expires_at, false), 5);
        // First purchase of the account: +15% tokens, fixed into the order when it was placed.
        $this->assertSame([7800 + 1170, 1170, 'First top-up: +15% tokens'], [(int) $order->tokens, (int) $order->bonus_tokens, $order->promotion]);
        Http::assertSent(fn ($r) => str_ends_with($r->url(), '/v1/payment') && $r->hasHeader('x-api-key', 'test-key')
            && $r['order_id'] === $order->public_id && $r['price_amount'] == 6.25 && $r['pay_currency'] === 'usdttrc20'
            && $r['order_description'] === 'Order ' . $order->public_id . ' - UserID: ' . $user->id
            && str_ends_with($r['ipn_callback_url'], '/payments/nowpayments/ipn'));

        $this->get(route('site.store.order', $order->public_id))->assertOk()
            ->assertSee('Pay with USDT')->assertSee('6.310021 USDT')->assertSee('TQ4vbVxA1xB2xC3xD4xE5xF6xG7xH8xJ9')
            ->assertSee('Time left')->assertSee('data:image/svg+xml;base64', false)->assertDontSee('NOWPayments');
    }

    public function test_a_coin_that_needs_a_bigger_amount_asks_for_another_coin(): void
    {
        Http::fake($this->coinList() + [self::API . 'payment' => Http::response(['status' => false, 'statusCode' => 400, 'code' => 'AMOUNT_MINIMAL_ERROR', 'message' => 'amountTo is too small'], 400)]);
        $package = $this->package();

        $this->actingAs(User::factory()->create())->from(route('site.store.checkout', $package))
            ->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'crypto', 'coin' => 'btc', 'agree' => '1'])
            ->assertRedirect(route('site.store.checkout', $package))->assertSessionHasErrors('coin');
        $this->assertSame(0, PaymentOrder::count());

        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'crypto', 'coin' => 'xrp', 'agree' => '1'])
            ->assertSessionHasErrors('coin');   // not switched on in the account
    }

    public function test_payment_page_asks_nowpayments_when_the_notification_is_late(): void
    {
        $user = User::factory()->create(['tokens' => 100]);
        $order = $this->cryptoOrder($user, $this->package(), ['provider_payment_id' => '777', 'pay_currency' => 'btc', 'pay_address' => 'bc1qtest', 'pay_amount' => '0.0001']);
        Http::fake([self::API . 'payment/777' => Http::response(['payment_id' => 777, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd', 'pay_currency' => 'btc', 'actually_paid' => 0.0001])]);

        $this->actingAs($user)->getJson(route('site.store.order.status', $order->public_id))->assertOk()->assertJson(['status' => 'completed']);
        $this->assertSame(7900, (int) $user->fresh()->tokens);

        $this->actingAs(User::factory()->create())->getJson(route('site.store.order.status', $order->public_id))->assertNotFound();
    }

    public function test_switching_coins_starts_a_new_payment_and_the_old_one_expiring_changes_nothing(): void
    {
        Http::fake($this->coinList() + [
            self::API . 'payment' => Http::response(['payment_id' => '902', 'payment_status' => 'waiting', 'pay_address' => 'bc1qnew', 'pay_amount' => 0.0001, 'network' => 'btc']),
            self::API . 'payment/*' => Http::response(['payment_status' => 'expired']),
        ]);
        $user = User::factory()->create();
        $order = $this->cryptoOrder($user, $this->package(), ['provider_payment_id' => '901', 'pay_currency' => 'usdttrc20', 'pay_address' => 'TQold', 'pay_amount' => '6.31']);

        $this->actingAs($user)->post(route('site.store.order.coin', $order->public_id), ['coin' => 'btc'])
            ->assertRedirect(route('site.store.order', $order->public_id));
        $this->assertSame(['902', 'btc', 'bc1qnew'], [$order->fresh()->provider_payment_id, $order->fresh()->pay_currency, $order->fresh()->pay_address]);

        $this->ipn(['payment_id' => 901, 'payment_status' => 'expired', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd'])->assertOk();
        $this->assertSame(PaymentOrder::STATUS_PENDING, $order->fresh()->status);
    }

    public function test_a_player_can_cancel_an_order_nothing_was_paid_for(): void
    {
        $user = User::factory()->create();
        $order = $this->cryptoOrder($user, $this->package(), ['provider_payment_id' => '801', 'pay_currency' => 'btc', 'pay_address' => 'bc1qcancel', 'pay_amount' => '0.0001']);
        Http::fake([self::API . 'payment/801' => Http::response(['payment_id' => 801, 'payment_status' => 'waiting', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd'])]);

        $this->actingAs($user)->get('/store')->assertOk()->assertSee(route('site.store.order.cancel', $order->public_id), false);
        $this->get(route('site.store.order', $order->public_id))->assertOk()->assertSee('Cancel order');

        $this->actingAs(User::factory()->create())->post(route('site.store.order.cancel', $order->public_id))->assertNotFound();

        $this->actingAs($user)->post(route('site.store.order.cancel', $order->public_id))
            ->assertRedirect(route('site.store.order', $order->public_id))->assertSessionHas('status');
        $this->assertSame(PaymentOrder::STATUS_CANCELLED, $order->fresh()->status);
        $this->assertStringContainsString('Cancelled by the player', (string) $order->fresh()->staff_note);
        $this->get(route('site.store.order', $order->public_id))->assertOk()->assertSee('You cancelled this order')
            ->assertDontSee('Cancel order')->assertDontSee('bc1qcancel');
    }

    public function test_an_order_with_money_on_its_way_stays_and_money_for_a_cancelled_one_is_delivered(): void
    {
        $user = User::factory()->create(['tokens' => 100]);
        $paying = $this->cryptoOrder($user, $this->package(), ['provider_payment_id' => '802', 'pay_currency' => 'btc', 'pay_address' => 'bc1qpaying', 'pay_amount' => '0.0001']);
        $cancelled = $this->cryptoOrder($user, $this->package(), ['provider_payment_id' => '803', 'status' => PaymentOrder::STATUS_CANCELLED]);
        Http::fake([
            self::API . 'payment/802' => Http::response(['payment_id' => 802, 'payment_status' => 'confirming', 'order_id' => $paying->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd', 'actually_paid' => 0.0001]),
            self::API . 'payment/803' => Http::response(['payment_id' => 803, 'payment_status' => 'finished', 'order_id' => $cancelled->public_id, 'price_amount' => 6.25]),
        ]);

        // NOWPayments already sees this payment: it can no longer be cancelled
        $this->actingAs($user)->post(route('site.store.order.cancel', $paying->public_id))->assertSessionHasErrors('store');
        $this->assertSame(PaymentOrder::STATUS_CONFIRMING, $paying->fresh()->status);

        // paid after all: the cancelled order opens again and is delivered
        $payload = ['payment_id' => 803, 'order_id' => $cancelled->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd', 'pay_currency' => 'btc', 'actually_paid' => 0.0001];
        $this->ipn(['payment_status' => 'confirming'] + $payload)->assertOk();
        $this->assertSame(PaymentOrder::STATUS_CONFIRMING, $cancelled->fresh()->status);
        $this->ipn(['payment_status' => 'finished'] + $payload)->assertOk();
        $this->assertSame(PaymentOrder::STATUS_COMPLETED, $cancelled->fresh()->status);
        $this->assertSame(7900, (int) $user->fresh()->tokens);

        // a card order the player cancelled is delivered too once its money is confirmed
        $card = PaymentOrder::fromPackage($p = $this->package(), $user, 'classic', $this->plainQuote($p), PaymentOrder::METHOD_CARD, null, '127.0.0.1');
        $card->forceFill(['status' => PaymentOrder::STATUS_CANCELLED])->save();
        $this->assertTrue(Fulfillment::complete($card, null, 'test'));
        $this->assertSame(15700, (int) $user->fresh()->tokens);
    }

    public function test_coin_logos_come_from_our_site_and_unsafe_ones_are_replaced(): void
    {
        Storage::fake('local');
        Http::fake($this->coinList() + [
            'nowpayments.io/images/coins/btc.svg' => Http::response('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><circle cx="5" cy="5" r="5" fill="#f7931a"/></svg>'),
            'nowpayments.io/images/coins/usdttrc20.svg' => Http::response('<svg xmlns="http://www.w3.org/2000/svg" onload="alert(1)"><script>alert(1)</script></svg>'),
        ]);
        $user = User::factory()->create();

        $good = $this->actingAs($user)->get(route('site.store.coin', 'btc'))->assertOk()
            ->assertHeader('Content-Type', 'image/svg+xml')->assertHeader('X-Content-Type-Options', 'nosniff')
            ->assertSee('#f7931a', false);
        Storage::disk('local')->assertExists('coins/btc.svg');
        // no session or cookies, so Cloudflare keeps the logo for a week
        $good->assertCookieMissing('XSRF-TOKEN')->assertCookieMissing(config('session.cookie'));
        $this->assertStringContainsString('public', (string) $good->headers->get('Cache-Control'));
        $this->assertStringContainsString('max-age=604800', (string) $good->headers->get('Cache-Control'));

        $bad = $this->get(route('site.store.coin', 'usdttrc20'))->assertOk();
        $this->assertStringNotContainsString('script', $bad->getContent());
        $this->assertStringNotContainsString('onload', $bad->getContent());
        $this->assertStringContainsString('USDT', $bad->getContent());
        $this->assertStringContainsString("default-src 'none'", (string) $bad->headers->get('Content-Security-Policy'));
        // the stand-in badge is kept only briefly, until the real logo can be copied
        $this->assertStringContainsString('max-age=600', (string) $bad->headers->get('Cache-Control'));
    }

    public function test_ipn_with_bad_signature_is_refused(): void
    {
        $order = $this->cryptoOrder(User::factory()->create(), $this->package());

        $this->ipn(['payment_id' => 1, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd'], 'deadbeef')
            ->assertForbidden();
        $this->assertNull($order->fresh()->credited_at);
    }

    public function test_finished_payment_is_delivered_exactly_once(): void
    {
        $user = User::factory()->create(['tokens' => 100]);
        $order = $this->cryptoOrder($user, $this->package());
        Http::fake([self::API . 'payment/*' => Http::response(['payment_id' => 777, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 6.25])]);

        $payload = ['payment_id' => 777, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd', 'pay_currency' => 'usdttrc20', 'actually_paid' => 6.31];

        $this->ipn(['payment_status' => 'confirming'] + $payload)->assertOk();
        $this->assertSame(PaymentOrder::STATUS_CONFIRMING, $order->fresh()->status);
        $this->assertSame(100, (int) $user->fresh()->tokens);

        $this->ipn($payload)->assertOk();
        $this->ipn($payload)->assertOk(); // repeated notification

        $this->assertSame(7900, (int) $user->fresh()->tokens);
        $this->assertSame(PaymentOrder::STATUS_COMPLETED, $order->fresh()->status);
        $this->assertSame(1, TokenLedgerEntry::where('payment_order_id', $order->id)->count());
    }

    public function test_payment_for_a_different_amount_is_not_delivered(): void
    {
        $user = User::factory()->create();
        $order = $this->cryptoOrder($user, $this->package());
        Http::fake(['*' => Http::response(['payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 0.5])]);

        $this->ipn(['payment_id' => 9, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 0.5, 'price_currency' => 'usd'])->assertOk();

        $this->assertSame(0, (int) $user->fresh()->tokens);
        $this->assertNull($order->fresh()->credited_at);
    }

    public function test_payment_not_confirmed_by_the_api_is_not_delivered(): void
    {
        $user = User::factory()->create();
        $order = $this->cryptoOrder($user, $this->package());
        Http::fake([self::API . 'payment/*' => Http::response(['payment_status' => 'waiting', 'order_id' => $order->public_id, 'price_amount' => 6.25])]);

        $this->ipn(['payment_id' => 10, 'payment_status' => 'finished', 'order_id' => $order->public_id, 'price_amount' => 6.25, 'price_currency' => 'usd'])->assertOk();

        $this->assertSame(0, (int) $user->fresh()->tokens);
        $this->assertSame(PaymentOrder::STATUS_CONFIRMING, $order->fresh()->status);
    }

    public function test_store_sale_and_first_top_up_bonus_never_pass_15_percent(): void
    {
        $package = $this->package(['tokens' => 18800, 'price_cents' => 1250]);
        $user = User::factory()->create();
        \App\Game\Support\GameDb::table('game_events')->insert([
            'key' => 'store_sale.test', 'name' => 'Test Sale', 'recurrence' => 'weekly', 'rule' => json_encode(['days' => [0, 1, 2, 3, 4, 5, 6]]),
            'params' => json_encode(['bonus_percent' => 10]), 'enabled' => true, 'created_at' => now(), 'updated_at' => now(),
        ]);
        \App\Game\Events\Calendar::forget();

        // The bigger bonus: first top-up 15% over the sale's 10%.
        $q = \App\Support\StoreOffers::quote($package, $user, 'classic');
        $this->assertSame([1250, null, 18800 + 2820, 2820, 'First top-up: +15% tokens'], [$q['price_cents'], $q['list_price_cents'], $q['tokens'], $q['bonus_tokens'], $q['promotion']]);
        $this->actingAs($user)->get(route('site.store', ['server' => 'classic']))->assertOk()->assertSee('Test Sale')->assertSee('First top-up bonus');

        // After a completed purchase only the sale bonus is left.
        $done = PaymentOrder::fromPackage($package, $user, 'classic', $this->plainQuote($package), PaymentOrder::METHOD_CRYPTO, null, null);
        $done->save();
        Fulfillment::complete($done);
        $q = \App\Support\StoreOffers::quote($package, $user, 'classic');
        $this->assertSame([1250, 18800 + 1880, 'Test Sale: +10% tokens'], [$q['price_cents'], $q['tokens'], $q['promotion']]);

        // A bigger sale is cut to 15% in all: the discount first, bonus tokens only for what is left.
        \App\Game\Support\GameDb::table('game_events')->where('key', 'store_sale.test')->update(['params' => json_encode(['discount_percent' => 20, 'bonus_percent' => 30])]);
        \App\Game\Events\Calendar::forget();
        $q = \App\Support\StoreOffers::quote($package, $user, 'classic');
        $this->assertSame([1063, 1250, 18800, 0], [$q['price_cents'], $q['list_price_cents'], $q['tokens'], $q['bonus_tokens']]);
    }

    public function test_rejected_order_delivers_nothing(): void
    {
        $user = User::factory()->create();
        $order = $this->cryptoOrder($user, $this->package(), ['status' => PaymentOrder::STATUS_PARTIAL]);

        $admin = User::factory()->create();
        $this->assertTrue(Fulfillment::reject($order, $admin, 'The payment was refunded.'));
        $this->assertFalse(Fulfillment::complete($order->fresh(), $admin));
        $this->assertSame(0, (int) $user->fresh()->tokens);
    }

    public function test_emblem_package_with_bonus_items(): void
    {
        $user = User::factory()->create();
        $char = $this->character($user, 'Hinata');
        $package = $this->package(['name' => 'Ninja Emblem', 'tokens' => 3000, 'grants_emblem' => true, 'bonus_rewards' => ['wpn_01', 'gold_5000:2']]);

        $order = PaymentOrder::fromPackage($pk = $package, $user, 'classic', $this->plainQuote($pk), PaymentOrder::METHOD_CRYPTO, $char->id, null);
        $order->save();
        Fulfillment::complete($order, $user);

        $this->assertSame(User::TYPE_EMBLEM, (int) $user->fresh()->account_type);
        $mail = CharacterMail::where('character_id', $char->id)->firstOrFail();
        $this->assertSame(['wpn_01', 'gold_5000:2'], $mail->rewards);
    }

    public function test_disabled_method_and_foreign_character_are_refused(): void
    {
        Http::fake($this->coinList());
        $package = $this->package(['bonus_rewards' => ['wpn_01']]);
        $user = User::factory()->create();
        $other = $this->character(User::factory()->create(), 'NotMine');

        $this->actingAs($user)->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:card', 'agree' => '1'])
            ->assertSessionHasErrors('pay');

        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'crypto', 'coin' => 'btc', 'character_id' => $other->id, 'agree' => '1'])
            ->assertSessionHasErrors('character_id');
        $this->assertSame(0, PaymentOrder::count());
    }

    public function test_connection_check_spots_a_live_key_in_sandbox_mode(): void
    {
        Http::fake([
            'api-sandbox.nowpayments.io/*' => Http::response(['message' => 'Invalid api key'], 403),
            'api.nowpayments.io/*' => Http::response(['selectedCurrencies' => ['BTC', 'USDTTRC20']]),
        ]);

        $result = \App\Payments\NowPayments::checkConnection();
        $this->assertFalse($result['ok']);
        $this->assertStringContainsString('LIVE API key', $result['message']);

        config(['payments.nowpayments.sandbox' => false]);
        $this->assertTrue(\App\Payments\NowPayments::checkConnection()['ok']);
    }

    public function test_players_cannot_open_other_players_orders(): void
    {
        $order = $this->cryptoOrder(User::factory()->create(), $this->package());

        $this->actingAs(User::factory()->create())->get(route('site.store.order', $order->public_id))->assertNotFound();
        $this->actingAs($order->user)->get(route('site.store.order', $order->public_id))->assertOk()->assertSee($order->public_id);
    }

    public function test_the_free_package_is_chosen_at_checkout_before_the_payment_method(): void
    {
        Http::fake($this->coinList() + [
            self::API . 'payment' => Http::response([
                'payment_id' => '5077125052', 'payment_status' => 'waiting', 'pay_address' => 'TQ4vbVxA1xB2xC3xD4xE5xF6xG7xH8xJ9', 'pay_amount' => 15.1,
                'pay_currency' => 'usdttrc20', 'network' => 'trx', 'expiration_estimate_date' => now()->addMinutes(20)->toIso8601String(),
            ]),
        ]);
        $small = $this->package();
        $big = $this->package(['name' => '18,800 Tokens', 'tokens' => 18800, 'price_cents' => 1500]);
        $user = User::factory()->create();
        $ninja = new Character();
        $ninja->forceFill(['user_id' => $user->id, 'name' => 'Buyer', 'gender' => 0, 'rank' => 1, 'hair' => '01_0', 'face' => '01_0',
            'equipped_weapon' => 1, 'equipped_body_set' => 1, 'equipped_skills' => '', 'inv_slots' => []])->save();
        $pay = ['server' => 'classic', 'pay' => 'crypto', 'coin' => 'usdttrc20', 'agree' => '1'];

        // a small package gives no free package: no picker
        $this->actingAs($user)->get(route('site.store.checkout', $small))->assertOk()->assertDontSee('Your free package');
        // the big one: the picker stands before the payment methods
        $this->get(route('site.store.checkout', $big))->assertOk()
            ->assertSeeInOrder(['Your free package', 'This month', 'How do you want it?', 'Claim it in the game', 'Send it by in-game mail', 'Payment method'])
            ->assertSee('value="valentine"', false)->assertSee('Buyer (Lv.');

        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'nope'])->assertSessionHasErrors('monthly_package');
        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'valentine', 'monthly_delivery' => 'mail'])->assertSessionHasErrors('character_id');
        $this->assertSame(0, PaymentOrder::count());

        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'valentine', 'monthly_delivery' => 'mail', 'character_id' => $ninja->id])->assertRedirect();
        $order = PaymentOrder::firstOrFail();
        $this->assertSame(['valentine', 'mail', $ninja->id], [$order->monthly_package, $order->monthly_delivery, (int) $order->character_id]);
        $this->get(route('site.store.order', $order->public_id))->assertOk()->assertSee('Free package')->assertSee('Valentine Package. Sent by in-game mail once the order is paid');
        $this->assertSame(0, CharacterMail::where('character_id', $ninja->id)->count());   // nothing before the payment

        $this->assertTrue(Fulfillment::complete($order));
        $mail = CharacterMail::where('character_id', $ninja->id)->firstOrFail();
        $this->assertSame(['Your Valentine Package', ['set1564', 'wpn966', 'hair491', 'back407', 'skill794', 'pet146']], [$mail->title, $mail->rewards]);
        $this->get(route('site.store.order', $order->public_id))->assertOk()->assertSee('Sent to the in-game mail of Buyer');

        // the same package again by mail to that ninja is refused at checkout; claimed in the game it is refused too (the only ninja has it)
        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'valentine', 'monthly_delivery' => 'mail', 'character_id' => $ninja->id])->assertSessionHasErrors('monthly_package');
        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'valentine', 'monthly_delivery' => 'game'])->assertSessionHasErrors('monthly_package');
        $this->post(route('site.store.purchase', $big), $pay + ['monthly_package' => 'magic', 'monthly_delivery' => 'game'])->assertRedirect();
        $second = PaymentOrder::latest('id')->firstOrFail();
        $this->assertSame(['magic', 'game'], [$second->monthly_package, $second->monthly_delivery]);
    }
}
