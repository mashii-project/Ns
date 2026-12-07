<?php

namespace App\Game\Seasons\Rules;

use App\Game\Support\GameDb;
use App\Models\AccountBan;
use App\Models\SeasonAudit;
use App\Models\User;
use Illuminate\Support\Collection;

/**
 * A banned account leaves the standings (all its points, weight 3): banned now, or banned during
 * the season (App\Support\AntiCheat; a ban lifted by staff or by an accepted appeal does not
 * count). In a clan, the reputation its banned members won does not count (weight 0: the clan
 * itself keeps its place), and they get no reward (Kinds\ClanKind).
 */
final class BannedAccounts extends Rule
{
    public const KEY = 'banned';

    public const WEIGHT = 3;

    public static function title(): string
    {
        return 'Banned account';
    }

    public static function scan(SeasonAudit $audit, Collection $entries): array
    {
        $out = [];
        $chars = $entries->where('subject_type', 'character');
        $banned = self::bannedUsers($audit, $chars->pluck('user_id')->filter()->unique()->values()->all());
        foreach ($chars as $e) {
            if (isset($banned[$e->user_id])) {
                $out[] = ['entry_id' => (int) $e->id, 'points' => (int) $e->points,
                    'evidence' => ['count' => 1, 'items' => [['at' => (string) $banned[$e->user_id]]]]];
            }
        }

        $clans = $entries->where('subject_type', 'clan')->keyBy('subject_id');
        if ($clans->isEmpty()) {
            return $out;
        }
        $battles = GameDb::table('clan_battles as b')->join('characters as c', 'c.id', '=', 'b.character_id')
            ->where('b.season', (int) $audit->ref)->where('b.result', 1)->whereIn('b.clan_id', $clans->keys())
            ->get(['b.id', 'b.clan_id', 'b.reputation', 'b.finished_at', 'c.user_id', 'c.name']);
        $bannedUsers = self::bannedUsers($audit, $battles->pluck('user_id')->unique()->values()->all());
        $found = [];
        foreach ($battles as $b) {
            if (isset($bannedUsers[$b->user_id]) && (int) $b->reputation > 0) {
                $id = $clans[$b->clan_id]->id;
                $found[$id]['points'] = ($found[$id]['points'] ?? 0) + (int) $b->reputation;
                $found[$id]['items'][] = ['battle' => (int) $b->id, 'at' => (string) $b->finished_at, 'member' => (string) $b->name, 'points' => (int) $b->reputation];
            }
        }

        return [...$out, ...self::collect($found, 0)];
    }

    /** user id => when the ban began: banned now, or by a ban that started during the season and stands. */
    private static function bannedUsers(SeasonAudit $audit, array $userIds): array
    {
        $out = User::whereIn('id', $userIds)->whereNotNull('banned_at')->get()->filter->isBanned()->mapWithKeys(fn ($u) => [$u->id => (string) $u->banned_at])->all();
        $since = \App\Game\Seasons\Kinds\Kind::for($audit->kind)->startedAt($audit->ref)->setTimezone(config('app.timezone'));
        foreach (AccountBan::whereIn('user_id', $userIds)->whereNull('lifted_at')->where('starts_at', '>=', $since)->get(['user_id', 'starts_at']) as $b) {
            $out[$b->user_id] ??= (string) $b->starts_at;
        }

        return $out;
    }
}
