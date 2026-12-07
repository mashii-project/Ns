<?php

namespace App\Game\Support;

use App\Models\Character;
use Illuminate\Support\Facades\DB;

/**
 * Classic clans: data access and the rules shared by ClanService, ClanManagement and
 * ClanWar. Reputation belongs to a clan season (game.seasons.clan_days): the first
 * time a clan or member is touched in a new season its counters start from zero,
 * after the finished season's standings were archived and rewarded (ClanSeason).
 */
final class Clans
{
    /** ClanData.BUILDING_DATA: id => [gold per level, tokens per level, bonus per level] */
    public const BUILDINGS = [
        1 => ['gold' => [1000000, 2000000, 0], 'token' => [0, 0, 4000], 'bonus' => 10],   // Ramen: stamina per tick
        2 => ['gold' => [1000000, 2000000, 0], 'token' => [0, 0, 4000], 'bonus' => 30],   // Hot Spring: HP %
        3 => ['gold' => [1000000, 2000000, 0], 'token' => [0, 0, 4000], 'bonus' => 30],   // Temple: CP %
        4 => ['gold' => [1000000, 2000000, 0], 'token' => [0, 0, 4000], 'bonus' => 30],   // Training Hall: damage %
    ];
    public const TICK = 1800;   // stamina refills at :00 and :30

    public static function cfg(string $key): mixed
    {
        return config('game.clan.' . $key);
    }

    public static function season(): int
    {
        return Seasons::number('clan');
    }

    /** The member row of a character (stamina refilled, season rolled), or null. */
    public static function member(Character|int $c): ?object
    {
        $id = $c instanceof Character ? (int) $c->id : $c;
        $m = GameDb::table('clan_members')->where('character_id', $id)->first();
        if (!$m) {
            return null;
        }
        $clan = self::clan((int) $m->clan_id);
        if (!$clan) {   // clan gone: the membership goes with it
            GameDb::table('clan_members')->where('character_id', $id)->delete();

            return null;
        }

        return self::settleMember($m, $clan);
    }

    /** A clan row with its season counters current. */
    public static function clan(int $id): ?object
    {
        $clan = GameDb::table('clans')->where('id', $id)->first();
        if (!$clan) {
            return null;
        }
        $season = self::season();
        if ((int) $clan->season !== $season) {
            ClanSeason::archiveUpTo($season - 1);
            GameDb::table('clans')->where('id', $id)->where('season', '!=', $season)
                ->update(['season' => $season, 'reputation' => 0, 'today' => null, 'today_reputation' => 0, 'today_bonus' => false, 'tournament' => 0]);
            $clan = GameDb::table('clans')->where('id', $id)->first();
        }
        $today = self::today();
        if ((string) $clan->today !== $today) {
            GameDb::table('clans')->where('id', $id)->update(['today' => $today, 'today_reputation' => 0, 'today_bonus' => false]);
            $clan->today = $today;
            $clan->today_reputation = 0;
            $clan->today_bonus = 0;
        }

        return $clan;
    }

    /** Stamina refill since the stored time; a new season clears the member's reputation. */
    private static function settleMember(object $m, object $clan): object
    {
        $now = time();
        $update = [];
        if ((int) $m->season !== (int) $clan->season) {
            $update += ['season' => (int) $clan->season, 'reputation_gain' => 0];
            $m->reputation_gain = 0;
        }
        $ticks = intdiv($now, self::TICK) - intdiv(max(0, (int) $m->stamina_at), self::TICK);
        if ($m->stamina_at && $ticks > 0 && $m->stamina < $m->max_stamina) {
            $per = (int) self::cfg('stamina_per_tick') + self::buildingBonus($clan, 1);
            $m->stamina = min((int) $m->max_stamina, (int) $m->stamina + $ticks * $per);
            $update['stamina'] = $m->stamina;
        }
        if (!$m->stamina_at || $ticks > 0) {
            $update['stamina_at'] = $now;
            $m->stamina_at = $now;
        }
        if ($update) {
            GameDb::table('clan_members')->where('character_id', $m->character_id)->update($update);
        }

        return $m;
    }

    /** [{id, level}] (ClanData.BUILDING_DATA ids) */
    public static function buildings(object $clan): array
    {
        $out = [];
        foreach ((array) json_decode((string) $clan->buildings, true) as $id => $level) {
            if ((int) $level > 0) {
                $out[] = ['id' => (int) $id, 'level' => (int) $level];
            }
        }

        return $out;
    }

    public static function buildingLevel(object $clan, int $id): int
    {
        $levels = (array) json_decode((string) $clan->buildings, true);

        return (int) ($levels[$id] ?? 0);
    }

    public static function buildingBonus(object $clan, int $id): int
    {
        return self::buildingLevel($clan, $id) * self::BUILDINGS[$id]['bonus'];
    }

    public static function memberCount(int $clanId): int
    {
        return GameDb::table('clan_members')->where('clan_id', $clanId)->count();
    }

    /** clan_data as ClanPanel reads it (ClanData keys). */
    public static function clientData(object $clan, ?object $member = null): array
    {
        $master = Character::find($clan->master_id);
        $data = [
            'id' => (int) $clan->id,
            'name' => (string) $clan->name,
            'master_id' => (string) $clan->master_id,
            'master_name' => (string) ($master->name ?? ''),
            'member_slots' => (int) $clan->member_slots,
            'tournament' => (int) $clan->tournament,
            'reputation' => (int) $clan->reputation,
            'gold' => (int) $clan->gold,
            'token' => (int) $clan->tokens,
            'member_number' => self::memberCount((int) $clan->id),
            'announcement' => (string) ($clan->announcement ?? ''),
            'new_request' => GameDb::table('clan_requests')->where('clan_id', $clan->id)->exists(),
        ];
        if ($member) {
            $data['character_stamina'] = (int) $member->stamina;
            $data['character_max_stamina'] = (int) $member->max_stamina;
        }

        return $data;
    }

    /** One row of a clan list (war list, clan list, search). */
    public static function listRow(object $clan): array
    {
        return [
            'id' => (int) $clan->id,
            'name' => (string) $clan->name,
            'master_name' => (string) (Character::whereKey($clan->master_id)->value('name') ?? ''),
            'member_number' => self::memberCount((int) $clan->id),
            'member_slots' => (int) $clan->member_slots,
            'reputation' => (int) $clan->reputation,
        ];
    }

    public static function history(int $clanId, int $type, string $data): void
    {
        GameDb::table('clan_history')->insert(['clan_id' => $clanId, 'type' => $type, 'type_data' => mb_substr($data, 0, 200), 'created_at' => now()]);
    }

    /** Join a clan (no checks here). */
    public static function addMember(int $clanId, int $characterId): void
    {
        GameDb::table('clan_members')->insert([
            'character_id' => $characterId, 'clan_id' => $clanId,
            'stamina' => (int) self::cfg('start_stamina'), 'max_stamina' => (int) self::cfg('start_stamina'),
            'stamina_at' => time(), 'season' => self::season(), 'joined_at' => now(),
        ]);
        GameDb::table('clan_requests')->where('character_id', $characterId)->delete();
    }

    /** Clan reputation, the member's share, the daily board bonus. Returns the bonus given. */
    public static function addReputation(object $clan, int $characterId, int $rep): int
    {
        GameDb::table('clans')->where('id', $clan->id)->increment('reputation', $rep, ['today_reputation' => DB::raw('today_reputation + ' . $rep)]);
        GameDb::table('clan_members')->where('character_id', $characterId)->increment('reputation_gain', $rep);
        $row = GameDb::table('clans')->where('id', $clan->id)->first(['today_reputation', 'today_bonus']);
        $target = (int) self::cfg('daily_target');
        if (!$row->today_bonus && (int) $row->today_reputation >= $target
            && GameDb::table('clans')->where('id', $clan->id)->where('today_bonus', false)->update(['today_bonus' => true]) === 1) {
            $bonus = (int) self::cfg('daily_bonus');
            GameDb::table('clans')->where('id', $clan->id)->increment('reputation', $bonus);

            return $bonus;
        }

        return 0;
    }

    public static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }

    /** Seconds until the clan season ends. */
    public static function remainingTime(): int
    {
        $s = Seasons::current('clan');

        return max(0, (int) now()->diffInSeconds($s['end'], false));
    }
}
