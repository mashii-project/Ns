<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\ClientHash;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\RateLimiter;

/** Login. Accounts are created on the website only. */
class SystemService
{
    private const LOGIN_ATTEMPTS = 8;      // per IP and per username
    private const LOGIN_WINDOW = 300;      // seconds

    /**
     * SystemService.login(username, password, buildNo)  (ninjasaga.linkage.LoginMenu)
     * The username field also accepts the account e-mail address.
     */
    public function login(Context $ctx): array
    {
        $login = mb_strtolower(trim($ctx->str(0, 120)));
        $password = $ctx->str(1, 200);

        // Play on the website: the patched LoginMenu signs in with the one-time token the
        // page got for the signed-in player (GameLoginToken), so no login form is shown.
        if ($login === self::TOKEN_LOGIN) {
            return $this->tokenLogin($ctx, $password);
        }

        $keys = ['game-login-ip:' . $ctx->ip, 'game-login-user:' . sha1($login)];
        foreach ($keys as $k) {
            if (RateLimiter::tooManyAttempts($k, self::LOGIN_ATTEMPTS)) {
                throw new GameError('Too many login attempts. Please wait a few minutes.');
            }
        }

        $user = User::where('username', $login)->orWhere('email', $login)->first();
        if ($user === null || !Hash::check($password, $user->password)) {
            foreach ($keys as $k) {
                RateLimiter::hit($k, self::LOGIN_WINDOW);
            }
            throw new GameError('Wrong username or password.');
        }
        if ($user->isBanned()) {
            throw new GameError('This account is banned' . ($user->ban_reason ? ': ' . $user->ban_reason : '.'));
        }
        if ($user->email_verified_at === null) {
            throw new GameError('Please verify your e-mail address first (check your inbox or the website).');
        }
        foreach ($keys as $k) {
            RateLimiter::clear($k);
        }

        $session = GameSession::open($user, $ctx->ip);
        Log::channel('game')->info('login', ['user' => $user->id, 'ip' => $ctx->ip]);

        return self::accountReply($user, $session);
    }

    /** Username of a website token sign-in (no real username can contain "#"). */
    public const TOKEN_LOGIN = '#gj';

    private function tokenLogin(Context $ctx, string $token): array
    {
        $key = 'game-login-ip:' . $ctx->ip;
        if (RateLimiter::tooManyAttempts($key, self::LOGIN_ATTEMPTS)) {
            throw new GameError('Too many login attempts. Please wait a few minutes.');
        }
        $user = \App\Support\GameLoginToken::consume($token);
        if ($user === null) {
            RateLimiter::hit($key, self::LOGIN_WINDOW);
            throw new GameError('Your sign-in has expired. Please reload the page.');
        }
        if ($user->isBanned()) {
            throw new GameError('This account is banned' . ($user->ban_reason ? ': ' . $user->ban_reason : '.'));
        }
        if ($user->email_verified_at === null) {
            throw new GameError('Please verify your e-mail address first (check your inbox or the website).');
        }
        $session = GameSession::open($user, $ctx->ip);
        Log::channel('game')->info('login', ['user' => $user->id, 'ip' => $ctx->ip, 'via' => 'website']);

        return self::accountReply($user, $session);
    }

    /** The account part of a login reply (Account.setupAccount). */
    public static function accountReply(User $user, GameSession $session): array
    {
        $type = $user->gameAccountType();
        // tokens and Free Tokens together: what a purchase can use (the client shows them as two bars)
        $tokens = \App\Game\Support\Wallet::tokens((int) $user->id);

        return [
            'status' => 1,
            'result' => [(int) $user->id, $type, $tokens, $session->session_key],
            'signature' => ClientHash::make($session->session_key, $user->id . '|' . $type . '|' . $tokens),
            // AppData[type + "Ver"]: the version is used as the CDN folder (swf/<version>/swf/...).
            'swf_versions' => [['type' => 'data', 'version' => (string) config('game.client_build', '3.3.00810')]],
            'account_registered_tutored' => 1,
            'account_registered_password' => $user->hasSecureCode() ? 1 : 0,
        ];
    }

    /** Facebook/Orkut/MySpace logins do not exist on this server. */
    public function snsLogin(Context $ctx): array
    {
        throw new GameError('Please sign in with your Genjutsu account.');
    }

    public function requireLogin(Context $ctx): array
    {
        throw new GameError('Please sign in with your Genjutsu account.');
    }

    /** SystemService.checkAmf(build, cls, hash, sessionKey) — only used after snsLogin. */
    public function checkAmf(Context $ctx): array
    {
        return ['status' => 1];
    }
}
