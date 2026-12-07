<?php

namespace App\Support;

use App\Game\Amf\GameError;
use App\Game\Services\MailService;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Models\Character;
use App\Models\GiftCode;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Support\Facades\RateLimiter;

/**
 * Gift codes made in the admin panel (Gift codes): each account claims a code once, in the
 * game's "Claim Code" box (rewards at once) or on the website's Redeem Code page (rewards by
 * in-game mail to the chosen ninja). Wrong codes are limited per account.
 */
final class GiftCodes
{
    private const MAX_WRONG = 10;   // wrong codes an hour

    /** "abcd2345-EFGH 6789..." -> ["ABCD2345", "EFGH6789JKMN2345"] (first 8, next 16). */
    public static function split(string $code): array
    {
        $c = GiftCode::normalize($code);

        return [substr($c, 0, 8), substr($c, 8)];
    }

    /**
     * Claims a code for $user's character $c. With $mail the rewards go to the ninja's mailbox,
     * otherwise straight into the inventory (the result of Rewards::grant is returned).
     *
     * @throws GameError with a message for the player
     */
    public static function redeem(User $user, Character $c, string $code1, string $code2, bool $mail): ?array
    {
        $limit = 'giftcode:' . $user->id;
        if (RateLimiter::tooManyAttempts($limit, self::MAX_WRONG)) {
            throw new GameError('Too many wrong codes. Please try again later.');
        }
        $code = GiftCode::where('code1', GiftCode::normalize($code1))->where('code2', GiftCode::normalize($code2))->first();
        if (!$code || !$code->enabled) {
            RateLimiter::hit($limit, 3600);
            throw new GameError('This code is not valid. Please check it and try again.');
        }
        if ($code->starts_at && $code->starts_at->isFuture()) {
            throw new GameError('This code cannot be used yet.');
        }
        if ($code->expires_at && $code->expires_at->isPast()) {
            throw new GameError('This code has expired.');
        }
        if ((int) $c->level < (int) $code->min_level) {
            throw new GameError('This code is for ninjas of level ' . (int) $code->min_level . ' and above.');
        }
        // A reseller cannot redeem a gift card of their own stock (they sell them to players).
        if (str_starts_with((string) $code->batch_id, 'reseller:')
            && \App\Models\ResellerCode::where('gift_code_id', $code->id)->whereHas('reseller', fn ($q) => $q->where('user_id', $user->id))->exists()) {
            throw new GameError('This gift card is from your own reseller stock. Sell it to a player instead.');
        }
        // Reseller codes of the old request system belong to the buyer they were delivered to.
        if ($code->locked_to_user_id !== null && (int) $code->locked_to_user_id !== (int) $user->id) {
            RateLimiter::hit($limit, 3600);
            throw new GameError('This code belongs to another account.');
        }

        try {
            $granted = GameDb::transaction(function () use ($c, $user, $code, $mail) {
                if (GameDb::table('gift_code_claims')->where(['gift_code_id' => $code->id, 'user_id' => $user->id])->exists()) {
                    throw new GameError('You have already used this code.');
                }
                $query = GameDb::table('gift_codes')->where('id', $code->id);
                if ($code->max_uses !== null) {
                    $query->where('uses', '<', (int) $code->max_uses);
                }
                if ($query->increment('uses') !== 1) {
                    throw new GameError('This code has already been claimed by everyone it was meant for.');
                }
                GameDb::table('gift_code_claims')->insert([
                    'gift_code_id' => $code->id, 'user_id' => $user->id, 'character_id' => $c->id, 'created_at' => now(),
                ]);
                // "set1286|set1287" = boy|girl version
                $rewards = array_map(fn ($r) => str_contains((string) $r, '|') ? explode('|', (string) $r)[(int) $c->gender === 1 ? 1 : 0] : (string) $r, (array) $code->rewards);
                if ($mail) {
                    MailService::send($c, 'Gift code', 'Here is the reward of your gift code. Enjoy, ninja!', $rewards);

                    return null;
                }

                return Rewards::grant($c, $rewards, 'giftcode.' . $code->id);
            });
        } catch (UniqueConstraintViolationException) {
            throw new GameError('You have already used this code.');
        }
        RateLimiter::clear($limit);
        if (str_starts_with((string) $code->batch_id, 'reseller:')) {
            \App\Resellers\Redemptions::record($code, $user);
            // tokens bought from a reseller count for Redeem Tickets like the Store's
            \App\Game\Ui\Panels\RedeemTicket::earnFromCode((int) $user->id, (array) $code->rewards);
        }

        return $granted;
    }
}
