<?php

namespace App\Game\Support;

/** Level each pet skill needs (from the pet SWFs, tools/gamedata/pet-skills.mjs). */
final class PetSkills
{
    public const DEFAULT_LEVELS = [1, 5, 10, 15, 20, 25];

    public static function level(int $petId, int $skill): int
    {
        $levels = GameData::get('pet_skills')[(string) $petId] ?? self::DEFAULT_LEVELS;

        return (int) ($levels[$skill] ?? PHP_INT_MAX);
    }
}
