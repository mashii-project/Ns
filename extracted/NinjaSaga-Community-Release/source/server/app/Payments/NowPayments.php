<?php

namespace App\Payments;

use App\Models\PaymentHealth;
use App\Models\PaymentOrder;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;

/**
 * NOWPayments crypto payments, shown on our own payment page (amount, address, QR code,
 * countdown, live status): players never see NOWPayments. Payment notifications (IPN) are
 * signed; tokens are delivered only for a finished payment that NOWPayments' own API
 * confirms. Settings come from config/payments.php, which the admin panel overrides.
 */
class NowPayments
{
    /** Payment states after which nothing more will happen. */
    public const FINAL_OK = 'finished';

    public static function enabled(): bool
    {
        return (bool) config('payments.nowpayments.enabled')
            && filled(config('payments.nowpayments.api_key'))
            && filled(config('payments.nowpayments.ipn_secret'));
    }

    private static function baseUrl(): string
    {
        return config('payments.nowpayments.sandbox')
            ? 'https://api-sandbox.nowpayments.io/v1/'
            : 'https://api.nowpayments.io/v1/';
    }

    /** $retry: only for questions; a payment is never sent twice. */
    public static function http(bool $retry = true)
    {
        $http = Http::baseUrl(self::baseUrl())
            ->withHeaders(['x-api-key' => (string) config('payments.nowpayments.api_key')])
            ->acceptJson()
            ->timeout(15);

        return $retry ? $http->retry(2, 300, throw: false) : $http;
    }

    /** Where NOWPayments sends payment notifications (the site's public address). */
    public static function ipnUrl(): string
    {
        return rtrim((string) config('app.url'), '/') . route('payments.nowpayments.ipn', [], false);
    }

    /**
     * Starts a payment of the order in one coin and keeps what the player must send:
     * amount, address, memo, network and when the price lock ends.
     *
     * @throws PaymentRefused when the coin cannot take this amount
     * @throws RuntimeException when NOWPayments does not answer
     */
    public static function createPayment(PaymentOrder $order, string $coin): void
    {
        $started = microtime(true);
        try {
            $response = self::http(false)->post('payment', [
                'price_amount' => round($order->price_cents / 100, 2),
                'price_currency' => $order->currency,
                'pay_currency' => $coin,
                'order_id' => $order->public_id,
                'order_description' => $order->description(),
                'ipn_callback_url' => self::ipnUrl(),
                'is_fixed_rate' => true,
                'is_fee_paid_by_user' => false,
            ]);
        } catch (\Throwable $e) {
            PaymentHealth::note('nowpayments', false, self::ms($started), 'payment: ' . $e->getMessage());
            throw new RuntimeException('NOWPayments did not answer: ' . $e->getMessage(), 0, $e);
        }

        $code = (string) $response->json('code');
        if (str_contains($code, 'AMOUNT_MINIMAL') || str_contains(strtolower((string) $response->json('message')), 'too small')) {
            PaymentHealth::note('nowpayments', true, self::ms($started));
            throw new PaymentRefused('This coin needs a bigger amount than this package. Please choose another coin.');
        }

        $address = (string) $response->json('pay_address');
        $amount = (string) $response->json('pay_amount');
        $id = (string) $response->json('payment_id');
        if (!$response->successful() || $address === '' || !is_numeric($amount) || !preg_match('/^\d{1,30}$/', $id)) {
            PaymentHealth::note('nowpayments', false, self::ms($started), 'payment: HTTP ' . $response->status() . ' ' . $code);
            throw new RuntimeException('NOWPayments did not create a payment (HTTP ' . $response->status() . ').');
        }
        PaymentHealth::note('nowpayments', true, self::ms($started));

        // NOWPayments answers in UTC ("...Z"): turned into the app's time zone, like every time we keep,
        // or it would be read back hours off (the order page's "Time left" showed 0:00).
        $expires = $response->json('expiration_estimate_date') ?: $response->json('valid_until');
        try {
            $expires = $expires ? \Illuminate\Support\Carbon::parse((string) $expires)->setTimezone(config('app.timezone')) : null;
        } catch (\Throwable) {
            $expires = null;
        }

        $order->forceFill([
            'provider' => 'nowpayments',
            'status' => PaymentOrder::STATUS_PENDING,
            'provider_payment_id' => $id,
            'provider_status' => (string) ($response->json('payment_status') ?: 'waiting'),
            'pay_currency' => mb_substr(strtolower($coin), 0, 20),
            'pay_amount' => mb_substr(rtrim(rtrim(sprintf('%.12F', (float) $amount), '0'), '.'), 0, 40),
            'pay_address' => mb_substr($address, 0, 191),
            'pay_extra_id' => filled($response->json('payin_extra_id')) ? mb_substr((string) $response->json('payin_extra_id'), 0, 100) : null,
            'pay_network' => filled($response->json('network')) ? mb_substr(strtolower((string) $response->json('network')), 0, 30) : null,
            'expires_at' => $expires && $expires->isFuture() ? $expires : now()->addMinutes(20),
            'actually_paid' => null,
        ])->save();
    }

    private static function ms(float $started): int
    {
        return (int) round((microtime(true) - $started) * 1000);
    }

    /** NOWPayments answers (no key needed): for the health screen. */
    public static function ping(): bool
    {
        $started = microtime(true);
        try {
            $ok = Http::timeout(10)->acceptJson()->get(self::baseUrl() . 'status')->json('message') === 'OK';
            PaymentHealth::note('nowpayments', $ok, self::ms($started), $ok ? null : 'status: unexpected answer');

            return $ok;
        } catch (\Throwable $e) {
            PaymentHealth::note('nowpayments', false, self::ms($started), 'status: ' . $e->getMessage());

            return false;
        }
    }

    /**
     * Check the saved API key without creating anything (admin "Test" button).
     *
     * @return array{ok: bool, message: string}
     */
    public static function checkConnection(): array
    {
        $key = (string) config('payments.nowpayments.api_key');
        if ($key === '') {
            return ['ok' => false, 'message' => 'No API key is saved.'];
        }

        $sandbox = (bool) config('payments.nowpayments.sandbox');
        $check = fn (string $base) => Http::timeout(10)->withHeaders(['x-api-key' => $key])->acceptJson()->get($base . 'merchant/coins');

        try {
            $response = $check(self::baseUrl());
            if ($response->successful()) {
                $coins = count((array) $response->json('selectedCurrencies'));
                $mode = $sandbox ? 'Sandbox (test)' : 'Live';

                return ['ok' => true, 'message' => "$mode API key works. $coins coins are switched on in your NOWPayments account."
                    . (filled(config('payments.nowpayments.ipn_secret')) ? '' : ' The IPN secret is still missing.')];
            }

            // A live key in sandbox mode (or the other way round) is the usual mistake.
            $other = $check($sandbox ? 'https://api.nowpayments.io/v1/' : 'https://api-sandbox.nowpayments.io/v1/');
            if ($other->successful()) {
                return ['ok' => false, 'message' => $sandbox
                    ? 'This is a LIVE API key, but Sandbox mode is on. Turn off "Sandbox (test) mode" for real payments, or use a key from your sandbox account.'
                    : 'This is a SANDBOX API key, but Sandbox mode is off. Turn on "Sandbox (test) mode", or use a key from your live account.'];
            }

            return ['ok' => false, 'message' => 'NOWPayments refused the API key (HTTP ' . $response->status() . '). Create a new key in the NOWPayments dashboard and save it again.'];
        } catch (\Throwable $e) {
            return ['ok' => false, 'message' => 'Could not reach NOWPayments: ' . mb_substr($e->getMessage(), 0, 150)];
        }
    }

    /** Ask NOWPayments for the current state of a payment. */
    public static function fetchPayment(string $paymentId): ?array
    {
        if (!preg_match('/^\d{1,30}$/', $paymentId)) {
            return null;
        }

        $response = self::http()->get('payment/' . $paymentId);

        return $response->successful() && is_array($response->json()) ? $response->json() : null;
    }

    /**
     * Asks NOWPayments about an open crypto order, for when its notification is late (the
     * payment page asks every few seconds, a scheduled sweep every few minutes).
     */
    public static function sync(PaymentOrder $order): string
    {
        if (!$order->isCrypto() || !$order->isOpen() || !$order->provider_payment_id || !self::enabled()) {
            return 'skipped';
        }
        if (!Cache::add('np-sync:' . $order->id, true, 15)) {
            return 'asked a moment ago';
        }

        $remote = self::fetchPayment((string) $order->provider_payment_id);

        return $remote ? self::handleNotification($remote, true) : 'no answer';
    }

    /** Check the x-nowpayments-sig header of an IPN request. */
    public static function validSignature(string $rawBody, ?string $signature): bool
    {
        $secret = trim((string) config('payments.nowpayments.ipn_secret'));
        if ($secret === '' || !is_string($signature) || $signature === '') {
            return false;
        }

        $data = json_decode($rawBody, true);
        if (!is_array($data)) {
            return false;
        }

        self::sortKeys($data);
        $expected = hash_hmac('sha512', json_encode($data, JSON_UNESCAPED_SLASHES), $secret);

        return hash_equals($expected, strtolower(trim($signature)));
    }

    private static function sortKeys(array &$data): void
    {
        ksort($data);
        foreach ($data as &$value) {
            if (is_array($value)) {
                self::sortKeys($value);
            }
        }
    }

    /** Map a NOWPayments payment_status to an order status. */
    public static function orderStatus(string $paymentStatus): ?string
    {
        return match ($paymentStatus) {
            'waiting' => PaymentOrder::STATUS_PENDING,
            'confirming', 'confirmed', 'sending' => PaymentOrder::STATUS_CONFIRMING,
            'partially_paid' => PaymentOrder::STATUS_PARTIAL,
            'finished' => PaymentOrder::STATUS_COMPLETED,
            'failed' => PaymentOrder::STATUS_FAILED,
            'expired' => PaymentOrder::STATUS_EXPIRED,
            'refunded' => PaymentOrder::STATUS_REFUNDED,
            default => null,
        };
    }

    /**
     * Apply a verified notification (or $fromApi: NOWPayments' own answer) to its order.
     * Tokens are delivered only when the payment is finished, matches the order's price
     * and currency, and NOWPayments' own API confirms it.
     *
     * @return string what happened, for the log
     */
    public static function handleNotification(array $data, bool $fromApi = false): string
    {
        $order = PaymentOrder::where('public_id', (string) ($data['order_id'] ?? ''))
            ->where('method', PaymentOrder::METHOD_CRYPTO)
            ->first();
        if (!$order) {
            return 'unknown order';
        }

        $status = (string) ($data['payment_status'] ?? '');
        $mapped = self::orderStatus($status);
        if ($mapped === null) {
            return 'unknown status ' . $status;
        }

        $paymentId = (string) ($data['payment_id'] ?? '');
        $priceCents = (int) round(((float) ($data['price_amount'] ?? 0)) * 100);
        $currency = strtolower((string) ($data['price_currency'] ?? ''));

        if ($priceCents !== (int) $order->price_cents || $currency !== $order->currency) {
            $order->forceFill(['provider_payload' => $data, 'staff_note' => 'Amount or currency in the notification did not match the order.'])->save();
            return 'amount mismatch';
        }

        if ($order->credited_at !== null) {
            return 'already delivered';
        }

        // The player switched coins: an older payment that ends without money changes nothing.
        $older = $paymentId !== '' && filled($order->provider_payment_id) && $paymentId !== (string) $order->provider_payment_id;
        if ($older && in_array($mapped, [PaymentOrder::STATUS_PENDING, PaymentOrder::STATUS_EXPIRED, PaymentOrder::STATUS_FAILED], true)) {
            return 'older payment ' . $status;
        }

        $order->forceFill([
            'provider_payment_id' => $paymentId !== '' ? $paymentId : $order->provider_payment_id,
            'provider_status' => $status,
            'pay_currency' => isset($data['pay_currency']) ? mb_substr(strtolower((string) $data['pay_currency']), 0, 20) : $order->pay_currency,
            'actually_paid' => isset($data['actually_paid']) ? mb_substr((string) $data['actually_paid'], 0, 40) : $order->actually_paid,
            'provider_payload' => $data,
        ]);
        if ($older && isset($data['pay_address'])) {
            $order->pay_address = mb_substr((string) $data['pay_address'], 0, 191);
            $order->pay_amount = isset($data['pay_amount']) ? mb_substr((string) $data['pay_amount'], 0, 40) : $order->pay_amount;
        }

        if ($mapped !== PaymentOrder::STATUS_COMPLETED) {
            // money for an order the player cancelled opens it again (and it is delivered once final)
            $reopened = $order->status === PaymentOrder::STATUS_CANCELLED && in_array($mapped, [PaymentOrder::STATUS_CONFIRMING, PaymentOrder::STATUS_PARTIAL], true);
            if ($order->isOpen() || $reopened) {
                $order->status = $mapped;
            }
            $order->save();
            return 'status ' . $status;
        }

        $order->save();

        // Second opinion straight from NOWPayments before anything is delivered.
        $remote = $fromApi ? $data : self::fetchPayment($paymentId);
        if (!$remote
            || ($remote['payment_status'] ?? null) !== self::FINAL_OK
            || (string) ($remote['order_id'] ?? '') !== $order->public_id
            || (int) round(((float) ($remote['price_amount'] ?? 0)) * 100) !== (int) $order->price_cents) {
            $order->forceFill(['status' => PaymentOrder::STATUS_CONFIRMING, 'staff_note' => 'Waiting for NOWPayments to confirm the payment.'])->save();
            return 'not confirmed by api';
        }

        return Fulfillment::complete($order, null, 'NOWPayments ' . $paymentId) ? 'delivered' : 'already delivered';
    }
}
