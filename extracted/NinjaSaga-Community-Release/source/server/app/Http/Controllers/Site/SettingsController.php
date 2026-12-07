<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Mail\AccountActionMail;
use App\Models\GameSession;
use App\Models\User;
use App\Support\TwoFactor;
use Illuminate\Contracts\Encryption\DecryptException;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\Facades\URL;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password as PasswordRule;
use Illuminate\Validation\ValidationException;
use Illuminate\View\View;

/** Player account settings: password, e-mail and two-step sign-in. */
class SettingsController extends Controller
{
    private const SETUP_SESSION = 'settings.two_factor_setup';
    private const EMAIL_LINK_MINUTES = 60;

    public function show(Request $request): View
    {
        $user = $request->user();
        $setupSecret = $request->session()->get(self::SETUP_SESSION);

        return view('site.settings', [
            'user' => $user,
            'logins' => \App\Models\LoginEvent::where('user_id', $user->id)->where('result', 'ok')->latest('id')->limit(8)->get(),
            'discordReady' => \App\Social\Discord::linkReady(),
            'discord' => \App\Models\DiscordLink::where('user_id', $user->id)->first(),
            'discordDaily' => \App\Social\DiscordLinks::dailyWaiting($user),
            'twoFactor' => TwoFactor::enabled($user),
            'recoveryLeft' => TwoFactor::recoveryCodesLeft($user),
            'setupSecret' => $setupSecret,
            'setupQr' => $setupSecret ? TwoFactor::qrCode($user, $setupSecret) : null,
        ]);
    }

    private function back(string $anchor): RedirectResponse
    {
        return redirect()->to(route('site.settings') . '#' . $anchor);
    }

    // --------------------------------------------------------------- password

    public function updatePassword(Request $request): RedirectResponse
    {
        $data = $request->validateWithBag('password', [
            'current_password' => ['required', 'string', 'current_password:web'],
            'password' => ['required', 'string', 'max:200', 'confirmed', 'different:current_password', PasswordRule::min(8)->letters()->numbers()],
        ], [
            'current_password.current_password' => 'Your current password is not correct.',
            'password.different' => 'Choose a password you are not using now.',
        ]);

        // A new password signs the account out of the game and of
        // "remember me" on other devices; this browser stays signed in.
        $request->user()->forceFill([
            'password' => $data['password'],
            'remember_token' => Str::random(60),
        ])->save();
        \App\Support\AccountSecurity::passwordChanged($request->user(), $request);   // game sessions end, the owner is told
        $request->session()->regenerate();

        return $this->back('password')->with('ok_password', 'Your password has been changed.');
    }

    // ----------------------------------------------------------------- e-mail

    public function requestEmailChange(Request $request): RedirectResponse
    {
        $user = $request->user();
        $data = $request->validateWithBag('email', [
            'email' => ['required', 'string', 'email:rfc', 'max:120', Rule::unique('users', 'email')->ignore($user->id),
                fn (string $attr, mixed $value, \Closure $fail) => \App\Support\AccountSecurity::disposable((string) $value) ? $fail('Please use a real e-mail address, not a throwaway one.') : null],
            'current_password' => ['required', 'string', 'current_password:web'],
        ], [
            'current_password.current_password' => 'Your current password is not correct.',
            'email.unique' => 'Another account already uses this e-mail address.',
        ]);

        $email = mb_strtolower(trim($data['email']));
        if ($email === mb_strtolower($user->email)) {
            throw ValidationException::withMessages(['email' => 'This is already your e-mail address.'])->errorBag('email');
        }

        $key = 'email-change:' . $user->id;
        if (RateLimiter::tooManyAttempts($key, 3)) {
            throw ValidationException::withMessages(['email' => 'Please wait a few minutes before trying again.'])->errorBag('email');
        }
        RateLimiter::hit($key, 900);

        $token = Crypt::encryptString(json_encode(['id' => $user->id, 'email' => $email, 'from' => $user->email]));
        $url = URL::temporarySignedRoute('site.settings.email.confirm', now()->addMinutes(self::EMAIL_LINK_MINUTES), ['token' => $token]);

        try {
            Mail::to($email)->send(new AccountActionMail(
                'Confirm your new Genjutsu e-mail',
                $user->username,
                'You asked to use this address for your Genjutsu account. Confirm it to finish the change.',
                'Confirm new e-mail',
                $url,
                'This link expires in <b>' . self::EMAIL_LINK_MINUTES . ' minutes</b>. If you did not ask for this, ignore this e-mail.',
            ));
        } catch (\Throwable $e) {
            Log::error('E-mail change mail failed', ['user' => $user->id, 'error' => $e->getMessage()]);
            throw ValidationException::withMessages(['email' => 'We could not send the confirmation e-mail. Please try again later.'])->errorBag('email');
        }

        return $this->back('email')->with('ok_email', 'We sent a confirmation link to ' . $email . '. Your e-mail changes when you open it.');
    }

    public function confirmEmailChange(Request $request, string $token): RedirectResponse
    {
        try {
            $data = json_decode(Crypt::decryptString($token), true, 4, JSON_THROW_ON_ERROR);
        } catch (DecryptException|\JsonException) {
            abort(403);
        }

        $user = User::find($data['id'] ?? 0);
        $email = (string) ($data['email'] ?? '');

        if (!$user || !hash_equals(mb_strtolower($user->email), mb_strtolower((string) ($data['from'] ?? '')))) {
            return redirect()->route('site.login')->with('error', 'This link is no longer valid.');
        }
        if (User::where('email', $email)->whereKeyNot($user->id)->exists()) {
            return redirect()->route('site.login')->with('error', 'Another account already uses this e-mail address.');
        }

        $old = $user->email;
        $user->forceFill(['email' => $email, 'email_verified_at' => now(), 'mail_bounced_at' => null])->save();

        try {
            Mail::to($old)->send(new AccountActionMail(
                'Your Genjutsu e-mail was changed',
                $user->username,
                'The e-mail address of your Genjutsu account was changed to ' . $email . '.',
                'Open Genjutsu',
                route('site.home'),
                'If you did not do this, reset your password right away and contact Support.',
            ));
        } catch (\Throwable) {
            // the change itself succeeded
        }

        return $request->user()
            ? $this->back('email')->with('ok_email', 'Your e-mail address is now ' . $email . '.')
            : redirect()->route('site.login')->with('status', 'Your e-mail address is now ' . $email . '. Please login.');
    }

    // ------------------------------------------------------------ secure code

    /** The code asked for when deleting a character in the game. */
    public function updateSecureCode(Request $request): RedirectResponse
    {
        $data = $request->validateWithBag('securecode', [
            'current_password' => ['required', 'string', 'current_password:web'],
            'secure_code' => ['required', 'string', 'min:4', 'max:20', 'alpha_num:ascii', 'confirmed'],
        ], [
            'current_password.current_password' => 'Your current password is not correct.',
            'secure_code.alpha_num' => 'Use only letters and numbers.',
        ]);

        if (\Illuminate\Support\Facades\Hash::check($data['secure_code'], $request->user()->password)) {
            throw ValidationException::withMessages(['secure_code' => 'Choose a code that is different from your password.'])->errorBag('securecode');
        }

        $request->user()->forceFill(['secure_code' => $data['secure_code']])->save();

        return $this->back('secure-code')->with('ok_securecode', 'Secure code saved. You need it to delete a character in the game.');
    }

    // ------------------------------------------------------- two-step sign-in

    public function startTwoFactor(Request $request): RedirectResponse
    {
        $request->validateWithBag('twofactor', [
            'current_password' => ['required', 'string', 'current_password:web'],
        ], ['current_password.current_password' => 'Your current password is not correct.']);

        if (TwoFactor::enabled($request->user())) {
            return $this->back('two-factor');
        }

        $request->session()->put(self::SETUP_SESSION, TwoFactor::newSecret());

        return $this->back('two-factor');
    }

    public function confirmTwoFactor(Request $request): RedirectResponse
    {
        $secret = $request->session()->get(self::SETUP_SESSION);
        $user = $request->user();
        if (!$secret || TwoFactor::enabled($user)) {
            return $this->back('two-factor');
        }

        $data = $request->validateWithBag('twofactor', ['code' => ['required', 'string', 'max:20']]);

        $key = 'web-2fa-setup:' . $user->id;
        if (RateLimiter::tooManyAttempts($key, 10)) {
            throw ValidationException::withMessages(['code' => 'Too many wrong codes. Wait a minute and try again.'])->errorBag('twofactor');
        }

        if (!TwoFactor::verify($user, $data['code'], $secret)) {
            RateLimiter::hit($key, 60);
            throw ValidationException::withMessages(['code' => 'That code is not correct. Make sure you scanned the code above and your phone\'s time is set automatically.'])->errorBag('twofactor');
        }

        RateLimiter::clear($key);
        $codes = TwoFactor::enable($user, $secret);
        $request->session()->forget(self::SETUP_SESSION);

        return $this->back('two-factor')
            ->with('ok_twofactor', 'Two-step sign-in is on. From now on you will enter a code from your app when you login on the website.')
            ->with('recovery_codes', $codes);
    }

    public function cancelTwoFactor(Request $request): RedirectResponse
    {
        $request->session()->forget(self::SETUP_SESSION);

        return $this->back('two-factor');
    }

    public function disableTwoFactor(Request $request): RedirectResponse
    {
        $user = $request->user();
        $data = $request->validateWithBag('twofactor', [
            'current_password' => ['required', 'string', 'current_password:web'],
            'code' => ['required', 'string', 'max:40'],
        ], ['current_password.current_password' => 'Your current password is not correct.']);

        $code = trim($data['code']);
        $ok = str_contains($code, '-') ? TwoFactor::useRecoveryCode($user, $code) : TwoFactor::verify($user, $code);
        if (!$ok) {
            throw ValidationException::withMessages(['code' => 'That code is not correct.'])->errorBag('twofactor');
        }

        TwoFactor::disable($user);
        \App\Support\AccountSecurity::twoFactorOff($user);

        return $this->back('two-factor')->with('ok_twofactor', 'Two-step sign-in is off.');
    }

    /** News e-mails on or off (App\Mailing\Newsletter). */
    public function updateNewsletter(Request $request): RedirectResponse
    {
        $on = $request->boolean('newsletter');
        \App\Mailing\Newsletter::set($request->user(), $on);

        return $this->back('news-mail')->with('ok_newsletter', $on ? 'News e-mails are on.' : 'News e-mails are off.');
    }

    /** How the password can be reset: e-mail link, authenticator code, or both one after the other. */
    public function updateResetMethod(Request $request): RedirectResponse
    {
        $user = $request->user();
        $data = $request->validateWithBag('twofactor', [
            'reset_method' => ['required', Rule::in(['email', 'code', 'both'])],
            'current_password' => ['required', 'string', 'current_password:web'],
        ], ['current_password.current_password' => 'Your current password is not correct.']);
        if ($data['reset_method'] !== 'email' && !TwoFactor::enabled($user)) {
            throw ValidationException::withMessages(['reset_method' => 'Turn on two-step sign-in first.'])->errorBag('twofactor');
        }
        $user->forceFill(['reset_method' => $data['reset_method']])->save();

        return $this->back('two-factor')->with('ok_twofactor', 'Password reset method saved.');
    }

    public function newRecoveryCodes(Request $request): RedirectResponse
    {
        $user = $request->user();
        $request->validateWithBag('twofactor', [
            'current_password' => ['required', 'string', 'current_password:web'],
        ], ['current_password.current_password' => 'Your current password is not correct.']);

        if (!TwoFactor::enabled($user)) {
            return $this->back('two-factor');
        }

        return $this->back('two-factor')
            ->with('ok_twofactor', 'New recovery codes created. The old ones no longer work.')
            ->with('recovery_codes', TwoFactor::newRecoveryCodes($user));
    }
}
