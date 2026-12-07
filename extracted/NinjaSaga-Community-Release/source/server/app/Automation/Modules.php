<?php

namespace App\Automation;

/**
 * Every job that runs by itself, with how often. They run through Automation::run (routes/console.php
 * schedules "auto:run <key>"): logged, retried, paused by the kill switch, watched by the watchdog.
 * Each job is safe to run again: rewards and posts check what was already done.
 */
final class Modules
{
    /** key => [label, cron, artisan command, what it does] */
    public const ALL = [
        'watchdog'        => ['Watchdog', '* * * * *', 'auto:watchdog', 'Checks every job and game service; reruns a late job.'],
        'events_state'    => ['Event calendar', '*/5 * * * *', 'events:tick', 'Moves events and seasons from scheduled to active, closing, ended and rewarded; warns when season rewards are late.'],
        'events_announce' => ['Event news', '*/5 * * * *', 'events:announce', 'Posts news when an event or sale starts.'],
        'referrals'       => ['Invite rewards', '*/10 * * * *', 'referrals:pay', 'Sends invite rewards for friends who reached the level.'],
        'giveaway'        => ['Giveaway draws', '*/5 * * * *', 'giveaway:draw', 'Draws finished giveaways and mails the prizes.'],
        'activity_pvp'    => ['Arena wins feed', '*/5 * * * *', 'activity:pvp', 'Posts new Arena wins to the activity feed.'],
        'clan_season'     => ['Clan seasons', '0 * * * *', 'clan:season', 'Freezes and checks finished clan seasons; mails the rewards after the check.'],
        'pve_season'      => ['Cooperative Hunting seasons', '5 * * * *', 'pve:season', 'Freezes and checks finished hunting seasons; mails the rewards after the check.'],
        'pvp_season'      => ['Arena League seasons', '10 * * * *', 'pvp:season', 'Freezes and checks ended Arena seasons; mails the rewards after the check.'],
        'anticheat'       => ['Anti-cheat checks', '20 * * * *', 'anticheat:scan', 'Flags bot-like play, ends timed bans that ran out, removes old records.'],
        'social'          => ['Discord news', '* * * * *', 'social:run', 'Shares new news posts on the Discord news channel.'],
        'discord_roles'   => ['Discord roles', '15 * * * *', 'discord:roles', 'Gives and takes the emblem role on Discord when a linked player\'s emblem starts or ends.'],
        'newsletter'      => ['News e-mails', '* * * * *', 'newsletter:run', 'E-mails news to players who asked for it: right-away posts at once, the others together once a day.'],
        'inactive_accounts' => ['Inactive accounts', '30 4 * * *', 'accounts:inactive', 'Warns and then removes accounts nobody used for months.'],
        'payments_health' => ['Payment checks', '*/5 * * * *', 'payments:health', 'Checks the payment providers and refreshes their lists.'],
        'payments_sweep'  => ['Payment tidy-up', '*/10 * * * *', 'payments:sweep', 'Fetches late crypto notices, expires unpaid card orders.'],
        'market'          => ['Market listings', '*/10 * * * *', 'market:expire', 'Sends unsold Market items back to their sellers by mail.'],
        'crew'            => ['Crew war', '*/10 * * * *', 'crew:tick', 'Gives out the castles when Phase 2 starts and pays the season when its results begin.'],
        'emblem_trial'    => ['Free Emblem trials', '25 * * * *', 'emblem:trials', 'Mails players whose free Ninja Emblem trial ended (nothing is deleted; extra ninjas wait for the Emblem).'],
        'free_tokens'     => ['Free Tokens', '35 * * * *', 'freetokens:expire', 'Ends Free Tokens whose time is over and mails players a day before theirs end.'],
        'giveaways'       => ['Free Token giveaways', '* * * * *', 'giveaways:run', 'Schedules the weekly Discord giveaway, opens due ones, draws ended ones, delivers the prizes and names the winners on Discord.'],
        'weekly_gift'     => ['Weekly update gifts', '* * * * *', 'weekly:gifts', 'Gives the weekly update gift to active players in batches.'],
    ];

    public static function get(string $key): ?array
    {
        $m = self::ALL[$key] ?? null;

        return $m ? ['key' => $key, 'label' => $m[0], 'cron' => $m[1], 'command' => $m[2], 'what' => $m[3]] : null;
    }

    /** @return list<array{key: string, label: string, cron: string, command: string, what: string}> */
    public static function list(): array
    {
        return array_map(fn (string $k) => self::get($k), array_keys(self::ALL));
    }
}
