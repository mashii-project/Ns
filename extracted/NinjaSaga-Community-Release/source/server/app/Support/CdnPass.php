<?php

namespace App\Support;

use Symfony\Component\HttpFoundation\Cookie;

/**
 * The game's files (/cdn/) are served to signed-in players only: the Play pages give the browser
 * a short-lived signed pass (cookie gj_cdn = "<expires>.<signature>"), and the web server checks
 * it by itself on every file (nginx secure_link, see devenv/nginx/nginx.conf), so no request for a
 * game file reaches PHP. Off while CDN_PASS_SECRET is empty (the web server then has no check).
 */
class CdnPass
{
    public const COOKIE = 'gj_cdn';

    /** How long a pass lasts; the Play pages renew it while the game is open. */
    public const TTL_SECONDS = 86400;

    public static function secret(): string
    {
        return (string) config('genjutsu.client.cdn_secret', '');
    }

    public static function enabled(): bool
    {
        return self::secret() !== '';
    }

    /** "<expires>.<signature>", the form nginx checks: base64url(md5("<expires> <secret>")). */
    public static function value(int $expires): string
    {
        $sig = rtrim(strtr(base64_encode(md5($expires . ' ' . self::secret(), true)), '+/', '-_'), '=');

        return $expires . '.' . $sig;
    }

    /** A fresh pass for this browser, or null when the check is off. */
    public static function cookie(): ?Cookie
    {
        if (!self::enabled()) {
            return null;
        }
        $expires = time() + self::TTL_SECONDS;

        return Cookie::create(self::COOKIE, self::value($expires), $expires, '/cdn', null,
            request()->isSecure(), true, true, Cookie::SAMESITE_LAX);
    }
}
