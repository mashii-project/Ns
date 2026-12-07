<?php

namespace App\Giveaways;

use App\Models\Character;
use App\Models\DiscordLink;
use App\Models\TokenGiveaway;
use App\Models\TokenGiveawayEntry;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\RateLimiter;

/**
 * The Join button of a giveaway message (a Discord message component, custom_id gw:join:<id>). The
 * answer is always shown to the player only. One entry per game account and per Discord account.
 */
final class TokenGiveawayJoin
{
    private const EPHEMERAL = 64;

    /** Clicks per Discord account per minute. */
    private const CLICKS = 5;

    /** Discord's epoch (2015-01-01) in milliseconds: an id's first 42 bits count from it. */
    private const DISCORD_EPOCH = 1420070400000;

    /** True when the interaction is one of our buttons. */
    public static function handles(string $customId): bool
    {
        return str_starts_with($customId, 'gw:');
    }

    /** @return array<string, mixed> the "data" of the answer */
    public static function click(string $customId, string $discordId, ?string $guildId): array
    {
        if (!preg_match('/^gw:join:([1-9]\d{0,9})$/', $customId, $m) || !preg_match('/^\d{5,25}$/', $discordId)) {
            return self::say('This button is not known.');
        }
        if ($guildId === null || $guildId !== (string) config('social.discord.guild_id')) {
            return self::say('Join on the Genjutsu Discord server.');
        }
        $key = 'token-giveaway:click:' . $discordId;
        if (RateLimiter::tooManyAttempts($key, self::CLICKS)) {
            return self::say('Slow down a little and try again in a minute.');
        }
        RateLimiter::hit($key, 60);

        $g = TokenGiveaway::find((int) $m[1]);
        if ($g === null || !TokenGiveaways::enabled() || !$g->isOpen()) {
            return self::say('This giveaway is not open.');
        }
        $link = DiscordLink::where('discord_id', $discordId)->first();
        $user = $link ? User::find($link->user_id) : null;
        if ($user === null) {
            return self::say('Link your Discord to your game account first: website Settings, Discord section. ' . route('site.settings') . '#discord');
        }
        if (TokenGiveawayEntry::where('giveaway_id', $g->id)->where(fn ($q) => $q->where('user_id', $user->id)->orWhere('discord_id', $discordId))->exists()) {
            return self::say('You are already in.');
        }
        if ($user->isBanned()) {
            return self::say('Your game account cannot join giveaways.');
        }
        if ($g->isEmblem() && $user->hasLastingEmblem()) {
            return self::say('You already have the Ninja Emblem for good: this giveaway is for players without it. Join the Token giveaways!');
        }
        $level = max(1, (int) config('genjutsu.giveaways.min_level', 10));
        if ((int) Character::where('user_id', $user->id)->max('level') < $level) {
            return self::say("You need a ninja at level $level or higher to join.");
        }
        $days = max(0, (int) config('genjutsu.giveaways.min_discord_days', 7));
        if ($days > 0 && self::discordCreated($discordId) > (int) (now()->subDays($days)->getPreciseTimestamp(3))) {
            return self::say("Your Discord account must be at least $days " . ($days === 1 ? 'day' : 'days') . ' old to join.');
        }

        try {
            DB::transaction(function () use ($g, $user, $discordId) {
                TokenGiveawayEntry::create(['giveaway_id' => $g->id, 'user_id' => $user->id, 'discord_id' => $discordId]);
                TokenGiveaway::whereKey($g->id)->increment('entries');
            });
        } catch (UniqueConstraintViolationException) {
            return self::say('You are already in.');
        }
        $end = $g->ends_at->getTimestamp();

        return self::say("You are in! The draw is <t:$end:R> (<t:$end:f>). Good luck!");
    }

    /** When the Discord account was made (milliseconds), from its id. */
    public static function discordCreated(string $discordId): int
    {
        return ((int) $discordId >> 22) + self::DISCORD_EPOCH;
    }

    private static function say(string $text): array
    {
        return ['content' => $text, 'flags' => self::EPHEMERAL];
    }
}
