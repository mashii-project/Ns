<?php

namespace App\Game\Support;

use App\Models\Character;
use App\Support\AntiCheat;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

/**
 * Every rewarded battle must be started on the server first. The start hands
 * out a one-time battle id; the finish must present it, match what was started
 * and come after a minimum fight time. This stops replayed, parallel and
 * scripted "instant win" finishes. A rejected finish is an anti-cheat signal
 * (App\Support\AntiCheat); a finished fight is kept for the play-pattern checks.
 */
final class BattleGuard
{
    private const TTL = 7200;            // a started battle may be finished within 2 hours

    /** Fight time of the last finish() in this request (BattleAudit reads it). */
    public static float $lastElapsed = 0.0;

    public static function start(Character $c, string $kind, string $ref): string
    {
        $id = bin2hex(random_bytes(8));
        Cache::put(self::key($c), ['id' => $id, 'kind' => $kind, 'ref' => $ref, 't' => microtime(true)], self::TTL);

        return $id;
    }

    /**
     * Finish the battle started with $battleId. Returns false (and logs) when the
     * finish does not belong to a live start or comes too fast.
     */
    public static function finish(Character $c, string $kind, string $ref, mixed $battleId, float $minSeconds = 4.0): bool
    {
        $started = Cache::pull(self::key($c));
        $ok = is_array($started)
            && is_string($battleId) && hash_equals($started['id'], $battleId)
            && $started['kind'] === $kind && $started['ref'] === $ref;
        $why = $ok ? null : 'no_start';
        $elapsed = $ok ? microtime(true) - $started['t'] : 0.0;
        self::$lastElapsed = $elapsed;
        if ($ok && $elapsed < $minSeconds) {
            [$ok, $why] = [false, 'too_fast'];
        }
        if ($ok) {
            $hourKey = 'battle-count:' . $c->id . ':' . date('YmdH');
            $n = Cache::increment($hourKey);
            if ($n === 1) {
                Cache::put($hourKey, 1, 3700);
            }
            if ($n > self::hourlyLimit()) {
                [$ok, $why] = [false, 'hourly'];
            }
        }
        if ($ok) {
            Cache::put(self::lastKey($c), ['id' => (string) $battleId, 'kind' => $kind, 't' => time()], self::TTL);
            GameDb::table('battle_finishes')->insert(['character_id' => $c->id, 'kind' => mb_substr($kind, 0, 16), 'seconds' => round($elapsed, 2), 'created_at' => now()]);
        } else {
            Log::channel('game')->warning('battle finish rejected', [
                'char' => $c->id, 'kind' => $kind, 'ref' => $ref,
                'started' => is_array($started) ? $started['kind'] . ':' . $started['ref'] : null,
                'elapsed' => round($elapsed, 2),
            ]);
            self::signal($c, (string) $why, $kind, $elapsed, $minSeconds, $battleId);
        }

        return $ok;
    }

    /**
     * Finish a battle the client fights without a server battle id (friend challenges).
     * Returns the started ref, or null when no such battle was started (or it came too fast).
     */
    public static function finishAny(Character $c, string $kind, float $minSeconds = 4.0): ?string
    {
        $started = self::peek($c);
        if ($started === null || $started['kind'] !== $kind) {
            Log::channel('game')->warning('battle finish rejected', ['char' => $c->id, 'kind' => $kind, 'started' => $started['kind'] ?? null]);
            self::signal($c, 'no_start', $kind, 0.0, $minSeconds, null);

            return null;
        }

        return self::finish($c, $kind, $started['ref'], $started['id'], $minSeconds) ? $started['ref'] : null;
    }

    /** Rewarded finishes per character per hour (Site Settings: game.battle_max_per_hour; 0 = no limit). */
    private static function hourlyLimit(): int
    {
        $limit = (int) config('genjutsu.battle.max_per_hour', 180);

        return $limit <= 0 ? PHP_INT_MAX : max(30, $limit);
    }

    /**
     * A rejected finish as an anti-cheat signal. The same finish sent again (a retry after a
     * network error) is not one; a win only a little too fast weighs less than an impossible one.
     */
    private static function signal(Character $c, string $why, string $kind, float $elapsed, float $min, mixed $battleId): void
    {
        $user = (int) $c->user_id;
        if ($why === 'no_start') {
            $last = Cache::get(self::lastKey($c));
            $retry = is_array($last) && ($battleId !== null ? $last['id'] === (string) $battleId : $last['kind'] === $kind && time() - $last['t'] < 60);
            if (!$retry) {
                AntiCheat::signal($user, (int) $c->id, 'battle_no_start', 1, ['kind' => $kind]);
            }
        } elseif ($why === 'too_fast') {
            AntiCheat::signal($user, (int) $c->id, 'battle_too_fast', $elapsed < $min / 2 ? 3 : 1, ['kind' => $kind, 'seconds' => round($elapsed, 2), 'min' => $min]);
        } elseif ($why === 'hourly' && Cache::add('battle-hourly-signal:' . $c->id . ':' . date('YmdH'), 1, 3700)) {
            AntiCheat::signal($user, (int) $c->id, 'battle_hourly', 1, ['kind' => $kind, 'limit' => self::hourlyLimit()]);
        }
    }

    private static function lastKey(Character $c): string
    {
        return 'battle-last:' . $c->id;
    }

    /**
     * End a started battle that pays nothing (an Encyclopedia practice battle): no finish is
     * counted or logged. Returns its ref, or null when no battle of that kind was started.
     */
    public static function drop(Character $c, string $kind): ?string
    {
        $started = self::peek($c);
        if ($started === null || $started['kind'] !== $kind) {
            return null;
        }
        Cache::forget(self::key($c));

        return (string) $started['ref'];
    }

    /** The battle started and not finished yet, if any. */
    public static function peek(Character $c): ?array
    {
        $started = Cache::get(self::key($c));

        return is_array($started) ? $started : null;
    }

    /** Remember a one-time fact about the running battle (e.g. "daily task counted"). */
    public static function tag(Character $c, string $tag): void
    {
        if ($started = self::peek($c)) {
            $started[$tag] = true;
            Cache::put(self::key($c), $started, self::TTL);
        }
    }

    private static function key(Character $c): string
    {
        return 'battle:' . $c->id;
    }
}
