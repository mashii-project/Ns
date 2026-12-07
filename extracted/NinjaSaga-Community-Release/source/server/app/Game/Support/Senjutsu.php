<?php

namespace App\Game\Support;

use App\Models\Character;

/**
 * Senjutsu (sage mode) skills a character has learned, as the client lists them in
 * extraData.senjutsu: [{senjutsu_id, skill_id, level}]. Skill ids are 3000-3999.
 */
final class Senjutsu
{
    private const KEY = 'senjutsu';

    public static function all(Character|int $c): array
    {
        return array_values((array) State::get(self::id($c), self::KEY, []));
    }

    public static function has(Character|int $c, int $skillId): bool
    {
        foreach (self::all($c) as $s) {
            if ((int) $s['skill_id'] === $skillId) {
                return true;
            }
        }

        return false;
    }

    public static function add(Character|int $c, int $senjutsuId, int $skillId, int $level = 1): void
    {
        State::update(self::id($c), self::KEY, function ($list) use ($senjutsuId, $skillId, $level) {
            $list = array_values((array) $list);
            foreach ($list as $s) {
                if ((int) $s['skill_id'] === $skillId) {
                    return $list;
                }
            }
            $list[] = ['senjutsu_id' => $senjutsuId, 'skill_id' => $skillId, 'level' => $level];

            return $list;
        }, []);
    }

    /** Sage modes: 0 locked, 1 open (Ninja Tutor graduation) without a mode, 2 toad, 3 snake. */
    public const NONE = 1;
    public const TOAD = 2;
    public const SNAKE = 3;

    /** extraData.senjutsu_system */
    public static function system(Character|int $c): int
    {
        $v = State::get(self::id($c), 'senjutsu.system', 0);

        return $v === true ? self::NONE : (int) $v;
    }

    public static function setSystem(Character|int $c, int $system): void
    {
        State::put(self::id($c), 'senjutsu.system', $system);
    }

    /** Sage mode unlocked (Ninja Tutor graduation). */
    public static function systemOpen(Character|int $c): bool
    {
        return self::system($c) >= self::NONE;
    }

    public static function openSystem(Character|int $c): void
    {
        if (self::system($c) < self::NONE) {
            self::setSystem($c, self::NONE);
        }
    }

    /** The sage mode itself: activated by the battle's magatama button, never in a slot. */
    public const SAGE_MODE = 3000;
    public const SUPER_CHARGES = 3500;

    /** The Ninja Tutor graduation's sage part: the system opens with the two common sage skills,
     *  both equipped (the client adds them to its equipped list too: SenninExamPanel). */
    public static function grantTutor(Character $c): void
    {
        self::add($c, 1, self::SUPER_CHARGES);
        self::openSystem($c);
        self::add($c, 1, self::SAGE_MODE);
        self::equip($c, [self::SAGE_MODE, self::SUPER_CHARGES]);
    }

    /** Every Ninja Tutor has the sage system. A Tutor whose rank came another way than the
     *  graduation (a staff fix in the database, old data) gets it at the next login, so the
     *  sage screens are never empty and a mode can be learned. Sage Mode stays equipped: the
     *  equip screen hides it, and the battle bar stops with an error when a sage jutsu is
     *  equipped without it (BattleActionBar.initButtons). */
    public static function ensureTutor(Character $c): void
    {
        if ((int) $c->rank >= Character::RANK_TUTOR && !self::systemOpen($c)) {
            self::grantTutor($c);
        } elseif (self::has($c, self::SAGE_MODE)) {
            self::equip($c, [self::SAGE_MODE]);
        }
    }

    /** Puts jutsu on the equipped list (sage jutsu have their own slots, apart from the six). */
    private static function equip(Character $c, array $ids): void
    {
        $list = $c->equippedSkillIds();
        $missing = array_values(array_diff($ids, $list));
        if ($missing) {
            $c->forceFill(['equipped_skills' => implode(',', array_merge($list, $missing))])->save();
        }
    }

    public static function put(Character|int $c, array $list): void
    {
        State::put(self::id($c), self::KEY, array_values($list));
    }

    public static function level(array $list, int $skillId): int
    {
        foreach ($list as $s) {
            if ((int) $s['skill_id'] === $skillId) {
                return (int) $s['level'];
            }
        }

        return 0;
    }

    private static function id(Character|int $c): int
    {
        return $c instanceof Character ? (int) $c->id : $c;
    }
}
