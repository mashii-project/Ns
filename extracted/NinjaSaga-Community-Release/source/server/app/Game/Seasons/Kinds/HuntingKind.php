<?php

namespace App\Game\Seasons\Kinds;

use App\Game\Pve\Pve;
use App\Game\Seasons\Rules\BannedAccounts;
use App\Game\Seasons\Rules\SameDeviceHunting;
use App\Game\Support\GameDb;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use Carbon\CarbonImmutable;

/** Cooperative Hunting: one season a month (Pve::season), rewards by rank (game.pve.season_rewards). */
final class HuntingKind extends Kind
{
    public function key(): string
    {
        return 'pve';
    }

    public function name(string $ref): string
    {
        return 'Cooperative Hunting ' . CarbonImmutable::createFromFormat('Y-m-d', $ref . '-01')->format('F Y');
    }

    public function unit(): string
    {
        return 'points';
    }

    public function sender(): string
    {
        return 'Cooperative Hunting';
    }

    public function rules(): array
    {
        return [BannedAccounts::class, SameDeviceHunting::class];
    }

    public function startedAt(string $ref): CarbonImmutable
    {
        return CarbonImmutable::createFromFormat('Y-m-d H:i:s', $ref . '-01 00:00:00', config('genjutsu.game_timezone'));
    }

    public function due(): array
    {
        $done = SeasonAudit::where('kind', 'pve')->pluck('ref')->flip();
        $legacy = GameDb::table('pve_seasons')->pluck('season')->flip();   // paid before the season check existed
        $tz = config('genjutsu.game_timezone');
        $out = [];
        foreach (GameDb::table('pve_scores')->where('season', '<', Pve::season())->distinct()->orderBy('season')->pluck('season') as $s) {
            if (!isset($done[$s]) && !isset($legacy[$s])) {
                $out[(string) $s] = CarbonImmutable::createFromFormat('Y-m-d H:i:s', $s . '-01 00:00:00', $tz)->addMonthNoOverflow();
            }
        }

        return $out;
    }

    public function standings(string $ref): array
    {
        return GameDb::table('pve_scores as s')->join('characters as c', 'c.id', '=', 's.character_id')
            ->where('s.season', $ref)->where('s.score', '>', 0)->orderByDesc('s.score')->orderBy('s.updated_at')->orderBy('s.character_id')
            ->get(['s.character_id', 'c.user_id', 'c.name', 's.score', 's.battles'])
            ->map(fn ($r) => ['subject_type' => 'character', 'subject_id' => (int) $r->character_id, 'user_id' => (int) $r->user_id,
                'name' => (string) $r->name, 'points' => (int) $r->score, 'data' => ['battles' => (int) $r->battles]])
            ->all();
    }

    public function rewards(SeasonAudit $audit, SeasonEntry $entry): array
    {
        foreach ((array) Pve::cfg()['season_rewards'] as $tier) {
            if ($entry->final_rank !== null && $entry->final_rank >= $tier['ranks'][0] && $entry->final_rank <= $tier['ranks'][1]) {
                return (array) $tier['rewards'];
            }
        }

        return [];
    }

    public function recipients(SeasonAudit $audit, SeasonEntry $entry): array
    {
        return [(int) $entry->subject_id => ['Cooperative Hunting season ' . $audit->ref,
            "Congratulations! You finished rank {$entry->final_rank} of the Cooperative Hunting season {$audit->ref}. Here is your reward, ninja!"]];
    }

    public function paid(SeasonAudit $audit): void
    {
        GameDb::table('pve_seasons')->insertOrIgnore(['season' => $audit->ref, 'paid_at' => now()]);
    }
}
