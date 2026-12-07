<?php

namespace App\Support;

use Carbon\CarbonImmutable;

/** The game time zone, shown as the live "server time" on the website. */
final class GameClock
{
    /** @return array{offset: int, label: string} offset in seconds from UTC, and a label such as "UTC+8" */
    public static function forView(): array
    {
        $offset = CarbonImmutable::now(config('genjutsu.game_timezone'))->getOffset();
        $hours = intdiv(abs($offset), 3600);
        $minutes = intdiv(abs($offset) % 3600, 60);

        // UTC+8 is the game day of the original servers: players know it as SGT.
        $label = $offset === 8 * 3600 ? 'SGT' : 'UTC' . ($offset < 0 ? '-' : '+') . $hours . ($minutes ? ':' . str_pad((string) $minutes, 2, '0', STR_PAD_LEFT) : '');

        return [
            'offset' => $offset,
            'label'  => $label,
        ];
    }
}
