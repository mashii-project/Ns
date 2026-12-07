<?php

namespace App\Payments;

use App\Models\PaymentHealth;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use InvalidArgumentException;
use RuntimeException;

/**
 * One card gateway: PayGate.to or Card2Crypto (the same API on another host). It makes a
 * receiving address for an order, builds the link of the hosted payment page, lists its
 * providers (PayPal, Apple Pay...) and answers payment status questions. No account is
 * needed: payouts go in USDC (Polygon) to the wallet set in the admin panel.
 *
 * Every call is timed and kept for the health screen; a gateway that fails rests for a
 * minute, so checkout goes straight to the next one.
 */
final class CardGateway
{
    /** In the order they are tried. */
    public const NAMES = ['paygate', 'card2crypto'];

    /** The USDC token contract on Polygon: never a payout wallet. */
    private const USDC_CONTRACT = '0x3c499c542cef5e3811e1192ce70d8cc03d5c3359';

    private function __construct(public readonly string $name)
    {
    }

    public static function get(string $name): self
    {
        if (!in_array($name, self::NAMES, true)) {
            throw new InvalidArgumentException("Unknown card gateway $name.");
        }

        return new self($name);
    }

    /** Gateways switched on with a payout wallet, in the order they are tried. @return list<self> */
    public static function ready(): array
    {
        return array_values(array_filter(array_map(fn (string $n) => new self($n), self::NAMES), fn (self $g) => $g->isReady()));
    }

    public static function validWallet(?string $wallet): bool
    {
        $wallet = trim((string) $wallet);

        return (bool) preg_match('/^0x[0-9a-fA-F]{40}$/', $wallet) && strtolower($wallet) !== self::USDC_CONTRACT;
    }

    private function config(string $key, mixed $default = null): mixed
    {
        return config("payments.gateways.{$this->name}.$key", $default);
    }

    public function label(): string
    {
        return (string) $this->config('label', $this->name);
    }

    public function isReady(): bool
    {
        return (bool) $this->config('enabled') && self::validWallet($this->config('wallet'));
    }

    /** Failed within the last minute: tried only after the others. */
    public function resting(): bool
    {
        return Cache::has("card-gateway:rest:{$this->name}");
    }

    /**
     * A receiving address for one order. $callbackUrl gets the payment details when the
     * provider has paid; it must be unique per order (the gateway reuses an address otherwise).
     *
     * @return array{address_in: string, polygon_address_in: string, ipn_token: string, callback: string}
     */
    public function createWallet(string $callbackUrl): array
    {
        $data = $this->call('api', 'control/wallet.php?address=' . rawurlencode(trim((string) $this->config('wallet')))
            . '&callback=' . rawurlencode($callbackUrl), 'wallet',
            fn (array $d) => is_string($d['address_in'] ?? null) && $d['address_in'] !== '' && is_string($d['polygon_address_in'] ?? null));

        return [
            'address_in' => $data['address_in'],
            'polygon_address_in' => strtolower($data['polygon_address_in']),
            'ipn_token' => (string) ($data['ipn_token'] ?? ''),
            'callback' => $callbackUrl,
        ];
    }

    /**
     * The hosted payment page: one provider's page, or with $provider null the gateway's own
     * page that offers every card provider of the player's country. Players are sent there
     * (never in a frame).
     */
    public function paymentUrl(string $addressIn, string $amount, string $currency, string $email, ?string $provider): string
    {
        $query = 'address=' . self::keepEncoded($addressIn) . '&amount=' . rawurlencode($amount)
            . ($provider !== null ? '&provider=' . rawurlencode($provider) : '')
            . '&email=' . rawurlencode($email) . '&currency=' . rawurlencode(strtoupper($currency));

        return rtrim((string) $this->config('checkout'), '/') . '/' . ($provider === null ? 'pay.php' : 'process-payment.php') . '?' . $query;
    }

    /**
     * The gateway's providers: id => [name, status, min, currency], from its live list (kept
     * 15 minutes, the last good list while the gateway does not answer). Null when unknown.
     *
     * @return array<string, array{name: string, status: string, min: ?float, currency: string}>|null
     */
    public function providers(bool $fresh = false): ?array
    {
        $key = "card-gateway:providers:{$this->name}";
        if (!$fresh) {
            $cached = Cache::get($key) ?? Cache::get("$key:last");
            if (is_array($cached) || $this->resting()) {
                return is_array($cached) ? $cached : null;
            }
        }

        try {
            // With the trailing slash: without it the gateway redirects to plain http.
            $data = $this->call('api', 'control/provider-status/', 'provider list', fn (array $d) => is_array($d['providers'] ?? null));
        } catch (RuntimeException) {
            $last = Cache::get("$key:last");

            return is_array($last) ? $last : null;
        }

        $list = [];
        foreach ($data['providers'] as $p) {
            if (is_array($p) && is_string($p['id'] ?? null) && preg_match('/^[a-z0-9_-]{2,30}$/', $p['id'])) {
                $list[$p['id']] = [
                    'name' => mb_substr((string) ($p['provider_name'] ?? $p['id']), 0, 60),
                    'status' => strtolower((string) ($p['status'] ?? '')),
                    'min' => is_numeric($p['minimum_amount'] ?? null) ? (float) $p['minimum_amount'] : null,
                    'currency' => strtoupper((string) ($p['minimum_currency'] ?? 'USD')),
                ];
            }
        }
        Cache::put($key, $list, 900);
        Cache::put("$key:last", $list, 7 * 86400);

        return $list;
    }

    /**
     * Whether the gateway reports the order's payment as paid. For callbacks that are not
     * signed; the gateway asks to use it sparingly. Null when it cannot say.
     *
     * @return array{paid: bool, value_coin: string, txid_out: string, coin: string}|null
     */
    public function paymentStatus(string $ipnToken): ?array
    {
        if ($ipnToken === '') {
            return null;
        }

        try {
            $d = $this->call('status', 'control/payment-status.php?ipn_token=' . self::keepEncoded($ipnToken), 'payment status',
                fn (array $d) => is_string($d['status'] ?? null));
        } catch (RuntimeException) {
            return null;
        }

        return [
            'paid' => strtolower($d['status']) === 'paid',
            'value_coin' => (string) ($d['value_coin'] ?? ''),
            'txid_out' => strtolower((string) ($d['txid_out'] ?? '')),
            'coin' => strtolower((string) ($d['coin'] ?? '')),
        ];
    }

    /** US dollars for one unit of $currency (EUR, INR, CAD...), straight from the gateway. */
    public function usdRate(string $currency): ?float
    {
        $currency = strtoupper($currency);
        if ($currency === 'USD') {
            return 1.0;
        }
        if (!preg_match('/^[A-Z]{3}$/', $currency)) {
            return null;
        }

        try {
            $d = $this->call('api', "control/convert.php?from=$currency&value=1000", 'convert', fn (array $d) => is_numeric($d['value_coin'] ?? null));
        } catch (RuntimeException) {
            return null;
        }
        $rate = (float) $d['value_coin'] / 1000;

        return $rate > 0 ? $rate : null;
    }

    private function http(): PendingRequest
    {
        $timeout = max(2, (int) config('payments.card.timeout', 5));

        return Http::acceptJson()->connectTimeout($timeout)->timeout($timeout)
            ->withOptions(['allow_redirects' => ['max' => 3, 'protocols' => ['https']]]);
    }

    /**
     * GET one of the gateway's hosts ($base: api | status), timed and kept for the health screen.
     *
     * @param callable(array): bool $valid what a good answer looks like
     * @throws RuntimeException when the gateway fails, is slow or answers something else
     */
    private function call(string $base, string $pathAndQuery, string $what, callable $valid): array
    {
        $started = microtime(true);
        try {
            $response = $this->http()->get(rtrim((string) $this->config($base), '/') . '/' . $pathAndQuery);
            $json = $response->json();
            if (!$response->successful() || !is_array($json) || !$valid($json)) {
                throw new RuntimeException("$what: unexpected answer (HTTP {$response->status()})");
            }
        } catch (\Throwable $e) {
            $this->record(false, $started, $e instanceof RuntimeException ? $e->getMessage() : "$what: " . $e->getMessage());
            throw $e instanceof RuntimeException ? $e : new RuntimeException("$what: " . $e->getMessage(), 0, $e);
        }
        $this->record(true, $started, null);

        return $json;
    }

    private function record(bool $ok, float $started, ?string $message): void
    {
        PaymentHealth::note($this->name, $ok, (int) round((microtime(true) - $started) * 1000), $message);
        $ok ? Cache::forget("card-gateway:rest:{$this->name}") : Cache::put("card-gateway:rest:{$this->name}", true, 60);
    }

    /** address_in and ipn_token come already percent-encoded: passed on as they are, never as extra parameters. */
    private static function keepEncoded(string $value): string
    {
        return preg_match('/^(?:[A-Za-z0-9._~-]|%[0-9A-Fa-f]{2})+$/', $value) ? $value : rawurlencode($value);
    }
}
