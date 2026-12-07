<?php

namespace App\Support;

use App\Game\Events\Calendar;
use App\Models\PaymentOrder;
use App\Models\TokenPackage;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Store promotions: sales of a server's event calendar (game_events keys "store_sale.*",
 * params bonus_percent / discount_percent / packages) and the first top-up bonus.
 * quote() is what the store shows and what an order is created with, so a player always
 * gets the deal the page promised. A purchase never gets more than MAX_PERCENT in all
 * (price discount and bonus tokens together), whatever a sale or a setting says.
 */
final class StoreOffers
{
    /** The most a promotion may give a purchase, in percent (the owner's rule). */
    public const MAX_PERCENT = 15;

    /**
     * The best running sale of a server: ['key', 'name', 'bonus', 'discount', 'packages' (ids|null), 'end'] or null.
     * Only the classic server has a calendar so far.
     */
    public static function sale(string $server): ?array
    {
        if ($server !== 'classic') {
            return null;
        }
        $best = null;
        foreach (Calendar::running() as $key => $occ) {
            if (!str_starts_with($key, 'store_sale.')) {
                continue;
            }
            $p = (array) $occ['params'];
            $sale = [
                'key' => $key,
                'name' => (string) ($p['title'] ?? $occ['name']),
                'bonus' => max(0, min(self::MAX_PERCENT, (int) ($p['bonus_percent'] ?? 0))),
                'discount' => max(0, min(self::MAX_PERCENT, (int) ($p['discount_percent'] ?? 0))),
                'packages' => isset($p['packages']) && $p['packages'] !== [] ? array_map('intval', (array) $p['packages']) : null,
                'end' => $occ['end'],
            ];
            if ($best === null || $sale['bonus'] + $sale['discount'] > $best['bonus'] + $best['discount']) {
                $best = $sale;
            }
        }

        return $best;
    }

    /** First top-up bonus (%) while the account has never completed a purchase. */
    public static function firstBonus(?User $user): int
    {
        $percent = max(0, min(self::MAX_PERCENT, (int) config('genjutsu.store.first_bonus_percent', self::MAX_PERCENT)));
        if ($percent === 0 || ($user && PaymentOrder::where('user_id', $user->id)->where('kind', 'store')->where('status', PaymentOrder::STATUS_COMPLETED)->exists())) {
            return 0;
        }

        return $percent;
    }

    /**
     * Price and contents of a package right now:
     * ['price_cents', 'list_price_cents', 'tokens', 'bonus_tokens', 'promotion', 'sale_end'].
     * The sale discount lowers the price; the bigger of the sale bonus and the first top-up
     * bonus adds tokens (packages that give tokens), up to what the discount leaves of MAX_PERCENT.
     */
    public static function quote(TokenPackage $package, ?User $user, string $server): array
    {
        $sale = self::sale($server);
        // the Seasonal Pass's Emblem+ is $5 whatever sale runs (owner, 2026-11-30)
        $inSale = $sale && !str_starts_with((string) $package->code, 'pass.plus.')
            && ($sale['packages'] === null || in_array((int) $package->id, $sale['packages'], true));
        $discount = $inSale ? $sale['discount'] : 0;
        $saleBonus = $inSale ? $sale['bonus'] : 0;
        $first = self::firstBonus($user);
        $bonusPercent = max(0, min(max($saleBonus, $first), self::MAX_PERCENT - $discount));
        $tokens = (int) $package->tokens;
        $bonusTokens = $tokens > 0 ? (int) floor($tokens * $bonusPercent / 100) : 0;
        $price = (int) $package->price_cents;
        $sold = $discount > 0 ? (int) max(1, round($price * (100 - $discount) / 100)) : $price;

        $promotion = [];
        if ($discount > 0) {
            $promotion[] = $sale['name'] . ": -$discount%";
        }
        if ($bonusTokens > 0) {
            $promotion[] = ($inSale && $saleBonus >= $first ? $sale['name'] : 'First top-up') . ": +$bonusPercent% tokens";
        }

        return [
            'price_cents' => $sold,
            'list_price_cents' => $sold !== $price ? $price : null,
            'tokens' => $tokens + $bonusTokens,
            'bonus_tokens' => $bonusTokens,
            'promotion' => $promotion ? implode(' · ', $promotion) : null,
            'sale_end' => $inSale ? $sale['end'] : null,
        ];
    }

    public static function endsText(?CarbonImmutable $end): ?string
    {
        return $end ? 'until ' . $end->subSecond()->format('j M H:i') . ' (server time)' : null;
    }
}
