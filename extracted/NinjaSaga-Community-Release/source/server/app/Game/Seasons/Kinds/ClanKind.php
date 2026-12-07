<?php

namespace App\Game\Seasons\Kinds;

use App\Game\Seasons\Rules\BannedAccounts;
use App\Game\Seasons\Rules\SameDeviceClan;
use App\Game\Support\ClanSeason;
use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Clan seasons: the clans ranked by reputation; every member who won reputation for a top clan
 * that season (game.clan.top_rewarded) gets the rank's rewards (ClanSeason::rewardsFor). The
 * members are taken when the season is frozen: a clan's counters start again when it is next
 * opened (Clans::clan). clan_season_results keeps the standings for the site and the Wall of Fame.
 */
final class ClanKind extends Kind
{
    public function key(): string
    {
        return 'clan';
    }

    public function name(string $ref): string
    {
        return 'Clan Season ' . $ref;
    }

    public function unit(): string
    {
        return 'reputation';
    }

    public function sender(): string
    {
        return 'Clan';
    }

    public function rules(): array
    {
        return [BannedAccounts::class, SameDeviceClan::class];
    }

    public function startedAt(string $ref): \Carbon\CarbonImmutable
    {
        return Seasons::dates('clan', (int) $ref)['start'];
    }

    public function due(): array
    {
        $done = SeasonAudit::where('kind', 'clan')->pluck('ref')->flip();
        // archived and paid before the season check existed
        $legacy = GameDb::table('clan_season_results')->where('rank', 0)->pluck('season')->map(fn ($s) => (string) $s)->flip();
        $out = [];
        for ($s = 1, $last = Clans::season() - 1; $s <= $last; $s++) {
            if (!isset($done[(string) $s]) && !isset($legacy[(string) $s])) {
                $out[(string) $s] = Seasons::dates('clan', $s)['end'];
            }
        }

        return $out;
    }

    public function standings(string $ref): array
    {
        $season = (int) $ref;
        $clans = GameDb::table('clans')->where('season', $season)->where('reputation', '>', 0)->orderByDesc('reputation')->orderBy('id')->get();
        $masters = GameDb::table('characters')->whereIn('id', $clans->pluck('master_id'))->get(['id', 'user_id', 'name'])->keyBy('id');
        $members = GameDb::table('clan_members as m')->join('characters as c', 'c.id', '=', 'm.character_id')
            ->whereIn('m.clan_id', $clans->pluck('id'))->where('m.season', $season)->where('m.reputation_gain', '>', 0)
            ->get(['m.clan_id', 'm.character_id', 'c.user_id'])->groupBy('clan_id');

        return $clans->map(fn ($clan) => [
            'subject_type' => 'clan', 'subject_id' => (int) $clan->id,
            'user_id' => isset($masters[$clan->master_id]) ? (int) $masters[$clan->master_id]->user_id : null,
            'name' => (string) $clan->name, 'points' => (int) $clan->reputation,
            'data' => ['master_id' => (int) $clan->master_id, 'master' => $masters[$clan->master_id]->name ?? null,
                'members' => GameDb::table('clan_members')->where('clan_id', $clan->id)->count()],
            'members' => ($members[$clan->id] ?? collect())->map(fn ($m) => [(int) $m->character_id, (int) $m->user_id])->values()->all(),
        ])->all();
    }

    public function rewards(SeasonAudit $audit, SeasonEntry $entry): array
    {
        if ($entry->final_rank === null || $entry->final_rank > (int) Clans::cfg('top_rewarded')) {
            return [];
        }

        // the rank's tokens and items, and for the top ten the season's Clan Tournament gear
        return array_merge(ClanSeason::rewardsFor((int) $entry->final_rank), ClanSeason::gearFor((int) $audit->ref, (int) $entry->final_rank));
    }

    public function recipients(SeasonAudit $audit, SeasonEntry $entry): array
    {
        $members = GameDb::table('season_entry_users')->where('entry_id', $entry->id)->get(['character_id', 'user_id']);
        $banned = User::whereIn('id', $members->pluck('user_id')->unique()->values())->whereNotNull('banned_at')->pluck('id')->flip();
        $out = [];
        foreach ($members as $m) {
            if (!isset($banned[$m->user_id])) {
                $out[(int) $m->character_id] = ["Clan Season {$audit->ref}: rank {$entry->final_rank}",
                    "Your clan {$entry->name} finished clan season {$audit->ref} in place {$entry->final_rank} with " . number_format($entry->finalPoints()) . ' reputation. Here are your rewards!'];
            }
        }

        return $out;
    }

    public function frozen(SeasonAudit $audit): void
    {
        $this->results($audit);
    }

    public function paid(SeasonAudit $audit): void
    {
        $this->results($audit);
    }

    /** clan_season_results (Clan War Result page, Wall of Fame) as the check stands. */
    private function results(SeasonAudit $audit): void
    {
        $season = (int) $audit->ref;
        GameDb::table('clan_season_results')->where('season', $season)->where('rank', '>', 0)->delete();
        foreach ($audit->entries()->whereNotNull('final_rank')->orderBy('final_rank')->get() as $e) {
            GameDb::table('clan_season_results')->insert([
                'season' => $season, 'rank' => $e->final_rank, 'clan_id' => $e->subject_id, 'name' => $e->name,
                'master_id' => $e->data['master_id'] ?? null, 'master' => $e->data['master'] ?? null,
                'reputation' => $e->finalPoints(), 'members' => (int) ($e->data['members'] ?? 0), 'created_at' => now(),
            ]);
        }
    }
}
