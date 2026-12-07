<?php

namespace App\Social;

use App\Models\DiscordLink;
use App\Models\User;
use Illuminate\Http\Client\PendingRequest;
use Illuminate\Support\Facades\Http;

/**
 * Discord's API (v10): the OAuth2 sign-in that links a game account (identify + guilds.join), and the
 * bot (adds the player to the server, gives and takes roles, checks membership, sets up the slash
 * commands). Keys: Site Settings, Community.
 */
final class Discord
{
    private const API = 'https://discord.com/api/v10';

    /** The bot can act on the server. */
    public static function botReady(): bool
    {
        return filled(config('social.discord.app_id')) && filled(config('social.discord.bot_token')) && filled(config('social.discord.guild_id'));
    }

    /** Players can link their account (the bot, plus the OAuth2 client secret). */
    public static function linkReady(): bool
    {
        return self::botReady() && filled(config('social.discord.client_secret'));
    }

    /**
     * For the game's Discord side button (SideButtons): only while players can link their account,
     * since the server invite alone is the website header's link; null hides it. daily = the daily
     * reward is waiting.
     */
    public static function gameButton(User $user): ?array
    {
        if (!self::linkReady()) {
            return null;
        }
        $link = DiscordLink::where('user_id', $user->id)->first();

        return ['linked' => $link !== null, 'daily' => $link !== null && DiscordLinks::dailyWaiting($user)];
    }

    // ---- OAuth2 (linking) ----------------------------------------------------------------------

    public static function authorizeUrl(string $state): string
    {
        return 'https://discord.com/oauth2/authorize?' . http_build_query([
            'client_id' => (string) config('social.discord.app_id'),
            'redirect_uri' => route('site.discord.callback'),
            'response_type' => 'code',
            'scope' => 'identify guilds.join',
            'state' => $state,
            'prompt' => 'none',
        ], '', '&', PHP_QUERY_RFC3986);
    }

    /** The code from the callback for the player's access token. */
    public static function token(string $code): string
    {
        $response = Http::asForm()->acceptJson()->timeout(10)->post(self::API . '/oauth2/token', [
            'grant_type' => 'authorization_code',
            'code' => $code,
            'redirect_uri' => route('site.discord.callback'),
            'client_id' => (string) config('social.discord.app_id'),
            'client_secret' => (string) config('social.discord.client_secret'),
        ]);
        if (!$response->successful() || !filled($response->json('access_token'))) {
            throw new \RuntimeException('Discord: ' . ($response->json('error_description') ?? 'HTTP ' . $response->status()));
        }

        return (string) $response->json('access_token');
    }

    /** @return array{id: string, name: string} the Discord account of the token */
    public static function me(string $accessToken): array
    {
        $response = Http::acceptJson()->withToken($accessToken)->timeout(10)->get(self::API . '/users/@me');
        if (!$response->successful() || !preg_match('/^\d{5,25}$/', (string) $response->json('id'))) {
            throw new \RuntimeException('Discord: HTTP ' . $response->status());
        }

        return ['id' => (string) $response->json('id'), 'name' => mb_substr((string) ($response->json('global_name') ?: $response->json('username')), 0, 64)];
    }

    // ---- the bot -------------------------------------------------------------------------------

    /** Adds the player to the server with these roles (already there: the roles are added one by one). */
    public static function join(string $discordId, string $accessToken, array $roles): void
    {
        $response = self::bot()->put(self::guild("/members/$discordId"), ['access_token' => $accessToken, 'roles' => array_values($roles)]);
        self::ok($response, 'join the server');
        if ($response->status() === 204) {   // already a member: the roles of the request are not given
            foreach ($roles as $role) {
                self::addRole($discordId, (string) $role);
            }
        }
    }

    public static function addRole(string $discordId, string $role): void
    {
        self::ok(self::bot()->put(self::guild("/members/$discordId/roles/$role")), 'give a role');
    }

    public static function removeRole(string $discordId, string $role): void
    {
        $response = self::bot()->delete(self::guild("/members/$discordId/roles/$role"));
        if ($response->status() !== 404) {   // not on the server anymore: nothing to take
            self::ok($response, 'take a role');
        }
    }

    /** Is the player on the server? null when Discord could not tell. */
    public static function isMember(string $discordId): ?bool
    {
        try {
            $response = self::bot()->get(self::guild("/members/$discordId"));
        } catch (\Throwable) {
            return null;
        }

        return match (true) {
            $response->successful() => true,
            $response->status() === 404 => false,
            default => null,
        };
    }

    /** Sets up the slash commands on the server (replaces the old list). @return int how many */
    public static function registerCommands(): int
    {
        $response = self::bot()->put(self::API . '/applications/' . config('social.discord.app_id') . '/guilds/' . config('social.discord.guild_id') . '/commands', DiscordCommands::COMMANDS);
        self::ok($response, 'set up the commands');

        return count((array) $response->json());
    }

    /** Posts a message in a channel as the bot. @return string the message's id */
    public static function postMessage(string $channelId, array $message): string
    {
        $response = self::bot()->post(self::API . "/channels/$channelId/messages", $message);
        self::ok($response, 'post a message');
        $id = (string) $response->json('id');
        if (!preg_match('/^\d{5,25}$/', $id)) {
            throw new \RuntimeException('Discord could not post a message: no message id came back');
        }

        return $id;
    }

    /**
     * A personal message from the bot to a player whose Discord is linked: a giveaway win, a refund, a
     * reward. Only such personal news, never announcements to everyone (Discord treats unasked bulk
     * DMs as spam), and at most 10 a player an hour. Never throws: false when it could not be sent
     * (no link, DMs closed, Discord down). Config social.discord.dm turns it off.
     */
    public static function dmUser(int $userId, string $text): bool
    {
        if (!config('social.discord.dm', true) || !self::botReady() || $userId <= 0) {
            return false;
        }
        $discordId = (string) \App\Models\DiscordLink::where('user_id', $userId)->value('discord_id');
        if (!preg_match('/^\d{5,25}$/', $discordId)) {
            return false;
        }
        $key = 'discord-dm:' . $userId;
        \Illuminate\Support\Facades\Cache::add($key, 0, 3600);
        if (\Illuminate\Support\Facades\Cache::increment($key) > 10) {
            return false;
        }
        try {
            $channel = self::bot()->post(self::API . '/users/@me/channels', ['recipient_id' => $discordId]);
            if (!$channel->successful() || !preg_match('/^\d{5,25}$/', (string) $channel->json('id'))) {
                return false;
            }

            return self::bot()->post(self::API . '/channels/' . $channel->json('id') . '/messages',
                ['content' => mb_substr($text, 0, 1900), 'allowed_mentions' => ['parse' => []]])->successful();
        } catch (\Throwable $e) {
            \Illuminate\Support\Facades\Log::channel('game')->info('discord dm not sent', ['user' => $userId, 'error' => mb_substr($e->getMessage(), 0, 120)]);

            return false;
        }
    }

    /** dmUser() for the owner of a character, after the database work around it is saved. */
    public static function dmCharacter(int $characterId, string $text): void
    {
        $userId = (int) \App\Game\Support\GameDb::table('characters')->where('id', $characterId)->value('user_id');
        \Illuminate\Support\Facades\DB::afterCommit(fn () => self::dmUser($userId, $text));
    }

    /** Changes a message the bot posted. */
    public static function editMessage(string $channelId, string $messageId, array $message): void
    {
        self::ok(self::bot()->patch(self::API . "/channels/$channelId/messages/$messageId", $message), 'edit a message');
    }

    private static function bot(): PendingRequest
    {
        return Http::acceptJson()->asJson()->timeout(10)->connectTimeout(4)->withHeaders([
            'Authorization' => 'Bot ' . config('social.discord.bot_token'),
            'User-Agent' => 'DiscordBot (https://' . config('genjutsu.domain') . ', 1.0)',
        ]);
    }

    private static function guild(string $path): string
    {
        return self::API . '/guilds/' . config('social.discord.guild_id') . $path;
    }

    private static function ok(\Illuminate\Http\Client\Response $response, string $what): void
    {
        if (!$response->successful()) {
            throw new \RuntimeException("Discord could not $what: HTTP " . $response->status() . ' ' . mb_substr((string) $response->json('message', ''), 0, 120));
        }
    }
}
