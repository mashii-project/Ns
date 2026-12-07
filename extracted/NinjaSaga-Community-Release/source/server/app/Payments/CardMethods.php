<?php

namespace App\Payments;

use Illuminate\Support\Facades\Cache;

/**
 * The card and wallet methods players pick at checkout, each with its own logo
 * (public/img/pay/<key>.svg). Each is a provider of the card gateways, or ('card') the
 * gateway's own page that offers the best card providers for the player's country.
 * A method shows only where it works: in its countries, for prices from its minimum,
 * and while a gateway offers it. Players never see the gateways' names.
 */
final class CardMethods
{
    private const EEA = ['AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', 'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', 'SI', 'ES', 'SE', 'IS', 'LI', 'NO'];

    /**
     * key => label, provider id at the gateways (null: the gateway's page with every card
     * provider), countries (only there) or not_in (everywhere but there), currency the
     * provider charges in (USD when not set), minimum when no gateway can be asked.
     */
    public const ALL = [
        'card'      => ['label' => 'Credit or Debit Card', 'provider' => null, 'min' => [2, 'USD']],
        'paypal'    => ['label' => 'PayPal', 'provider' => 'paypal', 'countries' => ['US'], 'min' => [5, 'USD']],
        'applepay'  => ['label' => 'Apple Pay', 'provider' => 'applepay', 'min' => [10, 'USD']],
        'googlepay' => ['label' => 'Google Pay', 'provider' => 'googlepay', 'min' => [10, 'USD']],
        'revolut'   => ['label' => 'Revolut', 'provider' => 'revolut', 'countries' => [...self::EEA, 'GB'], 'min' => [6, 'EUR']],
        'cashapp'   => ['label' => 'Cash App', 'provider' => 'cashapp', 'countries' => ['US'], 'min' => [2, 'USD']],
        'venmo'     => ['label' => 'Venmo', 'provider' => 'venmo', 'countries' => ['US'], 'min' => [2, 'USD']],
        'ideal'     => ['label' => 'iDEAL', 'provider' => 'ideal', 'countries' => ['NL'], 'min' => [46, 'EUR']],
        'klarna'    => ['label' => 'Klarna', 'provider' => 'klarna', 'countries' => ['SE'], 'min' => [125, 'SEK']],
        'upi'       => ['label' => 'UPI', 'provider' => 'upi', 'countries' => ['IN'], 'currency' => 'INR', 'min' => [1600, 'INR']],
        'interac'   => ['label' => 'Interac', 'provider' => 'interac', 'countries' => ['CA'], 'currency' => 'CAD', 'min' => [100, 'CAD']],
        'binance'   => ['label' => 'Binance', 'provider' => 'binance', 'not_in' => ['US'], 'min' => [15, 'USD']],
        'coinbase'  => ['label' => 'Coinbase', 'provider' => 'coinbase', 'min' => [2, 'USD']],
        'robinhood' => ['label' => 'Robinhood', 'provider' => 'robinhood', 'countries' => ['US'], 'min' => [5, 'USD']],
    ];

    /** Rough dollar values, for minimums while no gateway can convert. */
    private const USD_RATES = ['EUR' => 1.08, 'GBP' => 1.27, 'SEK' => 0.095, 'INR' => 0.012, 'CAD' => 0.72];

    public static function label(string $key): ?string
    {
        return self::ALL[$key]['label'] ?? null;
    }

    /** Card payments are switched on and a gateway has a payout wallet. */
    public static function enabled(): bool
    {
        return (bool) config('payments.card.enabled') && CardGateway::ready() !== [];
    }

    /**
     * What the checkout offers for a price (USD cents) in the player's country (null: unknown,
     * then only methods that work everywhere), in display order:
     * key => [label, min_cents, ok (the price reaches the minimum), gateways (names, in order)].
     *
     * @return array<string, array{label: string, min_cents: int, ok: bool, gateways: list<string>}>
     */
    public static function forCheckout(int $priceCents, ?string $country): array
    {
        $off = (array) config('payments.card.disabled_methods', []);
        $gateways = CardGateway::ready();
        $out = [];

        foreach (self::ALL as $key => $m) {
            if (in_array($key, $off, true) || !self::servesCountry($m, $country)) {
                continue;
            }

            [$at, $min] = self::offers($gateways, $m['provider']);
            if ($at === []) {
                continue;
            }

            [$amount, $currency] = $min ?? $m['min'];
            $minCents = (int) ceil($amount * self::usdRate($currency) * 100);
            $out[$key] = ['label' => $m['label'], 'min_cents' => $minCents, 'ok' => $priceCents >= $minCents, 'gateways' => $at];
        }

        return $out;
    }

    /** Names of the ready gateways that offer a method, in the order they are tried. @return list<string> */
    public static function gateways(string $key): array
    {
        return isset(self::ALL[$key]) ? self::offers(CardGateway::ready(), self::ALL[$key]['provider'])[0] : [];
    }

    /**
     * @param list<CardGateway> $gateways
     * @return array{list<string>, ?array} gateway names offering the provider, and the first one's minimum
     */
    private static function offers(array $gateways, ?string $provider): array
    {
        $at = [];
        $min = null;
        foreach ($gateways as $g) {
            $offer = self::offer($g, $provider);
            if ($offer === false) {
                continue;
            }
            $at[] = $g->name;
            $min ??= $offer;   // the first gateway's minimum: it is tried first
        }

        return [$at, $min];
    }

    /**
     * Whether the gateway offers a provider: false when not, else its minimum [amount, currency]
     * or null when the gateway's list is unknown (then it is tried anyway).
     */
    private static function offer(CardGateway $g, ?string $provider): array|false|null
    {
        if ($provider === null) {
            return null;   // the gateway's own page picks a card provider for the amount
        }
        $list = $g->providers();
        if ($list === null) {
            return null;
        }
        $p = $list[$provider] ?? null;
        if ($p === null || $p['status'] !== 'active') {
            return false;   // "if it is not active you should avoid using this provider"
        }

        return $p['min'] !== null ? [$p['min'], $p['currency']] : null;
    }

    private static function servesCountry(array $m, ?string $country): bool
    {
        if (isset($m['countries'])) {
            return $country !== null && in_array($country, $m['countries'], true);
        }

        return $country === null || !in_array($country, $m['not_in'] ?? [], true);
    }

    /** US dollars for one unit of a currency: the gateways' rate (kept 6 hours), else a rough value. */
    public static function usdRate(string $currency): float
    {
        $currency = strtoupper($currency);
        if ($currency === 'USD') {
            return 1.0;
        }

        $cached = Cache::get("card-fx:$currency");
        if (is_float($cached) || is_int($cached)) {
            return (float) $cached;
        }

        foreach (CardGateway::ready() as $g) {
            if (!$g->resting() && ($rate = $g->usdRate($currency)) !== null) {
                Cache::put("card-fx:$currency", $rate, 6 * 3600);

                return $rate;
            }
        }

        return self::USD_RATES[$currency] ?? 1.0;
    }

    /** The amount and currency a method is charged in, for a price in USD cents. @return array{string, string} */
    public static function charge(string $key, int $priceCents): array
    {
        $currency = self::ALL[$key]['currency'] ?? 'USD';
        $usd = $priceCents / 100;
        $amount = $currency === 'USD' ? $usd : ceil($usd / self::usdRate($currency) * 100) / 100;

        return [number_format($amount, 2, '.', ''), $currency];
    }
}
