<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;

/**
 * One call to a payment provider (a card gateway or NOWPayments): whether it worked and how
 * long it took. Checkout skips a gateway that is down, and the admin's health screen
 * (Payments → Payment health) is built from these rows. Kept for 30 days.
 */
class PaymentHealth extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $table = 'payment_health';

    protected $fillable = ['provider', 'ok', 'latency_ms', 'message'];

    protected function casts(): array
    {
        return ['ok' => 'boolean', 'created_at' => 'datetime'];
    }

    /** Keeps the result of one call. Never breaks a payment over a log row. */
    public static function note(string $provider, bool $ok, ?int $latencyMs = null, ?string $message = null): void
    {
        try {
            self::create([
                'provider' => $provider,
                'ok' => $ok,
                'latency_ms' => $latencyMs,
                // Addresses and callback tokens stay out of the log: query strings are cut.
                'message' => $message === null ? null : mb_substr((string) preg_replace('/\?\S*/', '?...', $message), 0, 255),
            ]);
        } catch (\Throwable) {
        }
    }

    /** The provider's last two calls failed, the latest within 15 minutes. */
    public static function isDown(string $provider): bool
    {
        $last = self::where('provider', $provider)->latest('id')->limit(2)->get(['ok', 'created_at']);

        return $last->count() === 2 && !$last[0]->ok && !$last[1]->ok && $last[0]->created_at->gt(now()->subMinutes(15));
    }

    /**
     * For the health screen: state (ok | problems | down | unknown), last call, its error,
     * success rate and average answer time over 24 hours.
     *
     * @return array{state: string, last: ?self, error: ?self, rate: ?int, latency: ?int, calls: int}
     */
    public static function summary(string $provider): array
    {
        $day = self::where('provider', $provider)->where('created_at', '>=', now()->subDay());
        $calls = (clone $day)->count();
        $good = (clone $day)->where('ok', true)->count();
        $last = self::where('provider', $provider)->latest('id')->first();

        return [
            'state' => match (true) {
                $last === null => 'unknown',
                self::isDown($provider) => 'down',
                !$last->ok || ($calls > 0 && $good / $calls < 0.9) => 'problems',
                default => 'ok',
            },
            'last' => $last,
            'error' => self::where('provider', $provider)->where('ok', false)->latest('id')->first(),
            'rate' => $calls > 0 ? (int) floor($good / $calls * 100) : null,
            'latency' => $calls > 0 ? (int) round((float) (clone $day)->where('ok', true)->avg('latency_ms')) : null,
            'calls' => $calls,
        ];
    }
}
