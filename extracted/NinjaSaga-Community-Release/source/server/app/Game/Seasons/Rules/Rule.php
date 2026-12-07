<?php

namespace App\Game\Seasons\Rules;

use App\Models\SeasonAudit;
use Illuminate\Support\Collection;

/**
 * A season rule reads what the game logged during the season and reports, per entry, the points
 * that were not won fairly, with the evidence. Rules report only what the logs prove, never a
 * guess. Weights add up per entry; config game.season_audit.disqualify_weight or more costs the
 * season's rewards. The anti-cheat checks add their own rules to the kinds (App\Game\Seasons\Kinds).
 */
abstract class Rule
{
    public const KEY = '';

    public const WEIGHT = 1;

    /** Most evidence lines kept per finding. */
    protected const MAX_ITEMS = 50;

    /** One short line for the player's report. */
    abstract public static function title(): string;

    /**
     * @param  Collection<int, \App\Models\SeasonEntry>  $entries  keyed by id
     * @return list<array{entry_id: int, points: int, weight?: int, evidence: array}>
     */
    abstract public static function scan(SeasonAudit $audit, Collection $entries): array;

    /** Findings from per-entry totals: [entry id => ['points' => n, 'items' => [...]]]. */
    protected static function collect(array $found, ?int $weight = null): array
    {
        $out = [];
        foreach ($found as $entryId => $f) {
            $out[] = ['entry_id' => (int) $entryId, 'points' => (int) $f['points'], 'weight' => $weight ?? static::WEIGHT,
                'evidence' => ['count' => count($f['items']), 'items' => array_slice($f['items'], 0, static::MAX_ITEMS)]];
        }

        return $out;
    }
}
