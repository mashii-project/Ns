<?php

namespace App\Resellers;

use App\Models\GiftCode;
use App\Models\Reseller;
use App\Models\ResellerAudit;
use App\Models\ResellerCode;
use App\Models\User;

/**
 * A reseller's gift card was redeemed: the card is sold (buyer and time on it) and counts as a
 * sale for the reseller's discount, unless the redeeming account shares a network or device with
 * the reseller (a likely side account: noted in the audit log, not counted).
 */
final class Redemptions
{
    public static function record(GiftCode $gift, User $user): void
    {
        $code = ResellerCode::where('gift_code_id', $gift->id)->with('reseller')->first();
        if (!$code) {
            return;
        }
        $fresh = $code->status === ResellerCode::STOCK;
        $code->forceFill(['redeemed_at' => now(), 'buyer_id' => $code->buyer_id ?? $user->id]
            + ($fresh ? ['status' => ResellerCode::SOLD, 'sold_at' => now()] : []))->save();

        $request = app()->bound('request') ? request() : null;
        $shared = $code->reseller ? Traces::shared($user->id, $code->reseller->user_id, Traces::device($request), $request?->ip()) : ['device' => false, 'ip' => false];
        $near = $shared['device'] || $shared['ip'];
        if ($fresh && !$near && $code->reseller) {
            Reseller::whereKey($code->reseller_id)->increment('sales_count');
        }
        ResellerAudit::log($near ? 'redeemed_near_reseller' : 'redeemed', [
            'reseller_id' => $code->reseller_id, 'request_id' => $code->request_id, 'code_id' => $code->id,
        ], ['user' => $user->id] + $shared);
    }
}
