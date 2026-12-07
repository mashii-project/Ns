<?php

namespace App\Social;

use App\Game\Services\MailService;
use App\Models\Character;
use App\Models\DiscordLink;
use App\Models\DiscordReward;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Game accounts linked to Discord:
 *  - linking (website, Discord sign-in) adds the player to the server with the linked role (and the
 *    emblem role while their emblem runs) and mails the link reward to their strongest ninja, once;
 *  - while linked and on the server, a daily reward (website button or /daily in Discord);
 *  - rewards are unique per game account and per Discord account (discord_rewards), so linking
 *    again, or another account, never pays twice;
 *  - job discord_roles gives and takes the emblem role when emblems start or end.
 */
final class DiscordLinks
{
    public static function link(User $user, array $me, string $accessToken): string
    {
        $taken = DiscordLink::where('discord_id', $me['id'])->where('user_id', '!=', $user->id)->exists();
        if ($taken) {
            return 'taken';
        }
        $link = DiscordLink::updateOrCreate(['user_id' => $user->id], ['discord_id' => $me['id'], 'discord_name' => $me['name'], 'linked_at' => now()]);

        $emblem = $user->isPremium() && filled(config('social.discord.emblem_role'));
        try {
            Discord::join($me['id'], $accessToken, array_values(array_filter([config('social.discord.linked_role'), $emblem ? config('social.discord.emblem_role') : null])));
            $link->update(['emblem_role' => $emblem]);
        } catch (\Throwable $e) {
            Log::warning('discord join failed', ['user' => $user->id, 'error' => $e->getMessage()]);
        }

        return self::grant('link', 'once', $user, $me['id'], (string) config('social.discord.link_reward'),
            'Discord linked', 'Thank you for linking your account to the Genjutsu Discord! Here is your reward.');
    }

    public static function unlink(User $user): void
    {
        $link = DiscordLink::where('user_id', $user->id)->first();
        if ($link === null) {
            return;
        }
        foreach (array_filter([config('social.discord.linked_role'), $link->emblem_role ? config('social.discord.emblem_role') : null]) as $role) {
            try {
                Discord::removeRole($link->discord_id, (string) $role);
            } catch (\Throwable $e) {
                Log::warning('discord role not removed', ['user' => $user->id, 'error' => $e->getMessage()]);
            }
        }
        $link->delete();
    }

    /**
     * The daily reward: sent, already, none (no reward set), no_ninja, not_linked, not_member, or
     * unknown (Discord could not say if they are on the server). $member: already known (a /daily
     * from the server itself).
     */
    public static function daily(User $user, ?bool $member = null): string
    {
        $link = DiscordLink::where('user_id', $user->id)->first();
        if ($link === null) {
            return 'not_linked';
        }
        if (blank(config('social.discord.daily_reward'))) {
            return 'none';
        }
        if (!self::dailyWaiting($user)) {
            return 'already';
        }
        $member ??= Discord::isMember($link->discord_id);
        if ($member !== true) {
            return $member === false ? 'not_member' : 'unknown';
        }

        return self::grant('daily', self::today(), $user, $link->discord_id, (string) config('social.discord.daily_reward'),
            'Discord daily reward', 'Your daily reward for being in the Genjutsu Discord. See you tomorrow!');
    }

    /** The daily reward was not taken today (by this account or its Discord account). */
    public static function dailyWaiting(User $user): bool
    {
        if (blank(config('social.discord.daily_reward'))) {
            return false;
        }
        $link = DiscordLink::where('user_id', $user->id)->first();

        return $link !== null && !DiscordReward::where(['kind' => 'daily', 'period' => self::today()])
            ->where(fn ($q) => $q->where('user_id', $user->id)->orWhere('discord_id', $link->discord_id))->exists();
    }

    /** Hourly: the emblem role follows the emblem. @return list<string> */
    public static function syncRoles(): array
    {
        $role = (string) config('social.discord.emblem_role');
        if ($role === '' || !Discord::botReady()) {
            return [];
        }
        $done = [];
        foreach (DiscordLink::with('user')->get() as $link) {
            $should = (bool) $link->user?->isPremium();
            if ($should === $link->emblem_role) {
                continue;
            }
            try {
                $should ? Discord::addRole($link->discord_id, $role) : Discord::removeRole($link->discord_id, $role);
                $link->update(['emblem_role' => $should]);
                $done[] = ($should ? 'gave' : 'took') . " the emblem role ({$link->discord_name})";
            } catch (\Throwable $e) {
                $done[] = "emblem role for {$link->discord_name} failed: " . mb_substr($e->getMessage(), 0, 120);
            }
        }

        return $done;
    }

    public static function today(): string
    {
        return now()->setTimezone((string) config('genjutsu.game_timezone'))->toDateString();
    }

    /** Mails the rewards to the account's strongest ninja, once per period: sent, already, none, no_ninja, bad_reward. */
    private static function grant(string $kind, string $period, User $user, string $discordId, string $list, string $title, string $body): string
    {
        $rewards = array_values(array_filter(array_map('trim', explode(',', $list))));
        if ($rewards === []) {
            return 'none';
        }
        $character = Character::where('user_id', $user->id)->orderByDesc('level')->orderBy('id')->first();
        if ($character === null) {
            return 'no_ninja';
        }
        try {
            DB::transaction(function () use ($kind, $period, $user, $discordId, $character, $rewards, $title, $body) {
                DiscordReward::create(['kind' => $kind, 'period' => $period, 'user_id' => $user->id, 'discord_id' => $discordId, 'character_id' => $character->id]);
                MailService::send($character, $title, $body, $rewards, 'Genjutsu Discord');
            });
        } catch (UniqueConstraintViolationException) {
            return 'already';
        } catch (\App\Game\Amf\GameError $e) {
            Log::error('discord reward is not a valid reward id', ['reward' => $list, 'error' => $e->getMessage()]);

            return 'bad_reward';
        }

        return 'sent';
    }
}
