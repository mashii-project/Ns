<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Mail\AccountActionMail;
use App\Models\GameSession;
use App\Models\User;
use App\Support\AccountSecurity;
use App\Support\Captcha;
use App\Support\TwoFactor;
use Illuminate\Auth\Events\PasswordReset;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password as PasswordRule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

class AuthController extends Controller
{
    private const LOGIN_ATTEMPTS = 5;          // per username + IP, per minute
    private const LOGIN_IP_ATTEMPTS = 25;      // per IP, per minute
    private const REGISTRATIONS_PER_IP = 5;    // per hour
    private const VERIFY_LINK_HOURS = 24;

    // ------------------------------------------------------------------ login

    public function showLogin(): View
    {
        return view('site.auth.login');
    }

    public function login(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'username' => ['required', 'string', 'max:120'],
            'password' => ['required', 'string', 'max:200'],
        ]);

        $login = trim($data['username']);
        $userKey = 'web-login:' . sha1(mb_strtolower($login)) . '|' . $request->ip();
        $ipKey = 'web-login-ip:' . $request->ip();

        if (RateLimiter::tooManyAttempts($userKey, self::LOGIN_ATTEMPTS) || RateLimiter::tooManyAttempts($ipKey, self::LOGIN_IP_ATTEMPTS)) {
            $seconds = max(RateLimiter::availableIn($userKey), RateLimiter::availableIn($ipKey));
            throw ValidationException::withMessages([
                'username' => 'Too many login attempts. Try again in ' . max(1, (int) ceil($seconds / 60)) . ' minute(s).',
            ]);
        }

        // Check the password without signing in yet: banned, unverified and
        // two-step accounts are handled before a session is created.
        $field = str_contains($login, '@') ? 'email' : 'username';
        if (!Auth::validate([$field => $login, 'password' => $data['password']])) {
            RateLimiter::hit($userKey, 60);
            RateLimiter::hit($ipKey, 60);
            AccountSecurity::logLogin($request, User::where($field, $field === 'email' ? mb_strtolower($login) : $login)->first(), 'wrong_password');
            throw ValidationException::withMessages(['username' => 'Wrong username or password.']);
        }

        RateLimiter::clear($userKey);
        /** @var User $user */
        $user = Auth::getLastAttempted();

        if ($user->isBanned()) {
            AccountSecurity::logLogin($request, $user, 'banned');
            // the reason, the end and the appeal link (the right password was given)
            return back()->withInput($request->only('username'))->with('ban', \App\Support\AntiCheat::notice($user));
        }

        if ($user->email_verified_at === null) {
            AccountSecurity::logLogin($request, $user, 'unverified');
            $request->session()->put('verify_email', $user->email);
            return redirect()->route('site.verify.notice')->with('status', 'Please verify your email address before logging in.');
        }

        if (TwoFactor::enabled($user)) {
            $request->session()->put(self::TWO_FACTOR_SESSION, [
                'id' => $user->id,
                'remember' => $request->boolean('remember'),
                'expires' => now()->addMinutes(5)->timestamp,
            ]);

            return redirect()->route('site.login.two-factor');
        }

        return $this->completeLogin($request, $user, $request->boolean('remember'));
    }

    private function completeLogin(Request $request, User $user, bool $remember): RedirectResponse
    {
        Auth::login($user, $remember);
        $request->session()->regenerate();
        AccountSecurity::signedIn($request, $user);   // the log, and an e-mail from a new browser

        return redirect()->intended(route('site.play'));
    }

    // ------------------------------------------------------- two-step sign-in

    private const TWO_FACTOR_SESSION = 'login.two_factor';
    private const TWO_FACTOR_ATTEMPTS = 5; // per account, per minute

    /** The account waiting for its authenticator code, if the wait has not expired. */
    private function pendingTwoFactorUser(Request $request): ?User
    {
        $pending = $request->session()->get(self::TWO_FACTOR_SESSION);
        if (!is_array($pending) || ($pending['expires'] ?? 0) < now()->timestamp) {
            $request->session()->forget(self::TWO_FACTOR_SESSION);
            return null;
        }

        $user = User::find($pending['id'] ?? 0);

        return $user && TwoFactor::enabled($user) && !$user->isBanned() ? $user : null;
    }

    public function showTwoFactor(Request $request): View|RedirectResponse
    {
        if (!$this->pendingTwoFactorUser($request)) {
            return redirect()->route('site.login')->with('error', 'Please sign in again.');
        }

        return view('site.auth.two-factor');
    }

    public function twoFactor(Request $request): RedirectResponse
    {
        $user = $this->pendingTwoFactorUser($request);
        if (!$user) {
            return redirect()->route('site.login')->with('error', 'The sign-in took too long. Please sign in again.');
        }

        $data = $request->validate(['code' => ['required', 'string', 'max:40']]);

        $key = 'web-2fa:' . $user->id;
        if (RateLimiter::tooManyAttempts($key, self::TWO_FACTOR_ATTEMPTS)) {
            throw ValidationException::withMessages([
                'code' => 'Too many wrong codes. Try again in ' . RateLimiter::availableIn($key) . ' seconds.',
            ]);
        }

        $code = trim($data['code']);
        $ok = str_contains($code, '-') || strlen(TwoFactor::clean($code)) !== 6
            ? TwoFactor::useRecoveryCode($user, $code)
            : TwoFactor::verify($user, $code);

        if (!$ok) {
            RateLimiter::hit($key, 60);
            AccountSecurity::logLogin($request, $user, 'bad_code');
            throw ValidationException::withMessages(['code' => 'That code is not correct. Check your authenticator app and try again.']);
        }

        RateLimiter::clear($key);
        $remember = (bool) ($request->session()->get(self::TWO_FACTOR_SESSION)['remember'] ?? false);
        $request->session()->forget(self::TWO_FACTOR_SESSION);

        return $this->completeLogin($request, $user, $remember);
    }

    // --------------------------------------------------------------- register

    public function showRegister(Request $request): View
    {
        // Invite link: /register?ref=code — remembered until the account is created.
        $code = $request->query('ref');
        if (is_string($code) && preg_match('/^[a-z0-9]{6,12}$/', $code) && User::where('referral_code', $code)->exists()) {
            $request->session()->put('referral', $code);
        }

        $inviter = $request->session()->has('referral')
            ? User::where('referral_code', $request->session()->get('referral'))->value('username')
            : null;

        return view('site.auth.register', ['inviter' => $inviter]);
    }

    public function register(Request $request): RedirectResponse
    {
        AccountSecurity::checkGuard($request);
        $ipKey = 'web-register:' . $request->ip();
        if (RateLimiter::tooManyAttempts($ipKey, self::REGISTRATIONS_PER_IP)) {
            throw ValidationException::withMessages(['username' => 'Too many accounts created from this network. Try again later.']);
        }

        $reserved = array_map('mb_strtolower', (array) config('genjutsu.reserved_usernames', []));

        $data = $request->validate([
            'username' => [
                'required', 'string', 'min:3', 'max:16', 'regex:/^[A-Za-z0-9_]+$/',
                Rule::unique('users', 'username'),
                function (string $attr, mixed $value, \Closure $fail) use ($reserved) {
                    if (in_array(mb_strtolower((string) $value), $reserved, true)) {
                        $fail('This username is reserved.');
                    }
                },
            ],
            'email'    => ['required', 'string', 'email:rfc', 'max:120', Rule::unique('users', 'email'),
                fn (string $attr, mixed $value, \Closure $fail) => AccountSecurity::disposable((string) $value) ? $fail('Please use a real e-mail address, not a throwaway one.') : null],
            'password' => ['required', 'string', 'max:200', 'confirmed', PasswordRule::min(8)->letters()->numbers(), 'different:username'],
            'terms'    => ['accepted'],
        ], [
            'username.regex' => 'Use only letters, numbers and underscores.',
            'terms.accepted' => 'Please accept the Terms of Service.',
        ]);

        if (!Captcha::verify($request->input(Captcha::field()), $request->ip())) {
            throw ValidationException::withMessages(['captcha' => 'Please complete the security check.']);
        }
        if (self::networkFull($request->ip()) || AccountSecurity::deviceFull(AccountSecurity::device($request))) {
            throw ValidationException::withMessages(['username' => 'Too many accounts created from this network. Try again later.']);
        }

        RateLimiter::hit($ipKey, 3600);

        $user = User::create([
            'name'         => $data['username'],
            'username'     => $data['username'],
            'email'        => mb_strtolower($data['email']),
            'password'     => $data['password'],
            'account_type' => User::TYPE_FREE,
            'tokens'       => 0,
        ]);

        $inviter = $request->session()->pull('referral');
        $inviterId = $inviter ? User::where('referral_code', $inviter)->value('id') : null;
        $user->forceFill(['registration_ip' => $request->ip(), 'registration_device' => AccountSecurity::device($request),
            'referred_by' => $inviterId, 'last_seen_at' => now()]
            + ($request->boolean('newsletter') ? ['newsletter' => true, 'newsletter_at' => now()] : []))->save();

        $this->sendVerification($user);
        $request->session()->put('verify_email', $user->email);

        return redirect()->route('site.verify.notice')->with('status', 'Account created! Please check your email to verify your account.');
    }

    /** True when this IP already created its allowed accounts for the day or the last 30 days. */
    public static function networkFull(string $ip): bool
    {
        foreach ([[1, (int) config('genjutsu.signup.per_ip_day')], [30, (int) config('genjutsu.signup.per_ip_month')]] as [$days, $max]) {
            if ($max > 0 && User::where('registration_ip', $ip)->where('created_at', '>=', now()->subDays($days))->count() >= $max) {
                return true;
            }
        }

        return false;
    }

    // ------------------------------------------------------- e-mail verification

    public function verifyNotice(Request $request): View|RedirectResponse
    {
        $email = $request->session()->get('verify_email');
        if (!$email) {
            return redirect()->route('site.login');
        }

        return view('site.auth.check-email', ['email' => $email]);
    }

    public function resendVerification(Request $request): RedirectResponse
    {
        $email = $request->session()->get('verify_email');
        $key = 'web-verify-resend:' . sha1((string) $email) . '|' . $request->ip();

        if ($email && !RateLimiter::tooManyAttempts($key, 3)) {
            RateLimiter::hit($key, 600);
            $user = User::where('email', $email)->whereNull('email_verified_at')->first();
            if ($user) {
                $this->sendVerification($user);
            }
        }

        return back()->with('status', 'If your account still needs verification, a new link is on its way.');
    }

    public function verify(Request $request, int $id, string $hash): RedirectResponse
    {
        $user = User::find($id);
        if (!$user || !hash_equals(sha1($user->email), $hash)) {
            return redirect()->route('site.login')->with('error', 'This verification link is not valid.');
        }

        if ($user->email_verified_at === null) {
            // one conditional update: two clicks at the same moment still verify, and welcome, once
            if (User::whereKey($user->id)->whereNull('email_verified_at')->update(['email_verified_at' => now()]) === 1) {
                $this->sendWelcome($user->refresh());
            }
        }

        return redirect()->route('site.login')->with('status', 'Email verified! You can now login.');
    }

    /** The welcome e-mail (free ways to get Tokens, Discord, Play), once: right after the first verification. */
    private function sendWelcome(User $user): void
    {
        try {
            Mail::to($user->email)->send(AccountActionMail::welcome($user->username, route('site.play'),
                (string) config('genjutsu.social.discord'), \App\Support\FreeTokens::welcomeOffer($user)));
        } catch (\Throwable $e) {
            Log::error('Welcome mail failed', ['user' => $user->id, 'error' => $e->getMessage()]);
        }
    }

    private function sendVerification(User $user): void
    {
        $url = URL::temporarySignedRoute('site.verify', now()->addHours(self::VERIFY_LINK_HOURS), [
            'id'   => $user->id,
            'hash' => sha1($user->email),
        ]);

        try {
            Mail::to($user->email)->send(AccountActionMail::verifyEmail($user->username, $url));
        } catch (\Throwable $e) {
            Log::error('Verification mail failed', ['user' => $user->id, 'error' => $e->getMessage()]);
        }
    }

    // ---------------------------------------------------------- password reset

    public function showForgot(): View
    {
        return view('site.auth.forgot');
    }

    public function sendResetLink(Request $request): RedirectResponse
    {
        AccountSecurity::checkGuard($request);
        $data = $request->validate(['email' => ['required', 'string', 'email', 'max:120']]);

        if (!Captcha::verify($request->input(Captcha::field()), $request->ip())) {
            throw ValidationException::withMessages(['captcha' => 'Please complete the security check.']);
        }

        $key = 'web-forgot:' . $request->ip();
        if (!RateLimiter::tooManyAttempts($key, 5)) {
            RateLimiter::hit($key, 900);
            $minutes = (int) config('auth.passwords.users.expire', 60);
            Password::sendResetLink(['email' => mb_strtolower($data['email'])], function (User $user, string $token) use ($minutes) {
                if ($user->reset_method === 'code') {
                    return;   // this account resets with its authenticator only
                }
                $url = route('site.password.reset', ['token' => $token, 'email' => $user->email]);
                Mail::to($user->email)->send(AccountActionMail::resetPassword($user->username, $url, $minutes));
            });
        }

        // Same answer whether or not the address has an account.
        return back()->with('status', 'If an account uses this email, we sent a link to reset its password.');
    }

    public function showReset(Request $request, string $token): View
    {
        $email = (string) $request->query('email');
        $both = User::where('email', mb_strtolower($email))->value('reset_method') === 'both';

        return view('site.auth.reset', ['token' => $token, 'email' => $email, 'needsCode' => $both]);
    }

    public function resetPassword(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'token'    => ['required', 'string'],
            'email'    => ['required', 'string', 'email'],
            'password' => ['required', 'string', 'max:200', 'confirmed', PasswordRule::min(8)->letters()->numbers()],
        ]);

        // "both": the e-mail link and then the authenticator code
        $owner = User::where('email', mb_strtolower($data['email']))->first();
        if ($owner !== null && $owner->reset_method === 'both' && !self::authenticatorCode($owner, (string) $request->input('code', ''))) {
            throw ValidationException::withMessages(['code' => 'That authenticator code is not correct.']);
        }

        $status = Password::reset($data, function (User $user, string $password) use ($request) {
            // A new password also ends every website and game session.
            $user->forceFill([
                'password'       => $password,
                'remember_token' => Str::random(60),
            ])->save();
            AccountSecurity::passwordChanged($user, $request);
            event(new PasswordReset($user));
        });

        if ($status !== Password::PASSWORD_RESET) {
            throw ValidationException::withMessages(['email' => 'This reset link is invalid or has expired. Request a new one.']);
        }

        return redirect()->route('site.login')->with('status', 'Your password has been changed. You can now login.');
    }

    /**
     * Password reset with the authenticator (accounts that chose "code" in their settings): the
     * username, a code from the app or a recovery code, and the new password. The same answer for
     * every failure, so nobody learns which accounts exist or how they reset.
     */
    public function resetWithCode(Request $request): RedirectResponse
    {
        AccountSecurity::checkGuard($request);
        $data = $request->validate([
            'username' => ['required', 'string', 'max:120'],
            'code' => ['required', 'string', 'max:40'],
            'password' => ['required', 'string', 'max:200', 'confirmed', PasswordRule::min(8)->letters()->numbers()],
        ]);
        $keys = ['web-code-reset:' . $request->ip(), 'web-code-reset:' . sha1(mb_strtolower(trim($data['username'])))];
        foreach ($keys as $key) {
            if (RateLimiter::tooManyAttempts($key, 5)) {
                throw ValidationException::withMessages(['code' => 'Too many tries. Try again in ' . max(1, (int) ceil(RateLimiter::availableIn($key) / 60)) . ' minute(s).']);
            }
        }
        $user = User::where('username', trim($data['username']))->first();
        $ok = $user !== null && $user->reset_method === 'code' && TwoFactor::enabled($user) && !$user->isBanned()
            && self::authenticatorCode($user, $data['code']);
        if (!$ok) {
            foreach ($keys as $key) {
                RateLimiter::hit($key, 900);
            }
            throw ValidationException::withMessages(['code' => 'The username or the code is not correct.']);
        }
        $user->forceFill(['password' => $data['password'], 'remember_token' => Str::random(60)])->save();
        AccountSecurity::passwordChanged($user, $request);
        event(new PasswordReset($user));

        return redirect()->route('site.login')->with('status', 'Your password has been changed. You can now login.');
    }

    /** A code from the authenticator app, or one of the recovery codes (used up). */
    private static function authenticatorCode(User $user, string $code): bool
    {
        $code = trim($code);
        if ($code === '' || !TwoFactor::enabled($user)) {
            return false;
        }

        return str_contains($code, '-') || strlen(TwoFactor::clean($code)) !== 6 ? TwoFactor::useRecoveryCode($user, $code) : TwoFactor::verify($user, $code);
    }

    // ----------------------------------------------------------------- logout

    public function logout(Request $request): RedirectResponse
    {
        Auth::guard('web')->logout();
        $request->session()->invalidate();
        $request->session()->regenerateToken();

        return redirect()->route('site.home');
    }
}
