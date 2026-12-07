<?php

/*
 * Discord (App\Social). Every key is set in the admin panel (Site Settings, Community) and kept
 * encrypted; these .env values are only the fallback. The server only calls out (Discord's API over
 * HTTPS); Discord calls back on the site's own address. The Facebook Page gets the news from the
 * RSS feed /news/rss.xml through Zapier (the same posts, the same two switches below).
 */
return [

    // News posts shared by the job "social" to a Discord channel webhook, and listed in the RSS feed.
    'share' => [
        'enabled' => true,
        // Automatic posts (event starts, sales, season results) are shared too.
        'auto_posts' => true,
    ],

    'discord' => [
        // Channel settings, Integrations, Webhooks: the news channel's webhook address.
        'news_webhook' => env('DISCORD_NEWS_WEBHOOK'),
        // News messages ping @everyone in the news channel (owner, 2026-11-30).
        'news_everyone' => (bool) env('DISCORD_NEWS_EVERYONE', true),

        // Discord application (discord.com/developers): slash commands, account linking, roles.
        'app_id' => env('DISCORD_APP_ID'),
        'public_key' => env('DISCORD_PUBLIC_KEY'),
        'bot_token' => env('DISCORD_BOT_TOKEN'),
        'client_secret' => env('DISCORD_CLIENT_SECRET'),
        'guild_id' => env('DISCORD_GUILD_ID'),
        // Roles the bot gives: every linked player, and players with an active emblem.
        'linked_role' => env('DISCORD_LINKED_ROLE'),
        'emblem_role' => env('DISCORD_EMBLEM_ROLE'),

        // Rewards (in-game mail ids, comma separated): once for linking, and each day while linked.
        'link_reward' => 'gold_20000',
        'daily_reward' => 'gold_3000',
    ],
];
