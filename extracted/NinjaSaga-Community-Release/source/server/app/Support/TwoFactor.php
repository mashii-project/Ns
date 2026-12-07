<?php

namespace App\Support;

use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;
use PragmaRX\Google2FAQRCode\Google2FA;
use SensitiveParameter;

/**
 * Optional two-step sign-in with an authenticator app (Google Authenticator,
 * Microsoft Authenticator, Authy, 2FAS, ...). Any account can turn it on in
 * Settings. Uses the users.app_authentication_* columns (stored encrypted).
 */
class TwoFactor
{
    /** Accept the previous and next 30-second code as well (phone clock drift). */
    private const WINDOW = 1;

    private const RECOVERY_CODES = 8;

    private static function engine(): Google2FA
    {
        return new Google2FA();
    }

    public static function enabled(User $user): bool
    {
        return filled($user->getAppAuthenticationSecret());
    }

    public static function newSecret(): string
    {
        return self::engine()->generateSecretKey(32);
    }

    /** QR code (data: URI) that authenticator apps scan. */
    public static function qrCode(User $user, #[SensitiveParameter] string $secret): string
    {
        $uri = self::engine()->getQRCodeInline('Genjutsu', $user->username, $secret, 220);

        return str_starts_with($uri, 'data:') ? $uri : 'data:image/svg+xml;base64,' . base64_encode($uri);
    }

    /** Secret split in groups of four for typing it in by hand. */
    public static function readable(#[SensitiveParameter] string $secret): string
    {
        return trim(chunk_split($secret, 4, ' '));
    }

    /** Only digits, so "123 456" and "123-456" work too. */
    public static function clean(string $code): string
    {
        return preg_replace('/\D/', '', $code) ?? '';
    }

    /**
     * Check a 6-digit code. A code that was already used cannot be used again
     * (the last accepted time step is remembered per account).
     */
    public static function verify(User $user, #[SensitiveParameter] string $code, #[SensitiveParameter] ?string $secret = null): bool
    {
        $secret ??= $user->getAppAuthenticationSecret();
        $code = self::clean($code);
        if (!$secret || strlen($code) !== 6) {
            return false;
        }

        $engine = self::engine();
        $key = 'two-factor:last-step:' . $user->getKey();
        $last = Cache::get($key, $engine->getTimestamp() - self::WINDOW - 1);

        $step = $engine->verifyKeyNewer($secret, $code, $last, self::WINDOW);
        if ($step === false) {
            return false;
        }

        Cache::put($key, $step === true ? $engine->getTimestamp() : $step, now()->addMinutes(5));

        return true;
    }

    /** Turn two-step sign-in on and return the recovery codes (shown once). */
    public static function enable(User $user, #[SensitiveParameter] string $secret): array
    {
        $user->saveAppAuthenticationSecret($secret);

        return self::newRecoveryCodes($user);
    }

    public static function disable(User $user): void
    {
        $user->forceFill(['app_authentication_secret' => null, 'app_authentication_recovery_codes' => null])->save();
        Cache::forget('two-factor:last-step:' . $user->getKey());
    }

    /** @return array<string> plain codes; only hashes are stored */
    public static function newRecoveryCodes(User $user): array
    {
        $codes = collect(range(1, self::RECOVERY_CODES))
            ->map(fn () => Str::lower(Str::random(5) . '-' . Str::random(5)))
            ->all();

        $user->saveAppAuthenticationRecoveryCodes(array_map(fn ($c) => Hash::make($c), $codes));

        return $codes;
    }

    public static function recoveryCodesLeft(User $user): int
    {
        return count($user->getAppAuthenticationRecoveryCodes() ?? []);
    }

    /** Use (and burn) one recovery code. */
    public static function useRecoveryCode(User $user, #[SensitiveParameter] string $code): bool
    {
        $code = Str::lower(trim($code));
        $hashes = $user->getAppAuthenticationRecoveryCodes() ?? [];

        foreach ($hashes as $i => $hash) {
            if (Hash::check($code, $hash)) {
                unset($hashes[$i]);
                $user->saveAppAuthenticationRecoveryCodes(array_values($hashes));

                return true;
            }
        }

        return false;
    }
}
