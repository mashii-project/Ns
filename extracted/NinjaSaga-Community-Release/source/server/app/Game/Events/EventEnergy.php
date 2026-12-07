<?php

namespace App\Game\Events;

use App\Game\Amf\GameError;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\User;

/**
 * Energy of an event battle (Battle Hearts and the like): a maximum (free / emblem),
 * one point back every refill_seconds, full again for tokens. Gifts from friends may
 * go above the maximum. Every new event occurrence starts full.
 */
final class EventEnergy
{
    /** @return array{n: int, max: int, refill: int} refill = seconds until the next point (0 when full) */
    public static function status(Character $c, User $user, string $event, array $cfg, string $occurrence): array
    {
        return self::change($c, $user, $event, $cfg, $occurrence, fn (array $s) => $s);
    }

    /** Use $n points; throws when there are not enough. */
    public static function spend(Character $c, User $user, string $event, array $cfg, string $occurrence, int $n = 1): array
    {
        return self::change($c, $user, $event, $cfg, $occurrence, function (array $s) use ($n, $cfg) {
            if ($s['n'] < $n) {
                throw new GameError((string) ($cfg['no_energy'] ?? 'You have no Battle Hearts left. Wait for the refill, ask your friends or buy more.'));
            }
            $s['n'] -= $n;

            return $s;
        });
    }

    public static function fill(Character $c, User $user, string $event, array $cfg, string $occurrence): array
    {
        return self::change($c, $user, $event, $cfg, $occurrence, function (array $s) use ($user, $cfg) {
            $s['n'] = max($s['n'], self::max($user, $cfg));

            return $s;
        });
    }

    public static function add(Character $c, User $user, string $event, array $cfg, string $occurrence, int $n): array
    {
        return self::change($c, $user, $event, $cfg, $occurrence, function (array $s) use ($n) {
            $s['n'] += $n;

            return $s;
        });
    }

    public static function max(User $user, array $cfg): int
    {
        return (int) ($cfg['hearts'][$user->isPremium() ? 1 : 0] ?? 5);
    }

    // ---------------------------------------------------------------------

    private static function change(Character $c, User $user, string $event, array $cfg, string $occurrence, callable $fn): array
    {
        $s = State::update($c->id, "event.$event.energy", function (?array $s) use ($user, $cfg, $occurrence, $fn) {
            $s = $fn(self::tick($s, $user, $cfg, $occurrence));
            if ($s['n'] >= self::max($user, $cfg)) {
                $s['t'] = time();   // the refill clock only runs below the maximum
            }

            return $s;
        });

        return self::view($s, $user, $cfg);
    }

    private static function tick(?array $s, User $user, array $cfg, string $occurrence): array
    {
        $max = self::max($user, $cfg);
        $now = time();
        if (!$s || ($s['occ'] ?? '') !== $occurrence) {
            return ['n' => $max, 't' => $now, 'occ' => $occurrence];
        }
        $every = max(60, (int) ($cfg['refill_seconds'] ?? 3600));
        if ($s['n'] < $max) {
            $ticks = intdiv(max(0, $now - (int) $s['t']), $every);
            if ($ticks > 0) {
                $s['n'] = min($max, $s['n'] + $ticks);
                $s['t'] = $s['n'] >= $max ? $now : (int) $s['t'] + $ticks * $every;
            }
        } else {
            $s['t'] = $now;
        }

        return $s;
    }

    private static function view(array $s, User $user, array $cfg): array
    {
        $max = self::max($user, $cfg);
        $every = max(60, (int) ($cfg['refill_seconds'] ?? 3600));

        return [
            'n' => (int) $s['n'],
            'max' => $max,
            'refill' => $s['n'] >= $max ? 0 : max(1, $every - (time() - (int) $s['t'])),
        ];
    }
}
