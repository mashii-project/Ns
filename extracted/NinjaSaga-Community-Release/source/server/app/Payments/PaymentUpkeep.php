<?php

namespace App\Payments;

use App\Models\PaymentHealth;
use App\Models\PaymentOrder;
use Illuminate\Support\Facades\Storage;

/**
 * Scheduled payment jobs (routes/console.php): checking every provider for the health screen
 * and the checkout (payments:health), and tidying orders (payments:sweep). Both are safe to
 * run any number of times.
 */
final class PaymentUpkeep
{
    /** Currencies of the methods whose minimum is not in dollars. */
    private const FX = ['EUR', 'SEK', 'INR', 'CAD'];

    /**
     * Asks each card gateway for its providers, NOWPayments for its status and coins, and
     * copies missing coin logos. @return list<string> one line per provider, for the log
     */
    public static function health(): array
    {
        $lines = [];
        foreach (CardGateway::ready() as $g) {
            $list = $g->providers(true);
            $active = $list === null ? 0 : count(array_filter($list, fn (array $p) => $p['status'] === 'active'));
            $lines[] = $g->label() . ': ' . ($list === null ? 'no answer' : "$active active providers");
        }
        if (CardGateway::ready() !== []) {
            foreach (self::FX as $currency) {
                CardMethods::usdRate($currency);   // kept 6 hours for the minimums
            }
        }

        if (config('payments.nowpayments.enabled')) {
            $up = NowPayments::ping();
            $coins = $up && NowPayments::enabled() ? CryptoCoins::refresh() : null;
            $lines[] = 'NOWPayments: ' . ($up ? 'up' : 'no answer') . ($coins !== null ? ', ' . count($coins) . ' coins' : '');

            // Logos are copied a few at a time, so a check never runs long.
            $copied = 0;
            foreach (array_keys($coins ?? []) as $code) {
                if ($copied >= 30) {
                    break;
                }
                if (!Storage::disk('local')->exists("coins/$code.svg")) {
                    CryptoCoins::logo($code);
                    $copied++;
                }
            }
        }

        return $lines;
    }

    /**
     * Late crypto notifications are fetched, card orders nobody paid expire after two days,
     * and health rows older than 30 days go. @return array{synced: int, expired: int, pruned: int}
     */
    public static function sweep(): array
    {
        $synced = 0;
        if (NowPayments::enabled()) {
            $open = PaymentOrder::where('method', PaymentOrder::METHOD_CRYPTO)->open()->whereNotNull('provider_payment_id')
                ->where('created_at', '>=', now()->subDays(3))->orderBy('updated_at')->limit(50)->get();
            foreach ($open as $order) {
                if (!in_array(NowPayments::sync($order), ['skipped', 'asked a moment ago', 'no answer'], true)) {
                    $synced++;
                }
            }
        }

        $expired = PaymentOrder::where('method', PaymentOrder::METHOD_CARD)->where('status', PaymentOrder::STATUS_PENDING)
            ->where('created_at', '<', now()->subDays(2))->update(['status' => PaymentOrder::STATUS_EXPIRED, 'updated_at' => now()]);

        $pruned = PaymentHealth::where('created_at', '<', now()->subDays(30))->delete();

        return ['synced' => $synced, 'expired' => $expired, 'pruned' => $pruned];
    }
}
