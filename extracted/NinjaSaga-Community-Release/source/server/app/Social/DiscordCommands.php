<?php

namespace App\Social;

use App\Automation\Watchdog;
use App\Game\Events\EventRuns;
use App\Game\Support\Clans;
use App\Game\Support\GameDb;
use App\Game\Support\PvpRecords;
use App\Models\Character;
use App\Models\DiscordLink;
use App\Models\GameSession;
use App\Models\User;
use Illuminate\Support\Facades\Cache;

/**
 * The bot's slash commands (Discord calls /discord/interactions): /status, /top, /events, /giveaway
 * (answered in the channel), /link, /daily and /support (answered to the player only). Times are Discord timestamps,
 * so every player sees them in their own time zone.
 */
final class DiscordCommands
{
    private const EPHEMERAL = 64;

    private const COLOR = 0x8F2FD6;

    public const COMMANDS = [
        ['name' => 'status', 'type' => 1, 'description' => 'Players online, the Arena and what is running now'],
        ['name' => 'top', 'type' => 1, 'description' => 'The top 10 of a leaderboard', 'options' => [[
            'type' => 3, 'name' => 'board', 'description' => 'Which leaderboard', 'required' => true,
            'choices' => [['name' => 'Arena (PvP)', 'value' => 'pvp'], ['name' => 'Levels (PvE)', 'value' => 'pve'], ['name' => 'Clans', 'value' => 'clans']],
        ]]],
        ['name' => 'events', 'type' => 1, 'description' => 'Events running now and coming up'],
        ['name' => 'link', 'type' => 1, 'description' => 'Link your Genjutsu account to Discord'],
        ['name' => 'daily', 'type' => 1, 'description' => 'Get your daily reward for being linked'],
        ['name' => 'support', 'type' => 1, 'description' => 'Get help from the Genjutsu team'],
        ['name' => 'giveaway', 'type' => 1, 'description' => 'The Token giveaway running now'],
    ];

    /** @return array<string, mixed> the "data" of the answer */
    public static function answer(string $name, array $options, string $discordId, ?string $guildId): array
    {
        return match ($name) {
            'status' => self::status(),
            'top' => self::top((string) (collect($options)->firstWhere('name', 'board')['value'] ?? 'pvp')),
            'events' => self::events(),
            'link' => self::link($discordId),
            'daily' => self::daily($discordId, $guildId),
            'support' => ['content' => 'Open a ticket and the team answers you there: ' . route('site.support'), 'flags' => self::EPHEMERAL],
            'giveaway' => self::giveaway(),
            default => ['content' => 'This command is not known.', 'flags' => self::EPHEMERAL],
        };
    }

    private static function status(): array
    {
        $online = (int) Cache::remember('online:classic', 60, fn () => GameSession::where('last_seen_at', '>=', now()->subMinutes(10))
            ->whereNotNull('character_id')->distinct()->count('user_id'));
        $pvp = Watchdog::service('pvp');
        $running = array_slice(self::running(), 0, 6);

        return ['embeds' => [[
            'title' => 'Genjutsu',
            'url' => route('site.play'),
            'color' => self::COLOR,
            'fields' => [
                ['name' => 'Online', 'value' => $online . ' ' . ($online === 1 ? 'player' : 'players'), 'inline' => true],
                ['name' => 'Arena', 'value' => $pvp === null ? 'Unknown' : ($pvp['ok'] ? 'Open' : 'Down for now'), 'inline' => true],
                ['name' => 'Running now', 'value' => $running ? implode("\n", array_map(fn ($i) => self::line($i, true), $running)) : 'Nothing right now.'],
            ],
        ]]];
    }

    private static function top(string $board): array
    {
        $rows = Cache::remember('discord:top:' . $board, 60, fn () => match ($board) {
            'pve' => Character::whereNotIn('user_id', self::unranked())->orderByDesc('level')->orderByDesc('xp')->orderBy('id')->limit(10)
                ->get(['name', 'level', 'rank'])->map(fn ($c) => "**{$c->name}** Lv {$c->level}, " . Character::rankName((int) $c->rank))->all(),
            'clans' => GameDb::table('clans')->selectRaw('name, case when season = ? then reputation else 0 end as reputation', [Clans::season()])
                ->orderByDesc('reputation')->orderBy('id')->limit(10)->get()->map(fn ($c) => "**{$c->name}** " . number_format((int) $c->reputation) . ' reputation')->all(),
            default => array_map(fn ($r) => "**{$r->name}** " . number_format((int) $r->season_points) . " points, Lv {$r->level}",
                array_slice(array_values(array_filter(PvpRecords::ranking(30), fn ($r) => !in_array($r->user_id, self::unranked(), true))), 0, 10)),
        });
        [$title, $page] = match ($board) {
            'pve' => ['Top 10: Levels', route('site.pve')],
            'clans' => ['Top 10: Clans', route('site.clans')],
            default => ['Top 10: Arena', route('site.pvp')],
        };
        $lines = array_map(fn ($line, $i) => ($i + 1) . '. ' . $line, $rows, array_keys($rows));

        return ['embeds' => [['title' => $title, 'url' => $page, 'color' => self::COLOR, 'description' => $lines ? implode("\n", $lines) : 'Nobody yet.']]];
    }

    private static function events(): array
    {
        $now = now()->toImmutable();
        $coming = [];
        foreach (EventRuns::calendar($now, $now->addDays(EventRuns::AHEAD)) as $i) {
            if ($i['state'] === 'scheduled' && $i['kind'] !== 'weekly' && !isset($coming[$i['key']])) {
                $coming[$i['key']] = $i;
            }
        }
        $running = array_slice(self::running(), 0, 8);
        $coming = array_slice(array_values($coming), 0, 6);

        return ['embeds' => [[
            'title' => 'Events',
            'url' => route('site.events'),
            'color' => self::COLOR,
            'fields' => [
                ['name' => 'Running now', 'value' => $running ? implode("\n", array_map(fn ($i) => self::line($i, true), $running)) : 'Nothing right now.'],
                ['name' => 'Coming up', 'value' => $coming ? implode("\n", array_map(fn ($i) => self::line($i, false), $coming)) : 'Nothing planned yet.'],
            ],
        ]]];
    }

    private static function link(string $discordId): array
    {
        $link = DiscordLink::where('discord_id', $discordId)->with('user')->first();
        if ($link?->user) {
            return ['content' => "Your Discord is linked to **{$link->user->username}**. Use /daily each day for your reward.", 'flags' => self::EPHEMERAL];
        }

        return ['content' => 'Link your Genjutsu account here: ' . route('site.discord.link'), 'flags' => self::EPHEMERAL];
    }

    private static function daily(string $discordId, ?string $guildId): array
    {
        if ($guildId === null || $guildId !== (string) config('social.discord.guild_id')) {
            return ['content' => 'Use /daily on the Genjutsu Discord server.', 'flags' => self::EPHEMERAL];
        }
        $user = User::whereKey(DiscordLink::where('discord_id', $discordId)->value('user_id'))->first();
        if ($user === null) {
            return ['content' => 'Link your Genjutsu account first: ' . route('site.discord.link'), 'flags' => self::EPHEMERAL];
        }
        $text = match (DiscordLinks::daily($user, true)) {
            'sent' => 'Your daily reward is in your game mail. See you tomorrow!',
            'already' => 'You already got today\'s reward. Come back tomorrow!',
            'no_ninja' => 'Make a ninja in the game first, then use /daily again.',
            'none' => 'There is no daily reward right now.',
            default => 'The reward could not be sent right now. Please try again later.',
        };

        return ['content' => $text, 'flags' => self::EPHEMERAL];
    }

    /** The Free Token giveaway running now (App\Giveaways\TokenGiveaways), with a link to its message. */
    private static function giveaway(): array
    {
        $g = \App\Giveaways\TokenGiveaways::enabled() ? \App\Models\TokenGiveaway::where('status', 'open')->where('ends_at', '>', now())->orderBy('ends_at')->first() : null;
        if ($g === null) {
            return ['content' => 'There is no giveaway right now.', 'flags' => self::EPHEMERAL];
        }
        $end = $g->ends_at->getTimestamp();
        $url = \App\Giveaways\TokenGiveaways::messageUrl($g) ?? route('site.giveaways.show', $g->id);

        return ['embeds' => [[
            'title' => $g->title,
            'url' => $url,
            'color' => self::COLOR,
            'description' => '**' . $g->prizeLine() . "**\nEnds <t:$end:R> (<t:$end:f>)\n\n[Join here]($url)",
        ]]];
    }

    /** @return list<array> events and seasons running now, the soonest to end first */
    private static function running(): array
    {
        $now = now()->toImmutable();
        $running = array_values(array_filter(EventRuns::calendar($now, $now->addDay()), fn ($i) => in_array($i['state'], ['active', 'closing'], true)));
        usort($running, fn ($a, $b) => [$a['end'] === null, $a['end'], $a['name']] <=> [$b['end'] === null, $b['end'], $b['name']]);

        return $running;
    }

    private static function line(array $i, bool $running): string
    {
        return $running
            ? "**{$i['name']}**" . ($i['end'] ? ' ends <t:' . $i['end']->getTimestamp() . ':R>' : '')
            : "**{$i['name']}** <t:" . $i['start']->getTimestamp() . ':R>';
    }

    /** Banned and staff accounts are not ranked. @return list<int> */
    private static function unranked(): array
    {
        return Cache::remember('ranking:unranked', 60, fn () => User::whereNotNull('banned_at')->orWhere('role', '!=', User::ROLE_PLAYER)->pluck('id')->all());
    }
}
