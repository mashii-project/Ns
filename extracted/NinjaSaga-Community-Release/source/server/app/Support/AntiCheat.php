<?php

namespace App\Support;

use App\Game\Support\GameDb;
use App\Models\AccountBan;
use App\Models\CheatSignal;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

/**
 * Anti-cheat. The server stays the authority: rewards, battles and prices are its own numbers,
 * and a battle must be started on the server and take a real fight's time (BattleGuard). On top:
 *  - signal(): what the server catches is written down with a weight (cheat_signals). Only what a
 *    normal client cannot do weighs anything; patterns a person could also show are flags
 *    (weight 0) for staff to look at.
 *  - When the last 24 hours weigh genjutsu.anticheat.ban_score or more, the account is banned by
 *    the graded steps (anticheat.ban_steps: 24 hours, 7 days, permanent). Staff accounts are
 *    only flagged.
 *  - Every ban can be appealed from the login screen; staff decide in the admin panel (Bans).
 *  - scan() (job "anticheat", hourly): play patterns, bans that ran out, old records.
 */
final class AntiCheat
{
    /** What each signal is called in the admin panel. */
    public const KINDS = [
        'battle_too_fast' => 'Battle won faster than possible',
        'battle_no_start' => 'Battle finished without a start',
        'battle_hourly' => 'Too many battles in an hour',
        'bad_checksum' => 'Forged request',
        'nonstop_play' => 'Played 20 hours or more in a day',
        'regular_timing' => 'Machine-like timing',
        'damage_alarm' => 'Client damage alarm',
        // the server's check of the battle log (App\Game\Support\BattleAudit)
        'battle_log_signature' => 'Battle log changed on the way',
        'battle_no_log' => 'Battle log removed',
        'battle_bad_log' => 'Broken battle log',
        'battle_gear_mismatch' => 'Fought with gear it never had',
        'battle_weapon_mismatch' => 'Attacked with a weapon it never had',
        'battle_unowned_skill' => 'Used a jutsu it never had',
        'battle_staff_gear' => 'Staff gear in battle',
        'battle_staff_gear_owned' => 'Staff gear in the bag used in battle',
        'battle_too_fast_for_rounds' => 'Rounds faster than possible',
        'battle_damage_too_high' => 'Hit far above the damage limit (check)',
    ];

    public static function signal(int $userId, ?int $characterId, string $kind, int $weight, array $detail = []): ?CheatSignal
    {
        if (!config('genjutsu.anticheat.enabled', true) || $userId <= 0) {
            return null;
        }
        $signal = CheatSignal::create(['user_id' => $userId, 'character_id' => $characterId, 'kind' => $kind,
            'weight' => max(0, $weight), 'detail' => $detail, 'ip' => request()?->ip()]);
        Log::channel('game')->warning('cheat signal', ['user' => $userId, 'char' => $characterId, 'kind' => $kind, 'weight' => $weight]);
        if ($weight > 0) {
            self::evaluate($userId);
        }

        return $signal;
    }

    /** The weight of the signals of the last 24 hours that did not lead to a ban yet. */
    public static function score(int $userId): int
    {
        return (int) CheatSignal::where('user_id', $userId)->whereNull('ban_id')->where('created_at', '>=', now()->subDay())->sum('weight');
    }

    /** Bans by the graded steps when the last 24 hours weigh ban_score or more. */
    public static function evaluate(int $userId): ?AccountBan
    {
        $limit = (int) config('genjutsu.anticheat.ban_score', 9);
        $recent = CheatSignal::where('user_id', $userId)->whereNull('ban_id')->where('weight', '>', 0)->where('created_at', '>=', now()->subDay())->get();
        if ($limit <= 0 || (int) $recent->sum('weight') < $limit) {
            return null;
        }
        $user = User::find($userId);
        if ($user === null || $user->isBanned() || $user->isStaff()) {
            return null;
        }
        $ban = self::ban($user, null, 'Automatic: the game found play that is not possible with the normal game.', true,
            ['score' => (int) $recent->sum('weight'), 'signals' => $recent->groupBy('kind')->map->count()->all()]);
        CheatSignal::whereIn('id', $recent->pluck('id'))->update(['ban_id' => $ban->id]);

        return $ban;
    }

    /**
     * Bans an account. $level null takes the next graded step; staff may give the length ($until,
     * or $permanent) themselves. The account is signed out of the game and the website.
     */
    public static function ban(User $user, ?int $level, string $reason, bool $automatic, array $evidence = [], ?int $staffId = null,
        ?CarbonImmutable $until = null, bool $permanent = false): AccountBan
    {
        $level ??= self::nextLevel($user);
        $hours = $level > 0 ? config("genjutsu.anticheat.ban_steps.$level") : null;
        $ends = $permanent ? null : ($until ?? ($hours === null ? null : now()->toImmutable()->addHours((int) $hours)));
        $ban = AccountBan::create(['user_id' => $user->id, 'level' => $level, 'reason' => mb_substr($reason, 0, 255), 'automatic' => $automatic,
            'evidence' => $evidence, 'starts_at' => now(), 'ends_at' => $ends, 'created_by' => $staffId]);
        $user->ban($reason, $ends);

        return $ban;
    }

    /** 1, 2 or 3: the step after the account's earlier bans (appeals that were accepted do not count). */
    public static function nextLevel(User $user): int
    {
        $before = AccountBan::where('user_id', $user->id)->where('level', '>', 0)
            ->where(fn ($q) => $q->whereNull('appeal_status')->orWhere('appeal_status', '!=', 'accepted'))->count();

        return min(3, $before + 1);
    }

    /** The ban that keeps the account out now, if any. */
    public static function currentBan(User $user): ?AccountBan
    {
        return AccountBan::where('user_id', $user->id)->whereNull('lifted_at')
            ->where(fn ($q) => $q->whereNull('ends_at')->orWhere('ends_at', '>', now()))->latest('id')->first();
    }

    public static function lift(AccountBan $ban, ?int $staffId, string $note): void
    {
        $ban->update(['lifted_at' => now(), 'lifted_by' => $staffId, 'lift_note' => mb_substr($note, 0, 255)]);
        $user = $ban->user;
        if ($user !== null && self::currentBan($user) === null) {
            $user->unban();
        }
    }

    /** The player's appeal of a ban (once). */
    public static function appeal(AccountBan $ban, string $message): void
    {
        if ($ban->appeal_status !== null) {
            throw ValidationException::withMessages(['message' => 'You have already appealed this ban.']);
        }
        $ban->update(['appeal' => mb_substr(trim($message), 0, 1000), 'appeal_status' => 'open', 'appealed_at' => now()]);
    }

    /** Staff answer an appeal; accepting it lifts the ban (and it does not count as a step). */
    public static function decideAppeal(AccountBan $ban, bool $accept, string $reply, ?int $staffId): void
    {
        $ban->update(['appeal_status' => $accept ? 'accepted' : 'rejected', 'appeal_reply' => mb_substr(trim($reply), 0, 1000)]);
        if ($accept && $ban->lifted_at === null) {
            self::lift($ban, $staffId, 'Appeal accepted');
        }
    }

    /**
     * What the login screen shows a banned player: reason, end, and a link to appeal (valid for two
     * hours; it is only made after the right password). Bans from before the ban records get one.
     */
    public static function notice(User $user): array
    {
        $ban = self::currentBan($user) ?? AccountBan::create(['user_id' => $user->id, 'level' => 0, 'reason' => $user->ban_reason,
            'starts_at' => $user->banned_at ?? now(), 'ends_at' => $user->banned_until]);
        [$game, $utc] = $ban->ends_at ? EventTimes::both($ban->ends_at->toImmutable()) : [null, null];

        return [
            'reason' => $ban->reason,
            'until' => $game ? $game . ' ' . GameClock::forView()['label'] . ' · ' . $utc . ' UTC' : null,
            'appeal' => \Illuminate\Support\Facades\URL::temporarySignedRoute('site.ban.appeal', now()->addHours(2), ['ban' => $ban->id]),
            'status' => $ban->appeal_status,
        ];
    }

    /** Accounts seen on the same browser mark or the same IP as this one: [user id => ['devices' => n, 'ips' => n]]. */
    public static function linkedAccounts(int $userId): array
    {
        $mine = \Illuminate\Support\Facades\DB::table('user_traces')->where('user_id', $userId)->get(['ip', 'device']);
        $out = [];
        $devices = $mine->pluck('device')->filter()->unique()->values();
        $ips = $mine->pluck('ip')->filter()->unique()->values();
        foreach (\Illuminate\Support\Facades\DB::table('user_traces')->where('user_id', '!=', $userId)
            ->where(fn ($q) => $q->whereIn('device', $devices)->orWhereIn('ip', $ips))->get(['user_id', 'ip', 'device']) as $t) {
            $out[(int) $t->user_id]['devices'] = ($out[(int) $t->user_id]['devices'] ?? 0) + ($devices->contains($t->device) ? 1 : 0);
            $out[(int) $t->user_id]['ips'] = ($out[(int) $t->user_id]['ips'] ?? 0) + ($ips->contains($t->ip) ? 1 : 0);
        }

        return $out;
    }

    /** Hourly: play patterns of the last 24 hours (flags), bans that ran out, old records. @return list<string> */
    public static function scan(): array
    {
        $done = [];
        $since = now()->subDay();
        $chars = GameDb::table('battle_finishes')->where('created_at', '>=', $since)->groupBy('character_id')
            ->havingRaw('count(*) >= ?', [(int) config('genjutsu.anticheat.bot_min_battles', 60)])->pluck('character_id');
        foreach ($chars as $charId) {
            $times = GameDb::table('battle_finishes')->where('character_id', $charId)->where('created_at', '>=', $since)->orderBy('id')
                ->pluck('created_at')->map(fn ($t) => CarbonImmutable::parse($t, config('app.timezone'))->getTimestamp())->all();
            $userId = (int) GameDb::table('characters')->where('id', $charId)->value('user_id');
            $hours = count(array_unique(array_map(fn ($t) => intdiv($t, 3600), $times)));
            if ($hours >= (int) config('genjutsu.anticheat.bot_active_hours', 20) && self::flagOnce($userId, (int) $charId, 'nonstop_play', ['hours' => $hours, 'battles' => count($times)])) {
                $done[] = "character $charId: nonstop play";
            }
            $gaps = [];
            for ($i = 1, $n = count($times); $i < $n; $i++) {
                $gaps[] = $times[$i] - $times[$i - 1];
            }
            $mean = $gaps ? array_sum($gaps) / count($gaps) : 0;
            $cv = $mean > 0 ? sqrt(array_sum(array_map(fn ($g) => ($g - $mean) ** 2, $gaps)) / count($gaps)) / $mean : 1;
            if ($cv < (float) config('genjutsu.anticheat.bot_regular_cv', 0.08)
                && self::flagOnce($userId, (int) $charId, 'regular_timing', ['battles' => count($times), 'every' => (int) round($mean), 'spread' => round($cv, 3)])) {
                $done[] = "character $charId: machine-like timing";
            }
        }
        foreach (User::whereNotNull('banned_at')->whereNotNull('banned_until')->where('banned_until', '<=', now())->get() as $u) {
            $u->unban();   // a timed ban that ran out
            $done[] = "user {$u->id}: ban over";
        }
        GameDb::table('battle_finishes')->where('created_at', '<', now()->subDays(30))->delete();
        CheatSignal::where('created_at', '<', now()->subDays(180))->delete();

        return $done;
    }

    /** A flag for staff, once a day per character and kind. */
    private static function flagOnce(int $userId, int $characterId, string $kind, array $detail): bool
    {
        if (!Cache::add("cheat-flag:$kind:$characterId", 1, 86400)
            || CheatSignal::where(['character_id' => $characterId, 'kind' => $kind])->where('created_at', '>=', now()->subDay())->exists()) {
            return false;
        }

        return self::signal($userId, $characterId, $kind, 0, $detail) !== null;
    }
}
