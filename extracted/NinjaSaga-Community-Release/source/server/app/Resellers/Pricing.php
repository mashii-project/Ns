<?php

namespace App\Resellers;

use App\Models\TokenPackage;
use App\Support\StoreOffers;

/**
 * Resellers set their own local prices, but never below a share of the Store price (map_percent,
 * a little lower while a Store sale runs), so the Store is never undercut.
 */
final class Pricing
{
    public static function floorPercent(): int
    {
        return (int) (StoreOffers::sale('classic')
            ? config('resellers.event_map_percent', 85)
            : config('resellers.map_percent', 90));
    }

    /** Lowest price of a package in a currency; null when the currency's value is unknown. */
    public static function floor(TokenPackage $package, string $currency): ?float
    {
        return Fx::fromUsd($package->price_cents / 100 * self::floorPercent() / 100, $currency);
    }

    /** The price in US dollars (for staff and listings), or null. */
    public static function inUsd(float $amount, string $currency): ?float
    {
        $rate = Fx::usdPer($currency);

        return $rate ? round($amount * $rate, 2) : null;
    }
}
