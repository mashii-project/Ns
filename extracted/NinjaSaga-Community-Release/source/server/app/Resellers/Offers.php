<?php

namespace App\Resellers;

use App\Models\Reseller;
use App\Models\ResellerCode;
use App\Models\TokenPackage;
use App\Models\User;
use Illuminate\Support\Collection;

/**
 * The resellers a buyer sees at the Store checkout (a payment method since 2026-11-22): every
 * listed reseller, those selling in the buyer's country first, then those holding a gift card of
 * the package, then by sales. The buyer contacts one, pays them their way and gets a gift card.
 */
final class Offers
{
    /** @return Collection<int, Reseller> with 'local' (sells in the country) and 'in_stock' (cards of the package) set */
    public static function forPackage(TokenPackage $package, ?string $country, ?User $viewer = null): Collection
    {
        if (!config('resellers.enabled')) {
            return collect();
        }
        $stock = ResellerCode::where('token_package_id', $package->id)->where('status', ResellerCode::STOCK)
            ->selectRaw('reseller_id, count(*) as n')->groupBy('reseller_id')->pluck('n', 'reseller_id');

        return Reseller::listed()->with('user')
            ->when($viewer, fn ($q) => $q->where('user_id', '!=', $viewer->id))
            ->whereNotNull('public_contact')
            ->get()
            ->each(function (Reseller $r) use ($stock, $country) {
                $r->setAttribute('local', $country !== null && in_array($country, (array) $r->countries, true));
                $r->setAttribute('in_stock', (int) ($stock[$r->id] ?? 0) > 0);
            })
            ->sortByDesc(fn (Reseller $r) => sprintf('%d%d%08d', $r->local ? 1 : 0, $r->in_stock ? 1 : 0, (int) $r->sales_count))
            ->values();
    }
}
