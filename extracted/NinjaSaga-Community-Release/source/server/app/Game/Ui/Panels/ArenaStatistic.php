<?php

namespace App\Game\Ui\Panels;

use App\Game\Support\ArenaLeague as League;
use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Game\Ui\Panel;

/**
 * Arena Statistic (Ninja Sage ArenaStatistic, the profile of its Shadow War): the ninja's Arena
 * battles by season and overall. Ninja Sage counts attacks and defences; this Arena has Quick
 * Matches and Tournaments, which take their places (the art says so: ns-panels.mjs TEXTS).
 * Private rooms are friendly matches and do not count.
 */
class ArenaStatistic extends Panel
{
    /** Ninja Sage's performance grades (ArenaStatistic.getGradeColor) by overall win rate in %. */
    public const GRADES = [[80, 'S+'], [70, 'S'], [62, 'A+'], [55, 'A'], [48, 'B+'], [40, 'B'], [30, 'C+'], [0, 'C']];

    /** Battles before a grade is given. */
    public const GRADE_MIN_BATTLES = 10;

    public function title(): string
    {
        return 'Arena Statistic';
    }

    public function hubCard(): ?array
    {
        return $this->card([], $this->title(), 'Your Arena battles by season: wins, win rates and your best season.',
            $this->button('Open', '@open', $this->key));
    }

    /** [season => [quick, quick_win, tournament, tournament_win, seconds]] of the ninja's matches. */
    private function battles(): array
    {
        $id = (int) $this->c->id;
        $out = [];
        $rows = GameDb::table('pvp_battles')->whereIn('type', ['quick', 'tournament'])
            ->where(fn ($q) => $q->where('team_a', 'like', "%$id%")->orWhere('team_b', 'like', "%$id%"))
            ->get(['type', 'team_a', 'team_b', 'winners', 'seconds', 'season']);
        foreach ($rows as $r) {
            $teams = array_merge((array) json_decode((string) $r->team_a, true), (array) json_decode((string) $r->team_b, true));
            if (!in_array($id, array_map('intval', $teams), true)) {
                continue;   // another ninja whose id holds these digits
            }
            $won = in_array($id, array_map('intval', (array) json_decode((string) $r->winners, true)), true);
            $s = (int) $r->season;
            $out[$s] ??= [0, 0, 0, 0, 0];
            $k = $r->type === 'tournament' ? 2 : 0;
            $out[$s][$k]++;
            $out[$s][$k + 1] += $won ? 1 : 0;
            $out[$s][4] += (int) $r->seconds;
        }

        return $out;
    }

    private static function rate(int $wins, int $of): int
    {
        return $of > 0 ? (int) round($wins * 100 / $of) : 0;
    }

    /** "4m 05s" */
    private static function time(int $seconds): string
    {
        return intdiv($seconds, 60) . 'm ' . str_pad((string) ($seconds % 60), 2, '0', STR_PAD_LEFT) . 's';
    }

    public static function grade(int $winRate, int $battles): string
    {
        if ($battles < self::GRADE_MIN_BATTLES) {
            return '-';
        }
        foreach (self::GRADES as [$min, $grade]) {
            if ($winRate >= $min) {
                return $grade;
            }
        }

        return 'C';
    }

    public function view(string $tab): array
    {
        $now = Seasons::current('pvp');
        $all = $this->battles();
        $all[$now['number']] ??= [0, 0, 0, 0, 0];   // the screen always shows the season running
        krsort($all);
        $seasonal = [];
        $t = [0, 0, 0, 0];
        $best = $worst = null;
        foreach ($all as $season => [$q, $qw, $tn, $tw, $secs]) {
            $n = $q + $tn;
            $dates = Seasons::dates('pvp', $season);
            $seasonal[] = ['season' => $season, 'started_at' => $dates['start']->format('d/m/y'), 'ended_at' => $dates['end']->subDay()->format('d/m/y'),
                'stats' => ['total_battles' => $n, 'attacks' => $q, 'attack_win' => $qw, 'win_rate_attack' => self::rate($qw, $q),
                    'defends' => $tn, 'defend_win' => $tw, 'win_rate_defend' => self::rate($tw, $tn),
                    'avg_battle_time' => self::time($n > 0 ? intdiv($secs, $n) : 0)]];
            if ($n > 0) {
                $rate = self::rate($qw + $tw, $n);
                $best = $best === null || $rate > $best[1] ? [$season, $rate] : $best;
                $worst = $worst === null || $rate < $worst[1] ? [$season, $rate] : $worst;
            }
            $t = [$t[0] + $q, $t[1] + $qw, $t[2] + $tn, $t[3] + $tw];
        }
        $played = count(array_filter($all, fn ($s) => $s[0] + $s[2] > 0));
        $total = $t[0] + $t[2];
        $rate = self::rate($t[1] + $t[3], $total);
        $points = (int) GameDb::table('character_pvp')->where(['character_id' => $this->c->id, 'season' => $now['number']])->value('season_points');
        $ns = [
            'name' => (string) $this->c->name,
            'level' => (int) $this->c->level,
            'league' => League::leagueFor($points),
            'seasonal' => $seasonal,
            'overall' => [
                'seasons_played' => $played, 'total_battles' => $total,
                'total_attacks' => $t[0], 'total_attack_wins' => $t[1], 'overall_attack_win_rate' => self::rate($t[1], $t[0]),
                'total_defends' => $t[2], 'total_defend_wins' => $t[3], 'overall_defend_win_rate' => self::rate($t[3], $t[2]),
                'avg_battles_per_season' => $played > 0 ? round($total / $played, 1) : 0,
                'performance_grade' => self::grade($rate, $total), 'overall_win_rate' => $rate,
                'best_season' => $best ? 'Season ' . $best[0] : '-', 'best_season_win_rate' => $best[1] ?? 0,
                'worst_season' => $worst ? 'Season ' . $worst[0] : '-', 'worst_season_win_rate' => $worst[1] ?? 0,
            ],
        ];

        return $tab === 'ns' ? ['ns' => $ns] : ['info' => 'Your Arena battles by season.', 'cards' => [], 'actions' => []];
    }
}
