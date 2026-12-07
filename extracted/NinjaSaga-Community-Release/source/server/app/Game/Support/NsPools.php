<?php

namespace App\Game\Support;

/**
 * Item pools for the automatic offers (Special Deals, Daily Gacha, Giveaways): the items ported
 * from Ninja Sage (gamedata/ns/*.json), without season / clan / crew / leaderboard rewards, which
 * stay rewards. pick() walks a pool with a period-based stride, so the same period gives the same
 * item on every server process and an item comes back only after the whole pool went round.
 */
final class NsPools
{
    /** Names of season, clan, crew and leaderboard rewards (never sold or raffled). */
    public const REWARD_ONLY = '/^(S\d+|Spirit of S\d+|Advance of S\d+)\b|\b(clan|shadow war|crew|leaderboard|runner up|champion|participant|tester)\b/i';

    /** Staff and test entries of Ninja Sage (never sold or raffled). */
    public const NOT_FOR_SALE = '/\b(tester|testing|dev|developer|admin|debug|gm)\b|\bno description\b/i';

    private static array $cache = [];

    /** id => entry of a ported set (body_sets_boy, hairs, weapons, back_items, accessories, skills). */
    public static function ported(string $set): array
    {
        if (!isset(self::$cache[$set])) {
            $file = GameData::dir() . "/ns/$set.json";
            $ids = is_file($file) ? array_keys((array) json_decode((string) file_get_contents($file), true)) : [];
            self::$cache[$set] = array_filter(array_intersect_key(GameData::get($set), array_flip($ids)),
                fn ($x) => !preg_match(self::REWARD_ONLY, (string) ($x['name'] ?? ''))
                    && (int) ($x['level'] ?? 1) < GameData::NEVER && !preg_match(self::NOT_FOR_SALE, (string) ($x['name'] ?? '') . ' ' . (string) ($x['description'] ?? '')));
        }

        return self::$cache[$set];
    }

    public static function pick(array $pool, int $period, int $salt): ?array
    {
        if (!$pool) {
            return null;
        }
        $pool = array_values($pool);

        return $pool[(($period * 7919) + $salt * 104729) % count($pool)];
    }

    /** $n different entries of a pool for one period. */
    public static function pickMany(array $pool, int $period, int $salt, int $n): array
    {
        $out = [];
        $pool = array_values($pool);
        for ($i = 0; $i < $n && $pool; $i++) {
            $x = self::pick($pool, $period, $salt + $i);
            $out[] = $x;
            array_splice($pool, array_search($x, $pool, true), 1);
        }

        return $out;
    }

    /**
     * Reward ids for a prize word: costume (with its hair), hair, weapon, back, accessory, skill,
     * pet — an item ported from Ninja Sage, picked by seed (names matching $theme first); any other
     * word is a reward id already.
     */
    public static function prize(string $word, int $seed, int $salt, string $theme = ''): array
    {
        $sets = ['costume' => 'body_sets_boy', 'hair' => 'hairs', 'weapon' => 'weapons', 'back' => 'back_items',
            'accessory' => 'accessories', 'skill' => 'skills', 'pet' => 'pets'];
        if (!isset($sets[$word])) {
            return [$word];
        }
        $pool = self::ported($sets[$word]);
        if ($word === 'hair') {
            $pool = array_filter($pool, fn ($x) => (int) ($x['gender'] ?? 0) === 0);
        }
        if ($word === 'costume') {
            $pool = array_filter($pool, fn ($x) => (int) ($x['level'] ?? 1) <= 80);
        }
        $themed = $theme !== '' ? array_filter($pool, fn ($x) => preg_match($theme, (string) $x['name'])) : [];
        $x = self::pick($themed ?: $pool, $seed % 100000, $salt);
        if (!$x) {
            return ['token20'];
        }
        if ($word === 'pet') {
            return ['pet' . $x['id']];
        }
        if ($word === 'costume' && ($hair = self::matchingHair($x))) {
            return [(string) $x['id'], (string) $hair['id']];
        }

        return [(string) $x['id']];
    }

    /** "Ars Archmage Costume" / "Ars Archmage Hairstyle" -> "ars archmage" */
    public static function baseName(string $name): string
    {
        return trim(preg_replace('/\s+/', ' ', preg_replace('/\b(costume|clothing|set|suit|outfit|armor|hairstyle|hair|special)\b/i', '', strtolower($name))));
    }

    /** Words that say nothing about a theme ("Black Robe" and "Black Fang" are not one set). */
    private const THEME_STOP = '/\b(costume|clothing|sets?|suit|outfit|armou?r|hairstyle|hair|special|limited|the|of|and|a|robe|uniform|attire|style|event)\b/';
    private const PLAIN = ['black', 'white', 'red', 'blue', 'light', 'dark', 'golden', 'gold', 'pink', 'green', 'purple',
        'yellow', 'silver', 'war', 'new', 'ninja', 'grey', 'gray', 'brown', 'orange', 'classic', 'royal', 'elite', 'battle'];

    private static function themeWords(string $name): array
    {
        return preg_split('/\s+/', trim(preg_replace('/[^a-z0-9 ]/', ' ', preg_replace(self::THEME_STOP, ' ', strtolower($name)))), -1, PREG_SPLIT_NO_EMPTY);
    }

    /**
     * Themed packages (Ninja Sage "Exotic Package"): a costume with the hairstyle, weapon, back item
     * and accessory of the same theme ("Shark Costume", "Shark Hoodie", "Shark Trident", "Shark
     * Tail"), at most 4 pieces, at least 3. [['title' => 'Shark', 'items' => [ids], 'level' => n], ...]
     */
    public static function themedPackages(): array
    {
        if (isset(self::$cache['_themes'])) {
            return self::$cache['_themes'];
        }
        $byTheme = [];
        foreach (array_filter(self::ported('body_sets_boy'), fn ($x) => (int) ($x['level'] ?? 1) <= 80) as $set) {
            $words = self::themeWords((string) $set['name']);
            $theme = implode(' ', array_slice($words, 0, 2));
            if ($theme === '' || isset($byTheme[$theme]) || (count($words) === 1 && in_array($words[0], self::PLAIN, true))) {
                continue;
            }
            $n = count(explode(' ', $theme));
            $find = function (array $pool, bool $boy = false) use ($theme, $n) {
                foreach ($pool as $x) {
                    if ((!$boy || (int) ($x['gender'] ?? 0) === 0) && implode(' ', array_slice(self::themeWords((string) $x['name']), 0, $n)) === $theme) {
                        return $x;
                    }
                }

                return null;
            };
            $items = [$set];
            foreach ([[self::ported('hairs'), true], [self::ported('weapons'), false], [self::ported('back_items'), false], [self::ported('accessories'), false]] as [$pool, $boy]) {
                if (count($items) < 4 && ($x = $find($pool, $boy))) {
                    $items[] = $x;
                }
            }
            if (count($items) >= 3) {
                $byTheme[$theme] = [
                    'title' => ucwords($theme),
                    'items' => array_map(fn ($x) => (string) $x['id'], $items),
                    'level' => max(array_map(fn ($x) => (int) ($x['level'] ?? 1), $items)),
                ];
            }
        }

        return self::$cache['_themes'] = array_values($byTheme);
    }

    /** The boy hairstyle named like a costume (each character gets its own gender's version). */
    public static function matchingHair(array $set): ?array
    {
        $base = self::baseName((string) $set['name']);

        return collect(self::ported('hairs'))->first(fn ($h) => (int) ($h['gender'] ?? 0) === 0 && self::baseName((string) $h['name']) === $base);
    }
}
