<?php

namespace App\Http\Controllers\Site;

use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Game\Support\PvpRecords;
use App\Game\Support\Seasons;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\User;
use App\Support\GameServers;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\View\View;

/**
 * Public leaderboards, per game server (?server=). Results are cached briefly so a busy
 * page never puts load on the game database. Banned and staff accounts are not ranked.
 */
class RankingController extends Controller
{
    private const LIMIT = 100;
    private const CACHE_SECONDS = 60;

    public function pve(Request $request): View
    {
        $server = GameServers::resolve($request);
        $rows = $server !== 'classic' ? [] : Cache::remember('ranking:classic:level', self::CACHE_SECONDS, fn () => Character::query()
            ->whereNotIn('user_id', $this->unranked())
            ->orderByDesc('level')->orderByDesc('xp')->orderBy('id')
            ->limit(self::LIMIT)
            ->get(['id', 'name', 'level', 'rank', 'xp'])
            ->map(fn ($c) => ['name' => $c->name, 'level' => (int) $c->level, 'rank' => Character::rankName((int) $c->rank), 'xp' => (int) $c->xp])
            ->all());

        return view('site.rankings.pve', $this->common($server) + ['rows' => $rows]);
    }

    public function pvp(Request $request): View
    {
        $server = GameServers::resolve($request);
        $season = Seasons::current('pvp');
        $rows = $server !== 'classic' ? [] : Cache::remember('ranking:classic:pvp:' . $season['number'], self::CACHE_SECONDS, function () {
            $unranked = array_flip($this->unranked());
            $top = array_values(array_filter(PvpRecords::ranking(self::LIMIT), fn ($r) => !isset($unranked[$r->user_id])));
            $records = GameDb::table('character_pvp')->whereIn('character_id', array_map(fn ($r) => $r->id, $top))
                ->where('season', Seasons::current('pvp')['number'])->get(['character_id', 'season_win', 'season_lose'])->keyBy('character_id');

            return array_map(fn ($r) => [
                'name' => $r->name, 'level' => (int) $r->level, 'points' => (int) $r->season_points,
                'won' => (int) ($records[$r->id]->season_win ?? 0), 'lost' => (int) ($records[$r->id]->season_lose ?? 0),
            ], $top);
        });

        return view('site.rankings.pvp', $this->common($server) + ['rows' => $rows, 'season' => $season]);
    }

    public function clans(Request $request): View
    {
        $server = GameServers::resolve($request);
        $season = Seasons::current('clan');
        $rows = $server !== 'classic' ? [] : Cache::remember('ranking:classic:clans:' . $season['number'], self::CACHE_SECONDS, function () {
            // Reputation counts for the running season only (clans roll over lazily).
            $clans = GameDb::table('clans')
                ->selectRaw('id, name, master_id, member_slots, case when season = ? then reputation else 0 end as reputation', [Clans::season()])
                ->orderByDesc('reputation')->orderBy('id')->limit(self::LIMIT)->get();
            $members = GameDb::table('clan_members')->whereIn('clan_id', $clans->pluck('id'))
                ->selectRaw('clan_id, count(*) as n')->groupBy('clan_id')->pluck('n', 'clan_id');
            $masters = Character::whereIn('id', $clans->pluck('master_id'))->pluck('name', 'id');

            return $clans->map(fn ($c) => [
                'name' => $c->name,
                'master' => $masters[$c->master_id] ?? null,
                'members' => (int) ($members[$c->id] ?? 0),
                'max' => (int) $c->member_slots,
                'reputation' => (int) $c->reputation,
            ])->all();
        });

        return view('site.rankings.clans', $this->common($server) + ['rows' => $rows, 'season' => $season]);
    }

    public function clanWar(Request $request): View
    {
        $server = GameServers::resolve($request);
        $seasons = $server !== 'classic' ? [] : GameDb::table('clan_season_results')->where('rank', '>', 0)
            ->distinct()->orderByDesc('season')->pluck('season')->map(fn ($s) => (int) $s)->all();
        $selected = in_array((int) $request->query('season'), $seasons, true) ? (int) $request->query('season') : ($seasons[0] ?? null);
        $results = $selected ? GameDb::table('clan_season_results')->where('season', $selected)->where('rank', '>', 0)
            ->orderBy('rank')->limit(10)->get(['rank', 'name', 'reputation', 'members', 'created_at']) : collect();

        return view('site.rankings.clanwar', $this->common($server) + compact('seasons', 'selected', 'results'));
    }

    // ---------------------------------------------------------------------

    private function common(string $server): array
    {
        return ['server' => $server, 'servers' => GameServers::enabled()];
    }

    /** Accounts that never appear on a leaderboard: banned and staff. */
    private function unranked(): array
    {
        return Cache::remember('ranking:unranked', self::CACHE_SECONDS, fn () => User::whereNotNull('banned_at')
            ->orWhere('role', '!=', User::ROLE_PLAYER)->pluck('id')->all());
    }
}
