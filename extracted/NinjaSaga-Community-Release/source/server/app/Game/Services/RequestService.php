<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\GameRequests;
use App\Game\Support\State;

/**
 * Request Inbox (requestBox panel) and the daily gift popup (popup_sendGift).
 * New requests are made by the play page's friend picker (PlayController::sendRequests).
 */
class RequestService
{
    /** FacebookService.getRequestList(key, token) -> requests, remain, view */
    public function getRequestList(Context $ctx): array
    {
        $c = $ctx->character();

        return ['status' => 1, 'requests' => GameRequests::inbox($c), 'remain' => GameRequests::remain($c), 'view' => true];
    }

    /** RequestIndexService.acceptGift(key, request, name, lang) -> reward "item_1026,..." */
    public function acceptGift(Context $ctx): array
    {
        $c = $ctx->character();
        $reward = GameRequests::accept($c, $ctx->user(), (int) ($ctx->object(1)['request_id'] ?? 0));

        return ['status' => 1, 'error' => 0, 'reward' => implode(',', $reward)];
    }

    /** RequestIndexService.acceptGiftAll(key, token, "type,type", name, lang) -> request, remain, rewards */
    public function acceptGiftAll(Context $ctx): array
    {
        $c = $ctx->character();
        $types = $this->types($ctx);
        $rewards = [];
        foreach (GameRequests::inbox($c, $types) as $r) {
            try {
                $rewards = array_merge($rewards, GameRequests::accept($c, $ctx->user(), $r['request_id']));
            } catch (GameError) {
                continue;   // daily cap reached for this type: the rest stays in the inbox
            }
        }

        return ['status' => 1, 'error' => 0, 'request' => GameRequests::inbox($c), 'remain' => GameRequests::remain($c), 'rewards' => implode(',', $rewards)];
    }

    /** RequestIndexService.ignoreGift(key, request, name, lang) */
    public function ignoreGift(Context $ctx): array
    {
        GameRequests::ignore($ctx->character(), [(int) ($ctx->object(1)['request_id'] ?? 0)]);

        return ['status' => 1];
    }

    /** RequestIndexService.ignoreGiftAll(key, token, "type,type", name, lang) -> request, remain */
    public function ignoreGiftAll(Context $ctx): array
    {
        $c = $ctx->character();
        GameRequests::ignore($c, array_column(GameRequests::inbox($c, $this->types($ctx)), 'request_id'));

        return ['status' => 1, 'request' => GameRequests::inbox($c), 'remain' => GameRequests::remain($c)];
    }

    /** FriendReward.getDailygiftStatus(key) — the gift popup may open. */
    public function getDailygiftStatus(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /** GiftService.createGiftRecord(key, "daily_gift_bag", giftId) -> record_id for the friend picker */
    public function createGiftRecord(Context $ctx): array
    {
        $c = $ctx->character();
        $gift = (int) $ctx->arg(2, -1);
        if ((string) $ctx->arg(1) !== 'daily_gift_bag' || !in_array($gift, GameRequests::SENDABLE, true)) {
            throw new GameError('You cannot send this gift.');
        }
        $id = bin2hex(random_bytes(6));
        State::put($c->id, 'gift.record', ['id' => $id, 'gift' => $gift, 'used' => false]);

        return ['status' => 1, 'record_id' => $id];
    }

    /** Halloween.checkRequestSent(key, friendId, hash) — did I ask this friend already today? (VisitFriendPanel2) */
    public function checkRequestSent(Context $ctx): array
    {
        $c = $ctx->character();
        $friend = $ctx->int(1, 1);
        if (!$ctx->signed((string) $friend, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $sent = GameDb::table('game_requests')
            ->where(['sender_id' => $c->id, 'receiver_id' => $friend, 'day' => GameRequests::day()])->exists();

        return ['status' => 1, 'aldready_sent' => $sent];   // (sic) as the panel reads it
    }

    /** InviteToken.getTokenClaimStatus(key) — asks left today (Easter 2015 menu). */
    public function getTokenClaimStatus(Context $ctx): array
    {
        return ['status' => 1, 'result' => ['remain' => GameRequests::remain($ctx->character())['easter_token_gift']]];
    }

    /** Request types of one inbox tab (the client sends them comma separated). */
    private function types(Context $ctx): array
    {
        return array_values(array_filter(array_map('trim', explode(',', (string) $ctx->arg(2, ''))), fn ($t) => preg_match('/^[a-z0-9_]{1,30}$/', $t)));
    }
}
