<?php

namespace App\Support;

use Carbon\CarbonImmutable;

/** Times on the Event Calendar: server time and UTC side by side, and how long until a moment. */
final class EventTimes
{
    /** ["Sun 8 Nov, 23:59" in server time, the same moment in UTC] */
    public static function both(CarbonImmutable $t): array
    {
        return [$t->setTimezone(config('genjutsu.game_timezone'))->format('D j M, H:i'), $t->utc()->format('D j M, H:i')];
    }

    /** "15 Oct to 7 Nov 2026" in server time ($end is the moment it stopped). */
    public static function range(CarbonImmutable $start, ?CarbonImmutable $end): string
    {
        $tz = config('genjutsu.game_timezone');
        $s = $start->setTimezone($tz);
        $e = $end?->subSecond()->setTimezone($tz);
        if ($e === null) {
            return 'Since ' . $s->format('j M Y');
        }
        if ($s->isSameDay($e)) {
            return $s->format('j M Y');
        }

        return $s->format($s->year === $e->year ? 'j M' : 'j M Y') . ' to ' . $e->format('j M Y');
    }

    /** "5d 3h" / "3h 20m" / "20m" from now until $t (site.js keeps it current). */
    public static function left(CarbonImmutable $t): string
    {
        $s = max(0, $t->getTimestamp() - time());
        $d = intdiv($s, 86400);
        $h = intdiv($s % 86400, 3600);
        $m = intdiv($s % 3600, 60);

        return $d ? "{$d}d {$h}h" : ($h ? "{$h}h {$m}m" : max(1, $m) . 'm');
    }
}
