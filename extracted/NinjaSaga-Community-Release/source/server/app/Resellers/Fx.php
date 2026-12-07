<?php

namespace App\Resellers;

use App\Payments\CardGateway;
use App\Payments\CardMethods;
use Illuminate\Support\Facades\Cache;

/**
 * US dollars for one unit of a local currency, for the resellers' lowest prices. The card
 * gateways' live rate is used when they are set up (kept 6 hours), else a rough table.
 */
final class Fx
{
    /** Rough dollar values (2026-11); only a fallback. */
    private const USD = [
        'USD' => 1.0, 'EUR' => 1.08, 'GBP' => 1.27, 'TRY' => 0.024, 'IDR' => 0.000062, 'MYR' => 0.22, 'PHP' => 0.017, 'THB' => 0.029,
        'VND' => 0.000039, 'SGD' => 0.75, 'BRL' => 0.18, 'MXN' => 0.052, 'ARS' => 0.00085, 'CLP' => 0.0011, 'COP' => 0.00024, 'PEN' => 0.27,
        'INR' => 0.012, 'PKR' => 0.0036, 'BDT' => 0.0082, 'LKR' => 0.0034, 'NPR' => 0.0074, 'SAR' => 0.27, 'AED' => 0.27, 'QAR' => 0.27,
        'KWD' => 3.25, 'BHD' => 2.65, 'OMR' => 2.6, 'JOD' => 1.41, 'EGP' => 0.02, 'MAD' => 0.1, 'DZD' => 0.0075, 'TND' => 0.32, 'IQD' => 0.00076,
        'RUB' => 0.011, 'UAH' => 0.024, 'KZT' => 0.002, 'AZN' => 0.59, 'GEL' => 0.37, 'PLN' => 0.25, 'CZK' => 0.043, 'HUF' => 0.0027,
        'RON' => 0.22, 'BGN' => 0.55, 'RSD' => 0.0092, 'CHF' => 1.12, 'SEK' => 0.095, 'NOK' => 0.092, 'DKK' => 0.145, 'CAD' => 0.72,
        'AUD' => 0.65, 'NZD' => 0.59, 'JPY' => 0.0066, 'KRW' => 0.00072, 'CNY' => 0.14, 'HKD' => 0.13, 'TWD' => 0.031, 'ZAR' => 0.055,
        'NGN' => 0.00065, 'KES' => 0.0077, 'GHS' => 0.065,
    ];

    public static function usdPer(string $currency): ?float
    {
        $currency = strtoupper($currency);
        if ($currency === 'USD') {
            return 1.0;
        }
        if (CardGateway::ready() !== [] || Cache::has("card-fx:$currency")) {
            return CardMethods::usdRate($currency);
        }

        return self::USD[$currency] ?? null;
    }

    /** An amount in US dollars as $currency, rounded up to whole cents. Null when the rate is unknown. */
    public static function fromUsd(float $usd, string $currency): ?float
    {
        $rate = self::usdPer($currency);

        return $rate ? ceil($usd / $rate * 100) / 100 : null;
    }
}
