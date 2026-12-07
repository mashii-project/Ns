<?php

namespace App\Game\Support;

use RuntimeException;

/**
 * Read-only game data extracted from the client (tools/gamedata/extract.mjs):
 * weapons, skills, items, pets, missions... The server uses exactly the numbers
 * the client shows (prices, levels, rewards).
 *
 * The JSON files are compiled once to PHP arrays (storage/app/gamedata/php) so
 * OPcache keeps them in memory between requests. Items ported from Ninja Sage
 * (tools/ninjasage/port_items.py, gamedata/ns/<set>.json) are merged in; the
 * client build puts the same entries into the client data.
 */
final class GameData
{
    public const FILES = [
        'weapons', 'skills', 'body_sets_boy', 'body_sets_girl', 'items', 'back_items', 'accessories',
        'hairs', 'bloodlines', 'bloodline_skills', 'senjutsu', 'senjutsu_skills', 'enemies', 'wallfeed',
        'pets', 'gear_sets', 'missions', 'enemy_list', 'achievements', 'hair_lists', 'pet_skills', 'npcs',
    ];

    /** @var array<string, array> */
    private static array $loaded = [];

    public static function dir(): string
    {
        return storage_path('app/gamedata');
    }

    public static function get(string $name): array
    {
        if (isset(self::$loaded[$name])) {
            return self::$loaded[$name];
        }
        if (!in_array($name, self::FILES, true)) {
            throw new RuntimeException("Unknown game data set '$name'");
        }

        $php = self::dir() . "/php/$name.php";
        // this file too: a change of compile()/balance() rebuilds the cached sets
        $sources = [self::dir() . "/$name.json", self::dir() . "/ns/$name.json", __FILE__];
        $stale = !is_file($php);
        foreach ($sources as $src) {
            $stale = $stale || (is_file($src) && filemtime($src) > filemtime($php));
        }
        if ($stale) {
            self::compile($name);
        }

        return self::$loaded[$name] = require $php;
    }

    public static function compile(string $name): void
    {
        $json = self::dir() . "/$name.json";
        if (!is_file($json)) {
            throw new RuntimeException("Game data file missing: $json (run tools/gamedata/extract.mjs)");
        }
        $data = json_decode(file_get_contents($json), true, 512, JSON_THROW_ON_ERROR);
        $ported = self::dir() . "/ns/$name.json";
        if (is_file($ported)) {
            $ns = json_decode(file_get_contents($ported), true, 512, JSON_THROW_ON_ERROR);
            $data += in_array($name, ['weapons', 'skills'], true) ? self::balance($data, $ns) : $ns;
        }
        if (in_array($name, self::GEAR_SETS, true)) {
            $data = self::block($name, $data);
        }
        @mkdir(self::dir() . '/php', 0775, true);
        $tmp = self::dir() . "/php/$name.php." . getmypid();
        file_put_contents($tmp, "<?php\n\nreturn " . var_export($data, true) . ";\n");
        rename($tmp, self::dir() . "/php/$name.php");
    }

    /** Level that marks a ported entry too strong for any ninja (never sold, raffled or equipped). */
    public const NEVER = 999;

    /**
     * Staff, test and developer gear ("category:id" of character_items; pets by pet id): never given,
     * sold, raffled, equipped or shown. block() finds most of them by their data; this list names
     * them all, so they stay blocked even when the data is ported again.
     */
    public const STAFF_ONLY = [
        // 3.3's own GM gear
        'weapon:1765', 'weapon:9999', 'weapon:9999998', 'weapon:9999999', 'back:999', 'back:9998', 'back:9999',
        // Ninja Sage: Dev's Weapon, the tester jutsu and the developers' own pet
        'weapon:21765', 'skill:20994', 'pet:20012',
        // Ninja Sage: Kinjutsu: Heavenly Punishment (kills every enemy outright, never released there)
        'skill:22219',
        // Ninja Sage: unreleased kinjutsu with placeholder data (no CP, no cooldown, "Not Available")
        'skill:20401', 'skill:27038', 'skill:27039',
        // Ninja Sage: gear made for its developers only (Dekasaurus, Fadli Serenity)
        'weapon:21685', 'weapon:22202', 'back:20504', 'back:20574', 'set:22536', 'set:22537', 'set:22700', 'set:22701',
        'hair:20660', 'hair:20661', 'hair:20712', 'hair:20713',
    ];

    /** Data sets of gear a ninja can own (block() runs over them). */
    public const GEAR_SETS = ['weapons', 'skills', 'back_items', 'accessories', 'body_sets_boy', 'body_sets_girl', 'hairs', 'pets'];

    private const SET_CATEGORY = [
        'weapons' => 'weapon', 'skills' => 'skill', 'back_items' => 'back', 'accessories' => 'accessory',
        'body_sets_boy' => 'set', 'body_sets_girl' => 'set', 'hairs' => 'hair', 'pets' => 'pet',
    ];

    /**
     * Staff and test entries of a set get gj_blocked (and gear the level NEVER, so no shop, prize or
     * equip check lets them through): the STAFF_ONLY list, ported entries that kill an enemy
     * outright whatever its HP (Ninja Sage's instant kill, not the "below N% HP" kind), GM, Dev's,
     * developer and tester names, and descriptions that say the entry is a developer's own, a tester
     * jutsu or not available.
     */
    private static function block(string $name, array $data): array
    {
        $category = self::SET_CATEGORY[$name];
        foreach ($data as $id => $x) {
            if (!is_array($x) || !self::isStaff($category, (string) $id, $x)) {
                continue;
            }
            $data[$id]['gj_blocked'] = true;
            if ($category !== 'pet') {
                $data[$id]['level'] = self::NEVER;
            }
        }

        return $data;
    }

    private static function isStaff(string $category, string $id, array $x): bool
    {
        $num = (int) preg_replace('/\D/', '', $id);
        $name = (string) ($x['name'] ?? '');
        $description = trim((string) ($x['description'] ?? ''));

        return in_array("$category:$num", self::STAFF_ONLY, true)
            || ($num >= 20000 && preg_match('/"(ns_)?instant_kill"/', json_encode($x)) === 1)
            || preg_match('/^(gm|dev\'?s?)\b|\b(developer|tester)\b/i', $name) === 1
            || preg_match('/\bexclusively (just )?for\b|\btester skill\b|\bfrom dev\b|^(\(kinjutsu\)\s*)?not available\.?$/i', $description) === 1;
    }

    /** True when no ninja may have this gear (category of character_items, or "pet"). */
    public static function blocked(string $category, int $id): bool
    {
        if (in_array("$category:$id", self::STAFF_ONLY, true)) {
            return true;
        }
        $x = match ($category) {
            'weapon' => self::weapon("wpn$id"),
            'skill' => self::skill("skill$id"),
            'back' => self::backItem("back$id"),
            'accessory' => self::accessory("acsy$id"),
            'hair' => self::hair("hair$id"),
            'set' => self::bodySet("set$id", 0) ?? self::bodySet("set$id", 1),
            'pet' => self::pet("pet$id"),
            default => null,
        };

        return !empty($x['gj_blocked']);
    }

    /** Lowest level of a ported kinjutsu. */
    public const KINJUTSU_LEVEL = 30;

    /**
     * Ninja Sage weapons and jutsu hit far harder than 3.3 gear of the same level (a level 1
     * Ninja Sage sword deals what a 3.3 sword of level 66 deals). A ported entry's level becomes
     * the level at which 3.3's own shop gear first reaches its damage, so shops, prizes and the
     * equip check follow 3.3's balance. Entries above every 3.3 level get NEVER. The original
     * level stays in 'ns_level'.
     */
    private static function balance(array $native, array $ported): array
    {
        $best = [];
        foreach ($native as $id => $x) {
            if (!empty($x['vendor']) && !isset($ported[$id])) {
                $l = max(1, (int) ($x['level'] ?? 1));
                $best[$l] = max($best[$l] ?? 0, (int) ($x['damage'] ?? 0));
            }
        }
        $curve = [];
        $run = 0;
        for ($l = 1; $l <= 100; $l++) {
            $curve[$l] = $run = max($run, $best[$l] ?? 0);
        }
        foreach ($ported as $id => $x) {
            $damage = (int) ($x['damage'] ?? 0);
            $level = max(1, (int) ($x['level'] ?? 1));
            $need = self::NEVER;
            // Ninja Sage kinjutsu are level 1 there; their effects alone outclass early 3.3 jutsu
            $from = preg_match('/^kinjutsu\b/i', (string) ($x['name'] ?? '')) ? max($level, self::KINJUTSU_LEVEL) : $level;
            for ($l = $from; $l <= 100; $l++) {
                if ($curve[$l] >= $damage) {
                    $need = $l;
                    break;
                }
            }
            // staff gear and instant kills (Dev's Weapon, Heavenly Punishment) are never anyone's; the
            // effect can sit in any of the entry's effect lists (a jutsu's are in gj_effects)
            if (preg_match('/"(ns_)?instant_kill"/', json_encode($x)) || preg_match('/\b(dev|developer|tester|gm)\b/i', (string) ($x['name'] ?? ''))) {
                $need = self::NEVER;
            }
            if ($need !== $level) {
                $ported[$id]['ns_level'] = $level;
                $ported[$id]['level'] = $need;
            }
        }

        return $ported;
    }

    // ---- lookups by full client id ("wpn12", "skill57", "item3", "pet4", ...) ----

    public static function weapon(string $id): ?array { return self::get('weapons')[$id] ?? null; }
    public static function skill(string $id): ?array { return self::get('skills')[$id] ?? null; }
    public static function item(string $id): ?array { return self::get('items')[$id] ?? null; }
    public static function backItem(string $id): ?array { return self::get('back_items')[$id] ?? null; }
    public static function accessory(string $id): ?array { return self::get('accessories')[$id] ?? null; }
    public static function hair(string $id): ?array { return self::get('hairs')[$id] ?? null; }
    public static function pet(string $id): ?array { return self::get('pets')[$id] ?? null; }
    public static function mission(string $id): ?array { return self::get('missions')[$id] ?? null; }

    public static function bodySet(string $id, int $gender): ?array
    {
        return self::get($gender === 0 ? 'body_sets_boy' : 'body_sets_girl')[$id] ?? null;
    }

    /**
     * The same clothing set or hair style for the other gender: "set2808" (boy, set_1453_0) is
     * "set2809" (girl, set_1453_1). Rewards name one id and every character gets its own version.
     * Returns the id unchanged when it already fits, null when the gender has no version.
     */
    public static function forGender(string $id, int $gender): ?string
    {
        if (str_starts_with($id, 'set')) {
            if (self::bodySet($id, $gender) !== null) {
                return $id;
            }
            $other = self::bodySet($id, 1 - $gender);
            $table = $gender === 0 ? 'body_sets_boy' : 'body_sets_girl';
        } elseif (str_starts_with($id, 'hair')) {
            $hair = self::hair($id);
            if ($hair === null || (int) $hair['gender'] === $gender) {
                return $hair ? $id : null;
            }
            $other = $hair;
            $table = 'hairs';
        } else {
            return $id;
        }
        if ($other === null || !preg_match('/^(.*)_[01]$/', (string) $other['swfName'], $m)) {
            return null;
        }
        static $bySwf = [];
        $bySwf[$table] ??= array_column(self::get($table), 'id', 'swfName');
        $match = $bySwf[$table][$m[1] . '_' . $gender] ?? null;
        if ($match !== null && $table === 'hairs' && (int) (self::hair($match)['gender'] ?? -1) !== $gender) {
            return null;
        }

        return $match;
    }
}
