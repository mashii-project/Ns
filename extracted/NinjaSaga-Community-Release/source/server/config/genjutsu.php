<?php

/*
 * Genjutsu server settings that are not part of a stock Laravel install.
 * Values come from .env so production can differ without code changes.
 */
return [

    // The public domain shown to players (terms, e-mails). Never an address of the server:
    // the site sits behind Cloudflare and its origin must not appear anywhere.
    'domain' => (string) env('SITE_DOMAIN', 'genjutsu.cc'),

    // Game servers players choose from (Play, Store, Rankings, News). Each has its own game
    // database and admin settings; accounts, payments and support are shared.
    'servers' => [
        'classic' => [
            'name' => 'Classic',
            'version' => '',   // shown to players only when set
            'tagline' => 'The classic ninja adventure, as players remember it.',
            'description' => 'The full game: Arena PvP, Cooperative Hunting, clans, Hunting House, Senjutsu, bloodlines, emblems and the seasonal events.',
            'features' => ['Live Arena PvP with seasons', 'Clans and clan wars', 'Hunting House and Material House', 'Senjutsu, bloodlines and Ninja Emblem', 'Seasonal events: Halloween, Christmas, Easter...'],
            'enabled' => (bool) env('SERVER_CLASSIC_ENABLED', true),
        ],
        'sage' => [
            'name' => 'Sage',
            'version' => '',
            'tagline' => 'The Ninja Sage version of the game, in a world of its own.',
            'description' => 'A separate world with its own characters, rankings and events.',
            'features' => ['Its own characters and rankings', 'Its own events and store packages', 'Same Genjutsu account'],
            'enabled' => (bool) env('SERVER_SAGE_ENABLED', false),
        ],
    ],

    // Store promotions (App\Support\StoreOffers). Sales come from each server's event calendar.
    'store' => [
        'first_bonus_percent' => (int) env('STORE_FIRST_BONUS_PERCENT', 15),   // extra tokens on an account's first purchase (at most 15)
    ],

    // Free Ninja Emblem trial (App\Support\EmblemTrial): once per account, offered by the game's own
    // trial popup at start until taken. Reminded in its last remind_days; a mail when it ends.
    'emblem_trial' => [
        'enabled' => (bool) env('EMBLEM_TRIAL_ENABLED', true),
        'days' => (int) env('EMBLEM_TRIAL_DAYS', 7),
        'remind_days' => 2,
    ],

    // Free Tokens (App\Support\FreeTokens): tokens given for free that end on a date, in their own
    // bar; used before tokens, never where value leaves the account (Wallet::PAID_ONLY). The welcome
    // gift comes with the free Emblem trial, once per account and device, a few per connection.
    'free_tokens' => [
        'enabled' => (bool) env('FREE_TOKENS_ENABLED', true),
        'welcome_enabled' => (bool) env('FREE_TOKENS_WELCOME', true),
        'welcome_amount' => (int) env('FREE_TOKENS_WELCOME_AMOUNT', 2500),
        'welcome_days' => (int) env('FREE_TOKENS_WELCOME_DAYS', 7),
        'welcome_one_per_device' => true,
        'welcome_per_ip' => 3,      // welcome gifts per sign-up address (0 = no limit)
        'warn_hours' => 24,         // "ends soon" mail this long before a grant ends
    ],

    // Free Token giveaways on Discord (App\Giveaways\TokenGiveaways): the bot posts them in channel_id,
    // players join with a button, the job "giveaways" draws and delivers. weekly: the automatic one
    // (weekday 0 = Sunday, hour in game time, length in hours). sit_out: winners sit out the next N
    // giveaways, and sit_out_days: every giveaway drawn within that many days after their win
    // (players are not told; 0 = off). The weekly prize steps down from prize to prize_min.
    'giveaways' => [
        'enabled' => (bool) env('GIVEAWAYS_ENABLED', true),
        'channel_id' => (string) env('GIVEAWAYS_CHANNEL_ID', ''),
        // the automatic giveaway: one after another, every_days long, starting at hour (game time)
        // from the anchor day; the prize is drawn when it is made, from prize_min to prize in
        // steps, the small amounts much more often than the big ones
        'auto' => [
            'enabled' => (bool) env('GIVEAWAYS_AUTO', true),
            'anchor' => '2026-11-23',
            'every_days' => 3,
            'hour' => 20,
            'prize_min' => 500,
            'prize' => 2500,
            'step' => 100,
            'winners' => 1,
        ],
        // the weekly Ninja Emblem giveaway, next to the Token ones: every_days long from the anchor day at
        // hour (game time); each winner gets days of Ninja Emblem (players with the Emblem for good
        // cannot join)
        'emblem' => [
            'enabled' => (bool) env('GIVEAWAYS_EMBLEM', true),
            'anchor' => '2026-11-24',
            'every_days' => 7,
            'hour' => 20,
            'days' => 7,
            'winners' => 1,
        ],
        'min_level' => 10,          // a ninja at this level or higher to join
        'min_discord_days' => 7,    // age of the Discord account to join
        'sit_out' => 1,
        'sit_out_days' => 5,        // more than one automatic giveaway (3 days apart)
        'announce' => true,         // a news post (shared like other news) when one opens
        // a new giveaway's Discord message pings "everyone" or "here" ("" for none; edits never ping)
        'ping' => (string) env('GIVEAWAYS_PING', 'everyone'),
    ],

    // URL path of the Filament admin panel (staff only, 2FA required).
    // Use a non-obvious value in production, e.g. ADMIN_PATH=ops-7f3k.
    'admin_path' => trim((string) env('ADMIN_PATH', 'admin'), '/'),

    // Time zone that defines the game day (daily rewards, welcome-login days).
    // The upstream server used Malaysia/Singapore time (UTC+8).
    'game_timezone' => (string) env('GAME_TIMEZONE', 'Asia/Kuala_Lumpur'),

    // Bot check on registration and password reset (App\Support\Captcha).
    'captcha' => [
        'provider' => (string) env('CAPTCHA_PROVIDER', 'turnstile'), // turnstile | recaptcha | none
        'site_key' => (string) env('CAPTCHA_SITE_KEY', ''),
        'secret'   => (string) env('CAPTCHA_SECRET', ''),
    ],

    // New accounts per network (registration IP), counted from the accounts table so the limit
    // survives cache clears. 0 = no limit.
    'signup' => [
        'per_ip_day'   => (int) env('SIGNUP_PER_IP_DAY', 3),
        'per_ip_month' => (int) env('SIGNUP_PER_IP_MONTH', 8),
        // accounts one browser (its gj_dev mark) may create per day and in total
        'per_device_day' => (int) env('SIGNUP_PER_DEVICE_DAY', 2),
        'per_device_total' => (int) env('SIGNUP_PER_DEVICE_TOTAL', 5),
        // more throwaway e-mail domains to refuse (resources/data/disposable-email-domains.txt has the usual ones)
        'blocked_domains' => [],
    ],

    // Accounts nobody uses (no website or game sign-in) for inactive_days are removed with their
    // ninjas, after a warning e-mail warn_days before (App\Support\AccountSecurity::inactive; 0 = off).
    // Staff, resellers and, with keep_payers, accounts that bought tokens are kept.
    'accounts' => [
        'inactive_days' => (int) env('ACCOUNTS_INACTIVE_DAYS', 90),
        'warn_days' => 14,
        'keep_payers' => (bool) env('ACCOUNTS_KEEP_PAYERS', true),
    ],

    // Usernames nobody may register (checked case-insensitively).
    'reserved_usernames' => ['admin', 'administrator', 'moderator', 'mod', 'gm', 'gamemaster', 'staff',
        'support', 'system', 'server', 'genjutsu', 'official', 'owner', 'root', 'null', 'undefined'],

    // Addresses the game client receives at start-up (SystemLogin.checkVersion).
    'client' => [
        // Where skills, items, pets, sounds ... are loaded from (trailing slash).
        'cdn' => (string) env('GAME_CDN_URL', rtrim((string) env('APP_URL', 'http://127.0.0.1:8080'), '/') . '/game/'),
        // Every client is a browser client (Ruffle; the apps load the website): it gets these
        // placeholder hosts, which the Play page maps to the site's WebSocket tunnel
        // (/ws-proxy/chat, /ws-proxy/pvp).
        'web_chat_socket' => 'http://chat.genjutsu.internal:80',
        'web_pvp_socket' => 'http://pvp.genjutsu.internal:80/pvp',
        // Browser client build (tools/client-build --target web) and the URL path it is served at.
        'web_build_path' => (string) env('GAME_WEB_BUILD_PATH', base_path('../client/build/web')),
        'web_path' => '/game',
        // The game's files only for signed-in players (App\Support\CdnPass); the web server checks
        // the pass with the same secret (nginx secure_link). Empty: no check.
        'cdn_secret' => (string) env('CDN_PASS_SECRET', ''),
    ],

    // Profile photos are served from here (an image-only address in production, e.g.
    // https://img.genjutsu.cc pointing at public/storage); empty: the site's own /storage.
    'media_url' => (string) env('MEDIA_URL', ''),

    // Seasonal music (App\Support\SeasonMusic, client/gj/sounds/season): while the Event Calendar's
    // "theme.<key>" event runs (from..to below only before events:seed, MM-DD game time)
    // the season's theme plays in the village by default and its battle music in battles; a player
    // can pick another track in the game's Music window. Rakion's music: Halloween (Battle Halloween 01 in the village, 02 in battles) and Christmas.
    'music' => [
        'seasons' => [
            'halloween' => ['name' => 'Halloween', 'from' => '10-01', 'to' => '11-07',
                'village' => 'halloween-village.mp3', 'battle' => ['halloween-battle.mp3']],
            'christmas' => ['name' => 'Christmas', 'from' => '12-01', 'to' => '01-06',
                'village' => 'christmas-village.mp3', 'battle' => ['christmas-battle.mp3']],
        ],
        // a season key that plays now whatever the date (tests, previews)
        'force' => (string) env('GJ_MUSIC_SEASON', ''),
    ],

    // The seasonal look of the game and the website (App\Support\Season): 'auto' follows the
    // calendar's season events (as the music), 'off' never shows one, a season key (christmas, halloween) shows it now (tests,
    // previews). Site Settings > Game changes it.
    'season_theme' => (string) env('GJ_SEASON_THEME', 'auto'),
    // Local development only: the client measures the village roofs for the snow and writes them to
    // its log (Panel.gjThemeScan, tools/client-build/season/README.md).
    'season_scan' => (bool) env('GJ_SEASON_SCAN', false),

    // News posts that were replaced: old slug => the post that took its place. Until that post is
    // published the old link opens the news list, then the post itself.
    'news_moved' => [
        'bug-fixes-rollbacks-and-2500-tokens-for-everyone' => 'big-update-bug-fixes-fairer-gear-and-new-features',
        'update-double-xp-fixed-unfair-gear-removed-tokens-for-everyone' => 'big-update-bug-fixes-fairer-gear-and-new-features',
    ],

    // Website look: v1 (the classic one) or v2 (the new design, tested locally first; SITE_DESIGN in .env).
    'site_design' => env('SITE_DESIGN', 'v1') === 'v2' ? 'v2' : 'v1',

    // Community links shown in the website header.
    'social' => [
        'discord'  => (string) env('SOCIAL_DISCORD', ''),
        'facebook' => (string) env('SOCIAL_FACEBOOK', ''),
        'group'    => (string) env('SOCIAL_GROUP', ''),
    ],

    // Invite friends (App\Support\Referrals): when a player who signed up with someone's invite link
    // gets a ninja to this level, the inviter and the friend both get reward_tokens after a fair-play
    // check hold_hours later (same device or a failed battle check: nothing; same sign-up network, cheat
    // signals or more than monthly_auto_limit rewards of one inviter in a calendar month: staff decide,
    // 0 = no limit).
    'referral' => [
        'required_level' => (int) env('REFERRAL_REQUIRED_LEVEL', 20),
        'reward_tokens' => (int) env('REFERRAL_REWARD_TOKENS', 2500),
        'hold_hours' => (int) env('REFERRAL_HOLD_HOURS', 24),
        'monthly_auto_limit' => (int) env('REFERRAL_MONTHLY_AUTO_LIMIT', 10),
        'kunai' => (int) env('REFERRAL_KUNAI', 1), // Friendship Kunai for the in-game Invite Friends shop (the inviter)
        // the inviter's share of every Store purchase of the player it invited, percent of the tokens (0 = off)
        'commission_percent' => (int) env('REFERRAL_COMMISSION_PERCENT', 5),
    ],

    // Activity feed on the website: level-ups, wins, new jutsu ... other
    // players can claim a small reward from each post.
    'activity' => [
        'enabled' => (bool) env('ACTIVITY_ENABLED', true),
        'claim_reward' => (string) env('ACTIVITY_CLAIM_REWARD', 'gold_1000'),
        'daily_claims' => (int) env('ACTIVITY_DAILY_CLAIMS', 10),   // per account
        'claims_per_post' => 10,
        'post_hours' => 48,
    ],

    'clan_season' => [
        // Clan reputation starts from zero in every new season.
        'reset_reputation' => (bool) env('CLAN_SEASON_RESET_REPUTATION', true),
    ],

    'battle' => [
        // A PvE battle that "finishes" sooner than this after it started is
        // rejected (bots and packet replays). Real fights take longer.
        'min_seconds' => (int) env('BATTLE_MIN_SECONDS', 4),

        // Battles a character may start per clock hour across all battle types
        // (0 = unlimited). Real players stay far below this; farming bots do not.
        'max_per_hour' => (int) env('BATTLE_MAX_PER_HOUR', 180),
    ],

    // Anti-cheat (App\Support\AntiCheat): signals of the last 24 hours that weigh ban_score or more
    // ban automatically by the graded steps (hours; null = permanent). Play-pattern checks only flag.
    'anticheat' => [
        'enabled' => (bool) env('ANTICHEAT_ENABLED', true),
        'ban_score' => (int) env('ANTICHEAT_BAN_SCORE', 9),
        'ban_steps' => [1 => 24, 2 => 168, 3 => null],
        // the server's check of every won PvE battle's flow log (App\Game\Support\BattleAudit):
        // enforce = a battle with a problem a normal client cannot send (BattleAudit::ENFORCED) pays
        // nothing and weighs as a signal, the rest are notes for staff; observe = everything is
        // recorded and flagged for staff only; off = not checked. Live runs enforce since 2026-11-23.
        'battle_audit' => (string) env('ANTICHEAT_BATTLE_AUDIT', 'enforce'),
        'bot_min_battles' => 60,      // battles in 24 hours before the pattern checks look
        'bot_active_hours' => 20,     // hours with battles in a day
        'bot_regular_cv' => 0.08,     // spread of the time between battles below this is machine-like
    ],

];
