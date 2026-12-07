<?php

namespace App\Game\Support;

use Carbon\CarbonImmutable;

/**
 * Season numbers and dates, counted from game.seasons.start in the game timezone.
 * Nothing is stored: every season starts and ends by the calendar, so seasons
 * keep running without anyone opening them.
 */
final class Seasons
{
    /** 1-based season number of $kind (clan, crew, pve, pvp) at $at. */
    public static function number(string $kind, ?CarbonImmutable $at = null): int
    {
        return self::current($kind, $at)['number'];
    }

    /** ['number' => int, 'start' => Carbon, 'end' => Carbon, 'break' => bool] */
    public static function current(string $kind, ?CarbonImmutable $at = null): array
    {
        $tz = config('genjutsu.game_timezone');
        $at ??= CarbonImmutable::now($tz);
        $start = CarbonImmutable::parse((string) config('game.seasons.start'), $tz)->startOfDay();
        $length = max(1, (int) config("game.seasons.{$kind}_days", 28));
        $gap = $kind === 'pvp' ? max(0, (int) config('game.seasons.pvp_break_days', 0)) : 0;
        $cycle = $length + $gap;
        $days = max(0, (int) floor($start->diffInDays($at, false)));
        $index = intdiv($days, $cycle);
        $seasonStart = $start->addDays($index * $cycle);

        return [
            'number' => $index + 1,
            'start' => $seasonStart,
            'end' => $seasonStart->addDays($length),
            'break' => $days - $index * $cycle >= $length,
        ];
    }

    /** Start and end of season $number of $kind. */
    public static function dates(string $kind, int $number): array
    {
        $tz = config('genjutsu.game_timezone');
        $start = CarbonImmutable::parse((string) config('game.seasons.start'), $tz)->startOfDay();
        $length = max(1, (int) config("game.seasons.{$kind}_days", 28));
        $gap = $kind === 'pvp' ? max(0, (int) config('game.seasons.pvp_break_days', 0)) : 0;
        $from = $start->addDays((max(1, $number) - 1) * ($length + $gap));

        return ['start' => $from, 'end' => $from->addDays($length)];
    }

    /** Season number as the map's season counter shows it: clan "007" (3 digits), crew "07" (2 digits). */
    public static function label(string $kind, int $digits = 3, ?CarbonImmutable $at = null): string
    {
        return str_pad((string) min(10 ** $digits - 1, self::number($kind, $at)), $digits, '0', STR_PAD_LEFT);
    }
}
