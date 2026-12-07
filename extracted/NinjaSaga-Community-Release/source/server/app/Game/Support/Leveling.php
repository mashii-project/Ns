<?php

namespace App\Game\Support;

use App\Models\Character;
use App\Models\CharacterPet;
use Illuminate\Support\Facades\DB;

/** XP and levels, with the client's own formulas (ninjasaga.data.Formula). */
final class Leveling
{
    private static array $xpByLv = [];

    /** Total xp needed to reach a level (Formula.getXpByLv). */
    public static function xpForLevel(int $level, float $factor = 1.0): int
    {
        $key = $level . ':' . $factor;
        if (isset(self::$xpByLv[$key])) {
            return self::$xpByLv[$key];
        }
        $sum = 0;
        for ($i = 1; $i < $level; $i++) {
            $sum += (int) round($i * 130 * (50 ** ($i / 50)) * $factor);
        }

        return self::$xpByLv[$key] = $sum;
    }

    /** Level for an xp total (Formula.getLvByXp). */
    public static function levelForXp(int $xp, float $factor = 1.0): int
    {
        $sum = 0;
        $level = 0;
        while ($sum <= $xp) {
            $level++;
            $sum += (int) round($level * 130 * (50 ** ($level / 50)) * $factor);
        }

        return $level;
    }

    /**
     * Add xp, respecting the rank level cap (Character.updateXP): at the cap no xp
     * is gained; below it the total stops at the last point of the cap level. The equipped pet
     * gets its 20% share here too. Returns the xp actually added.
     */
    public static function addXp(Character $character, int $amount): int
    {
        if ($amount <= 0) {
            return 0;
        }
        $character->refresh();
        // the equipped pet gets 20% of every xp the ninja gets (Character.updateXP shows it in the
        // client for missions, bosses, Eudemon, scratch cards and mail rewards alike, cap or not)
        $pet = CharacterPet::where('character_id', $character->id)->where('equipped', true)->first();
        if ($pet !== null) {
            self::addPetXp($pet, (int) round($amount * 0.2), (int) $character->level);
        }
        $cap = $character->levelCap();
        if ((int) $character->level >= $cap) {
            return 0;
        }
        $max = self::xpForLevel($cap + 1) - 1;
        $newXp = min((int) $character->xp + $amount, $max);
        $newLevel = min($cap, self::levelForXp($newXp));
        $added = $newXp - (int) $character->xp;

        // Saved through Eloquent so level-up observers (activity feed) run.
        $character->forceFill(['xp' => $newXp, 'level' => max((int) $character->level, $newLevel)])->save();
        \App\Game\Services\DailyTaskService::progress($character, \App\Game\Services\DailyTaskService::XP, $added);

        return $added;
    }

    /** Pets level with 20% of the character curve and never above their owner. */
    public static function addPetXp(CharacterPet $pet, int $amount, int $ownerLevel): void
    {
        if ($amount <= 0 || (int) $pet->level >= $ownerLevel) {
            return;
        }
        $max = self::xpForLevel($ownerLevel + 1, 0.2) - 1;
        $xp = min((int) $pet->xp + $amount, $max);
        $pet->forceFill(['xp' => $xp, 'level' => min($ownerLevel, self::levelForXp($xp, 0.2))])->save();
    }
}
