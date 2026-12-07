<?php

namespace Tests\Feature;

use App\Models\PaymentHealth;
use App\Models\PaymentOrder;
use App\Models\TokenLedgerEntry;
use App\Models\TokenPackage;
use App\Models\User;
use App\Payments\CardMethods;
use App\Payments\CardPayments;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

/**
 * Card and wallet payments: methods by country and minimum, the silent switch to the second
 * gateway, signed callbacks, settled-only delivery and the limits against stolen cards.
 */
class CardPaymentsTest extends TestCase
{
    use RefreshDatabase;

    private const WALLET_A = '0x1111111111111111111111111111111111111111';
    private const WALLET_B = '0x2222222222222222222222222222222222222222';
    private const ORDER_ADDRESS = '0xa3115ef321463f0cf20f3f97b5de63b68bda9f65';

    /** @var \OpenSSLAsymmetricKey the gateway's signing key in these tests */
    private $privateKey;

    protected function setUp(): void
    {
        parent::setUp();
        Mail::fake();
        Cache::flush();
        config([
            'payments.currency' => 'usd',
            'payments.nowpayments.enabled' => false,
            'payments.card' => ['enabled' => true, 'paused' => false, 'notice' => '', 'disabled_methods' => [], 'min_level' => 0, 'daily_limit' => 3, 'min_paid_percent' => 60, 'timeout' => 5],
            'payments.gateways.paygate.wallet' => self::WALLET_A,
            'payments.gateways.card2crypto.wallet' => self::WALLET_B,
        ]);

        // A key pair made for these tests only (the real public key is in resources/payments).
        $this->privateKey = openssl_pkey_get_private((string) file_get_contents(base_path('tests/Fixtures/paygate_test_private.pem')));
        config(['payments.paygate_keys.v1' => base_path('tests/Fixtures/paygate_test_public.pem')]);
    }

    private function package(int $cents = 625): TokenPackage
    {
        return TokenPackage::create(['name' => '7,800 Tokens', 'tokens' => 7800, 'price_cents' => $cents, 'is_active' => true]);
    }

    /** Both gateways list these providers. */
    private function providerLists(): array
    {
        $list = ['providers' => [
            ['id' => 'paypal', 'provider_name' => 'PayPal (USA)', 'status' => 'active', 'minimum_currency' => 'USD', 'minimum_amount' => 5],
            ['id' => 'applepay', 'provider_name' => 'Apple Pay', 'status' => 'active', 'minimum_currency' => 'USD', 'minimum_amount' => 10],
            ['id' => 'googlepay', 'provider_name' => 'Google Pay', 'status' => 'unstable', 'minimum_currency' => 'USD', 'minimum_amount' => 10],
            ['id' => 'revolut', 'provider_name' => 'Revolut (EU/EEA)', 'status' => 'active', 'minimum_currency' => 'EUR', 'minimum_amount' => 6],
        ]];

        return [
            'api.paygate.to/control/provider-status/' => Http::response($list),
            'api.card2crypto.org/control/provider-status/' => Http::response($list),
            '*/control/convert.php*' => Http::response(['status' => 'success', 'value_coin' => '1100.00', 'exchange_rate' => '1.1']),
        ];
    }

    private function walletAnswer(): \GuzzleHttp\Promise\PromiseInterface
    {
        return Http::response([
            'address_in' => 'k1PrTuxSNpkdPZwdmCm4K3nMjAYo1sx17ea6uG0LunhFbr7SHBGQ8NBs3b5jkQw9RVoyWIbOyqzh7wtEipPbGg%3D%3D',
            'polygon_address_in' => '0xA3115EF321463f0Cf20F3F97b5de63b68bda9F65',
            'callback_url' => 'ignored',
            'ipn_token' => 'ZEE2cW8zb05xOWFz%3D',
        ]);
    }

    /** A card order sent to a gateway, as checkout leaves it. */
    private function startedOrder(User $user, string $gateway = 'paygate', string $method = 'card'): PaymentOrder
    {
        $package = $this->package();
        $order = PaymentOrder::fromPackage($package, $user, 'classic', ['price_cents' => 625, 'list_price_cents' => null, 'tokens' => 7800, 'bonus_tokens' => 0, 'promotion' => null], PaymentOrder::METHOD_CARD, null, '127.0.0.1');
        $order->pay_method = $method;
        $order->save();

        $wallet = ['address_in' => 'abc%3D', 'polygon_address_in' => self::ORDER_ADDRESS, 'ipn_token' => 'tok%3D', 'callback' => CardPayments::callbackUrl($order, $gateway)];
        $order->forceFill(['provider' => $gateway, 'provider_ref' => self::ORDER_ADDRESS, 'provider_payload' => ['wallet' => $wallet]])->save();

        return $order;
    }

    /** The gateway's GET to our callback: the registered link plus the payment, optionally signed. */
    private function gatewayCalls(PaymentOrder $order, array $payment = [], bool $sign = true, ?string $signQuery = null)
    {
        $registered = $order->provider_payload['wallet']['callback'];
        $query = parse_url($registered, PHP_URL_QUERY) . '&' . http_build_query($payment + [
            'value_coin' => '6.1', 'coin' => 'polygon_usdc',
            'txid_in' => '0x' . str_repeat('a', 64), 'txid_out' => '0x' . str_repeat('b', 64),
            'address_in' => self::ORDER_ADDRESS, 'value_forwarded_coin' => '6.0',
        ], '', '&', PHP_QUERY_RFC3986);
        $base = substr($registered, 0, strpos($registered, '?'));

        $headers = [];
        if ($sign) {
            openssl_sign($base . '?' . ($signQuery ?? $query), $sig, $this->privateKey, OPENSSL_ALGO_SHA256);
            $headers = ['X-PayGate-Signature' => base64_encode($sig), 'X-PayGate-Key-Id' => 'v1', 'User-Agent' => 'paygate.to'];
        }

        return $this->withHeaders($headers)->get(parse_url($base, PHP_URL_PATH) . '?' . $query);
    }

    public function test_methods_follow_the_country_the_minimum_and_the_gateways(): void
    {
        Http::fake($this->providerLists());

        $us = CardMethods::forCheckout(625, 'US');
        $this->assertSame(['card', 'paypal', 'applepay'], array_keys($us));   // Google Pay is unstable, Cash App not listed
        $this->assertTrue($us['paypal']['ok']);
        $this->assertSame([false, 1000], [$us['applepay']['ok'], $us['applepay']['min_cents']]);
        $this->assertSame(['paygate', 'card2crypto'], $us['card']['gateways']);

        $nl = CardMethods::forCheckout(625, 'NL');
        $this->assertArrayNotHasKey('paypal', $nl);   // PayPal: USA only
        $this->assertSame(660, $nl['revolut']['min_cents']);   // 6 EUR at the gateway's rate

        $this->assertArrayNotHasKey('revolut', CardMethods::forCheckout(625, null));   // unknown country: methods for everywhere only

        config(['payments.card.disabled_methods' => ['paypal']]);
        $this->assertArrayNotHasKey('paypal', CardMethods::forCheckout(625, 'US'));
    }

    public function test_checkout_switches_to_the_second_gateway_when_the_first_does_not_answer(): void
    {
        Http::fake($this->providerLists() + [
            'api.paygate.to/control/wallet.php*' => fn () => throw new ConnectionException('cURL error 28: timed out'),
            'api.card2crypto.org/control/wallet.php*' => $this->walletAnswer(),
        ]);
        $package = $this->package();
        $user = User::factory()->create(['email' => 'ninja@example.com']);

        $this->actingAs($user)->withHeader('CF-IPCountry', 'US')->get(route('site.store.checkout', $package))->assertOk()
            ->assertSee('Credit or Debit Card')->assertSee('PayPal')->assertSee('img/pay/paypal.svg')
            ->assertDontSee('PayGate')->assertDontSee('Card2Crypto');

        $response = $this->withHeader('CF-IPCountry', 'US')->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:paypal', 'agree' => '1']);

        $order = PaymentOrder::firstOrFail();
        $response->assertRedirect('https://pay.card2crypto.org/process-payment.php?address=k1PrTuxSNpkdPZwdmCm4K3nMjAYo1sx17ea6uG0LunhFbr7SHBGQ8NBs3b5jkQw9RVoyWIbOyqzh7wtEipPbGg%3D%3D&amount=6.25&provider=paypal&email=ninja%40example.com&currency=USD');
        $this->assertSame(['card2crypto', 'paypal', self::ORDER_ADDRESS, 'US', PaymentOrder::STATUS_PENDING], [$order->provider, $order->pay_method, $order->provider_ref, $order->country, $order->status]);

        // The callback link is unique to the order, carries the player's id and a secret token.
        Http::assertSent(function ($r) use ($order, $user) {
            if (!str_contains($r->url(), 'api.card2crypto.org/control/wallet.php')) {
                return false;
            }
            parse_str((string) parse_url($r->url(), PHP_URL_QUERY), $q);
            parse_str((string) parse_url($q['callback'], PHP_URL_QUERY), $cb);

            return $q['address'] === self::WALLET_B && $cb['order'] === $order->public_id && (int) $cb['uid'] === $user->id && $cb['t'] === CardPayments::token($order);
        });
        $this->assertFalse(PaymentHealth::where('provider', 'paygate')->latest('id')->first()->ok);
        $this->assertTrue(PaymentHealth::where('provider', 'card2crypto')->latest('id')->first()->ok);

        // The order page offers to go back to the payment page; the gateway's name never shows.
        $this->get(route('site.store.order', $order->public_id))->assertOk()->assertSee('Continue to payment')->assertSee('PayPal')->assertDontSee('Card2Crypto');
    }

    public function test_no_answer_from_any_gateway_charges_nothing_and_shows_the_notice(): void
    {
        Http::fake(['*' => fn () => throw new ConnectionException('timed out')]);
        $package = $this->package();

        $this->actingAs(User::factory()->create())->from(route('site.store.checkout', $package))
            ->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:card', 'agree' => '1'])
            ->assertSessionHasErrors('pay');
        $this->assertSame(PaymentOrder::STATUS_FAILED, PaymentOrder::firstOrFail()->status);

        // Both gateways just failed: card methods make way for the notice until one answers again.
        $this->get(route('site.store.checkout', $package))->assertOk()->assertSee('taking a short break')->assertDontSee('Credit or Debit Card');
    }

    public function test_admin_pause_shows_its_own_notice(): void
    {
        Http::fake($this->providerLists());
        config(['payments.card.paused' => true, 'payments.card.notice' => 'Cards are resting today, crypto works.']);

        $this->actingAs(User::factory()->create())->get(route('site.store.checkout', $this->package()))->assertOk()
            ->assertSee('Cards are resting today, crypto works.')->assertDontSee('Credit or Debit Card');
    }

    public function test_signed_callback_delivers_once(): void
    {
        $user = User::factory()->create(['tokens' => 0]);
        $order = $this->startedOrder($user);

        $this->gatewayCalls($order)->assertOk()->assertSee('ok');
        $this->gatewayCalls($order)->assertOk();   // the gateway repeats itself

        $this->assertSame(7800, (int) $user->fresh()->tokens);
        $this->assertSame(PaymentOrder::STATUS_COMPLETED, $order->fresh()->status);
        $this->assertSame('0x' . str_repeat('a', 64), $order->fresh()->provider_txid);
        $this->assertSame(1, TokenLedgerEntry::where('payment_order_id', $order->id)->count());
        Http::assertNothingSent();   // signed and paid out: no need to ask the gateway
    }

    public function test_forged_callbacks_are_refused(): void
    {
        $user = User::factory()->create(['tokens' => 0]);
        $order = $this->startedOrder($user);
        Http::fake();

        // Signed for one amount, sent with another.
        $good = parse_url($order->provider_payload['wallet']['callback'], PHP_URL_QUERY) . '&' . http_build_query(['value_coin' => '0.5', 'coin' => 'polygon_usdc', 'txid_in' => '0x' . str_repeat('a', 64), 'txid_out' => '0x' . str_repeat('b', 64), 'address_in' => self::ORDER_ADDRESS, 'value_forwarded_coin' => '6.0'], '', '&', PHP_QUERY_RFC3986);
        $this->gatewayCalls($order, [], true, $good)->assertForbidden();

        // Wrong token.
        $other = $this->startedOrder(User::factory()->create());
        $path = parse_url($other->provider_payload['wallet']['callback'], PHP_URL_PATH);
        $this->get($path . '?order=' . $other->public_id . '&t=' . CardPayments::token($order) . '&value_coin=6.25&coin=polygon_usdc&txid_in=0x' . str_repeat('c', 64))->assertForbidden();

        // The other gateway's route for this order.
        $this->get('/payments/card/card2crypto/callback?order=' . $order->public_id . '&t=' . CardPayments::token($order))->assertNotFound();

        $this->assertSame(0, (int) $user->fresh()->tokens);
        $this->assertNull($order->fresh()->credited_at);
    }

    public function test_unsigned_callback_is_confirmed_with_the_gateway_first(): void
    {
        $user = User::factory()->create(['tokens' => 0]);
        $order = $this->startedOrder($user, 'card2crypto');

        Http::fake(['card2crypto.org/control/payment-status.php*' => Http::sequence()
            ->push(['status' => 'unpaid'])
            ->push(['status' => 'paid', 'value_coin' => '6.05', 'txid_out' => '0x' . str_repeat('d', 64), 'coin' => 'polygon_usdc'])]);

        $this->gatewayCalls($order, [], false)->assertStatus(503);   // the gateway tries again later
        $this->assertSame([0, PaymentOrder::STATUS_CONFIRMING], [(int) $user->fresh()->tokens, $order->fresh()->status]);

        $this->gatewayCalls($order, ['value_coin' => '600'], false)->assertOk();   // the gateway's number counts, not the link's
        $this->assertSame(7800, (int) $user->fresh()->tokens);
        $this->assertSame('6.05', $order->fresh()->actually_paid);
        Http::assertSent(fn ($r) => str_starts_with($r->url(), 'https://card2crypto.org/control/payment-status.php?ipn_token=tok%3D'));
    }

    public function test_too_little_or_an_odd_coin_waits_for_staff(): void
    {
        $user = User::factory()->create(['tokens' => 0]);
        $low = $this->startedOrder($user);
        $this->gatewayCalls($low, ['value_coin' => '2.00'])->assertOk();
        $this->assertSame(PaymentOrder::STATUS_PARTIAL, $low->fresh()->status);
        $this->assertStringContainsString('2.00 USD arrived', (string) $low->fresh()->staff_note);

        $pol = $this->startedOrder($user);
        $this->gatewayCalls($pol, ['coin' => 'polygon_pol', 'value_coin' => '30', 'txid_in' => '0x' . str_repeat('e', 64)])->assertOk();
        $this->assertSame(PaymentOrder::STATUS_CONFIRMING, $pol->fresh()->status);
        $this->assertSame(0, (int) $user->fresh()->tokens);

        // A transaction already used by another order is never credited again.
        $copy = $this->startedOrder($user);
        $this->gatewayCalls($copy, ['txid_in' => '0x' . str_repeat('a', 64)])->assertOk();
        $this->assertSame(PaymentOrder::STATUS_PENDING, $copy->fresh()->status);
    }

    public function test_new_accounts_and_the_daily_limit(): void
    {
        Http::fake($this->providerLists() + ['*/control/wallet.php*' => $this->walletAnswer()]);
        $package = $this->package();
        $user = User::factory()->create();
        $this->character($user, 'Fresh');   // level 1

        config(['payments.card.min_level' => 10]);
        $this->actingAs($user)->get(route('site.store.checkout', $package))->assertOk()->assertSee('reaches level 10');
        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:card', 'agree' => '1'])->assertSessionHasErrors('pay');

        config(['payments.card.min_level' => 0, 'payments.card.daily_limit' => 1]);
        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:card', 'agree' => '1'])->assertRedirect();
        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:card', 'agree' => '1'])->assertSessionHasErrors('pay');
        $this->assertSame(1, PaymentOrder::count());
    }

    public function test_a_method_below_its_minimum_cannot_be_picked(): void
    {
        Http::fake($this->providerLists());
        $package = $this->package(500);

        $this->actingAs(User::factory()->create())->get(route('site.store.checkout', $package))->assertOk()->assertSee('From 10.00');
        $this->post(route('site.store.purchase', $package), ['server' => 'classic', 'pay' => 'card:applepay', 'agree' => '1'])
            ->assertSessionHasErrors(['pay' => 'Apple Pay works for prices from 10.00 USD.']);
    }

    public function test_settings_keep_wallets_and_switched_off_methods(): void
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);

        \Livewire\Livewire::test(\App\Filament\Pages\SiteSettings::class)
            ->set('data.paygate__wallet', '0x3c499c542cef5e3811e1192ce70d8cc03d5c3359')   // the USDC token, not a wallet
            ->call('save')->assertHasErrors(['data.paygate__wallet']);

        \Livewire\Livewire::test(\App\Filament\Pages\SiteSettings::class)
            ->set('data.paygate__wallet', self::WALLET_B)
            ->set('data.card__disabled_methods', ['klarna', 'venmo'])
            ->set('data.card__min_level', 15)
            ->call('save')->assertHasNoErrors();

        \App\Support\Settings::applyToConfig();
        $this->assertSame([self::WALLET_B, ['klarna', 'venmo'], 15], [config('payments.gateways.paygate.wallet'), config('payments.card.disabled_methods'), config('payments.card.min_level')]);
    }
}
