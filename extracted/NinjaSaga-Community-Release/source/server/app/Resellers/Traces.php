<?php

namespace App\Resellers;

use App\Models\User;
use App\Models\UserTrace;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Where accounts are used from: the IP address and the browser fingerprint (cookie "gj_dev",
 * made by site.js from canvas, WebGL, audio and a stored token). Kept for every signed-in
 * account so side accounts of a reseller can be spotted. Shared IPs alone are only a reason
 * for a staff check (homes, schools and mobile networks share them).
 */
final class Traces
{
    public static function device(?Request $request): ?string
    {
        $value = $request?->cookie('gj_dev');

        return is_string($value) && preg_match('/^[a-f0-9]{32,64}$/', $value) ? $value : null;
    }

    /** At most once an hour per account, address and device. */
    public static function record(Request $request, User $user): void
    {
        $ip = (string) $request->ip();
        $device = self::device($request) ?? '';
        if ($ip === '' || !Cache::add('trace:' . $user->id . ':' . md5($ip . '|' . $device), true, 3600)) {
            return;
        }

        try {
            $updated = UserTrace::where(['user_id' => $user->id, 'ip' => $ip, 'device' => $device])
                ->update(['hits' => DB::raw('hits + 1'), 'last_seen_at' => now()]);
            if ($updated === 0) {
                UserTrace::create(['user_id' => $user->id, 'ip' => $ip, 'device' => $device, 'first_seen_at' => now(), 'last_seen_at' => now()]);
            }
        } catch (\Throwable) {
            // a race with another request of the same account: the row exists
        }
    }

    /**
     * What two accounts have shared in the last 90 days.
     *
     * @return array{device: bool, ip: bool}
     */
    public static function shared(int $userA, int $userB, ?string $deviceA = null, ?string $ipA = null): array
    {
        $since = now()->subDays(90);
        $of = fn (int $id) => UserTrace::where('user_id', $id)->where('last_seen_at', '>=', $since);

        $devicesB = (clone $of($userB))->where('device', '!=', '')->pluck('device')->all();
        $devicesA = array_filter(array_merge((clone $of($userA))->where('device', '!=', '')->pluck('device')->all(), [$deviceA]));
        $ipsB = (clone $of($userB))->pluck('ip')->all();
        $ipsA = array_filter(array_merge((clone $of($userA))->pluck('ip')->all(), [$ipA]));
        $regB = User::whereKey($userB)->value('registration_ip');
        if ($regB) {
            $ipsB[] = $regB;
        }

        return [
            'device' => array_intersect($devicesA, $devicesB) !== [],
            'ip' => array_intersect($ipsA, $ipsB) !== [],
        ];
    }
}
