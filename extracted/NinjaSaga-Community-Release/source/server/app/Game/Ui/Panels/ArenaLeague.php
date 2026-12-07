<?php

namespace App\Game\Ui\Panels;

use App\Game\Support\ArenaLeague as League;
use App\Game\Support\GameDb;
use App\Game\Support\PvpRecords;
use App\Game\Support\Seasons;
use App\Game\Ui\Panel;
use App\Models\Character;

/**
 * Arena League window (Ninja Sage ArenaLeague / ArenaRewards / PvpLeaderboard): the player's
 * league this season, the rewards of every league, the top 10 and the last season's result.
 */
class ArenaLeague extends Panel
{
    public const KEY = 'league';

    public function title(): string
    {
        return 'Arena League';
    }

    private function mine(int $season): array
    {
        $row = GameDb::table('character_pvp')->where(['character_id' => $this->c->id, 'season' => $season])->first();

        return ['points' => (int) ($row->season_points ?? 0), 'win' => (int) ($row->season_win ?? 0), 'lose' => (int) ($row->season_lose ?? 0)];
    }

    public function hubCard(): ?array
    {
        $now = Seasons::current('pvp');
        $m = $this->mine($now['number']);
        $league = League::cfg()['leagues'][League::leagueFor($m['points'])];

        return $this->card([(string) $league['rewards'][0]], 'Arena League',
            $now['break'] ? 'Season break: rewards on their way' : "{$league['name']} League · {$m['points']} points",
            $this->button('Open', '@open', self::KEY));
    }

    /** Ranked players shown on Ninja Sage's PvP leaderboard (top three, then seven a page). */
    private const NS_ROWS = 52;

    /**
     * Ninja Sage's PvpLeaderboard screen (PvPService.getLeaderboard): the player's place and points,
     * the ranking, and its reward popup: the top ranks' bonuses and the player's league reward.
     */
    private function nsData(): array
    {
        $now = Seasons::current('pvp');
        $season = $now['number'];
        $m = $this->mine($season);
        $mine = League::leagueFor($m['points']);
        $cfg = League::cfg();
        $rows = PvpRecords::ranking(self::NS_ROWS);
        $ranks = Character::whereIn('id', array_map(fn ($r) => $r->id, $rows))->pluck('rank', 'id');
        $top = [];
        $pos = 0;
        foreach ($rows as $i => $r) {
            $top[] = ['id' => (int) $r->id, 'name' => (string) $r->name, 'level' => (int) $r->level, 'points' => (int) $r->season_points,
                'rank' => (int) ($ranks[$r->id] ?? 1), 'league' => (string) $cfg['leagues'][League::leagueFor((int) $r->season_points)]['name']];
            if ((int) $r->id === (int) $this->c->id) {
                $pos = $i + 1;
            }
        }
        if (!$pos && $m['win'] + $m['lose'] > 0) {
            $pos = 1 + GameDb::table('character_pvp')->where('season', $season)->whereRaw('season_win + season_lose > 0')
                ->where('season_points', '>', $m['points'])->count();
        }
        $ord = fn (int $n) => $n . (in_array($n % 100, [11, 12, 13], true) ? 'th' : (['th', 'st', 'nd', 'rd'][$n % 10] ?? 'th'));
        $rewards = [];
        foreach ($cfg['top'] as [$from, $to]) {
            $rewards[] = ['label' => $ord($from) . ($to > $from ? ' - ' . $ord($to) : '') . ' Place', 'items' => $this->icons(League::topRewards($season, $from))];
        }
        $rewards[] = ['label' => $cfg['leagues'][$mine]['name'] . ' League', 'items' => $this->icons(League::rewards($season, $mine, 999))];

        return [
            'title' => 'Arena League',
            'season' => $season,
            'break' => $now['break'],
            'name' => (string) $this->c->name,
            'rank' => (int) $this->c->rank,
            'points' => $m['points'],
            'pos' => $pos,
            'league' => (string) $cfg['leagues'][$mine]['name'],
            'top' => $top,
            'rewards' => $rewards,
        ];
    }

    public function view(string $tab): array
    {
        if ($tab === 'ns') {
            return ['ns' => $this->nsData()];
        }
        $tab = in_array($tab, ['league', 'top', 'last'], true) ? $tab : 'league';
        $now = Seasons::current('pvp');
        $season = $now['number'];
        $m = $this->mine($season);
        $mine = League::leagueFor($m['points']);
        $cfg = League::cfg();
        $cards = [];
        if ($tab === 'league') {
            foreach ($cfg['leagues'] as $i => $league) {
                $next = $cfg['leagues'][$i + 1]['min'] ?? null;
                $text = $next ? "{$league['min']}–" . ($next - 1) . ' points' : "{$league['min']}+ points";
                $badge = $i === $mine ? 'new' : ($i < $mine ? 'done' : '');
                $cards[] = $this->card(League::rewards($season, $i, 999), $league['name'] . ' League',
                    $text . ($i === $mine ? ' · you are here' : ''), null, $i === count($cfg['leagues']) - 1 ? 'grand' : $badge);
            }
            foreach ($cfg['top'] as [$from, $to, $extra]) {
                $cards[] = $this->card(League::topRewards($season, $from),
                    $from === $to ? "Rank $from" : "Rank {$from}–{$to}", 'Extra rewards for the top ranks', null, 'grand');
            }
        } elseif ($tab === 'top') {
            foreach (PvpRecords::ranking(10) as $i => $r) {
                $l = $cfg['leagues'][League::leagueFor((int) $r->season_points)];
                $cards[] = $this->card([(string) $l['rewards'][0]], '#' . ($i + 1) . ' ' . $r->name,
                    number_format((int) $r->season_points) . " points · {$l['name']} · Lv {$r->level}", null, (int) $r->id === (int) $this->c->id ? 'new' : '');
            }
        } else {
            $last = GameDb::table('pvp_season_results')->where('character_id', $this->c->id)->orderByDesc('season')->first();
            if ($last) {
                $paid = GameDb::table('pvp_seasons')->where('season', $last->season)->value('paid_at');
                $rewards = (array) json_decode((string) $last->rewards, true);
                $cards[] = $this->card($rewards, "Season {$last->season}: {$last->league} League",
                    "Rank {$last->rank} · {$last->points} points · {$last->wins}W {$last->loses}L · "
                    . (!$rewards ? 'too few battles for rewards' : ($paid ? 'rewards sent by mail' : 'rewards arrive after the fair check')), null, $paid ? 'done' : '');
            }
        }
        $end = $now['break'] ? League::dates($season + 1)['start'] : $now['end'];

        return [
            'info' => $now['break'] ? 'Season break: no rated battles until the next season starts.' : 'Win Arena battles: +10 points, a loss −5. Rewards by league, by mail after the season.',
            'stats' => "Season $season · {$cfg['leagues'][$mine]['name']} · {$m['points']} pts · {$m['win']}W {$m['lose']}L",
            'ends' => self::left($end),
            'tabs' => [['id' => 'league', 'label' => 'Leagues'], ['id' => 'top', 'label' => 'Top 10'], ['id' => 'last', 'label' => 'Last Season']],
            'tab' => $tab,
            'cols' => $tab === 'league' ? 5 : ($tab === 'top' ? 5 : 3),
            'cards' => $cards,
        ];
    }
}
