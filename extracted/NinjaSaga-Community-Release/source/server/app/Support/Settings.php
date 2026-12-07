<?php

namespace App\Support;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * Admin-editable settings, stored encrypted in `site_settings` and applied on
 * top of config/*.php (whose .env values stay the fallback).
 *
 * DEFINITIONS lists every setting: the config key it overrides, its type, and
 * whether it is a secret (never shown again in the admin panel once saved).
 */
final class Settings
{
    private const CACHE_KEY = 'site-settings:v1';

    public const DEFINITIONS = [
        // Mail (SMTP)
        'mail.host'         => ['config' => 'mail.mailers.smtp.host'],
        'mail.port'         => ['config' => 'mail.mailers.smtp.port', 'type' => 'int'],
        'mail.username'     => ['config' => 'mail.mailers.smtp.username'],
        'mail.password'     => ['config' => 'mail.mailers.smtp.password', 'secret' => true],
        'mail.scheme'       => ['config' => 'mail.mailers.smtp.scheme'],
        'mail.from_address' => ['config' => 'mail.from.address'],
        'mail.from_name'    => ['config' => 'mail.from.name'],
        'mail.reply_to'     => ['config' => 'mail.reply_to.address'],
        'mail.smtp.enabled' => ['config' => 'mailing.providers.smtp.enabled', 'type' => 'bool'],
        'mail.smtp.order'   => ['config' => 'mailing.providers.smtp.order', 'type' => 'int'],
        'mail.smtp.daily'   => ['config' => 'mailing.providers.smtp.daily', 'type' => 'int'],

        // Mail providers (App\Mailing\Providers), tried in their order
        'mail.brevo.enabled'      => ['config' => 'mailing.providers.brevo.enabled', 'type' => 'bool'],
        'mail.brevo.order'        => ['config' => 'mailing.providers.brevo.order', 'type' => 'int'],
        'mail.brevo.key'          => ['config' => 'mailing.providers.brevo.key', 'secret' => true],
        'mail.brevo.daily'        => ['config' => 'mailing.providers.brevo.daily', 'type' => 'int'],
        'mail.mailjet.enabled'    => ['config' => 'mailing.providers.mailjet.enabled', 'type' => 'bool'],
        'mail.mailjet.order'      => ['config' => 'mailing.providers.mailjet.order', 'type' => 'int'],
        'mail.mailjet.key'        => ['config' => 'mailing.providers.mailjet.key', 'secret' => true],
        'mail.mailjet.secret'     => ['config' => 'mailing.providers.mailjet.secret', 'secret' => true],
        'mail.mailjet.daily'      => ['config' => 'mailing.providers.mailjet.daily', 'type' => 'int'],
        'mail.resend.enabled'     => ['config' => 'mailing.providers.resend.enabled', 'type' => 'bool'],
        'mail.resend.order'       => ['config' => 'mailing.providers.resend.order', 'type' => 'int'],
        'mail.resend.key'         => ['config' => 'mailing.providers.resend.key', 'secret' => true],
        'mail.resend.daily'       => ['config' => 'mailing.providers.resend.daily', 'type' => 'int'],
        'mail.sendpulse.enabled'  => ['config' => 'mailing.providers.sendpulse.enabled', 'type' => 'bool'],
        'mail.sendpulse.order'    => ['config' => 'mailing.providers.sendpulse.order', 'type' => 'int'],
        'mail.sendpulse.id'       => ['config' => 'mailing.providers.sendpulse.id', 'secret' => true],
        'mail.sendpulse.secret'   => ['config' => 'mailing.providers.sendpulse.secret', 'secret' => true],
        'mail.sendpulse.daily'    => ['config' => 'mailing.providers.sendpulse.daily', 'type' => 'int'],

        // News e-mails (App\Mailing\Newsletter)
        'newsletter.enabled'    => ['config' => 'mailing.newsletter.enabled', 'type' => 'bool'],
        'newsletter.hour'       => ['config' => 'mailing.newsletter.hour', 'type' => 'int'],
        'newsletter.auto_posts' => ['config' => 'mailing.newsletter.auto_posts', 'type' => 'bool'],
        'newsletter.reserve'    => ['config' => 'mailing.newsletter.reserve', 'type' => 'int'],
        'newsletter.batch'      => ['config' => 'mailing.newsletter.batch', 'type' => 'int'],

        // Captcha
        'captcha.provider'  => ['config' => 'genjutsu.captcha.provider'],
        'captcha.site_key'  => ['config' => 'genjutsu.captcha.site_key'],
        'captcha.secret'    => ['config' => 'genjutsu.captcha.secret', 'secret' => true],
        'signup.per_ip_day'   => ['config' => 'genjutsu.signup.per_ip_day', 'type' => 'int'],
        'signup.per_ip_month' => ['config' => 'genjutsu.signup.per_ip_month', 'type' => 'int'],
        'signup.per_device_day'   => ['config' => 'genjutsu.signup.per_device_day', 'type' => 'int'],
        'signup.per_device_total' => ['config' => 'genjutsu.signup.per_device_total', 'type' => 'int'],
        'signup.blocked_domains'  => ['config' => 'genjutsu.signup.blocked_domains', 'type' => 'list'],
        'accounts.inactive_days'  => ['config' => 'genjutsu.accounts.inactive_days', 'type' => 'int'],
        'accounts.keep_payers'    => ['config' => 'genjutsu.accounts.keep_payers', 'type' => 'bool'],

        // Payments
        'nowpayments.enabled'    => ['config' => 'payments.nowpayments.enabled', 'type' => 'bool'],
        'nowpayments.sandbox'    => ['config' => 'payments.nowpayments.sandbox', 'type' => 'bool'],
        'nowpayments.api_key'    => ['config' => 'payments.nowpayments.api_key', 'secret' => true],
        'nowpayments.ipn_secret' => ['config' => 'payments.nowpayments.ipn_secret', 'secret' => true],
        'card.enabled'           => ['config' => 'payments.card.enabled', 'type' => 'bool'],
        'card.paused'            => ['config' => 'payments.card.paused', 'type' => 'bool'],
        'card.notice'            => ['config' => 'payments.card.notice'],
        'card.disabled_methods'  => ['config' => 'payments.card.disabled_methods', 'type' => 'list'],
        'card.min_level'         => ['config' => 'payments.card.min_level', 'type' => 'int'],
        'card.daily_limit'       => ['config' => 'payments.card.daily_limit', 'type' => 'int'],
        'card.min_paid_percent'  => ['config' => 'payments.card.min_paid_percent', 'type' => 'int'],
        'paygate.enabled'        => ['config' => 'payments.gateways.paygate.enabled', 'type' => 'bool'],
        'paygate.wallet'         => ['config' => 'payments.gateways.paygate.wallet'],
        'card2crypto.enabled'    => ['config' => 'payments.gateways.card2crypto.enabled', 'type' => 'bool'],
        'card2crypto.wallet'     => ['config' => 'payments.gateways.card2crypto.wallet'],

        // Resellers
        'resellers.enabled'           => ['config' => 'resellers.enabled', 'type' => 'bool'],
        'resellers.sales_tiers'       => ['config' => 'resellers.sales_tiers', 'type' => 'list'],
        'resellers.max_discount'      => ['config' => 'resellers.max_discount', 'type' => 'int'],
        'resellers.map_percent'       => ['config' => 'resellers.map_percent', 'type' => 'int'],
        'resellers.event_map_percent' => ['config' => 'resellers.event_map_percent', 'type' => 'int'],
        'resellers.first_stock_limit' => ['config' => 'resellers.first_stock_limit', 'type' => 'int'],
        'resellers.auto_reject_below' => ['config' => 'resellers.auto_reject_below', 'type' => 'int'],
        'resellers.auto_approve_from' => ['config' => 'resellers.auto_approve_from', 'type' => 'int'],
        'resellers.cancel_limit'      => ['config' => 'resellers.cancel_limit', 'type' => 'int'],
        'resellers.offsite_strikes'   => ['config' => 'resellers.offsite_strikes', 'type' => 'int'],

        // Automation kill switch (System status page)
        'automation.paused'         => ['config' => 'automation.paused', 'type' => 'bool'],
        'automation.paused_modules' => ['config' => 'automation.paused_modules', 'type' => 'list'],

        // Discord and the news RSS feed (App\Social)
        'share.enabled'         => ['config' => 'social.share.enabled', 'type' => 'bool'],
        'share.auto_posts'      => ['config' => 'social.share.auto_posts', 'type' => 'bool'],
        'discord.news_webhook'  => ['config' => 'social.discord.news_webhook', 'secret' => true],
        'discord.news_everyone' => ['config' => 'social.discord.news_everyone', 'type' => 'bool'],
        'discord.app_id'        => ['config' => 'social.discord.app_id'],
        'discord.public_key'    => ['config' => 'social.discord.public_key'],
        'discord.bot_token'     => ['config' => 'social.discord.bot_token', 'secret' => true],
        'discord.client_secret' => ['config' => 'social.discord.client_secret', 'secret' => true],
        'discord.guild_id'      => ['config' => 'social.discord.guild_id'],
        'discord.linked_role'   => ['config' => 'social.discord.linked_role'],
        'discord.emblem_role'   => ['config' => 'social.discord.emblem_role'],
        'discord.link_reward'   => ['config' => 'social.discord.link_reward'],
        'discord.daily_reward'  => ['config' => 'social.discord.daily_reward'],

        // Free Token giveaways on Discord (App\Giveaways\TokenGiveaways)
        'giveaways.enabled'           => ['config' => 'genjutsu.giveaways.enabled', 'type' => 'bool'],
        'giveaways.channel_id'        => ['config' => 'genjutsu.giveaways.channel_id'],
        'giveaways.auto.enabled'      => ['config' => 'genjutsu.giveaways.auto.enabled', 'type' => 'bool'],
        'giveaways.auto.every_days'   => ['config' => 'genjutsu.giveaways.auto.every_days', 'type' => 'int'],
        'giveaways.auto.hour'         => ['config' => 'genjutsu.giveaways.auto.hour', 'type' => 'int'],
        'giveaways.auto.prize_min'    => ['config' => 'genjutsu.giveaways.auto.prize_min', 'type' => 'int'],
        'giveaways.auto.prize'        => ['config' => 'genjutsu.giveaways.auto.prize', 'type' => 'int'],
        'giveaways.auto.winners'      => ['config' => 'genjutsu.giveaways.auto.winners', 'type' => 'int'],
        'giveaways.emblem.enabled'    => ['config' => 'genjutsu.giveaways.emblem.enabled', 'type' => 'bool'],
        'giveaways.emblem.days'       => ['config' => 'genjutsu.giveaways.emblem.days', 'type' => 'int'],
        'giveaways.emblem.winners'    => ['config' => 'genjutsu.giveaways.emblem.winners', 'type' => 'int'],
        'giveaways.min_level'         => ['config' => 'genjutsu.giveaways.min_level', 'type' => 'int'],
        'giveaways.min_discord_days'  => ['config' => 'genjutsu.giveaways.min_discord_days', 'type' => 'int'],
        'giveaways.sit_out'           => ['config' => 'genjutsu.giveaways.sit_out', 'type' => 'int'],
        'giveaways.announce'          => ['config' => 'genjutsu.giveaways.announce', 'type' => 'bool'],

        // Downloads

        // Community links
        'social.discord'  => ['config' => 'genjutsu.social.discord'],
        'social.facebook' => ['config' => 'genjutsu.social.facebook'],
        'social.group'    => ['config' => 'genjutsu.social.group'],

        // Game
        'game.timezone'           => ['config' => 'genjutsu.game_timezone'],
        'season.theme'            => ['config' => 'genjutsu.season_theme'],
        'game.battle_max_per_hour' => ['config' => 'genjutsu.battle.max_per_hour', 'type' => 'int'],
        'anticheat.enabled'        => ['config' => 'genjutsu.anticheat.enabled', 'type' => 'bool'],
        'anticheat.ban_score'      => ['config' => 'genjutsu.anticheat.ban_score', 'type' => 'int'],

        // Market (App\Game\Ui\Panels\Market)
        'market.enabled'             => ['config' => 'game.market.enabled', 'type' => 'bool'],
        'market.fee_percent'         => ['config' => 'game.market.fee_percent', 'type' => 'int'],
        'market.price_min'           => ['config' => 'game.market.price_min', 'type' => 'int'],
        'market.price_max'           => ['config' => 'game.market.price_max', 'type' => 'int'],
        'market.days'                => ['config' => 'game.market.days', 'type' => 'int'],
        'market.max_listings'        => ['config' => 'game.market.max_listings', 'type' => 'int'],
        'market.bank_max'            => ['config' => 'game.market.bank_max', 'type' => 'int'],
        'market.block_shared_device' => ['config' => 'game.market.block_shared_device', 'type' => 'bool'],

        // Crew war (App\Game\Crew)
        'crew.enabled'                => ['config' => 'game.crew.enabled', 'type' => 'bool'],
        'crew.min_level'              => ['config' => 'game.crew.min_level', 'type' => 'int'],
        'crew.create_tokens'          => ['config' => 'game.crew.create_tokens', 'type' => 'int'],
        'crew.rename_tokens'          => ['config' => 'game.crew.rename_tokens', 'type' => 'int'],
        'crew.stamina.refill_tokens'  => ['config' => 'game.crew.stamina.refill_tokens', 'type' => 'int'],
        'crew.stamina.upgrade_tokens' => ['config' => 'game.crew.stamina.upgrade_tokens', 'type' => 'int'],
        'crew.recover.tokens'         => ['config' => 'game.crew.recover.tokens', 'type' => 'int'],
        'crew.minigame.time_tokens'   => ['config' => 'game.crew.minigame.time_tokens', 'type' => 'int'],
        'crew.minigame.heart_tokens'  => ['config' => 'game.crew.minigame.heart_tokens', 'type' => 'int'],
        'crew.pool.base'              => ['config' => 'game.crew.pool.base', 'type' => 'int'],
        'crew.pool.share'             => ['config' => 'game.crew.pool.share', 'type' => 'int'],
        'crew.pool.cap'               => ['config' => 'game.crew.pool.cap', 'type' => 'int'],

        // Invite friends
        'store.first_bonus_percent' => ['config' => 'genjutsu.store.first_bonus_percent', 'type' => 'int'],

        // Free Ninja Emblem trial
        'emblem_trial.enabled' => ['config' => 'genjutsu.emblem_trial.enabled', 'type' => 'bool'],
        'emblem_trial.days'    => ['config' => 'genjutsu.emblem_trial.days', 'type' => 'int'],

        // Free Tokens (App\Support\FreeTokens)
        'free_tokens.enabled'                => ['config' => 'genjutsu.free_tokens.enabled', 'type' => 'bool'],
        'free_tokens.welcome_enabled'        => ['config' => 'genjutsu.free_tokens.welcome_enabled', 'type' => 'bool'],
        'free_tokens.welcome_amount'         => ['config' => 'genjutsu.free_tokens.welcome_amount', 'type' => 'int'],
        'free_tokens.welcome_days'           => ['config' => 'genjutsu.free_tokens.welcome_days', 'type' => 'int'],
        'free_tokens.welcome_one_per_device' => ['config' => 'genjutsu.free_tokens.welcome_one_per_device', 'type' => 'bool'],
        'free_tokens.welcome_per_ip'         => ['config' => 'genjutsu.free_tokens.welcome_per_ip', 'type' => 'int'],

        // App shells (config/downloads.php, App\Support\ClientReleases); a file's sha256 and size
        // are measured when the settings are saved
        'downloads.windows.enabled'     => ['config' => 'downloads.windows.enabled', 'type' => 'bool'],
        'downloads.windows.version'     => ['config' => 'downloads.windows.version'],
        'downloads.windows.min_version' => ['config' => 'downloads.windows.min_version'],
        'downloads.windows.file'        => ['config' => 'downloads.windows.file'],
        'downloads.windows.url'         => ['config' => 'downloads.windows.url'],
        'downloads.windows.sha256'      => ['config' => 'downloads.windows.sha256'],
        'downloads.windows.size'        => ['config' => 'downloads.windows.size', 'type' => 'int'],
        'downloads.windows.notes'       => ['config' => 'downloads.windows.notes'],
        'downloads.android.enabled'     => ['config' => 'downloads.android.enabled', 'type' => 'bool'],
        'downloads.android.version'     => ['config' => 'downloads.android.version'],
        'downloads.android.min_version' => ['config' => 'downloads.android.min_version'],
        'downloads.android.file'        => ['config' => 'downloads.android.file'],
        'downloads.android.url'         => ['config' => 'downloads.android.url'],
        'downloads.android.sha256'      => ['config' => 'downloads.android.sha256'],
        'downloads.android.size'        => ['config' => 'downloads.android.size', 'type' => 'int'],
        'downloads.android.notes'       => ['config' => 'downloads.android.notes'],
        'downloads.ios.enabled'         => ['config' => 'downloads.ios.enabled', 'type' => 'bool'],

        'referral.required_level'     => ['config' => 'genjutsu.referral.required_level', 'type' => 'int'],
        'referral.reward_tokens'      => ['config' => 'genjutsu.referral.reward_tokens', 'type' => 'int'],
        'referral.hold_hours'         => ['config' => 'genjutsu.referral.hold_hours', 'type' => 'int'],
        'referral.monthly_auto_limit' => ['config' => 'genjutsu.referral.monthly_auto_limit', 'type' => 'int'],
        'referral.commission_percent' => ['config' => 'genjutsu.referral.commission_percent', 'type' => 'int'],

        // Activity feed
        'activity.enabled'      => ['config' => 'genjutsu.activity.enabled', 'type' => 'bool'],
        'activity.claim_reward' => ['config' => 'genjutsu.activity.claim_reward'],
        'activity.daily_claims' => ['config' => 'genjutsu.activity.daily_claims', 'type' => 'int'],
    ];

    /** @var array<string, string>|null raw encrypted values, keyed by setting */
    private static ?array $raw = null;

    public static function isSecret(string $key): bool
    {
        return !empty(self::DEFINITIONS[$key]['secret']);
    }

    /** True when the setting has a value saved in the admin panel. */
    public static function has(string $key): bool
    {
        return array_key_exists($key, self::raw());
    }

    public static function get(string $key, mixed $default = null): mixed
    {
        $raw = self::raw()[$key] ?? null;
        if ($raw === null) {
            return $default;
        }

        try {
            return self::cast($key, Crypt::decryptString($raw));
        } catch (\Throwable) {
            return $default; // written with another APP_KEY
        }
    }

    /**
     * Saves values; null or '' removes the override (the .env value applies again).
     *
     * @param array<string, mixed> $values
     * @return list<string> keys whose stored value changed
     */
    public static function save(array $values, ?int $userId = null): array
    {
        $changed = [];
        foreach ($values as $key => $value) {
            if (!array_key_exists($key, self::DEFINITIONS)) {
                continue;
            }
            $before = self::has($key) ? self::get($key) : null;

            if ($value === null || $value === '' || $value === []) {
                if (self::has($key)) {
                    DB::table('site_settings')->where('key', $key)->delete();
                    $changed[] = $key;
                }
                continue;
            }

            $string = self::toString($value);
            if ($before !== null && self::toString($before) === $string) {
                continue;
            }

            DB::table('site_settings')->updateOrInsert(
                ['key' => $key],
                ['value' => Crypt::encryptString($string), 'updated_by' => $userId, 'updated_at' => now(), 'created_at' => now()],
            );
            $changed[] = $key;
        }

        self::flush();
        if ($changed) {
            // Which settings changed and by whom; never the values.
            Log::notice('Site settings changed', ['by' => $userId, 'keys' => $changed]);
        }

        return $changed;
    }

    /** Copies saved settings over the matching config values. Safe before migrations run. */
    public static function applyToConfig(): void
    {
        self::$raw = null; // re-read on each boot; the shared cache stays
        try {
            $raw = self::raw();
        } catch (\Throwable) {
            return;
        }

        foreach (array_keys($raw) as $key) {
            if (!isset(self::DEFINITIONS[$key])) {
                continue;
            }
            $value = self::get($key);
            if ($value !== null) {
                config([self::DEFINITIONS[$key]['config'] => $value]);
            }
        }

        // A provider set up: mail goes through the providers in order; else an SMTP host set here.
        if (\App\Mailing\Providers::configured() !== []) {
            config(['mail.default' => 'providers']);
        } elseif (!empty($raw['mail.host'])) {
            config(['mail.default' => 'smtp']);
        }
    }

    public static function flush(): void
    {
        self::$raw = null;
        Cache::forget(self::CACHE_KEY);
    }

    /** @return array<string, string> */
    private static function raw(): array
    {
        // The cache holds the encrypted strings only.
        return self::$raw ??= Cache::rememberForever(self::CACHE_KEY, fn () => DB::table('site_settings')->pluck('value', 'key')->all());
    }

    private static function cast(string $key, string $value): mixed
    {
        return match (self::DEFINITIONS[$key]['type'] ?? 'string') {
            'int'   => (int) $value,
            'bool'  => $value === '1',
            'list'  => array_values(array_filter(explode(',', $value), 'strlen')),
            default => $value,
        };
    }

    private static function toString(mixed $value): string
    {
        return match (true) {
            is_bool($value) => $value ? '1' : '0',
            is_array($value) => implode(',', array_map('strval', $value)),
            default => (string) $value,
        };
    }
}
