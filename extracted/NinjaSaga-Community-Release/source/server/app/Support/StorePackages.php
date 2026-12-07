<?php

namespace App\Support;

use App\Game\Support\GameData;
use App\Models\TokenPackage;
use App\Models\User;

/**
 * Store packages the game shows on Ninja Sage's own screens: the Chakra Ancestor Package of Chunin
 * Packages (config gjui.store_packages) and the packages of Ninja Sage's package sale (gjui.ns_packages,
 * gamedata ns/packages.json). They are ordinary rows of token_packages found by their code, so the
 * Store sells and delivers them like any package (tokens, Ninja Emblem, bonus items by mail) and
 * staff edit them under Payments -> Store packages. The game's Buy opens the Store's checkout.
 */
final class StorePackages
{
    /** code => [name, description, tokens, emblem, rewards, price_cents, badge, event, sort] */
    public static function definitions(): array
    {
        $out = [];
        foreach ((array) config('gjui.store_packages', []) as $code => $p) {
            $out[$code] = $p + ['event' => null];
        }
        $cfg = (array) config('gjui.ns_packages');
        foreach (self::sale() as $i => $p) {
            $out[self::saleCode($i)] = [
                'name' => (string) $p['name'],
                'description' => (string) ($cfg['title'] ?? 'Packages') . ': ' . implode(', ', array_filter([
                    (int) $p['tokens'] > 0 ? number_format((int) $p['tokens']) . ' tokens' : null,
                    !empty($p['emblem']) ? 'Ninja Emblem' : null,
                    count((array) $p['items']) . ' items',
                ])) . '.',
                'tokens' => (int) $p['tokens'],
                'emblem' => !empty($p['emblem']),
                'rewards' => array_values((array) $p['items']),
                'price_cents' => (int) (($cfg['prices'] ?? [])[$i] ?? 0),
                'badge' => 'Limited',
                'event' => (string) ($cfg['event'] ?? '') ?: null,
                'sort' => 40 + $i,
            ];
        }

        return $out;
    }

    /** The packages of the package sale's set (ns/packages.json). */
    public static function sale(): array
    {
        static $all = null;
        if ($all === null) {
            $file = GameData::dir() . '/ns/packages.json';
            $all = is_file($file) ? (array) json_decode((string) file_get_contents($file), true) : [];
        }

        return array_values((array) ($all[(string) config('gjui.ns_packages.set')] ?? []));
    }

    public static function saleCode(int $i): string
    {
        return 'ns.' . config('gjui.ns_packages.set') . '.' . ($i + 1);
    }

    /** Adds the packages that have no row yet; rows that exist stay as staff edited them. */
    public static function sync(): int
    {
        $added = 0;
        foreach (self::definitions() as $code => $p) {
            if ((int) $p['price_cents'] <= 0 || TokenPackage::where('code', $code)->exists()) {
                continue;
            }
            TokenPackage::create([
                'server' => 'classic', 'code' => $code, 'event' => $p['event'],
                'name' => mb_substr((string) $p['name'], 0, 80), 'description' => mb_substr((string) ($p['description'] ?? ''), 0, 200),
                'tokens' => (int) $p['tokens'], 'grants_emblem' => (bool) $p['emblem'], 'bonus_rewards' => array_values((array) $p['rewards']),
                'price_cents' => (int) $p['price_cents'], 'badge' => $p['badge'] ?? null, 'is_active' => true, 'sort' => (int) ($p['sort'] ?? 0),
            ]);
            $added++;
        }

        return $added;
    }

    /**
     * A package as a game screen shows it, or null when it is not on sale now:
     * ['id', 'name', 'price' (with the running sale), 'tokens', 'emblem', 'rewards', 'url'].
     */
    public static function forGame(string $code, ?User $user): ?array
    {
        $package = TokenPackage::where('code', $code)->first();
        if (!$package || !$package->onSale() || !in_array($package->server, ['all', 'classic'], true)) {
            return null;
        }
        $quote = StoreOffers::quote($package, $user, 'classic');

        return [
            'id' => (int) $package->id,
            'name' => (string) $package->name,
            'price' => self::price((int) $quote['price_cents']),
            'tokens' => (int) $quote['tokens'],
            'emblem' => (bool) $package->grants_emblem,
            'rewards' => array_values((array) $package->bonus_rewards),
            'url' => '/store/buy/' . $package->id,
        ];
    }

    /** "$2.50" (or "2.50 EUR" in another currency) */
    public static function price(int $cents): string
    {
        $currency = strtoupper((string) config('payments.currency', 'usd'));

        return $currency === 'USD' ? '$' . TokenPackage::money($cents) : TokenPackage::money($cents) . ' ' . $currency;
    }
}
