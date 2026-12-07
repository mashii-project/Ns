<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Daily Login (daily_login / Roulette2): one claim a day along a 5-day line that starts
 * again after day 5 or a missed day. The panel applies the reward to its own display;
 * the server grants it (config game.daily_login).
 */
class DailyRewardService
{
    private const STATE = 'daily_login';   // {last: Y-m-d, streak: claims in the current line}

    /** extraData.DailyReward {allow_to_claim, claimed_times, items: [{item_type, amount} x5]} */
    public static function forClient(Character $c): array
    {
        [$claimed, $allowed] = self::position($c);

        return [
            'allow_to_claim' => $allowed,
            'claimed_times' => $claimed,
            'items' => array_map(fn ($r) => ['item_type' => (string) $r[0], 'amount' => (int) $r[1]], self::line()),
        ];
    }

    /** GiftService.confirmDailyItemReward(key) — today's reward of the line. */
    public function confirmDailyItemReward(Context $ctx): array
    {
        $c = $ctx->character();
        GameDb::transaction(function () use ($c) {
            [$claimed, $allowed] = self::position($c);
            if (!$allowed) {
                throw new GameError('You have already claimed today\'s reward. Come back tomorrow!');
            }
            [$type, $amount] = self::line()[$claimed];
            match ($type) {
                'GOLD' => Wallet::addGold($c, $amount, 'daily_login'),
                'TOKEN' => Wallet::addTokens((int) $c->user_id, $amount, 'daily_login'),
                'TP' => GameDb::table('characters')->where('id', $c->id)->increment('bloodline', $amount),
                'XP' => Leveling::addXp($c, (int) round((Leveling::xpForLevel((int) $c->level + 1) - Leveling::xpForLevel((int) $c->level)) * $amount)),
                default => Rewards::grant($c, [$type . ($amount > 1 ? '_' . $amount : '')], 'daily_login'),
            };
            State::put($c->id, self::STATE, ['last' => self::today(), 'streak' => $claimed + 1]);
            Ledger::record($c, 'daily_login.day' . ($claimed + 1), 0, 0, [$type . '_' . $amount]);
        });

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** @return array{0: int, 1: bool} claims already made in the line, may claim today */
    private static function position(Character $c): array
    {
        $s = (array) State::get($c->id, self::STATE, []);
        $last = $s['last'] ?? null;
        $streak = (int) ($s['streak'] ?? 0);
        if ($last === self::today()) {
            return [min($streak, count(self::line())), false];
        }
        $yesterday = now(config('genjutsu.game_timezone'))->subDay()->toDateString();
        if ($last !== $yesterday || $streak >= count(self::line())) {
            $streak = 0;   // missed a day, or the line is complete: start again
        }

        return [$streak, true];
    }

    /** @return array<int, array{0: string, 1: int}> */
    private static function line(): array
    {
        return array_values(array_slice((array) config('game.daily_login'), 0, 5));
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }
}
