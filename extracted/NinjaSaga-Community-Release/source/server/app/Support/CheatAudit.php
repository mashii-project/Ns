<?php

namespace App\Support;

use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Services\GearService;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

/**
 * Impossible states across every account, found from the records alone (php artisan anticheat:audit,
 * and once a day by the anti-cheat job, which flags new findings for staff). Each finding has a
 * character, a kind, a short detail and a weight (how sure it is a cheat or bug abuse):
 *
 *  gear_above_level    equipped weapon, back item, accessory or ported jutsu above the ninja's level
 *  staff_item          an item no player may own (GameData::STAFF_ONLY, level NEVER)
 *  equipped_not_owned  equipped gear or jutsu that is not in the bag
 *  attributes          attribute points above the level or above an element's limit
 *  level_xp            a level the XP total does not reach, or above the rank's cap
 *  daily_repeat        a daily mission paid more than once in a game day
 *  battle_rate         more rewarded battles in an hour than a person can fight
 *  battle_audit        won battles whose signed flow log failed the server's check
 *  token_gap           tokens on the account that no ledger line explains
 *  gold_gap            far more gold than the ledger shows coming in
 */
final class CheatAudit
{
    /** @return list<array{character: int, user: int, name: string, kind: string, weight: int, detail: string}> */
    public static function run(int $days = 7): array
    {
        $since = now()->subDays($days);
        $out = [];
        $chars = GameDb::table('characters')->whereNull('deleted_at')->get();
        $items = GameDb::table('character_items')->get()->groupBy('character_id');
        // staff pets (the pet table is apart from the bag)
        foreach (GameDb::table('character_pets')->get(['character_id', 'pet_id']) as $p) {
            if (GameData::blocked('pet', (int) $p->pet_id)) {
                $owner = $chars->firstWhere('id', $p->character_id);
                $out[] = ['character' => (int) $p->character_id, 'user' => (int) ($owner->user_id ?? 0), 'name' => (string) ($owner->name ?? '?'),
                    'kind' => 'staff_item', 'weight' => 5, 'detail' => 'pet:' . (int) $p->pet_id];
            }
        }
        $tz = (string) config('genjutsu.game_timezone');
        $missions = GameData::get('missions');
        $staff = array_flip(GameData::STAFF_ONLY);

        foreach ($chars as $c) {
            $add = function (string $kind, int $weight, string $detail) use (&$out, $c) {
                $out[] = ['character' => (int) $c->id, 'user' => (int) $c->user_id, 'name' => (string) $c->name, 'kind' => $kind, 'weight' => $weight, 'detail' => $detail];
            };
            $level = (int) $c->level;
            $bag = [];
            foreach ($items[$c->id] ?? [] as $it) {
                $bag[$it->category][(int) $it->item_id] = true;
                if (isset($staff[$it->category . ':' . $it->item_id]) || GameData::blocked((string) $it->category, (int) $it->item_id)) {
                    $add('staff_item', 5, "$it->category:$it->item_id");
                } elseif (in_array($it->category, ['weapon', 'skill'], true) && (int) $it->item_id >= 20000) {
                    $d = $it->category === 'weapon' ? GameData::weapon('wpn' . $it->item_id) : GameData::skill('skill' . $it->item_id);
                    if ($d && (int) $d['level'] >= GameData::NEVER) {
                        $add('staff_item', 5, "$it->category:$it->item_id never obtainable");
                    }
                }
            }

            // equipped gear: owned and within the level
            foreach (['weapon' => ['equipped_weapon', 'wpn', 'weapon'], 'back' => ['equipped_back_item', 'back', 'backItem'], 'accessory' => ['equipped_accessory', 'acsy', 'accessory']] as $cat => [$col, $prefix, $fn]) {
                $id = (int) $c->{$col};
                if ($id <= 0 || ($cat === 'weapon' && $id === 1)) {
                    continue;
                }
                if (empty($bag[$cat][$id])) {
                    $add('equipped_not_owned', 4, "$prefix$id");
                }
                $d = GameData::$fn($prefix . $id);
                if ($d && (int) ($d['level'] ?? 1) > $level) {
                    $add('gear_above_level', 3, "$prefix$id needs " . (int) $d['level']);
                }
            }
            foreach (array_filter(array_map('intval', explode(',', (string) $c->equipped_skills))) as $sid) {
                if ($sid >= 3000 && $sid < 4000) {
                    continue;   // senjutsu
                }
                if (empty($bag['skill'][$sid]) && $sid !== \App\Game\Services\ExamService::classSkill(\App\Models\Character::find($c->id))) {
                    $add('equipped_not_owned', 4, "skill$sid");
                }
                $d = $sid >= 20000 ? GameData::skill('skill' . $sid) : null;
                if ($d && (int) $d['level'] > $level) {
                    $add('gear_above_level', 3, "skill$sid needs " . (int) $d['level']);
                }
            }

            // attribute points
            $points = 0;
            foreach (GearService::ATTRIBUTE_LIMIT as $attr => $limit) {
                $points += (int) $c->{$attr};
                if ((int) $c->{$attr} > $limit) {
                    $add('attributes', 4, "$attr " . (int) $c->{$attr} . " > $limit");
                }
            }
            if ($points > $level) {
                $add('attributes', 4, "$points points at level $level");
            }

            // level against xp and the rank's cap
            $model = \App\Models\Character::find($c->id);
            if ($level > Leveling::levelForXp((int) $c->xp) || ($model && $level > $model->levelCap())) {
                $add('level_xp', 4, "level $level, xp " . (int) $c->xp);
            }
        }

        // daily missions paid twice in a game day, and battles per hour; repeats before a character's
        // rollback.daily_repeat line were taken back by it, so they are no finding anymore
        $perDay = [];
        $perHour = [];
        $rolledBack = GameDb::table('game_ledger')->where('action', 'rollback.daily_repeat')
            ->selectRaw('character_id, max(created_at) t')->groupBy('character_id')->pluck('t', 'character_id');
        foreach (GameDb::table('game_ledger')->where('created_at', '>=', $since)->where('action', 'like', 'mission.msn%')->get(['character_id', 'action', 'created_at']) as $r) {
            if (isset($rolledBack[$r->character_id]) && (string) $r->created_at <= (string) $rolledBack[$r->character_id]) {
                continue;
            }
            $at = CarbonImmutable::parse($r->created_at)->setTimezone($tz);
            $id = substr($r->action, 8);
            if (!empty($missions[$id]['daily'])) {
                $k = $r->character_id . '|' . $id . '|' . $at->toDateString();
                $perDay[$k] = ($perDay[$k] ?? 0) + 1;
            }
        }
        foreach (GameDb::table('battle_finishes')->where('created_at', '>=', $since)->get(['character_id', 'created_at']) as $r) {
            $k = $r->character_id . '|' . substr((string) $r->created_at, 0, 13);
            $perHour[$k] = ($perHour[$k] ?? 0) + 1;
        }
        $names = $chars->keyBy('id');
        $byChar = function (int $id, string $kind, int $w, string $d) use (&$out, $names): void {
            $out[] = ['character' => $id, 'user' => (int) ($names[$id]->user_id ?? 0), 'name' => (string) ($names[$id]->name ?? '?'), 'kind' => $kind, 'weight' => $w, 'detail' => $d];
        };
        foreach ($perDay as $k => $n) {
            if ($n > 1) {
                [$cid, $mid, $day] = explode('|', $k);
                $byChar((int) $cid, 'daily_repeat', 3, "$mid x$n on $day");
            }
        }
        $hourLimit = (int) config('genjutsu.audit.battles_per_hour', 90);
        foreach ($perHour as $k => $n) {
            if ($n > $hourLimit) {
                [$cid, $hour] = explode('|', $k);
                $byChar((int) $cid, 'battle_rate', 2, "$n battles in hour $hour");
            }
        }

        // failed battle checks (BattleAudit::ENFORCED), and hits far above the damage limit (a note: the
        // battle paid, since effects that take a share of the enemy's HP can do that too)
        foreach (GameDb::table('battle_audits')->where('created_at', '>=', $since)
            ->where(fn ($q) => $q->where('ok', false)->orWhere('max_ratio', '>=', (int) (\App\Game\Support\BattleAudit::ABSURD * 100)))
            ->selectRaw('character_id, ok, reason, count(*) n, max(max_hit) hit, max(max_ratio) ratio')->groupBy('character_id', 'ok', 'reason')->get() as $r) {
            if ((bool) $r->ok) {
                $byChar((int) $r->character_id, 'battle_audit', 1, "hit {$r->ratio}% of the limit x$r->n (strongest hit $r->hit)");

                continue;
            }
            $byChar((int) $r->character_id, 'battle_audit', (\App\Game\Support\BattleAudit::ENFORCED[$r->reason] ?? 0) >= 4 ? 4 : 2,
                "$r->reason x$r->n (strongest hit $r->hit)");
        }

        // tokens no ledger line explains
        $last = DB::table('token_ledger')->selectRaw('user_id, max(id) id')->groupBy('user_id')->pluck('id', 'user_id');
        $after = $last->isEmpty() ? collect() : DB::table('token_ledger')->whereIn('id', $last->values())->pluck('balance_after', 'user_id');
        foreach (User::where('tokens', '>', 0)->get(['id', 'username', 'tokens']) as $u) {
            $expected = (int) ($after[$u->id] ?? 0);
            if ((int) $u->tokens > $expected + 10) {
                $cid = (int) ($chars->firstWhere('user_id', $u->id)->id ?? 0);
                $out[] = ['character' => $cid, 'user' => (int) $u->id, 'name' => (string) $u->username, 'kind' => 'token_gap', 'weight' => 3,
                    'detail' => (int) $u->tokens . ' tokens, ledger ends at ' . $expected];
            }
        }

        // gold: more than everything the ledger paid in (start money + generous room for untracked small gains)
        $income = GameDb::table('game_ledger')->where('gold', '>', 0)->selectRaw('character_id, sum(gold) g')->groupBy('character_id')->pluck('g', 'character_id');
        foreach ($chars as $c) {
            $in = (int) ($income[$c->id] ?? 0);
            if ((int) $c->gold > ($in + 50000) * 1.5) {
                $byChar((int) $c->id, 'gold_gap', 2, (int) $c->gold . ' gold, ledger income ' . $in);
            }
        }

        usort($out, fn ($a, $b) => [$b['weight'], $a['character']] <=> [$a['weight'], $b['character']]);

        return $out;
    }

    /**
     * Flags each new finding of the day for staff (AntiCheat signal with weight 0: no ban by itself;
     * staff decide). Returns how many were new.
     */
    public static function flag(): int
    {
        $new = 0;
        foreach (self::run(2) as $f) {
            if ($f['user'] <= 0) {
                continue;
            }
            $key = 'audit_' . $f['kind'];
            $exists = \App\Models\CheatSignal::where('user_id', $f['user'])->where('kind', $key)
                ->where('created_at', '>=', now()->subDay())->where('detail->detail', $f['detail'])->exists();
            if (!$exists) {
                AntiCheat::signal($f['user'], $f['character'] ?: null, $key, 0, ['detail' => $f['detail'], 'weight' => $f['weight']]);
                $new++;
            }
        }

        return $new;
    }
}
