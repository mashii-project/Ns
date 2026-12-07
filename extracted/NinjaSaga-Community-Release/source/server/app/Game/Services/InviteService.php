<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\State;

/**
 * The Invite Friends reward panel (invitFrdPanel / InviteReward2): Friendship Kunai,
 * earned when a friend invited through the website reaches the invite level
 * (App\Support\Referrals), are spent on the rewards of config game.invite_shop.
 */
class InviteService
{
    public const KUNAI = 'invite.friendship_kunai';   // account state (user_states)

    /** FacebookService.getInviteRecord(key) -> friendship_kunai, reward_list */
    public function getInviteRecord(Context $ctx): array
    {
        $ctx->character();

        return [
            'status' => 1,
            'friendship_kunai' => (int) State::userGet($ctx->user()->id, self::KUNAI, 0),
            'reward_list' => self::shop(),
        ];
    }

    /** FacebookService.claimInviteReward(key, hash(rewardId), rewardId, lang) — the client adds the reward itself. */
    public function claimInviteReward(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(2, 40, '/^[a-z]+_\d{1,9}$/');
        if (!$ctx->signed($id, (string) $ctx->arg(1, ''))) {
            throw new GameError('Invalid request.');
        }
        $reward = collect(self::shop())->firstWhere('rewardId', $id) ?? throw new GameError('This reward is not available.');
        [$type, $num] = explode('_', $id);
        $grant = match ($type) {
            'gold', 'token' => $type . (int) $reward['amount'],
            'material' => 'item' . $num . ((int) $reward['amount'] > 1 ? '_' . (int) $reward['amount'] : ''),
            default => $type . $num,
        };

        GameDb::transaction(function () use ($c, $ctx, $reward, $grant) {
            $left = (int) State::userGet($ctx->user()->id, self::KUNAI, 0);
            if ($left < (int) $reward['price']) {
                throw new GameError('You do not have enough Friendship Kunai. Invite more friends!');
            }
            State::userPut($ctx->user()->id, self::KUNAI, $left - (int) $reward['price']);
            Rewards::grant($c, [$grant], 'invite.shop');
        });

        return ['status' => 1];
    }

    /** Give an account Friendship Kunai (website invites). */
    public static function addKunai(int $userId, int $amount): int
    {
        $now = (int) State::userGet($userId, self::KUNAI, 0) + $amount;
        State::userPut($userId, self::KUNAI, $now);

        return $now;
    }

    /** reward_list as the panel reads it: rewardId, type, amount, price, priority, active. */
    public static function shop(): array
    {
        return array_values(array_map(fn ($r, $i) => [
            'rewardId' => (string) $r[0], 'type' => explode('_', (string) $r[0])[0],
            'amount' => (int) ($r[1] ?? 1), 'price' => (int) $r[2], 'priority' => $i, 'active' => true,
        ], (array) config('game.invite_shop'), array_keys((array) config('game.invite_shop'))));
    }
}
