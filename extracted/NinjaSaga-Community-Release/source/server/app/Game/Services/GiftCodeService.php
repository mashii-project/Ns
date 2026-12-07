<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Support\Rewards;
use App\Support\GiftCodes;

/**
 * Anni4th.claimStickerGift — the "Claim Code" box of the monthly package popup
 * (Anni4_ClaimCode): an 8 + 16 character gift code (App\Support\GiftCodes).
 */
class GiftCodeService
{
    /** Anni4th.claimStickerGift(key, code1, code2) -> message (+ update_inventory with the rewards) */
    public function claimStickerGift(Context $ctx): array
    {
        $c = $ctx->character();
        $granted = GiftCodes::redeem($ctx->user(), $c, $ctx->str(1, 40), $ctx->str(2, 60), false);

        return [
            'status' => 1,
            'message' => 'Gift code accepted! Enjoy your reward, ninja.',
            'update_inventory' => Rewards::updateBlock($c, $granted),
        ];
    }
}
