<?php

namespace App\Game\Ui\Panels;

use App\Game\Support\GameDb;
use App\Game\Ui\Panel;
use Carbon\CarbonImmutable;

/**
 * Wall of Fame (Ninja Sage Panels.WallOfFame, opened from its clan village): the winning clan of
 * every finished clan season, newest first, four a page (Clan.seasonHistories: season, clan name,
 * master, reputation, end date; Ninja Sage's clan banner is the master's head here). Listed in the
 * Event Menu with the art of Ninja Sage's Fame button.
 */
class WallOfFame extends Panel
{
    public function title(): string
    {
        return 'Wall of Fame';
    }

    public function hubCard(): ?array
    {
        return $this->card([], $this->title(), 'The winning clan of every clan season.', $this->button('Open', '@open', $this->key));
    }

    /** The winners of the finished seasons (ClanSeason archives rank 1 of each). */
    public static function histories(int $limit = 100): array
    {
        return GameDb::table('clan_season_results as r')
            ->leftJoin('clans as c', 'c.id', '=', 'r.clan_id')
            ->leftJoin('characters as m', 'm.id', '=', 'c.master_id')
            ->where('r.rank', 1)->orderByDesc('r.season')->limit($limit)
            ->get(['r.season', 'r.name', 'r.reputation', 'r.created_at', 'r.master_id', 'r.master', 'c.master_id as now_master_id', 'm.name as now_master'])
            ->map(fn ($r) => [
                'season' => (int) $r->season,
                'clan_name' => (string) $r->name,
                // the master of that season; rows archived before it was kept show today's master
                'master' => (string) ($r->master ?? $r->now_master ?? 'Unknown'),
                'master_id' => (int) ($r->master_id ?? $r->now_master_id ?? 0),
                'reputation' => number_format((int) $r->reputation),
                'season_ended_at' => $r->created_at ? CarbonImmutable::parse($r->created_at)->format('j M Y') : '',
            ])->all();
    }

    public function view(string $tab): array
    {
        return ['histories' => self::histories()];
    }
}
