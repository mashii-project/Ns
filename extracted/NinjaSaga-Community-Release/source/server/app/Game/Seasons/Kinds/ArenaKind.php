<?php

namespace App\Game\Seasons\Kinds;

use App\Game\Seasons\Rules\BannedAccounts;
use App\Game\Seasons\Rules\SameDeviceArena;
use App\Game\Support\ArenaLeague;
use App\Game\Support\GameDb;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;

/**
 * Arena League seasons (game.seasons.pvp_days, then a break): rewards by league for players with
 * min_matches rated battles, extras for the top ranks. pvp_seasons and pvp_season_results keep
 * what the game's Arena League window shows (Last Season tab).
 */
final class ArenaKind extends Kind
{
    public function key(): string
    {
        return 'pvp';
    }

    public function name(string $ref): string
    {
        return 'Arena League Season ' . $ref;
    }

    public function unit(): string
    {
        return 'points';
    }

    public function sender(): string
    {
        return 'Arena League';
    }

    public function rules(): array
    {
        return [BannedAccounts::class, SameDeviceArena::class];
    }

    public function startedAt(string $ref): \Carbon\CarbonImmutable
    {
        return ArenaLeague::dates((int) $ref)['start'];
    }

    public function due(): array
    {
        $done = SeasonAudit::where('kind', 'pvp')->pluck('ref')->flip();
        // paid before the season check existed
        $legacy = GameDb::table('pvp_seasons')->whereNotNull('paid_at')->pluck('season')->map(fn ($s) => (string) $s)->flip();
        $out = [];
        for ($s = 1, $last = ArenaLeague::lastEnded(); $s <= $last; $s++) {
            if (!isset($done[(string) $s]) && !isset($legacy[(string) $s])) {
                $out[(string) $s] = ArenaLeague::dates($s)['end'];
            }
        }

        return $out;
    }

    public function standings(string $ref): array
    {
        return GameDb::table('character_pvp as p')->join('characters as c', 'c.id', '=', 'p.character_id')
            ->where('p.season', (int) $ref)->whereRaw('p.season_win + p.season_lose > 0')
            ->orderByDesc('p.season_points')->orderByDesc('p.season_win')->orderBy('p.updated_at')->orderBy('p.character_id')
            ->get(['p.character_id', 'c.user_id', 'c.name', 'p.season_points', 'p.season_win', 'p.season_lose'])
            ->map(fn ($r) => ['subject_type' => 'character', 'subject_id' => (int) $r->character_id, 'user_id' => (int) $r->user_id,
                'name' => (string) $r->name, 'points' => (int) $r->season_points, 'data' => ['wins' => (int) $r->season_win, 'losses' => (int) $r->season_lose]])
            ->all();
    }

    public function rewards(SeasonAudit $audit, SeasonEntry $entry): array
    {
        $d = (array) $entry->data;
        if ($entry->final_rank === null || (int) ($d['wins'] ?? 0) + (int) ($d['losses'] ?? 0) < (int) ArenaLeague::cfg()['min_matches']) {
            return [];
        }

        return ArenaLeague::rewards((int) $audit->ref, ArenaLeague::leagueFor($entry->finalPoints()), (int) $entry->final_rank);
    }

    public function recipients(SeasonAudit $audit, SeasonEntry $entry): array
    {
        $league = $this->league($entry);

        return [(int) $entry->subject_id => ["Arena season {$audit->ref} rewards",
            "You finished the Arena season {$audit->ref} in the {$league} League, rank {$entry->final_rank} ({$entry->finalPoints()} points). Here are your rewards, ninja!"]];
    }

    public function frozen(SeasonAudit $audit): void
    {
        GameDb::table('pvp_seasons')->insertOrIgnore(['season' => (int) $audit->ref, 'frozen_at' => now()]);
        $this->results($audit);
    }

    public function paid(SeasonAudit $audit): void
    {
        GameDb::table('pvp_seasons')->updateOrInsert(['season' => (int) $audit->ref], ['paid_at' => now()]);
        $this->results($audit);
    }

    private function league(SeasonEntry $entry): string
    {
        return (string) ArenaLeague::cfg()['leagues'][ArenaLeague::leagueFor($entry->finalPoints())]['name'];
    }

    /** pvp_season_results as the check stands (rewards: the ones sent, or the ones expected). */
    private function results(SeasonAudit $audit): void
    {
        GameDb::table('pvp_season_results')->where('season', (int) $audit->ref)->delete();
        foreach ($audit->entries()->whereNotNull('final_rank')->orderBy('final_rank')->get() as $e) {
            GameDb::table('pvp_season_results')->insert([
                'season' => (int) $audit->ref, 'character_id' => $e->subject_id, 'rank' => $e->final_rank, 'points' => $e->finalPoints(),
                'wins' => (int) ($e->data['wins'] ?? 0), 'loses' => (int) ($e->data['losses'] ?? 0), 'league' => $this->league($e),
                'rewards' => json_encode($e->rewards ?? $this->rewards($audit, $e)),
            ]);
        }
    }
}
