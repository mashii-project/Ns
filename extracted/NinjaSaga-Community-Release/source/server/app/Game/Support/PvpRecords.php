<?php

namespace App\Game\Support;

use App\Models\Character;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Arena results: lifetime counts, the season rating and the PvP shop points.
 *
 * Rating (config game.pvp.rating): +10 for a win, -5 for a loss, never below 0.
 * Unrated: matches during the season break, private rooms, very short matches,
 * and more than max_rated_pairs_per_day matches between the same two players.
 */
final class PvpRecords
{
    /** Apply a finished match from pvp-server. Returns false when it was already recorded. */
    public static function record(array $m): bool
    {
        $key = substr((string) ($m['matchKey'] ?? ''), 0, 40);
        $teamA = array_map('intval', (array) ($m['teams']['a'] ?? []));
        $teamB = array_map('intval', (array) ($m['teams']['b'] ?? []));
        $winners = array_map('intval', (array) ($m['winners'] ?? []));
        $left = array_map('intval', (array) ($m['left'] ?? []));
        $type = in_array($m['type'] ?? '', ['quick', 'tournament', 'private'], true) ? $m['type'] : 'quick';
        $seconds = max(0, (int) ($m['seconds'] ?? 0));
        if ($key === '' || !$teamA || !$teamB) {
            return false;
        }
        $season = Seasons::current('pvp');
        $cfg = config('game.pvp');

        return GameDb::transaction(function () use ($key, $teamA, $teamB, $winners, $left, $type, $seconds, $season, $cfg, $m) {
            if (GameDb::table('pvp_battles')->where('match_key', $key)->exists()) {
                return false;
            }
            $rated = $type !== 'private' && !$season['break'] && $seconds >= (int) $cfg['min_rated_seconds']
                && self::pairCount($teamA, $teamB) < (int) $cfg['max_rated_pairs_per_day'];
            GameDb::table('pvp_battles')->insert([
                'match_key' => $key, 'type' => $type, 'mode' => (int) ($m['mode'] ?? 1),
                'team_a' => json_encode($teamA), 'team_b' => json_encode($teamB), 'winners' => json_encode($winners),
                'left' => json_encode($left), 'seconds' => $seconds, 'rated' => $rated, 'season' => $season['number'],
                'created_at' => now(),
            ]);

            $levels = Character::whereIn('id', [...$teamA, ...$teamB])->pluck('level', 'id')->all();
            $points = [];
            $avg = fn (array $ids) => $ids ? array_sum(array_map(fn ($id) => (int) ($levels[$id] ?? 0), $ids)) / count($ids) : 0;
            foreach ([[$teamA, $teamB], [$teamB, $teamA]] as [$own, $other]) {
                foreach ($own as $id) {
                    if (!isset($levels[$id])) {
                        continue;
                    }
                    $won = in_array($id, $winners, true);
                    $points[$id] = self::apply($id, $won, in_array($id, $left, true), (int) round($avg($other) - (int) $levels[$id]), $rated, $season['number'], $type);
                    if ($rated) {
                        \App\Game\Pass\SeasonPass::arena($id, $won);   // rated battles only: no Pass XP from private rooms
                    }
                }
            }
            // what each one's rating changed by (the season check reads it)
            GameDb::table('pvp_battles')->where('match_key', $key)->update(['points' => json_encode($points)]);

            return true;
        });
    }

    /** @return int how much the season rating changed */
    private static function apply(int $characterId, bool $won, bool $left, int $levelDiff, bool $rated, int $season, string $type): int
    {
        $change = 0;
        $cfg = config('game.pvp');
        $row = (array) (GameDb::table('character_pvp')->where('character_id', $characterId)->lockForUpdate()->first() ?? []);
        $fresh = !$row;
        $row += ['play' => 0, 'win' => 0, 'lose' => 0, 'disconnect' => 0, 'level_diff_sum' => 0, 'tickets' => 0, 'season' => $season, 'season_points' => 0, 'season_win' => 0, 'season_lose' => 0];
        if ((int) $row['season'] !== $season) {   // a new season starts from zero
            $row['season'] = $season;
            $row['season_points'] = $row['season_win'] = $row['season_lose'] = 0;
        }
        $row['play']++;
        $row['level_diff_sum'] += $levelDiff;
        $row[$won ? 'win' : 'lose']++;
        if ($left) {
            $row['disconnect']++;
        }
        $tournament = $type === 'tournament';
        if ($tournament) {   // the match used one ticket
            $row['tickets'] = max(0, (int) $row['tickets'] - 1);
        }
        if ($rated) {
            $row[$won ? 'season_win' : 'season_lose']++;
            $delta = $won ? (int) $cfg['rating']['win'] * ($tournament ? (int) $cfg['tournament']['rating_multiplier'] : 1) : -(int) $cfg['rating']['lose'];
            $before = (int) $row['season_points'];
            $row['season_points'] = max(0, $before + $delta);
            $change = $row['season_points'] - $before;
            $shop = (int) $cfg['shop_points'][$won ? 'win' : ($left ? 'left' : 'lose')] * ($tournament ? (int) $cfg['tournament']['shop_multiplier'] : 1);
            if ($shop > 0) {
                GameDb::table('characters')->where('id', $characterId)->increment('pvp_point', $shop);
            }
        }
        $row['updated_at'] = now();
        unset($row['character_id']);
        if ($fresh) {
            GameDb::table('character_pvp')->insert(['character_id' => $characterId] + $row);
        } else {
            GameDb::table('character_pvp')->where('character_id', $characterId)->update($row);
        }

        return $change;
    }

    /** Tournament tickets bought in the arena. */
    public static function addTickets(int $characterId, int $count): void
    {
        $season = Seasons::current('pvp')['number'];
        GameDb::table('character_pvp')->insertOrIgnore(['character_id' => $characterId, 'season' => $season, 'updated_at' => now()]);
        GameDb::table('character_pvp')->where('character_id', $characterId)->increment('tickets', $count, ['updated_at' => now()]);
    }

    /** Tickets left (pvp-server checks this before a tournament queue). */
    public static function tickets(int $characterId): int
    {
        return (int) GameDb::table('character_pvp')->where('character_id', $characterId)->value('tickets');
    }

    /**
     * This season's ranking: rating, then wins, then who got there first. Only
     * players with a rated match this season; banned accounts are left out.
     *
     * @return list<object>  id, name, level, season_points
     */
    public static function ranking(int $limit): array
    {
        $season = Seasons::current('pvp')['number'];
        $banned = User::whereNotNull('banned_at')->pluck('id')->all();

        return GameDb::table('character_pvp as p')
            ->join('characters as c', 'c.id', '=', 'p.character_id')
            ->where('p.season', $season)
            ->whereRaw('p.season_win + p.season_lose > 0')
            ->when($banned, fn ($q) => $q->whereNotIn('c.user_id', $banned))
            ->orderByDesc('p.season_points')->orderByDesc('p.season_win')->orderBy('p.updated_at')->orderBy('p.character_id')
            ->limit($limit)
            ->get(['c.id', 'c.user_id', 'c.name', 'c.level', 'p.season_points'])->all();
    }

    /** Rated matches between any two of these players today. */
    private static function pairCount(array $a, array $b): int
    {
        $since = CarbonImmutable::now(config('genjutsu.game_timezone'))->startOfDay();
        $n = 0;
        foreach (GameDb::table('pvp_battles')->where('rated', true)->where('created_at', '>=', $since)->get(['team_a', 'team_b']) as $r) {
            $ra = json_decode($r->team_a, true) ?: [];
            $rb = json_decode($r->team_b, true) ?: [];
            if ((array_intersect($a, $ra) && array_intersect($b, $rb)) || (array_intersect($a, $rb) && array_intersect($b, $ra))) {
                $n++;
            }
        }

        return $n;
    }

    /** extraData.pvp_record (ArenaPanel2 / PvPData keys). */
    public static function forClient(Character $c): array
    {
        $row = GameDb::table('character_pvp')->where('character_id', $c->id)->first();
        $play = (int) ($row->play ?? 0);

        return [
            'play' => $play,
            'win' => (int) ($row->win ?? 0),
            'lose' => (int) ($row->lose ?? 0),
            'disconnect' => (int) ($row->disconnect ?? 0),
            'avg_level_diff' => $play ? round(((int) $row->level_diff_sum) / $play, 2) : 0,
            'pvp_currency' => 0,
            'pvp_point' => (int) $c->pvp_point,
            'pvp_ticket' => (int) ($row->tickets ?? 0),
        ];
    }
}
