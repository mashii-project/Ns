<?php

namespace App\Payments;

use App\Game\Support\MonthlyPackage;
use App\Mail\AccountActionMail;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\PaymentOrder;
use App\Models\TokenLedgerEntry;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Mail;

/**
 * Delivers a paid order exactly once: tokens, Ninja Emblem and bonus items
 * (sent as an in-game mail). Every delivery is written to the token ledger.
 */
class Fulfillment
{
    /**
     * @return bool true when this call delivered the order, false when it was
     *              already delivered or can no longer be delivered.
     */
    public static function complete(PaymentOrder $order, ?User $actor = null, ?string $note = null): bool
    {
        $share = null;   // the inviter's share of this purchase (Referrals::commission)
        $buyer = null;
        $delivered = DB::transaction(function () use ($order, $actor, $note, &$share, &$buyer) {
            /** @var PaymentOrder $locked */
            $locked = PaymentOrder::whereKey($order->id)->lockForUpdate()->first();
            if (!$locked || $locked->credited_at !== null || in_array($locked->status, [PaymentOrder::STATUS_REFUNDED, PaymentOrder::STATUS_REJECTED], true)) {
                return false;
            }

            // Each game server has its own wallet; the website account is the classic one.
            if (($locked->server ?? 'classic') !== 'classic') {
                throw new \RuntimeException("Orders for the {$locked->server} server cannot be delivered yet.");
            }
            /** @var User $user */
            $user = User::whereKey($locked->user_id)->lockForUpdate()->first();
            if (!$user) {
                return false;
            }

            // Reseller stock: the codes go into the reseller's stock, nothing to the account.
            if ($locked->kind === 'reseller') {
                \App\Resellers\Stock::fill($locked);
                $locked->forceFill(['status' => PaymentOrder::STATUS_COMPLETED, 'credited_at' => now(), 'reviewed_by' => $actor?->id ?? $locked->reviewed_by, 'reviewed_at' => $actor ? now() : $locked->reviewed_at])->save();

                return true;
            }

            if ($locked->tokens > 0) {
                $user->tokens = (int) $user->tokens + (int) $locked->tokens;
                // Redeem Tickets (Ninja Sage's recharge bonus): one for every 5,000 tokens bought
                \App\Game\Ui\Panels\RedeemTicket::earn($user, (int) $locked->tokens);
            }
            if ($locked->grants_emblem) {
                // a bought Emblem is for good, also when it is bought during the free trial
                $user->account_type = User::TYPE_EMBLEM;
                $user->emblem_expires_at = null;
            }
            $user->save();

            TokenLedgerEntry::create([
                'user_id' => $user->id,
                'delta' => (int) $locked->tokens,
                'balance_after' => (int) $user->tokens,
                'reason' => 'purchase',
                'payment_order_id' => $locked->id,
                'actor_id' => $actor?->id,
                'note' => mb_substr(trim($locked->public_id . ' ' . ($note ?? '')), 0, 255),
            ]);

            if (!empty($locked->bonus_rewards)) {
                self::mailBonusItems($locked, $user);
            }

            // the player who invited the buyer gets its share of the tokens
            $share = \App\Support\Referrals::commission($locked, $user);
            $buyer = $user;

            $locked->forceFill([
                'status' => PaymentOrder::STATUS_COMPLETED,
                'credited_at' => now(),
                'reviewed_by' => $actor?->id ?? $locked->reviewed_by,
                'reviewed_at' => $actor ? now() : $locked->reviewed_at,
            ])->save();

            // last, so nothing above can fail after the package was mailed (the game database is its own)
            self::deliverMonthlyPackage($locked, $user);
            if ($locked->isPassPlus() && !\App\Game\Pass\SeasonPass::grantPlus((int) $user->id)) {
                Log::warning('Emblem+ paid outside a pass: staff refund', ['order' => $locked->public_id, 'user' => $user->id]);
            }

            return true;
        });

        if ($delivered) {
            $order->refresh();
            Log::info('Store order delivered', ['order' => $order->public_id, 'user' => $order->user_id, 'by' => $actor?->id]);
            if ($share !== null && $buyer !== null) {
                \App\Support\Referrals::commissionNote($share, $buyer);
            }
            if ($order->kind === 'reseller') {
                self::notify($order, 'Your Genjutsu reseller stock has arrived',
                    'Thank you! Your order ' . $order->public_id . ' (' . $order->package_name . ') is paid and the codes are in your stock.',
                    'Open your Reseller Panel to set prices and answer buyers.');
            } else {
                self::notify($order, 'Your Genjutsu purchase has arrived',
                    'Thank you for supporting Genjutsu! Your order ' . $order->public_id . ' (' . $order->package_name . ') has been delivered: ' . $order->contents() . '.',
                    trim(($order->monthlyPackageName() ? 'Your free ' . $order->monthlyPackageName() . ': ' . lcfirst((string) $order->monthlyPackageState()) . '. ' : '')
                        . ($order->bonus_rewards ? 'Bonus items are waiting in your in-game mail.' : 'Sign in to the game to use your tokens.')));
            }
        }

        return $delivered;
    }

    /** Refuse an order that will not be delivered (staff, for example after a payment problem). */
    public static function reject(PaymentOrder $order, User $actor, string $reason): bool
    {
        $done = DB::transaction(function () use ($order, $actor, $reason) {
            $locked = PaymentOrder::whereKey($order->id)->lockForUpdate()->first();
            if (!$locked || !$locked->isOpen()) {
                return false;
            }
            $locked->forceFill([
                'status' => PaymentOrder::STATUS_REJECTED,
                'staff_note' => mb_substr($reason, 0, 500),
                'reviewed_by' => $actor->id,
                'reviewed_at' => now(),
            ])->save();

            return true;
        });

        if ($done) {
            $order->refresh();
            self::notify($order, 'About your Genjutsu order ' . $order->public_id,
                'We could not accept your order ' . $order->public_id . ' (' . $order->package_name . '). Reason: ' . $reason,
                'If you think this is a mistake, contact us through Support and include your order number.');
        }

        return $done;
    }

    /**
     * The free monthly package the buyer chose at checkout: mailed to the order's ninja, or left
     * waiting for the game's Package button. A problem here never holds back the paid order: the
     * claim then stays without a choice, and the buyer chooses on the Store page.
     */
    private static function deliverMonthlyPackage(PaymentOrder $order, User $user): void
    {
        if (!$order->monthly_package || !MonthlyPackage::qualifies((int) $order->tokens, (bool) $order->grants_emblem)) {
            return;
        }
        try {
            $to = $order->monthly_delivery === MonthlyPackage::DELIVERY_MAIL && $order->character_id
                ? Character::where('id', $order->character_id)->where('user_id', $user->id)->first()
                : null;
            MonthlyPackage::choose($user, (string) $order->monthly_package, (string) $order->monthly_delivery, $to, (int) $order->id);
        } catch (\Throwable $e) {
            Log::error('Monthly package of a store order not delivered: ' . $e->getMessage(), ['order' => $order->public_id]);
        }
    }

    private static function mailBonusItems(PaymentOrder $order, User $user): void
    {
        $character = $order->character_id
            ? Character::where('id', $order->character_id)->where('user_id', $user->id)->first()
            : null;
        $character ??= Character::where('user_id', $user->id)->orderBy('id')->first();

        if (!$character) {
            // No ninja yet: staff can resend from the order page once one exists.
            Log::warning('Store bonus items not mailed: account has no character', ['order' => $order->public_id]);
            return;
        }

        CharacterMail::create([
            'character_id' => $character->id,
            'title' => 'Store: ' . mb_substr($order->package_name, 0, 60),
            'sender' => 'Genjutsu Store',
            'body' => 'Thank you for your purchase! Order ' . $order->public_id . '. Claim your bonus items below.',
            'rewards' => array_values($order->bonus_rewards),
        ]);
    }

    private static function notify(PaymentOrder $order, string $subject, string $intro, string $note): void
    {
        $user = $order->user;
        if (!$user?->email) {
            return;
        }

        try {
            Mail::to($user->email)->send(new AccountActionMail(
                $subject,
                $user->username,
                $intro,
                'View my order',
                route('site.store.order', $order->public_id),
                e($note),
            ));
        } catch (\Throwable $e) {
            Log::warning('Store e-mail failed: ' . $e->getMessage(), ['order' => $order->public_id]);
        }
    }
}
