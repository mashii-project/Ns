<?php

namespace App\Game\Events;

use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Cache;
use App\Game\Support\GameDb;
use Illuminate\Support\Facades\DB;

/**
 * Which events are running right now (game_events). Read by every feature that
 * changes with events: xp/gold rates, drop rates, event panels, packages,
 * seasons. Results are cached for a minute.
 */
final class Calendar
{
    private const CACHE_SECONDS = 60;

    /** Is any enabled event with this key running now? */
    public static function active(string $key, ?CarbonImmutable $at = null): bool
    {
        return self::current($key, $at) !== null;
    }

    /**
     * The running occurrence of $key: ['start' => Carbon, 'end' => Carbon, 'params' => array, 'name' => string]
     * or null.
     */
    public static function current(string $key, ?CarbonImmutable $at = null): ?array
    {
        $at ??= self::now();
        foreach (self::rows($key) as $row) {
            foreach (self::occurrences($row, $at) as [$start, $end]) {
                if ($at->gte($start) && ($end === null || $at->lt($end))) {
                    return ['start' => $start, 'end' => $end, 'params' => $row['params'], 'name' => $row['name'], 'id' => $row['id']];
                }
            }
        }

        return null;
    }

    /**
     * Like current(), but a run of back-to-back occurrences (weekly Fri+Sat+Sun) counts as
     * one: start is where the event was not on just before, end where it stops.
     */
    public static function run(string $key, ?CarbonImmutable $at = null): ?array
    {
        $occ = self::current($key, $at);
        if (!$occ) {
            return null;
        }
        for ($i = 0; $i < 14 && self::active($key, $occ['start']->subSecond()); $i++) {
            $occ['start'] = self::current($key, $occ['start']->subSecond())['start'];
        }
        for ($i = 0; $i < 14 && $occ['end'] !== null && self::active($key, $occ['end']); $i++) {
            $occ['end'] = self::current($key, $occ['end'])['end'];
        }

        return $occ;
    }

    /** Next occurrence starting after $at (for countdowns), or null. */
    public static function next(string $key, ?CarbonImmutable $at = null): ?array
    {
        $at ??= self::now();
        $best = null;
        foreach (self::rows($key) as $row) {
            foreach (self::occurrences($row, $at) as [$start, $end]) {
                if ($start->gt($at) && ($best === null || $start->lt($best['start']))) {
                    $best = ['start' => $start, 'end' => $end, 'params' => $row['params'], 'name' => $row['name'], 'id' => $row['id']];
                }
            }
        }

        return $best;
    }

    /** Every running event: key => occurrence. */
    public static function running(?CarbonImmutable $at = null): array
    {
        $at ??= self::now();
        $out = [];
        foreach (array_unique(array_column(self::all(), 'key')) as $key) {
            if ($cur = self::current($key, $at)) {
                $out[$key] = $cur;
            }
        }

        return $out;
    }

    /** Keys of every enabled event. */
    public static function keys(): array
    {
        return array_values(array_unique(array_column(self::all(), 'key')));
    }

    /** The name of an event (its first enabled row), or null. */
    public static function name(string $key): ?string
    {
        return self::rows($key)[0]['name'] ?? null;
    }

    /** On every day with no date limits: a feature that is always open (Daily Gacha), not an event. */
    public static function alwaysOn(string $key): bool
    {
        foreach (self::rows($key) as $row) {
            if ($row['recurrence'] === 'weekly' && !$row['starts_at'] && !$row['ends_at']
                && count(array_unique(array_map('intval', (array) ($row['rule']['days'] ?? [])))) === 7) {
                return true;
            }
        }

        return false;
    }

    /** Weekdays (0 = Sunday) of an event that runs every week, or null when it is not weekly. */
    public static function weekdays(string $key): ?array
    {
        $rows = self::rows($key);
        if (!$rows || array_filter($rows, fn ($r) => $r['recurrence'] !== 'weekly')) {
            return null;
        }
        $days = array_values(array_unique(array_merge(...array_map(fn ($r) => array_map('intval', (array) ($r['rule']['days'] ?? [])), $rows))));
        sort($days);

        return $days;
    }

    /**
     * The runs of $key that overlap $from..$to, back-to-back occurrences (Saturday + Sunday) as one.
     * @return list<array{start: CarbonImmutable, end: ?CarbonImmutable, name: string, id: int}>
     */
    public static function spans(string $key, CarbonImmutable $from, CarbonImmutable $to): array
    {
        $from = $from->setTimezone(config('genjutsu.game_timezone', 'UTC'));
        $to = $to->setTimezone($from->getTimezone());
        $found = [];
        foreach (self::rows($key) as $row) {
            // occurrences() looks a week (or a month, or a year) around a moment: step through the range
            for ($at = $from; $at->lte($to->addDays(7)); $at = $at->addDays(5)) {
                foreach (self::occurrences($row, $at) as [$s, $e]) {
                    $found[$s->getTimestamp() . '-' . ($e?->getTimestamp() ?? 'open')] = ['start' => $s, 'end' => $e, 'name' => $row['name'], 'id' => $row['id']];
                }
            }
        }
        usort($found, fn ($a, $b) => $a['start'] <=> $b['start']);
        $runs = [];
        foreach ($found as $o) {
            $last = count($runs) - 1;
            if ($last >= 0 && ($runs[$last]['end'] === null || $o['start']->lte($runs[$last]['end']))) {
                if ($runs[$last]['end'] !== null && ($o['end'] === null || $o['end']->gt($runs[$last]['end']))) {
                    $runs[$last]['end'] = $o['end'];
                }
                continue;
            }
            $runs[] = $o;
        }

        return array_values(array_filter($runs, fn ($r) => $r['start']->lt($to) && ($r['end'] === null || $r['end']->gt($from))));
    }

    public static function now(): CarbonImmutable
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone', 'UTC'));
    }

    public static function forget(): void
    {
        Cache::forget('game-events:all');
    }

    /** Western Easter Sunday (anonymous Gregorian algorithm), no extension needed. */
    public static function easterSunday(int $y, \DateTimeZone|string $tz): CarbonImmutable
    {
        $a = $y % 19; $b = intdiv($y, 100); $c = $y % 100; $d = intdiv($b, 4); $e = $b % 4;
        $f = intdiv($b + 8, 25); $g = intdiv($b - $f + 1, 3); $h = (19 * $a + $b - $d - $g + 15) % 30;
        $i = intdiv($c, 4); $k = $c % 4; $l = (32 + 2 * $e + 2 * $i - $h - $k) % 7; $m = intdiv($a + 11 * $h + 22 * $l, 451);
        $month = intdiv($h + $l - 7 * $m + 114, 31);
        $day = (($h + $l - 7 * $m + 114) % 31) + 1;

        return CarbonImmutable::create($y, $month, $day, 0, 0, 0, $tz);
    }

    /**
     * The first day of Ramadan and of Shawwal (Eid al-Fitr) whose Ramadan starts in Gregorian year
     * $y, by the tabular Islamic calendar (no extension needed; it can be a day off the sighting).
     * @return array{0: CarbonImmutable, 1: CarbonImmutable}
     */
    public static function ramadan(int $y, \DateTimeZone|string $tz): array
    {
        // Julian Day of a day of the tabular Islamic calendar (civil epoch), as a Gregorian date
        $day = function (int $hy, int $hm) use ($tz) {
            $jd = 1 + (int) ceil(29.5 * ($hm - 1)) + ($hy - 1) * 354 + intdiv(3 + 11 * $hy, 30) + 1948439 - 1;
            $utc = CarbonImmutable::createFromTimestampUTC((int) round(($jd + 0.5 - 2440587.5) * 86400));

            return CarbonImmutable::create($utc->year, $utc->month, $utc->day, 0, 0, 0, $tz);
        };
        $hy = intdiv(($y - 622) * 33, 32);
        for ($k = -1; $k <= 2; $k++) {
            if ($day($hy + $k, 9)->year === $y) {
                return [$day($hy + $k, 9), $day($hy + $k, 10)];
            }
        }

        return [$day($hy, 9), $day($hy, 10)];
    }

    // ---------------------------------------------------------------------

    private static function all(): array
    {
        return Cache::remember('game-events:all', self::CACHE_SECONDS, fn () => GameDb::table('game_events')
            ->where('enabled', true)->get()->map(fn ($r) => [
                'id' => (int) $r->id,
                'key' => (string) $r->key,
                'name' => (string) $r->name,
                'recurrence' => (string) $r->recurrence,
                'rule' => json_decode((string) $r->rule, true) ?: [],
                'starts_at' => $r->starts_at,
                'ends_at' => $r->ends_at,
                'params' => json_decode((string) $r->params, true) ?: [],
            ])->all());
    }

    private static function rows(string $key): array
    {
        return array_values(array_filter(self::all(), fn ($r) => $r['key'] === $key));
    }

    /**
     * Occurrences of a row near $at: the current/previous one and the next one.
     * @return array<int, array{0: CarbonImmutable, 1: ?CarbonImmutable}>
     */
    private static function occurrences(array $row, CarbonImmutable $at): array
    {
        $tz = $at->getTimezone();
        $rule = $row['rule'];
        $bounded = function (CarbonImmutable $s, ?CarbonImmutable $e) use ($row, $tz) {
            // Recurring rows can still be limited to a date range.
            if ($row['recurrence'] !== 'once') {
                if ($row['starts_at'] && $e !== null && $e->lte(CarbonImmutable::parse($row['starts_at'], config('app.timezone'))->setTimezone($tz))) {
                    return null;
                }
                if ($row['ends_at'] && $s->gte(CarbonImmutable::parse($row['ends_at'], config('app.timezone'))->setTimezone($tz))) {
                    return null;
                }
            }

            return [$s, $e];
        };

        $out = [];
        switch ($row['recurrence']) {
            case 'once':
                if ($row['starts_at']) {
                    $out[] = [
                        CarbonImmutable::parse($row['starts_at'], config('app.timezone'))->setTimezone($tz),
                        $row['ends_at'] ? CarbonImmutable::parse($row['ends_at'], config('app.timezone'))->setTimezone($tz) : null,
                    ];
                }
                break;

            case 'weekly':
                $days = array_map('intval', (array) ($rule['days'] ?? []));
                for ($d = -7; $d <= 7; $d++) {
                    $day = $at->startOfDay()->addDays($d);
                    if (in_array($day->dayOfWeek, $days, true)) {
                        $out[] = $bounded($day, $day->addDay());
                    }
                }
                break;

            case 'yearly':
                foreach ([$at->year - 1, $at->year, $at->year + 1] as $y) {
                    [$fm, $fd] = array_map('intval', explode('-', (string) ($rule['from'] ?? '01-01')));
                    [$tm, $td] = array_map('intval', explode('-', (string) ($rule['to'] ?? '12-31')));
                    $s = CarbonImmutable::create($y, $fm, $fd, 0, 0, 0, $tz);
                    $e = CarbonImmutable::create($y, $tm, $td, 0, 0, 0, $tz)->addDay();
                    if ($e->lte($s)) {
                        $e = $e->addYear(); // wraps the new year (e.g. 12-15 .. 01-05)
                    }
                    $out[] = $bounded($s, $e);
                }
                break;

            case 'monthly':
                // Every month from day `from` to day `to` (included; clamped to the month's length).
                foreach ([$at->subMonthNoOverflow(), $at, $at->addMonthNoOverflow()] as $m) {
                    $first = $m->startOfMonth();
                    $from = min(max(1, (int) ($rule['from'] ?? 1)), $first->daysInMonth);
                    $to = min(max($from, (int) ($rule['to'] ?? $from)), $first->daysInMonth);
                    $out[] = $bounded($first->addDays($from - 1), $first->addDays($to));
                }
                break;

            case 'easter':
                foreach ([$at->year - 1, $at->year, $at->year + 1] as $y) {
                    $easter = self::easterSunday($y, $tz);
                    $out[] = $bounded($easter->subDays((int) ($rule['before'] ?? 7)), $easter->addDays((int) ($rule['after'] ?? 7) + 1));
                }
                break;

            case 'ramadan':
                // the month of Ramadan up to Eid al-Fitr, with days before and after it
                foreach ([$at->year - 1, $at->year, $at->year + 1] as $y) {
                    [$start, $eid] = self::ramadan($y, $tz);
                    $out[] = $bounded($start->subDays((int) ($rule['before'] ?? 0)), $eid->addDays((int) ($rule['after'] ?? 3) + 1));
                }
                break;
        }

        return array_values(array_filter($out));
    }
}
