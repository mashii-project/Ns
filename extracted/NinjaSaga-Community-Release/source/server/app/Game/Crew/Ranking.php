<?php

namespace App\Game\Crew;

use App\Game\Support\GameDb;

/**
 * The season's crew ranking: castles held first, then the merit the members earned in battles this
 * season (damage in Phase 1 and Phase 2). The ranks decide the token pool share, the season merit
 * and the item rewards (Rewards).
 */
final class Ranking
{
    /** crew id => [castles, merit], best first. */
    public static function scores(?int $season = null): array
    {
        $season ??= CrewSeason::number();
        // from the battle log: it keeps each season's merit with the crew it was won for
        $merit = GameDb::table(Castles::BATTLES)->where('season', $season)->selectRaw('crew_id, SUM(merit) m')->groupBy('crew_id')->pluck('m', 'crew_id');
        $castles = GameDb::table(Castles::TABLE)->where('season', $season)->whereNotNull('owner_crew_id')
            ->selectRaw('owner_crew_id, COUNT(*) n')->groupBy('owner_crew_id')->pluck('n', 'owner_crew_id');
        $ids = GameDb::table(Crews::CREWS)->pluck('id');
        $out = [];
        foreach ($ids as $id) {
            $m = (int) ($merit[$id] ?? 0);
            $k = (int) ($castles[$id] ?? 0);
            if ($m > 0 || $k > 0) {
                $out[(int) $id] = ['castles' => $k, 'merit' => $m];
            }
        }
        uksort($out, fn ($a, $b) => [-$out[$a]['castles'], -$out[$a]['merit'], $a] <=> [-$out[$b]['castles'], -$out[$b]['merit'], $b]);

        return $out;
    }

    /** crew id => rank (1-based); crews that did nothing this season have none. */
    public static function ranks(?int $season = null): array
    {
        $out = [];
        $i = 0;
        foreach (array_keys(self::scores($season)) as $id) {
            $out[$id] = ++$i;
        }

        return $out;
    }
}
