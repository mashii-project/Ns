<?php

namespace App\Mailing;

use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * The outside mail providers, tried in their order (ProviderTransport, mailer "providers"):
 *  - a provider that fails mailing.breaker.failures times in a row rests for breaker.minutes;
 *  - one that reached its daily limit is skipped until tomorrow; news e-mails also leave
 *    mailing.newsletter.reserve of it for account e-mails;
 *  - every send and failure is counted per day (mail_provider_days) for the admin Mail page.
 * All but the SMTP relay are HTTPS APIs on free plans: the provider writes the e-mail on its own
 * servers, so this server's address is never in it.
 */
final class Providers
{
    public const NAMES = [
        'brevo' => 'Brevo', 'mailjet' => 'Mailjet', 'resend' => 'Resend', 'sendpulse' => 'SendPulse', 'smtp' => 'SMTP relay',
    ];

    /** Webhooks that report bounces and spam complaints. */
    public const WEBHOOKS = ['brevo', 'mailjet', 'resend'];

    /** Providers whose API cannot carry the one-click unsubscribe headers: account e-mails only, never news. */
    public const ACCOUNT_ONLY = ['sendpulse'];

    private static bool $bulk = false;

    public static function make(string $name): Provider
    {
        return match ($name) {
            'brevo' => new BrevoProvider(),
            'mailjet' => new MailjetProvider(),
            'resend' => new ResendProvider(),
            'sendpulse' => new SendPulseProvider(),
            'smtp' => new SmtpProvider(),
        };
    }

    /** Turned on and its keys filled in. */
    public static function ready(string $name): bool
    {
        $c = (array) config("mailing.providers.$name", []);

        return (bool) ($c['enabled'] ?? false) && match ($name) {
            'brevo', 'resend' => filled($c['key'] ?? null),
            'mailjet' => filled($c['key'] ?? null) && filled($c['secret'] ?? null),
            'sendpulse' => filled($c['id'] ?? null) && filled($c['secret'] ?? null),
            'smtp' => filled(config('mail.mailers.smtp.host')),
            default => false,
        };
    }

    /** @return list<string> ready providers, first one first */
    public static function configured(): array
    {
        $names = array_keys(self::NAMES);
        $ready = array_values(array_filter($names, fn (string $n) => self::ready($n)));
        usort($ready, fn (string $a, string $b) => [(int) config("mailing.providers.$a.order"), array_search($a, $names, true)]
            <=> [(int) config("mailing.providers.$b.order"), array_search($b, $names, true)]);

        return $ready;
    }

    /**
     * The providers to try now: ready, not resting after failures, under their daily limit.
     * @return list<string>
     */
    public static function chain(?bool $bulk = null): array
    {
        $bulk ??= self::$bulk;
        $states = self::states();
        $today = self::today();

        return array_values(array_filter(self::configured(), function (string $n) use ($bulk, $states, $today) {
            if ($bulk && in_array($n, self::ACCOUNT_ONLY, true)) {
                return false;
            }
            $until = $states[$n]->down_until ?? null;
            if ($until !== null && Carbon::parse($until)->isFuture()) {
                return false;
            }

            return self::left($n, $today[$n] ?? 0, $bulk) !== 0;
        }));
    }

    /** How many news e-mails the providers can still send today; null when one has no limit. */
    public static function room(): ?int
    {
        $today = self::today();
        $total = 0;
        foreach (self::chain(true) as $n) {
            $left = self::left($n, $today[$n] ?? 0, true);
            if ($left === null) {
                return null;
            }
            $total += $left;
        }

        return $total;
    }

    /** Sends inside $send count as news e-mails (they leave the reserve alone). */
    public static function bulk(callable $send): mixed
    {
        $before = self::$bulk;
        self::$bulk = true;
        try {
            return $send();
        } finally {
            self::$bulk = $before;
        }
    }

    public static function sent(string $name): void
    {
        self::count($name, 'sent');
        self::state($name, ['fails' => 0, 'down_until' => null, 'last_ok_at' => now()]);
    }

    /** The provider refused one e-mail: counted, but it keeps its place. */
    public static function rejected(string $name, string $error): void
    {
        self::count($name, 'failed');
        self::state($name, ['last_error' => mb_substr($error, 0, 255), 'last_error_at' => now()]);
    }

    /** The provider failed: after breaker.failures in a row it rests for breaker.minutes. */
    public static function failed(string $name, string $error): void
    {
        self::count($name, 'failed');
        $fails = (int) (self::states()[$name]->fails ?? 0) + 1;
        $rest = $fails >= max(1, (int) config('mailing.breaker.failures', 3));
        self::state($name, ['fails' => min(65535, $fails), 'last_error' => mb_substr($error, 0, 255), 'last_error_at' => now()]
            + ($rest ? ['down_until' => now()->addMinutes(max(1, (int) config('mailing.breaker.minutes', 10)))] : []));
        Log::warning('mail provider failed', ['provider' => $name, 'in_a_row' => $fails, 'error' => mb_substr($error, 0, 255)]);
    }

    /** Lets a resting provider be tried again now (admin). */
    public static function wake(string $name): void
    {
        self::state($name, ['fails' => 0, 'down_until' => null]);
    }

    /**
     * For the admin pages: state (working, problems, resting, off, unset, waiting), today's numbers,
     * the last good send and the last error.
     * @return array<string, mixed>
     */
    public static function summary(string $name): array
    {
        $s = self::states()[$name] ?? null;
        $day = DB::table('mail_provider_days')->where('provider', $name)->where('day', now()->toDateString())->first();
        $enabled = (bool) config("mailing.providers.$name.enabled");
        $until = $s?->down_until ? Carbon::parse($s->down_until) : null;
        $lastOk = $s?->last_ok_at ? Carbon::parse($s->last_ok_at) : null;
        $lastError = $s?->last_error_at ? Carbon::parse($s->last_error_at) : null;

        return [
            'name' => $name,
            'label' => self::NAMES[$name],
            'state' => match (true) {
                !$enabled => 'off',
                !self::ready($name) => 'unset',
                $until !== null && $until->isFuture() => 'resting',
                $lastOk === null && $lastError === null => 'waiting',
                $lastError !== null && ($lastOk === null || $lastError->gt($lastOk)) => 'problems',
                default => 'working',
            },
            'order' => (int) config("mailing.providers.$name.order"),
            'sent' => (int) ($day->sent ?? 0),
            'failed' => (int) ($day->failed ?? 0),
            'limit' => (int) config("mailing.providers.$name.daily", 0),
            'until' => $until,
            'lastOk' => $lastOk,
            'lastError' => $lastError,
            'error' => $s->last_error ?? null,
        ];
    }

    /** The secret part of a provider's webhook address (bounces and complaints). */
    public static function webhookToken(string $provider): string
    {
        return substr(hash_hmac('sha256', 'mail-events|' . $provider, (string) config('app.key')), 0, 32);
    }

    public static function webhookUrl(string $provider): string
    {
        return route('mail.events', ['provider' => $provider, 'token' => self::webhookToken($provider)]);
    }

    /** Old daily numbers go after 90 days. */
    public static function prune(): int
    {
        return DB::table('mail_provider_days')->where('day', '<', now()->subDays(90)->toDateString())->delete();
    }

    /** E-mails a provider may still send today (null = no limit; 0 = none). */
    private static function left(string $name, int $sentToday, bool $bulk): ?int
    {
        $limit = (int) config("mailing.providers.$name.daily", 0);
        if ($limit <= 0) {
            return null;
        }

        return max(0, $limit - $sentToday - ($bulk ? max(0, (int) config('mailing.newsletter.reserve', 0)) : 0));
    }

    /** @return array<string, object> */
    private static function states(): array
    {
        return DB::table('mail_providers')->get()->keyBy('name')->all();
    }

    /** @return array<string, int> */
    private static function today(): array
    {
        return DB::table('mail_provider_days')->where('day', now()->toDateString())->pluck('sent', 'provider')->map(fn ($v) => (int) $v)->all();
    }

    private static function count(string $name, string $column): void
    {
        DB::table('mail_provider_days')->upsert(
            [['provider' => $name, 'day' => now()->toDateString(), 'sent' => $column === 'sent' ? 1 : 0, 'failed' => $column === 'failed' ? 1 : 0]],
            ['provider', 'day'],
            [$column => DB::raw("$column + 1")],
        );
    }

    private static function state(string $name, array $values): void
    {
        DB::table('mail_providers')->updateOrInsert(['name' => $name], $values);
    }
}
