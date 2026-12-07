<?php

namespace App\Game\Support;

use App\Game\Seasons\Audit;

/**
 * End of a clan season. The season check (App\Game\Seasons\Audit, Kinds\ClanKind) freezes the
 * standings and the members who won reputation for their clan, and after its review time every
 * such member of the top clans (game.clan.top_rewarded) gets the rank's rewards by mail. A clan
 * opened in a new season freezes the ended seasons first (Clans::clan), then its counters restart.
 */
final class ClanSeason
{
    /** Freeze every finished season up to $season that is not frozen yet. */
    public static function archiveUpTo(int $season): int
    {
        return $season < 1 ? 0 : count(Audit::freezeDue('clan', (string) $season));
    }

    /** The reward tier whose rank limit is the first one >= $rank. */
    public static function rewardsFor(int $rank): array
    {
        $tiers = (array) config('game.clan.season_rewards');
        ksort($tiers);
        foreach ($tiers as $limit => $rewards) {
            if ($rank <= (int) $limit) {
                return (array) $rewards;
            }
        }

        return [];
    }

    /**
     * The season's clan gear by final rank, 3.3's Clan Tournament rewards: our season 1 gives Season 36's,
     * then one season after another up to 60, and again from 36. Champion: its clothing, weapon and back
     * item; 1st runner-up: clothing, weapon, back item; 2nd runner-up: clothing, back item; 4th to 10th:
     * the winners' clothing. This gear is what players sell in the Market (Panels\Market).
     */
    public static function gearFor(int $season, int $rank): array
    {
        $g = self::gear(36 + (max(1, $season) - 1) % 25);

        return array_values(array_filter(match (true) {
            $rank === 1 => [$g['champion'], $g['weapon'], $g['back']],
            $rank === 2 => [$g['runner1'], $g['weapon'], $g['back']],
            $rank === 3 => [$g['runner2'], $g['back']],
            $rank >= 4 && $rank <= 10 => [$g['winners']],
            default => [],
        }));
    }

    /** One 3.3 Clan Tournament season's gear (the clothing in its boy version; the lowest id of each). */
    public static function gear(int $s): array
    {
        $out = ['champion' => null, 'runner1' => null, 'runner2' => null, 'winners' => null, 'weapon' => null, 'back' => null];
        $named = '/^S' . $s . '\s/';
        $lowest = function (?string $have, string $id): string {
            return $have !== null && (int) preg_replace('/\D/', '', $have) < (int) preg_replace('/\D/', '', $id) ? $have : $id;
        };
        foreach (GameData::get('body_sets_boy') as $id => $set) {
            if (preg_match($named, (string) ($set['name'] ?? '')) && preg_match('/(champion|1st runner-up|2nd runner-up|winners)/i', (string) ($set['description'] ?? ''), $m)) {
                $key = ['champion' => 'champion', '1st runner-up' => 'runner1', '2nd runner-up' => 'runner2', 'winners' => 'winners'][strtolower($m[1])];
                $out[$key] = $lowest($out[$key], (string) $id);
            }
        }
        foreach (['weapon' => 'weapons', 'back' => 'back_items'] as $key => $file) {
            foreach (GameData::get($file) as $id => $item) {
                if (preg_match($named, (string) ($item['name'] ?? ''))) {
                    $out[$key] = $lowest($out[$key], (string) $id);
                }
            }
        }

        return $out;
    }
}
