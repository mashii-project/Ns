<?php

namespace App\Support;

use App\Mail\AccountActionMail;
use App\Models\GameSession;
use App\Models\LoginEvent;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Validation\ValidationException;

/**
 * Account security on the website:
 *  - every sign-in attempt is kept (login_events; staff ones marked) and the owner gets an e-mail
 *    when their account is signed in from a browser it was never used on;
 *  - security e-mails when the password changes or two-step sign-in is turned off;
 *  - forms against bots: a field people never see and a minimum fill time (guard/check), and no
 *    throwaway e-mail addresses (disposable);
 *  - accounts nobody used for genjutsu.accounts.inactive_days are removed (inactive(), job
 *    inactive_accounts), after a warning e-mail; staff, resellers and, by default, accounts that
 *    bought tokens are kept.
 */
final class AccountSecurity
{
    /** Writes a sign-in attempt. */
    public static function logLogin(Request $request, ?User $user, string $result): LoginEvent
    {
        return LoginEvent::create([
            'user_id' => $user?->id,
            'result' => $result,
            'ip' => $request->ip(),
            'device' => self::device($request),
            'agent' => mb_substr((string) $request->userAgent(), 0, 160),
            'staff' => $user?->isStaff() ?? false,
        ]);
    }

    /**
     * A successful sign-in: when the account was used before but never from this browser (its mark,
     * or without one this IP and browser), the owner gets an e-mail.
     */
    public static function signedIn(Request $request, User $user): void
    {
        $device = self::device($request);
        $before = LoginEvent::where('user_id', $user->id)->where('result', 'ok');
        $known = $device !== null
            ? (clone $before)->where('device', $device)->exists()
            : (clone $before)->where('ip', $request->ip())->where('agent', mb_substr((string) $request->userAgent(), 0, 160))->exists();
        $first = !(clone $before)->exists();
        self::logLogin($request, $user, 'ok');
        self::touch($user, true);
        if (!$known && !$first) {
            self::mail($user, AccountActionMail::newSignIn($user->username, self::browser((string) $request->userAgent()), self::maskIp((string) $request->ip()),
                now()->setTimezone(config('genjutsu.game_timezone'))->format('j M Y, H:i') . ' ' . GameClock::forView()['label'], route('site.settings')));
        }
    }

    /** The account was used: kept up to date once an hour (website and game). */
    public static function touch(User $user, bool $now = false): void
    {
        if ($now || $user->last_seen_at === null || $user->last_seen_at->lt(now()->subHour())) {
            $user->forceFill(['last_seen_at' => now(), 'inactive_warned_at' => null])->saveQuietly();
        }
    }

    /** The password was changed (settings or reset): every session ends and the owner is told. */
    public static function passwordChanged(User $user, Request $request): void
    {
        GameSession::where('user_id', $user->id)->delete();
        self::mail($user, AccountActionMail::passwordChanged($user->username, self::maskIp((string) $request->ip()), route('site.password.request')));
    }

    public static function twoFactorOff(User $user): void
    {
        if ($user->reset_method !== 'email') {
            $user->forceFill(['reset_method' => 'email'])->save();   // a code needs the authenticator
        }
        self::mail($user, AccountActionMail::twoFactorOff($user->username, route('site.settings') . '#two-factor'));
    }

    // ---- bots --------------------------------------------------------------------------------

    /** The hidden fields of a guarded form (a field people never fill, and when the form was made). */
    public static function guardFields(): string
    {
        return '<div class="hp" aria-hidden="true"><label>Website <input type="text" name="website" tabindex="-1" autocomplete="off"></label></div>'
            . '<input type="hidden" name="form_time" value="' . e(Crypt::encryptString((string) time())) . '">';
    }

    /** A filled hidden field, or a form sent back faster than a person can: refused. */
    public static function checkGuard(Request $request, int $minSeconds = 3): void
    {
        $made = 0;
        try {
            $made = (int) Crypt::decryptString((string) $request->input('form_time', ''));
        } catch (\Throwable) {
        }
        $timed = (bool) config('genjutsu.form_guard', true);   // the fill-time part (off in feature tests)
        if (filled($request->input('website')) || $timed && ($made <= 0 || time() - $made < $minSeconds || time() - $made > 86400)) {
            Log::notice('form refused as automated', ['path' => $request->path(), 'ip' => $request->ip()]);
            throw ValidationException::withMessages(['form' => 'Please wait a moment and send the form again.']);
        }
    }

    /** A throwaway e-mail service (resources/data list + Site Settings: signup.blocked_domains). */
    public static function disposable(string $email): bool
    {
        $domain = mb_strtolower(trim((string) substr(strrchr($email, '@') ?: '', 1)));
        if ($domain === '') {
            return false;
        }
        $list = Cache::rememberForever('disposable-domains', fn () => array_values(array_filter(array_map('trim',
            preg_split('/\R/', (string) @file_get_contents(resource_path('data/disposable-email-domains.txt')))), fn ($l) => $l !== '' && $l[0] !== '#')));
        $blocked = array_merge($list, array_map('mb_strtolower', (array) config('genjutsu.signup.blocked_domains', [])));
        foreach ($blocked as $b) {
            if ($domain === $b || str_ends_with($domain, '.' . $b)) {
                return true;
            }
        }

        return false;
    }

    /** True when this browser already made its allowed accounts today or in total. */
    public static function deviceFull(?string $device): bool
    {
        if ($device === null) {
            return false;
        }
        foreach ([[1, (int) config('genjutsu.signup.per_device_day', 2)], [null, (int) config('genjutsu.signup.per_device_total', 5)]] as [$days, $max]) {
            $q = User::where('registration_device', $device);
            if ($days !== null) {
                $q->where('created_at', '>=', now()->subDays($days));
            }
            if ($max > 0 && $q->count() >= $max) {
                return true;
            }
        }

        return false;
    }

    // ---- inactive accounts ---------------------------------------------------------------------

    /**
     * Daily (job inactive_accounts): accounts unused for accounts.inactive_days are removed with
     * their ninjas (AccountDeleter); warn_days before, a verified e-mail gets a warning. Staff,
     * resellers and (accounts.keep_payers) accounts that bought tokens are kept.
     * @return list<string>
     */
    public static function inactive(): array
    {
        $days = (int) config('genjutsu.accounts.inactive_days', 90);
        if ($days <= 0) {
            return [];
        }
        $warn = max(0, (int) config('genjutsu.accounts.warn_days', 14));
        $done = [];
        $candidates = fn () => User::where('role', User::ROLE_PLAYER)
            ->whereNotIn('id', \Illuminate\Support\Facades\DB::table('resellers')->select('user_id'))
            ->when((bool) config('genjutsu.accounts.keep_payers', true), fn ($q) => $q->whereNotIn('id',
                \Illuminate\Support\Facades\DB::table('payment_orders')->where('status', \App\Models\PaymentOrder::STATUS_COMPLETED)->select('user_id')));

        if ($warn > 0) {
            foreach ($candidates()->whereNull('inactive_warned_at')->whereNotNull('email_verified_at')
                ->where('last_seen_at', '<', now()->subDays($days - $warn))->limit(500)->get() as $u) {
                $date = $u->last_seen_at->addDays($days)->setTimezone(config('genjutsu.game_timezone'))->format('j F Y');
                self::mail($u, AccountActionMail::inactiveWarning($u->username, $date, route('site.login')));
                $u->forceFill(['inactive_warned_at' => now()])->saveQuietly();
                $done[] = "warned {$u->username}";
            }
        }
        foreach ($candidates()->where('last_seen_at', '<', now()->subDays($days))->limit(200)->get() as $u) {
            $r = AccountDeleter::delete($u);
            $done[] = "removed {$u->username} ({$r['characters']} ninjas)";
        }

        return $done;
    }

    // ---- helpers -----------------------------------------------------------------------------

    /** The browser mark (site.js sets the gj_dev cookie), or null. */
    public static function device(Request $request): ?string
    {
        $d = (string) $request->cookie('gj_dev', '');

        return preg_match('/^[A-Za-z0-9_-]{8,64}$/', $d) ? $d : null;
    }

    /** "Chrome on Windows" */
    public static function browser(string $agent): string
    {
        $b = match (true) {
            str_contains($agent, 'Edg/') => 'Edge',
            str_contains($agent, 'OPR/') || str_contains($agent, 'Opera') => 'Opera',
            str_contains($agent, 'Firefox/') => 'Firefox',
            str_contains($agent, 'Chrome/') => 'Chrome',
            str_contains($agent, 'Safari/') => 'Safari',
            default => 'A browser',
        };
        $os = match (true) {
            str_contains($agent, 'Android') => 'Android',
            str_contains($agent, 'iPhone') || str_contains($agent, 'iPad') => 'iOS',
            str_contains($agent, 'Windows') => 'Windows',
            str_contains($agent, 'Mac OS') => 'macOS',
            str_contains($agent, 'Linux') => 'Linux',
            default => null,
        };

        return $os ? "$b on $os" : $b;
    }

    /** 85.104.*.* (and 2a02:4780:*:* for IPv6): enough to recognise, not to locate. */
    public static function maskIp(string $ip): string
    {
        if (str_contains($ip, ':')) {
            $parts = explode(':', $ip);

            return ($parts[0] ?? '') . ':' . ($parts[1] ?? '') . ':*:*';
        }
        $parts = explode('.', $ip);

        return count($parts) === 4 ? "{$parts[0]}.{$parts[1]}.*.*" : '*';
    }

    /** Sends a security e-mail to a verified address; a mail error never breaks the action. */
    private static function mail(User $user, AccountActionMail $mail): void
    {
        if ($user->email_verified_at === null || !filled($user->email)) {
            return;
        }
        try {
            Mail::to($user->email)->send($mail);
        } catch (\Throwable $e) {
            Log::warning('security e-mail not sent', ['user' => $user->id, 'error' => $e->getMessage()]);
        }
    }
}
