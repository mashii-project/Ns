<?php

namespace App\Game\Crew;

use App\Game\Support\GameDb;

/**
 * The season's token pool (Ninja Sage's "Total Token Pool: t + base"): a share of the tokens players
 * spend on the crew war (stamina, max stamina, wall recovery, mini game) plus a base, capped
 * (config game.crew.pool). Split among the top crews by rank at the end of the season (Rewards).
 */
final class Pool
{
    public const TABLE = 'gj_crew_seasons';

    /** Tokens spent on the crew war this season. */
    public static function spent(int $tokens): void
    {
        if ($tokens <= 0) {
            return;
        }
        $season = CrewSeason::number();
        GameDb::table(self::TABLE)->insertOrIgnore(['season' => $season, 'spent' => 0, 'created_at' => now(), 'updated_at' => now()]);
        GameDb::table(self::TABLE)->where('season', $season)->increment('spent', $tokens, ['updated_at' => now()]);
    }

    /** The pool's part that grew from spending (Ninja Sage's "t"), within the cap. */
    public static function grown(?int $season = null): int
    {
        $season ??= CrewSeason::number();
        $spent = (int) GameDb::table(self::TABLE)->where('season', $season)->value('spent');
        $cfg = (array) config('game.crew.pool');
        $cap = max(0, (int) $cfg['cap'] - (int) $cfg['base']);

        return min($cap, intdiv($spent * max(0, min(100, (int) $cfg['share'])), 100));
    }

    public static function base(): int
    {
        return (int) config('game.crew.pool.base');
    }

    public static function total(?int $season = null): int
    {
        return self::base() + self::grown($season);
    }
}
