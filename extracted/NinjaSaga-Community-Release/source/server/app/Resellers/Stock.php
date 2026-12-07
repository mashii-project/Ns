<?php

namespace App\Resellers;

use App\Models\GiftCode;
use App\Models\PaymentOrder;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\ResellerDiscountCode;
use App\Models\ResellerPurchase;
use App\Models\TokenPackage;
use App\Models\User;
use Illuminate\Support\Collection;

/**
 * A reseller's gift cards (since 2026-11-22): bought with a cart of Store packages (any number of
 * each, paid by crypto or card), the discount growing with the reseller's sales. Each card is a
 * gift code the reseller sees in the panel and sells their own way; a buyer redeems it on the
 * Redeem Code page. Limited-time packages (event packages) are never sold to resellers.
 */
final class Stock
{
    /** Packages resellers can buy: on sale now, for the classic server, without an event (never limited-time). */
    public static function packages(): Collection
    {
        return TokenPackage::forSale()->forServer('classic')
            ->where(fn ($q) => $q->whereNull('event')->orWhere('event', ''))
            ->get();
    }

    /**
     * Sales => percent, lowest first. config resellers.sales_tiers is [sales => percent], or the
     * Site Settings list ["0:10", "25:15", ...].
     */
    public static function tiers(): array
    {
        $out = [];
        foreach ((array) config('resellers.sales_tiers', []) as $k => $v) {
            if (is_string($v) && str_contains($v, ':')) {
                [$k, $v] = array_map('trim', explode(':', $v, 2));
            }
            if (is_numeric($k) && is_numeric($v)) {
                $out[max(0, (int) $k)] = max(0, min(90, (int) $v));
            }
        }
        ksort($out);

        return $out;
    }

    /** The reseller's discount in percent: grows with codes sold (tiers()). */
    public static function discount(Reseller $reseller): int
    {
        $sales = (int) $reseller->sales_count;
        $percent = 0;
        foreach (self::tiers() as $from => $p) {
            if ($sales >= (int) $from) {
                $percent = max($percent, (int) $p);
            }
        }

        return min($percent, (int) config('resellers.max_discount', 30));
    }

    /** The next step: [sales needed, percent] or null at the top. */
    public static function nextTier(Reseller $reseller): ?array
    {
        $now = self::discount($reseller);
        foreach (self::tiers() as $from => $p) {
            if ((int) $p > $now && (int) $p <= (int) config('resellers.max_discount', 30)) {
                return [(int) $from, (int) $p];
            }
        }

        return null;
    }

    /** Discount with a staff code's extra percent on top (never above max_total_discount). */
    public static function percentOff(Reseller $reseller, int $extra = 0): int
    {
        $base = self::discount($reseller);

        return $extra > 0 ? min($base + $extra, max($base, (int) config('resellers.max_total_discount', 40))) : $base;
    }

    /**
     * The cart as lines: [[package, quantity], ...] for the eligible packages with a quantity.
     *
     * @param array<int|string, mixed> $quantities package id => quantity
     */
    public static function cart(array $quantities): array
    {
        $packages = self::packages()->keyBy('id');
        $lines = [];
        foreach ($quantities as $id => $qty) {
            $qty = (int) $qty;
            $package = $packages[(int) $id] ?? null;
            if ($package && $qty > 0) {
                $lines[] = [$package, min($qty, 1000)];
            }
        }

        return $lines;
    }

    /** [list price, price to pay] of a cart in cents. */
    public static function totals(Reseller $reseller, array $lines, int $extra = 0): array
    {
        $list = 0;
        foreach ($lines as [$package, $qty]) {
            $list += (int) $package->price_cents * $qty;
        }

        return [$list, (int) round($list * (100 - self::percentOff($reseller, $extra)) / 100)];
    }

    /** Codes a reseller may hold unsold at once: staff's number, or grows with sales. */
    public static function limit(Reseller $reseller): int
    {
        if ((int) $reseller->stock_limit > 0) {
            return (int) $reseller->stock_limit;
        }
        $first = (int) config('resellers.first_stock_limit', 50);
        $sales = (int) $reseller->sales_count;

        return match (true) {
            $sales >= 150 => max($first, 500),
            $sales >= 50 => max($first, 200),
            $sales >= 15 => max($first, 100),
            default => $first,
        };
    }

    /** Unsold codes the reseller holds. */
    public static function held(Reseller $reseller, ?int $packageId = null): int
    {
        return ResellerCode::where('reseller_id', $reseller->id)->where('status', ResellerCode::STOCK)
            ->when($packageId, fn ($q) => $q->where('token_package_id', $packageId))->count();
    }

    /** What one code of the package gives, as gift code rewards: tokens, the Ninja Emblem, bonus items. */
    public static function rewards(TokenPackage $package): array
    {
        return array_values(array_filter(array_merge(
            $package->tokens > 0 ? ['token' . (int) $package->tokens] : [],
            $package->grants_emblem ? ['emblem36500'] : [],
            (array) $package->bonus_rewards,
        )));
    }

    /** A crypto or card order for a cart; the codes come when it is delivered (fill). */
    public static function order(Reseller $reseller, array $lines, ?string $ip, string $method = PaymentOrder::METHOD_CRYPTO, ?string $cardMethod = null, ?ResellerDiscountCode $code = null, ?string $country = null): PaymentOrder
    {
        $extra = $code ? (int) $code->percent : 0;
        [$list, $total] = self::totals($reseller, $lines, $extra);
        $count = array_sum(array_map(fn ($l) => $l[1], $lines));
        $name = count($lines) === 1 ? "{$lines[0][1]} x {$lines[0][0]->name}" : "$count gift cards (" . count($lines) . ' packages)';

        $purchase = ResellerPurchase::create([
            'reseller_id' => $reseller->id,
            'token_package_id' => count($lines) === 1 ? $lines[0][0]->id : null,
            'package_name' => mb_substr($name, 0, 80),
            'quantity' => $count,
            'unit_cents' => count($lines) === 1 ? (int) $lines[0][0]->price_cents : 0,
            'discount_percent' => self::percentOff($reseller, $extra),
            'discount_code_id' => $code?->id,
            'code_percent' => $extra,
            'total_cents' => $total,
            'rewards' => count($lines) === 1 ? self::rewards($lines[0][0]) : [],
            'lines' => array_map(fn ($l) => [
                'package' => $l[0]->id, 'name' => $l[0]->name, 'quantity' => $l[1], 'unit_cents' => (int) $l[0]->price_cents,
                'rewards' => self::rewards($l[0]), 'tokens' => (int) $l[0]->tokens, 'emblem' => (bool) $l[0]->grants_emblem,
            ], $lines),
            'tokens' => count($lines) === 1 ? (int) $lines[0][0]->tokens : 0,
            'grants_emblem' => count($lines) === 1 && (bool) $lines[0][0]->grants_emblem,
            'status' => ResellerPurchase::PENDING,
        ]);

        $order = new PaymentOrder([
            'public_id' => PaymentOrder::newPublicId(),
            'user_id' => $reseller->user_id,
            'server' => 'classic',
            'token_package_id' => count($lines) === 1 ? $lines[0][0]->id : null,
            'method' => $method,
            'status' => PaymentOrder::STATUS_PENDING,
            'package_name' => mb_substr($name . ' (reseller)', 0, 80),
            'price_cents' => $total,
            'list_price_cents' => $list,
            'currency' => strtolower((string) config('payments.currency', 'usd')),
            'tokens' => 0,
            'bonus_tokens' => 0,
            'promotion' => "Reseller: -{$purchase->discount_percent}%" . ($code ? " (code {$code->code})" : ''),
            'grants_emblem' => false,
            'ip' => $ip,
        ]);
        $order->forceFill(['kind' => 'reseller', 'reseller_purchase_id' => $purchase->id, 'pay_method' => $cardMethod, 'country' => $country])->save();

        return $order;
    }

    /**
     * Makes the gift cards of a paid order (called once, inside Fulfillment's transaction): one
     * gift code per card, kept sealed for the reseller's panel.
     */
    public static function fill(PaymentOrder $order): int
    {
        $purchase = ResellerPurchase::whereKey($order->reseller_purchase_id)->lockForUpdate()->first();
        if (!$purchase || $purchase->status !== ResellerPurchase::PENDING) {
            return 0;
        }
        // older orders (one package, before carts) have no lines
        $lines = $purchase->lines ?: [[
            'package' => $purchase->token_package_id, 'name' => $purchase->package_name, 'quantity' => $purchase->quantity, 'rewards' => (array) $purchase->rewards,
        ]];

        $made = 0;
        foreach ($lines as $line) {
            for ($i = 0; $i < (int) $line['quantity']; $i++) {
                do {
                    $plain = GiftCode::randomPart(8) . GiftCode::randomPart(16);
                    $hash = CodeVault::hash($plain);
                } while (ResellerCode::where('code_hash', $hash)->exists() || GiftCode::where('code1', substr($plain, 0, 8))->where('code2', substr($plain, 8))->exists());

                $gift = (new GiftCode())->forceFill([
                    'name' => 'Reseller ' . $purchase->reseller_id . ' / ' . mb_substr((string) $line['name'], 0, 60),
                    'code1' => substr($plain, 0, 8),
                    'code2' => substr($plain, 8),
                    'rewards' => (array) $line['rewards'],
                    'batch_id' => 'reseller:' . $purchase->id,
                    'max_uses' => 1,
                    'min_level' => 1,
                    'enabled' => true,
                ]);
                $gift->save();
                ResellerCode::create([
                    'reseller_id' => $purchase->reseller_id,
                    'reseller_purchase_id' => $purchase->id,
                    'token_package_id' => $line['package'] ?? null,
                    'code_enc' => CodeVault::seal($plain),
                    'code_hash' => $hash,
                    'status' => ResellerCode::STOCK,
                ])->forceFill(['gift_code_id' => $gift->id])->save();
                $made++;
            }
        }
        $purchase->forceFill(['status' => ResellerPurchase::STOCKED, 'stocked_at' => now()])->save();
        if ($purchase->discount_code_id) {
            ResellerDiscountCode::whereKey($purchase->discount_code_id)->increment('uses');
        }
        ResellerAudit::log('stock_added', ['reseller_id' => $purchase->reseller_id], [
            'purchase' => $purchase->id, 'order' => $order->public_id, 'package' => $purchase->package_name, 'quantity' => $made,
        ]);

        return $made;
    }

    /** Takes back every unsold code (a banned reseller): its gift code stops working too. @return int codes revoked */
    public static function revokeUnsold(Reseller $reseller, ?User $actor): int
    {
        $codes = ResellerCode::where('reseller_id', $reseller->id)->where('status', ResellerCode::STOCK)->get(['id', 'gift_code_id']);
        $gifts = $codes->pluck('gift_code_id')->filter()->all();
        if ($gifts) {
            GiftCode::whereIn('id', $gifts)->update(['enabled' => false]);
        }
        $count = ResellerCode::whereIn('id', $codes->pluck('id'))
            ->update(['status' => ResellerCode::REVOKED, 'revoked_at' => now(), 'updated_at' => now()]);
        ResellerAudit::log('stock_revoked', ['reseller_id' => $reseller->id, 'actor_id' => $actor?->id], ['codes' => $count]);

        return $count;
    }
}
