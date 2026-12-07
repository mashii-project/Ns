<?php

namespace App\Payments;

use App\Models\Character;
use App\Models\PaymentHealth;
use App\Models\PaymentOrder;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use RuntimeException;

/**
 * Card and wallet payments (PayPal, Apple Pay...): the order goes to the first card gateway
 * that answers (PayGate.to, then Card2Crypto) and the player is sent to the hosted page of
 * the method they picked. A gateway that fails or is slow is skipped without the player
 * noticing. The gateway calls us back when the provider has paid; the order is delivered
 * only for a settled payment of at least the price (less the provider's fees).
 */
final class CardPayments
{
    private const DEFAULT_NOTICE = 'Card and PayPal payments are taking a short break. Please pay with crypto for now; they will be back soon.';

    /** Why the card methods are not offered right now (admin pause, or no gateway answers), or null. */
    public static function notice(): ?string
    {
        if (!CardMethods::enabled()) {
            return null;
        }
        if (config('payments.card.paused') || self::allDown()) {
            return filled(config('payments.card.notice')) ? (string) config('payments.card.notice') : self::DEFAULT_NOTICE;
        }

        return null;
    }

    private static function allDown(): bool
    {
        foreach (CardGateway::ready() as $g) {
            if (!$g->resting() && !PaymentHealth::isDown($g->name)) {
                return false;
            }
        }

        return true;
    }

    /** Why this account cannot pay by card now (the limits against stolen cards), or null. */
    public static function refusal(User $user): ?string
    {
        $level = (int) config('payments.card.min_level', 0);
        if ($level > 0 && (int) Character::where('user_id', $user->id)->max('level') < $level) {
            return "Card payments open once one of your ninjas reaches level $level. Crypto works right away.";
        }

        $limit = (int) config('payments.card.daily_limit', 0);
        if ($limit > 0 && PaymentOrder::where('user_id', $user->id)->where('method', PaymentOrder::METHOD_CARD)
            ->where('created_at', '>=', now()->subDay())
            ->whereNotIn('status', [PaymentOrder::STATUS_FAILED, PaymentOrder::STATUS_EXPIRED])->count() >= $limit) {
            return "You reached the limit of $limit card payments a day. Please try again tomorrow, or pay with crypto.";
        }

        return null;
    }

    /**
     * Sends the order to the first gateway that answers and returns the payment page link.
     *
     * @throws RuntimeException when no gateway answers
     */
    public static function start(PaymentOrder $order, string $email): string
    {
        $method = CardMethods::ALL[(string) $order->pay_method] ?? throw new RuntimeException('Unknown card method.');
        [$amount, $currency] = CardMethods::charge((string) $order->pay_method, (int) $order->price_cents);

        foreach (self::gatewaysFor((string) $order->pay_method) as $g) {
            try {
                $wallet = $g->createWallet(self::callbackUrl($order, $g->name));
            } catch (RuntimeException $e) {
                Log::warning("Card gateway {$g->name} did not answer, trying the next one", ['order' => $order->public_id, 'error' => $e->getMessage()]);
                continue;
            }

            $url = $g->paymentUrl($wallet['address_in'], $amount, $currency, $email, $method['provider']);
            $order->forceFill([
                'provider' => $g->name,
                'provider_ref' => $wallet['polygon_address_in'],
                'invoice_url' => $url,
                'provider_payload' => ['wallet' => $wallet + ['amount' => $amount, 'currency' => $currency]],
            ])->save();

            return $url;
        }

        throw new RuntimeException('No card gateway answered.');
    }

    /** Gateways that offer the method, in order; one that failed a moment ago goes last. @return list<CardGateway> */
    private static function gatewaysFor(string $methodKey): array
    {
        $names = CardMethods::gateways($methodKey);
        $list = array_values(array_filter(CardGateway::ready(), fn (CardGateway $g) => in_array($g->name, $names, true)));
        usort($list, fn (CardGateway $a, CardGateway $b) => (int) $a->resting() <=> (int) $b->resting());

        return $list;
    }

    /**
     * Where the gateway reports the payment: unique per order (the gateway reuses an address
     * for the same link), with a secret token and the player's id for tracing disputes.
     */
    public static function callbackUrl(PaymentOrder $order, string $gateway): string
    {
        return rtrim((string) config('app.url'), '/') . route('payments.card.callback', ['gateway' => $gateway], false) . '?'
            . http_build_query(['order' => $order->public_id, 'uid' => $order->user_id, 't' => self::token($order)], '', '&', PHP_QUERY_RFC3986);
    }

    public static function token(PaymentOrder $order): string
    {
        return substr(hash_hmac('sha256', 'card-callback:' . $order->public_id, (string) config('app.key')), 0, 40);
    }

    /**
     * A gateway's callback: the provider has paid the order's address.
     *
     * @return array{int, string} HTTP status and body; anything but 200 "ok" makes the gateway try again later
     */
    public static function handleCallback(string $gateway, Request $request): array
    {
        $raw = self::rawQuery($request);
        parse_str($raw, $q);

        /** @var PaymentOrder|null $order */
        $order = PaymentOrder::where('public_id', (string) ($q['order'] ?? ''))->where('method', PaymentOrder::METHOD_CARD)->first();
        if (!$order || $order->provider !== $gateway) {
            return [404, 'unknown order'];
        }
        if (!hash_equals(self::token($order), (string) ($q['t'] ?? ''))) {
            return [403, 'invalid token'];
        }

        $wallet = (array) ($order->provider_payload['wallet'] ?? []);
        $signed = null;
        if (filled($request->header('X-PayGate-Signature'))) {
            $signed = PayGateSignature::verify((string) ($wallet['callback'] ?? ''), $raw, (string) $request->header('X-PayGate-Signature'), (string) $request->header('X-PayGate-Key-Id', 'v1'));
            if ($signed === false) {
                return [403, 'invalid signature'];
            }
        }

        $txidIn = strtolower((string) ($q['txid_in'] ?? ''));
        $txidOut = strtolower((string) ($q['txid_out'] ?? ''));
        $value = (string) ($q['value_coin'] ?? '');
        $coin = strtolower((string) ($q['coin'] ?? ''));
        $address = strtolower((string) ($q['address_in'] ?? ''));
        if (!preg_match('/^0x[0-9a-f]{64}$/', $txidIn) || !is_numeric($value)) {
            return [400, 'missing payment data'];
        }
        if ($address !== '' && $address !== (string) $order->provider_ref) {
            return [400, 'address mismatch'];
        }
        if ($order->credited_at !== null || $order->provider_txid === $txidIn) {
            return [200, 'ok'];
        }
        if (PaymentOrder::where('provider_txid', $txidIn)->exists()) {
            Log::warning('Card callback with a transaction of another order', ['order' => $order->public_id, 'txid' => $txidIn]);

            return [200, 'ok'];
        }

        // Not signed, or not paid out yet: the gateway's own status page must confirm it.
        if ($signed !== true || $txidOut === '') {
            $status = CardGateway::get($gateway)->paymentStatus((string) ($wallet['ipn_token'] ?? ''));
            if (!$status || !$status['paid']) {
                // a payment seen for an order the player cancelled opens it again
                if ($order->isOpen() || $order->status === PaymentOrder::STATUS_CANCELLED) {
                    $order->forceFill(['status' => PaymentOrder::STATUS_CONFIRMING])->save();
                }

                return [503, 'not confirmed yet'];
            }
            $value = is_numeric($status['value_coin']) ? $status['value_coin'] : $value;
            $coin = $status['coin'] !== '' ? $status['coin'] : $coin;
            $txidOut = $status['txid_out'] !== '' ? $status['txid_out'] : $txidOut;
        }

        $order->forceFill([
            'provider_txid' => $txidIn,
            'provider_status' => 'paid',
            'pay_currency' => mb_substr($coin, 0, 20),
            'actually_paid' => mb_substr($value, 0, 40),
            'provider_payload' => ['wallet' => $wallet, 'callback' => array_intersect_key($q, array_flip(['value_coin', 'coin', 'txid_in', 'txid_out', 'address_in', 'value_forwarded_coin']))],
        ]);

        // Dollar coins only: anything else needs a person to check its value.
        if (!preg_match('/(^|_)(usdc|usdt)(\.e)?$/', $coin)) {
            $order->forceFill(['status' => PaymentOrder::STATUS_CONFIRMING, 'staff_note' => "Paid in $coin ($value): check the value, then deliver by hand."])->save();

            return [200, 'ok'];
        }

        $expected = $order->price_cents / 100 * CardMethods::usdRate((string) $order->currency);
        $minPercent = (int) config('payments.card.min_paid_percent', 60) - (isset(CardMethods::ALL[(string) $order->pay_method]['currency']) ? 10 : 0);
        if ((float) $value * 100 < $expected * $minPercent) {
            $order->forceFill([
                'status' => PaymentOrder::STATUS_PARTIAL,
                'staff_note' => sprintf('%s USD arrived for a %.2f USD order (under %d%% after fees).', $value, $expected, $minPercent),
            ])->save();

            return [200, 'ok'];
        }

        $order->save();
        Fulfillment::complete($order, null, "$gateway $txidIn");

        return [200, 'ok'];
    }

    /** The query string exactly as it arrived (the signature covers it byte for byte). */
    private static function rawQuery(Request $request): string
    {
        $uri = (string) $request->server('REQUEST_URI', '');
        $uri = substr($uri, 0, strcspn($uri, '#'));
        $mark = strpos($uri, '?');

        return $mark !== false ? substr($uri, $mark + 1) : (string) $request->server('QUERY_STRING', '');
    }
}
