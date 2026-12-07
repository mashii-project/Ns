<?php

namespace App\Game\Support;

use App\Models\Character;

/**
 * Talents (the client calls them bloodlines): extreme talents (type 0, one per
 * character) and secret talents (type 1, up to two). A character's list is what the
 * client reads as extraData.bloodline / raw.bloodline:
 *   [{bloodline_id: "3", skill_id: "", level: ""}]          talent learned, no skill yet
 *   [{bloodline_id: "3", skill_id: "1027", level: 4}, ...]  one entry per learned skill
 * Talent points (TP) are characters.bloodline.
 */
final class Talents
{
    private const KEY = 'talents';

    public const EXTREME = 0;
    public const SECRET = 1;
    public const MAX_SKILL_LEVEL = 10;
    /** TP to raise a skill from level N to N+1 (BloodlineProfile.tpbylvArr). */
    public const TP_BY_LEVEL = [5, 10, 25, 50, 100, 200, 300, 450, 600, 800];
    /** TP a newly learned talent comes with (BloodlineShop: saveTP(20)). */
    public const DISCOVER_TP = 20;

    public static function all(Character|int $c): array
    {
        return array_values((array) State::get(self::id($c), self::KEY, []));
    }

    public static function put(Character|int $c, array $list): void
    {
        State::put(self::id($c), self::KEY, array_values($list));
    }

    /** Talent ids the character has learned. */
    public static function owned(Character|int $c): array
    {
        return array_values(array_unique(array_map(fn ($t) => (int) $t['bloodline_id'], self::all($c))));
    }

    public static function type(int $bloodlineId): ?int
    {
        $t = GameData::get('bloodlines')['bloodline' . $bloodlineId] ?? null;

        return $t ? (int) $t['type'] : null;
    }

    public static function skill(int $skillId): ?array
    {
        return GameData::get('bloodline_skills')['bloodline_skill' . $skillId] ?? null;
    }

    public static function level(array $list, int $skillId): int
    {
        foreach ($list as $t) {
            if ((string) $t['skill_id'] === (string) $skillId) {
                return (int) $t['level'];
            }
        }

        return 0;
    }

    /** Learned talent skills as skill ids ("skill1027"), for equip checks. */
    public static function hasSkill(Character|int $c, int $skillId): bool
    {
        return self::level(self::all($c), $skillId) > 0;
    }

    private static function id(Character|int $c): int
    {
        return $c instanceof Character ? (int) $c->id : $c;
    }
}
