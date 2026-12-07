<?php

namespace App\Support;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

/**
 * Bot check on registration and password reset forms.
 *
 * Providers: "turnstile" (Cloudflare, default), "recaptcha" (Google v2), or
 * "none" (local development only). Keys come from CAPTCHA_SITE_KEY and
 * CAPTCHA_SECRET.
 */
final class Captcha
{
    public static function provider(): string
    {
        return (string) config('genjutsu.captcha.provider', 'none');
    }

    public static function enabled(): bool
    {
        return self::provider() !== 'none';
    }

    public static function siteKey(): string
    {
        return (string) config('genjutsu.captcha.site_key');
    }

    /** Name of the form field the widget posts its token in. */
    public static function field(): string
    {
        return self::provider() === 'recaptcha' ? 'g-recaptcha-response' : 'cf-turnstile-response';
    }

    public static function scriptUrl(): ?string
    {
        return match (self::provider()) {
            'turnstile' => 'https://challenges.cloudflare.com/turnstile/v0/api.js',
            'recaptcha' => 'https://www.google.com/recaptcha/api.js',
            default     => null,
        };
    }

    public static function verify(?string $token, ?string $ip = null): bool
    {
        if (!self::enabled()) {
            return true;
        }
        if (!is_string($token) || $token === '' || strlen($token) > 4096) {
            return false;
        }

        $endpoint = self::provider() === 'recaptcha'
            ? 'https://www.google.com/recaptcha/api/siteverify'
            : 'https://challenges.cloudflare.com/turnstile/v0/siteverify';

        try {
            $response = Http::asForm()->timeout(8)->post($endpoint, array_filter([
                'secret'   => (string) config('genjutsu.captcha.secret'),
                'response' => $token,
                'remoteip' => $ip,
            ]));

            return $response->ok() && $response->json('success') === true;
        } catch (\Throwable $e) {
            Log::warning('Captcha verification failed', ['error' => $e->getMessage()]);
            return false;
        }
    }
}
