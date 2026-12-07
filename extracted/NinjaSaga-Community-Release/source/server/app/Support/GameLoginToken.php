<?php

namespace App\Support;

use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

/**
 * One-time token that lets the browser game sign in as the player who is
 * already signed in on the website, so the in-game login screen is skipped.
 * Only a hash is stored, it works once and expires after two minutes.
 */
class GameLoginToken
{
    private const TTL_SECONDS = 600;

    public static function issue(User $user): string
    {
        $token = Str::random(48);
        Cache::put(self::key($token), $user->id, self::TTL_SECONDS);

        return $token;
    }

    /** The user the token belongs to; the token is used up either way. */
    public static function consume(?string $token): ?User
    {
        if (!is_string($token) || strlen($token) !== 48 || !ctype_alnum($token)) {
            return null;
        }
        $userId = Cache::pull(self::key($token));

        return $userId ? User::find($userId) : null;
    }

    private static function key(string $token): string
    {
        return 'game-login:' . hash('sha256', $token);
    }
}
