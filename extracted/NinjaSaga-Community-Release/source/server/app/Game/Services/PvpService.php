<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\GameDb;
use App\Game\Support\PvpRecords;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterPet;

/**
 * Arena (ArenaPanel2) AMF calls. The live part of PvP — lobby, queues, rooms,
 * battles — runs in pvp-server (socket.io); these calls give the client the
 * server address and the data it loads around a match.
 */
class PvpService
{
    public const ARENA_VERSION = '1';

    /** SystemData.getPvpServerInit(key, lang) -> pvpstatus, pvp_server, time_list, ... */
    public function getPvpServerInit(Context $ctx): array
    {
        $ctx->character();

        return self::status() + [
            'pvp_server' => self::serverList(),
            'server_select' => false,
            'handoff_token' => '',
            'handoff_nonce' => '',
            'time_list' => [],
            'ads' => [],
            'pvp_layout' => 0,                 // 0 = points, tickets and tournament shown
            'daily_first_bonus' => 0,
            'choose_room_message' => '',
        ];
    }

    /** SystemData.getPvpServer(key) -> pvpstatus (before picking a mode) */
    public function getPvpServer(Context $ctx): array
    {
        $ctx->character();

        return self::status() + ['pvp_server' => self::serverList()];
    }

    /** CharacterDAO.getPvpCharacter(key, characterId) -> result: raw character, pet_data */
    public function getPvpCharacter(Context $ctx): array
    {
        $ctx->character();
        $target = Character::whereKey($ctx->int(1, 1))->notBanned()->first() ?? throw new GameError('Character not found.');
        $pet = CharacterPet::where('character_id', $target->id)->where('equipped', true)->first();

        return [
            'status' => 1,
            'result' => CharacterPresenter::raw($target, $ctx->sessionKey(), false),
            'pet_data' => $pet ? CharacterPresenter::pet($pet) : null,
        ];
    }

    /** CharacterDAO.applySkillProfile(key, "pvp"|"hunting") — skill profiles are not used; the equipped jutsu stay. */
    public function applySkillProfile(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /** PVPService.getRankingList(key, page) -> size, ranking_list [{id, name, level, pvp_points}] (10 per page) */
    public function getRankingList(Context $ctx): array
    {
        $ctx->character();
        $size = (int) config('game.pvp.ranking_size');
        $page = $ctx->int(1, 1, max(1, (int) ceil($size / 10)));
        $all = PvpRecords::ranking($size);
        $list = array_map(fn ($r) => ['id' => (string) $r->id, 'name' => $r->name, 'level' => (int) $r->level, 'pvp_points' => (int) $r->season_points],
            array_slice($all, ($page - 1) * 10, 10));

        return ['status' => 1, 'size' => max(1, count($all)), 'ranking_list' => $list];
    }

    /** PVPService.getMyRanking(key, characterId) -> my_ranking_num (-1 when not ranked) */
    public function getMyRanking(Context $ctx): array
    {
        $c = $ctx->character();
        $pos = array_search($c->id, array_map(fn ($r) => (int) $r->id, PvpRecords::ranking((int) config('game.pvp.ranking_size'))), true);

        return ['status' => 1, 'my_ranking_num' => $pos === false ? -1 : $pos + 1];
    }

    /** PVPService.buyTournamentTicket(key, count 1-10) — 10 tokens per ticket. */
    public function buyTournamentTicket(Context $ctx): array
    {
        $c = $ctx->character();
        $count = $ctx->int(1, 1, 10);
        GameDb::transaction(function () use ($c, $count) {
            Wallet::spend($c, 0, $count * (int) config('game.pvp.ticket_tokens'), 'pvp.ticket');
            PvpRecords::addTickets($c->id, $count);
        });
        $balance = Wallet::tokens($c->user_id);

        return ['status' => 1, 'tickets' => PvpRecords::forClient($c)['pvp_ticket'], 'update_inventory' => ['token' => $balance, 'total_token' => $balance]];
    }

    /**
     * PVPService.pvpFinishRecord(key, json, 0) — the client's own report of a match
     * against the AI. Live matches are recorded by pvp-server, so this never
     * changes records or gives anything.
     */
    public function pvpFinishRecord(Context $ctx): array
    {
        $c = $ctx->character();

        return ['status' => 1, 'result' => ['data' => ['currency_gain_list' => [(string) $c->id => 0]]]];
    }

    // ---------------------------------------------------------------------

    /** [{ip, port, name}] — the address the client connects to (ip carries https:// on a secure site). */
    public static function serverList(): array
    {
        $cfg = config('game.pvp');
        if (empty($cfg['enabled'])) {
            return [];
        }
        $at = self::address();

        return [[
            'ip' => ($at['secure'] ? 'https://' : '') . $at['host'],
            'port' => $at['port'],
            'name' => (string) $cfg['name'],
        ]];
    }

    /**
     * The public address of the Arena and chat sockets. The client joins ip:port and Ruffle tunnels
     * that host:port through the site (WebClient socketProxy), so both must be the address the
     * page runs on: GAME_PVP_HOST / _PORT / _SECURE when set, otherwise APP_URL's own parts.
     *
     * @return array{host: string, port: int, secure: bool}
     */
    public static function address(): array
    {
        $cfg = (array) config('game.pvp');
        $site = parse_url((string) config('app.url')) ?: [];
        $secure = $cfg['secure'] ?? null;
        $secure = $secure === null || $secure === ''
            ? strtolower((string) ($site['scheme'] ?? 'http')) === 'https'
            : filter_var($secure, FILTER_VALIDATE_BOOLEAN);
        $host = trim((string) ($cfg['host'] ?? ''));
        $port = (int) ($cfg['port'] ?? 0);

        return [
            'host' => $host !== '' ? $host : (string) ($site['host'] ?? '127.0.0.1'),
            'port' => $port > 0 ? $port : (int) ($site['port'] ?? ($secure ? 443 : 80)),
            'secure' => $secure,
        ];
    }

    private static function status(): array
    {
        $cfg = config('game.pvp');

        return [
            'status' => 1,
            'pvpstatus' => ['status' => !empty($cfg['enabled']), 'mode' => array_values(array_map('boolval', (array) $cfg['modes']))],
        ];
    }
}
