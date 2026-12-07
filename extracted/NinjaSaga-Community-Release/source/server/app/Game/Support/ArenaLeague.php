<?php

namespace App\Game\Support;

use Carbon\CarbonImmutable;

/**
 * Arena League (Ninja Sage ArenaLeague): leagues by season rating (game.pvp.league.leagues),
 * season rewards by league plus extras for the top ranks. When a season ends the season check
 * (App\Game\Seasons\Audit, Kinds\ArenaKind) freezes its standings and, after its review time,
 * mails the rewards.
 */
final class ArenaLeague
{
    public static function cfg(): array
    {
        return (array) config('game.pvp.league');
    }

    /** Index of the league for these points. */
    public static function leagueFor(int $points): int
    {
        $i = 0;
        foreach (self::cfg()['leagues'] as $n => $league) {
            if ($points >= (int) $league['min']) {
                $i = $n;
            }
        }

        return $i;
    }

    /** Rewards of a league / rank in a season (prize words resolved by the season). */
    public static function rewards(int $season, int $league, int $rank): array
    {
        $out = [];
        foreach (array_values((array) self::cfg()['leagues'][$league]['rewards']) as $i => $r) {
            array_push($out, ...NsPools::prize((string) $r, crc32('pvp' . $season), 10 * $league + $i));
        }

        return [...$out, ...self::topRewards($season, $rank)];
    }

    /** Extra rewards of a top rank in a season, the same in every league (none below the top). */
    public static function topRewards(int $season, int $rank): array
    {
        $out = [];
        foreach ((array) self::cfg()['top'] as [$from, $to, $extra]) {
            if ($rank >= $from && $rank <= $to) {
                foreach (array_values((array) $extra) as $i => $r) {
                    array_push($out, ...NsPools::prize((string) $r, crc32('pvp' . $season), 100 + $from + $i));
                }
            }
        }

        return $out;
    }

    /** Start and end of a season (any number). */
    public static function dates(int $season): array
    {
        $tz = config('genjutsu.game_timezone');
        $start = CarbonImmutable::parse((string) config('game.seasons.start'), $tz)->startOfDay();
        $length = max(1, (int) config('game.seasons.pvp_days', 60));
        $cycle = $length + max(0, (int) config('game.seasons.pvp_break_days', 0));
        $from = $start->addDays(($season - 1) * $cycle);

        return ['start' => $from, 'end' => $from->addDays($length)];
    }

    /** The last season that has ended (0 = none yet). */
    public static function lastEnded(): int
    {
        $now = Seasons::current('pvp');

        return $now['break'] ? $now['number'] : $now['number'] - 1;
    }
}
