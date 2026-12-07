<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\ClanSeason;
use App\Game\Support\Clans;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Seasons;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;

/**
 * Clan information, membership requests and stamina (clan_panel ClanService.*).
 * Management (master actions, donations) is ClanManagementService; battles are
 * ClanWarService.
 */
class ClanService
{
    /** ClanService.getClanStatus(key) -> clan_status 0 (open), result.account_locked */
    public function getClanStatus(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1, 'clan_status' => 0, 'result' => ['account_locked' => false]];
    }

    /** ClanService.getClan(key) -> result 0 no clan / 1 member / 2 message; clan_data, building_data, ... */
    public function getClan(Context $ctx): array
    {
        $c = $ctx->character();
        $season = Seasons::current('clan');
        $tz = config('genjutsu.game_timezone');
        $out = [
            'status' => 1,
            'getclan_key' => bin2hex(random_bytes(8)),
            'server_time' => time(),
            'clan_lang' => [
                sprintf('Clan Season %d: %s - %s', $season['number'], $season['start']->format('j M Y'), $season['end']->subDay()->format('j M Y')),
                sprintf('第%d季: %s - %s', $season['number'], $season['start']->format('Y-m-d'), $season['end']->subDay()->format('Y-m-d')),
            ],
            'remaining_time' => Clans::remainingTime(),
            'target_reputation' => (int) Clans::cfg('daily_target'),
            'extra_reputation' => (int) Clans::cfg('daily_bonus'),
            'today_reputation' => 0,
            'daily_reputation_show' => true,
        ];
        ClanSeason::archiveUpTo(Clans::season() - 1);
        $member = Clans::member($c);
        if (!$member) {
            if ((int) $c->level < (int) Clans::cfg('min_level')) {
                return $out + ['result' => 2, 'message' => 'You have to reach LEVEL ' . Clans::cfg('min_level') . ' first.'];
            }

            return $out + ['result' => 0];
        }
        $clan = Clans::clan((int) $member->clan_id);

        return array_merge($out, [
            'result' => 1,
            'clan_data' => Clans::clientData($clan, $member),
            'building_data' => Clans::buildings($clan),
            'stamina_item' => $c->inventory()->count('item', (int) Clans::cfg('stamina_item')),
            'today_reputation' => (int) $clan->today_reputation,
        ]);
    }

    /** ClanService.getClanList(key) -> clans with free slots, highest reputation first */
    public function getClanList(Context $ctx): array
    {
        $ctx->character();
        $season = Clans::season();
        $rows = [];
        foreach (GameDb::table('clans')->orderByRaw('season = ? desc', [$season])->orderByDesc('reputation')->orderBy('id')->limit(200)->get() as $clan) {
            $clan = Clans::clan((int) $clan->id);
            $row = Clans::listRow($clan);
            if ($row['member_number'] < $row['member_slots']) {
                $rows[] = $row;
            }
            if (count($rows) >= 80) {
                break;
            }
        }

        return $rows ? ['status' => 1, 'result' => 1, 'clan_list' => $rows] : ['status' => 1, 'result' => 0];
    }

    /** ClanService.searchClan(key, hash(id), id) -> clan_data */
    public function searchClan(Context $ctx): array
    {
        $ctx->character();
        $id = $ctx->int(2, 0);
        $this->hash($ctx, (string) $ctx->arg(2), 1);
        $clan = $id > 0 ? Clans::clan($id) : null;

        return $clan ? ['status' => 1, 'result' => 1, 'clan_data' => Clans::listRow($clan)] : ['status' => 1, 'result' => 0];
    }

    /** ClanService.requestMembership(key, hash(clanId), clanId) */
    public function requestMembership(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(2, 1);
        $this->hash($ctx, (string) $ctx->arg(2), 1);
        if (Clans::member($c)) {
            return ['status' => 1, 'has_clan' => true];
        }
        if ((int) $c->level < (int) Clans::cfg('min_level')) {
            return ['status' => 1, 'message' => 'You have to reach LEVEL ' . Clans::cfg('min_level') . ' first.'];
        }
        $clan = Clans::clan($id) ?? throw new GameError('Clan is not found.');
        if (Clans::memberCount($id) >= (int) $clan->member_slots) {
            return ['status' => 1, 'message' => $clan->name . ' is full.'];
        }
        if (GameDb::table('clan_requests')->where('character_id', $c->id)->count() >= 10) {
            return ['status' => 1, 'message' => 'You have sent too many requests. Wait for an answer first.'];
        }
        GameDb::table('clan_requests')->insertOrIgnore(['clan_id' => $id, 'character_id' => $c->id, 'created_at' => now()]);

        return ['status' => 1, 'result' => 1];
    }

    /** ClanService.getMemberRequest(key) -> request_list [{id, level, name, account_type, skill_type}] (master) */
    public function getMemberRequest(Context $ctx): array
    {
        [, , $clan] = $this->master($ctx);
        $list = [];
        $rows = GameDb::table('clan_requests')->where('clan_id', $clan->id)->orderBy('created_at')->limit(200)->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');
        foreach ($rows as $r) {
            $ch = $chars[$r->character_id] ?? null;
            if (!$ch || Clans::member($ch)) {   // gone or already in a clan
                GameDb::table('clan_requests')->where(['clan_id' => $clan->id, 'character_id' => $r->character_id])->delete();
                continue;
            }
            $list[] = [
                'id' => (string) $ch->id, 'level' => (int) $ch->level, 'name' => (string) $ch->name,
                'account_type' => User::find($ch->user_id)?->isPremium() ? 2 : 1,
                'skill_type' => implode(',', self::elements($ch)),
            ];
        }

        return $list ? ['status' => 1, 'result' => 1, 'request_list' => $list] : ['status' => 1, 'result' => 0];
    }

    /** ClanService.getMemberList(key) -> result {id: member}, member_number */
    public function getMemberList(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $members = self::members((int) $member->clan_id);

        return ['status' => 1, 'result' => $members, 'member_number' => count($members)];
    }

    /** ClanService.getHistory(key, hash(clanId), clanId) -> clan_history [{type, type_data, time}] (last 7 days) */
    public function getHistory(Context $ctx): array
    {
        $c = $ctx->character();
        $this->hash($ctx, (string) $ctx->arg(2), 1);
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $rows = GameDb::table('clan_history')->where('clan_id', $member->clan_id)
            ->where('created_at', '>=', now()->subDays((int) Clans::cfg('history_days')))
            ->orderByDesc('id')->limit(100)->get();
        $tz = config('genjutsu.game_timezone');
        $history = $rows->map(fn ($r) => [
            'type' => (int) $r->type, 'type_data' => (string) $r->type_data,
            'time' => \Carbon\CarbonImmutable::parse($r->created_at)->setTimezone($tz)->format('Y-m-d H:i'),
        ])->all();

        return $history ? ['status' => 1, 'result' => 1, 'clan_history' => $history] : ['status' => 1, 'result' => 0];
    }

    /** ClanService.getClanHallData(key) -> result {clan_gold, clan_token, member_number} */
    public function getClanHallData(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c) ?? throw new GameError('Your membership has been removed.');
        $clan = Clans::clan((int) $member->clan_id);

        return ['status' => 1, 'result' => [
            'clan_gold' => (int) $clan->gold, 'clan_token' => (int) $clan->tokens, 'member_number' => Clans::memberCount((int) $clan->id),
        ]];
    }

    /** ClanService.getWarList(key) -> war_list (other clans, closest reputation first), character_stamina */
    public function getWarList(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        $own = Clans::clan((int) $member->clan_id);
        $list = [];
        $rows = GameDb::table('clans')->where('id', '!=', $own->id)
            ->orderByRaw('ABS(CAST(reputation AS SIGNED) - ?)', [(int) $own->reputation])->orderBy('id')->limit(45)->get();
        foreach ($rows as $row) {
            if (Clans::memberCount((int) $row->id) > 0) {
                $list[] = Clans::listRow(Clans::clan((int) $row->id));
            }
        }

        return ['status' => 1, 'result' => 1, 'war_list' => $list, 'character_stamina' => (int) $member->stamina];
    }

    /** ClanService.buyStamina(key) — +50 stamina for a Stamina Roll, or 20 tokens. */
    public function buyStamina(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c);
        if (!$member) {
            return ['status' => 1, 'quit_clan' => true];
        }
        if ((int) $member->stamina >= (int) $member->max_stamina) {
            throw new GameError('Your stamina is full.');
        }
        $item = (int) Clans::cfg('stamina_item');
        GameDb::transaction(function () use ($c, $member, $item) {
            if ($c->inventory()->has('item', $item)) {
                $c->inventory()->remove('item', $item);
                Ledger::record($c, 'clan.stamina', 0, 0, ['item' . $item . '_-1']);
            } else {
                Wallet::spend($c, 0, (int) Clans::cfg('restore_tokens'), 'clan.stamina');
            }
            GameDb::table('clan_members')->where('character_id', $c->id)
                ->update(['stamina' => min((int) $member->max_stamina, (int) $member->stamina + (int) Clans::cfg('restore_stamina'))]);
        });

        return ['status' => 1];
    }

    /** ClanService.upgradeStamina(key) -> max_stamina (+50 for 500 tokens, up to 200; stamina refilled) */
    public function upgradeStamina(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c) ?? throw new GameError('Your membership has been removed.');
        $max = (int) $member->max_stamina + (int) Clans::cfg('upgrade_stamina');
        if ($max > (int) Clans::cfg('max_stamina')) {
            throw new GameError('Max. Stamina is ' . Clans::cfg('max_stamina') . '!');
        }
        GameDb::transaction(function () use ($c, $max) {
            Wallet::spend($c, 0, (int) Clans::cfg('upgrade_tokens'), 'clan.stamina_max');
            GameDb::table('clan_members')->where('character_id', $c->id)->update(['max_stamina' => $max, 'stamina' => $max]);
        });

        return ['status' => 1, 'max_stamina' => $max];
    }

    /** ClanService.getRemainingTime(key) -> remaining_time (seconds left in the clan season) */
    public function getRemainingTime(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1, 'remaining_time' => Clans::remainingTime()];
    }

    /** ClanService.joinTournament(key) — master registers the clan for the season (members x 100 clan tokens). */
    public function joinTournament(Context $ctx): array
    {
        [, , $clan] = $this->master($ctx);
        $cost = (int) $clan->member_slots * (int) Clans::cfg('tournament_unit_tokens');
        if ((int) $clan->tournament === Clans::season()) {
            return ['status' => 1];
        }
        $ok = GameDb::table('clans')->where('id', $clan->id)->where('tokens', '>=', $cost)
            ->update(['tokens' => GameDb::table('clans')->raw('tokens - ' . $cost), 'tournament' => Clans::season()]);
        if ($ok !== 1) {
            throw new GameError("Sorry, your clan doesn't have enough clan token to join the new season tournament.");
        }

        return ['status' => 1];
    }

    /**
     * ClanService.getCharacterByUIDs(key, hash(uids), "uid,uid") — the recruit tab's friend
     * list: characters of those accounts ({source_id, character_id, character_level}).
     */
    public function getCharacterByUIDs(Context $ctx): array
    {
        $ctx->character();
        $raw = (string) $ctx->arg(2, '');
        $this->hash($ctx, $raw, 1);
        $uids = array_slice(array_filter(array_map('intval', explode(',', str_replace("'", '', $raw)))), 0, 500);
        $out = [];
        foreach (Character::whereIn('user_id', $uids)->notBanned()->get(['id', 'user_id', 'level']) as $ch) {
            $out[] = ['source_id' => (string) $ch->user_id, 'character_id' => (int) $ch->id, 'character_level' => (int) $ch->level];
        }

        return ['status' => 1, 'result' => $out];
    }

    /**
     * CrewService.getCrewOpen(key) -> result {crew_open, account_locked}: the Crew building (MapBase)
     * opens Ninja Sage's crew screens (GjUi "crew") unless the season's results are being worked out.
     */
    public function getCrewOpen(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1, 'result' => ['crew_open' => \App\Game\Crew\CrewSeason::open(), 'account_locked' => $ctx->user()->isBanned()]];
    }

    // ---------------------------------------------------------------------

    /** Members as the panel lists them: {id: {id, name, level, stamina, reputation_gain, donated_gold, donated_token}} */
    public static function members(int $clanId): array
    {
        $rows = GameDb::table('clan_members')->where('clan_id', $clanId)->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');
        $out = [];
        foreach ($rows as $m) {
            $ch = $chars[$m->character_id] ?? null;
            if (!$ch) {
                continue;
            }
            $m = Clans::member($ch) ?? $m;
            $out[(string) $ch->id] = [
                'id' => (string) $ch->id, 'name' => (string) $ch->name, 'level' => (int) $ch->level,
                'stamina' => (int) $m->stamina, 'reputation_gain' => (int) $m->reputation_gain,
                'donated_gold' => (int) $m->donated_gold, 'donated_token' => (int) $m->donated_tokens,
            ];
        }

        return $out;
    }

    /** Elements of the jutsu a character learned (request list icons). */
    public static function elements(Character $c): array
    {
        $types = [];
        foreach (array_keys($c->inventory()->all()['skill'] ?? []) as $id) {
            $t = GameData::skill('skill' . $id)['type'] ?? null;
            if (in_array($t, AcademyService::ELEMENTS, true)) {
                $types[$t] = true;
            }
        }

        return array_keys($types);
    }

    /** [character, member, clan] when the character is the master of its clan. */
    public function master(Context $ctx): array
    {
        $c = $ctx->character();
        $member = Clans::member($c) ?? throw new GameError('Your membership has been removed.');
        $clan = Clans::clan((int) $member->clan_id);
        if ((int) $clan->master_id !== (int) $c->id) {
            throw new GameError('Only the clan master can do this.');
        }

        return [$c, $member, $clan];
    }

    private function hash(Context $ctx, string $data, int $arg): void
    {
        if (!$ctx->signed($data, (string) $ctx->arg($arg))) {
            throw new GameError('Invalid request.');
        }
    }
}
