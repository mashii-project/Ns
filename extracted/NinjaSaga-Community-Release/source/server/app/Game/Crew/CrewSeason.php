<?php

namespace App\Game\Crew;

use App\Game\Support\Seasons;
use Carbon\CarbonImmutable;

/**
 * The crew war's calendar: a crew season (Seasons 'crew', game.seasons.crew_days) is split by
 * config game.crew.phases into preparation (phase 0: crews form, upgrade, mini game, shop),
 * Phase 1 (boss battles at the castles), Phase 2 (the castle war) and the results (the rest of the
 * season: the Crew building is closed while rewards are worked out). Nothing is stored.
 */
final class CrewSeason
{
    public const PREPARATION = 0;

    public const RESULTS = 3;

    /**
     * ['number', 'phase' 0..3, 'start', 'end' (of the season), 'phase_end', 'left' (seconds of the phase),
     *  'phase1' / 'phase2' / 'results' (their start)]
     */
    public static function now(?CarbonImmutable $at = null): array
    {
        $tz = config('genjutsu.game_timezone');
        $at ??= CarbonImmutable::now($tz);
        $s = Seasons::current('crew', $at);
        [$prep, $p1, $p2] = array_map('intval', array_pad((array) config('game.crew.phases', [11, 4, 12]), 3, 0));
        $phase1 = $s['start']->addDays($prep);
        $phase2 = $phase1->addDays($p1);
        $results = min($phase2->addDays($p2), $s['end']);
        $phase = match (true) {
            $at->lessThan($phase1) => self::PREPARATION,
            $at->lessThan($phase2) => 1,
            $at->lessThan($results) => 2,
            default => self::RESULTS,
        };
        $end = [self::PREPARATION => $phase1, 1 => $phase2, 2 => $results, self::RESULTS => $s['end']][$phase];

        return [
            'number' => (int) $s['number'], 'phase' => $phase, 'start' => $s['start'], 'end' => $s['end'],
            'phase_end' => $end, 'left' => max(0, $at->diffInSeconds($end, false)),
            'phase1' => $phase1, 'phase2' => $phase2, 'results' => $results,
        ];
    }

    public static function number(): int
    {
        return self::now()['number'];
    }

    public static function phase(): int
    {
        return self::now()['phase'];
    }

    /** The Crew building opens except while the results are worked out. */
    public static function open(): bool
    {
        return (bool) config('game.crew.enabled') && self::phase() !== self::RESULTS;
    }

    /** A name for the phase, for the screens and news. */
    public static function label(int $phase): string
    {
        return [self::PREPARATION => 'Preparation', 1 => 'Phase 1', 2 => 'Phase 2', self::RESULTS => 'Results'][$phase] ?? '';
    }
}
