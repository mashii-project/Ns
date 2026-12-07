<?php

namespace App\Resellers;

use App\Models\GiftCode;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\ResellerMessage;
use App\Models\ResellerPrice;
use App\Models\ResellerRequest;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use RuntimeException;

/**
 * Buying from a reseller: a request, a chat to agree on the payment, and a delivery the
 * reseller (or staff) starts. Nothing is reserved by a request: stock is checked and one code
 * taken only at delivery, under a row lock. The delivered code is a gift code only the buyer
 * can redeem.
 */
final class Requests
{
    /** Why this buyer cannot open a request now, or null. */
    public static function refusal(User $buyer): ?string
    {
        if (ResellerRequest::where('buyer_id', $buyer->id)->active()->exists()) {
            return 'You already have an open request. Finish or cancel it first.';
        }
        $limit = (int) config('resellers.cancel_limit', 3);
        $cancels = ResellerRequest::where('buyer_id', $buyer->id)->where('cancelled_by', 'buyer')
            ->where('cancelled_at', '>=', now()->subDay())->orderByDesc('cancelled_at')->pluck('cancelled_at');
        if ($limit > 0 && $cancels->count() >= $limit) {
            $until = $cancels[$limit - 1]->copy()->addDay();

            return 'You cancelled ' . $limit . ' requests today. You can ask again ' . $until->diffForHumans() . '.';
        }

        return null;
    }

    /**
     * Opens a request for one package at the reseller's price in a country.
     *
     * @throws RuntimeException with a message for the buyer
     */
    public static function open(User $buyer, ResellerPrice $price, Request $http): ResellerRequest
    {
        $reseller = $price->reseller;
        if (!$reseller || !$reseller->isApproved() || $reseller->user_id === $buyer->id) {
            throw new RuntimeException('This reseller cannot take requests right now.');
        }
        if ($refusal = self::refusal($buyer)) {
            throw new RuntimeException($refusal);
        }
        if (Stock::held($reseller, $price->token_package_id) < 1) {
            throw new RuntimeException('This reseller has none of this package left. Please pick another one.');
        }

        $device = Traces::device($http);
        $shared = Traces::shared($buyer->id, $reseller->user_id, $device, $http->ip());
        if ($shared['device']) {
            // The same browser as the reseller: a side account.
            ResellerAudit::log('side_account_refused', ['reseller_id' => $reseller->id], ['buyer' => $buyer->id]);
            throw new RuntimeException('This request cannot be made. Contact Support if you think this is a mistake.');
        }

        $request = ResellerRequest::create([
            'public_id' => ResellerRequest::newPublicId(),
            'reseller_id' => $reseller->id,
            'buyer_id' => $buyer->id,
            'token_package_id' => $price->token_package_id,
            'package_name' => (string) $price->package?->name,
            'country' => $price->country,
            'currency' => $price->currency,
            'amount' => $price->amount,
            'status' => $shared['ip'] ? ResellerRequest::HOLD : ResellerRequest::OPEN,
            'hold_reason' => $shared['ip'] ? 'Buyer and reseller used the same network.' : null,
            'buyer_ip' => $http->ip(),
            'buyer_device' => $device,
        ]);
        self::system($request, "{$buyer->username} asked for {$request->package_name} at {$request->price()}. Agree on the payment here; the code comes on this page once {$reseller->display_name} delivers it.");
        if ($shared['ip']) {
            self::system($request, 'A staff member checks this request before it can be delivered.');
        }
        ResellerAudit::log('request_opened', ['reseller_id' => $reseller->id, 'request_id' => $request->id], ['buyer' => $buyer->id, 'hold' => $shared['ip']]);

        return $request;
    }

    public static function system(ResellerRequest $request, string $body): ResellerMessage
    {
        return ResellerMessage::create(['request_id' => $request->id, 'sender_id' => null, 'role' => 'system', 'body' => mb_substr($body, 0, 1000)]);
    }

    /** Cancels an active request; $by: buyer | reseller | staff. */
    public static function cancel(ResellerRequest $request, string $by, ?User $actor): bool
    {
        $done = DB::transaction(function () use ($request, $by) {
            $locked = ResellerRequest::whereKey($request->id)->lockForUpdate()->first();
            if (!$locked || !$locked->isActive()) {
                return false;
            }
            $locked->forceFill(['status' => ResellerRequest::CANCELLED, 'cancelled_by' => $by, 'cancelled_at' => now()])->save();

            return true;
        });
        if ($done) {
            $request->refresh();
            self::system($request, 'The request was cancelled by the ' . ($by === 'staff' ? 'staff' : $by) . '.');
            ResellerAudit::log('request_cancelled', ['reseller_id' => $request->reseller_id, 'request_id' => $request->id, 'actor_id' => $actor?->id], ['by' => $by]);
        }

        return $done;
    }

    /**
     * Delivers one code of the reseller's stock to the buyer: the code is opened and becomes a
     * gift code locked to the buyer. $staff: delivered by staff (also for a request on hold).
     *
     * @throws RuntimeException when there is nothing to deliver
     */
    public static function deliver(ResellerRequest $request, User $actor, bool $staff = false): ResellerCode
    {
        $code = DB::transaction(function () use ($request, $staff) {
            $locked = ResellerRequest::whereKey($request->id)->lockForUpdate()->first();
            $allowed = $staff ? $locked?->isActive() : $locked?->status === ResellerRequest::OPEN;
            if (!$locked || !$allowed) {
                throw new RuntimeException($locked?->status === ResellerRequest::HOLD ? 'A staff member must check this request first.' : 'This request cannot be delivered.');
            }
            $code = ResellerCode::where('reseller_id', $locked->reseller_id)->where('token_package_id', $locked->token_package_id)
                ->where('status', ResellerCode::STOCK)->orderBy('id')->lockForUpdate()->first();
            if (!$code) {
                throw new RuntimeException('No code of this package is left in stock.');
            }

            $code->forceFill(['status' => ResellerCode::SOLD, 'request_id' => $locked->id, 'buyer_id' => $locked->buyer_id, 'sold_at' => now()])->save();
            $locked->forceFill(['status' => ResellerRequest::DELIVERED, 'delivered_at' => now()])->save();
            Reseller::whereKey($locked->reseller_id)->increment('sales_count');

            // Last, in the game database: if it fails, nothing above is kept. A code can become
            // only one gift code (code1 + code2 are unique there).
            $plain = CodeVault::open($code->code_enc);
            $gift = (new GiftCode())->forceFill([
                'name' => 'Reseller ' . $locked->reseller_id . ' / ' . $locked->public_id,
                'code1' => substr($plain, 0, 8),
                'code2' => substr($plain, 8),
                'rewards' => $code->purchase?->rewards ?? [],
                'locked_to_user_id' => $locked->buyer_id,
                'batch_id' => 'reseller:' . $code->reseller_purchase_id,
                'max_uses' => 1,
                'min_level' => 1,
                'enabled' => true,
            ]);
            $gift->save();
            $code->forceFill(['gift_code_id' => $gift->id])->save();

            return $code;
        });

        $request->refresh();
        self::system($request, $staff ? 'Staff delivered the code. It is shown above, for the buyer only.' : 'Delivered! The code is shown above, for the buyer only. Redeem it here or on the Redeem Code page.');
        ResellerAudit::log($staff ? 'delivered_by_staff' : 'delivered', ['reseller_id' => $request->reseller_id, 'request_id' => $request->id, 'code_id' => $code->id, 'actor_id' => $actor->id], [
            'buyer' => $request->buyer_id, 'buyer_ip' => $request->buyer_ip, 'buyer_device' => $request->buyer_device, 'gift_code' => $code->gift_code_id,
        ]);

        return $code;
    }

    /** The delivered code for its buyer ("ABCD2345-EFGH6789JKMN2345"). */
    public static function codeFor(ResellerRequest $request, User $viewer): ?string
    {
        if ($request->status !== ResellerRequest::DELIVERED || $viewer->id !== $request->buyer_id) {
            return null;
        }
        $gift = $request->code?->gift_code_id ? GiftCode::find($request->code->gift_code_id) : null;

        return $gift?->fullCode();
    }
}
