<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\Gauntlet;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;

/**
 * Daily Lucky Spin (Popup_LuckyDraw_2014, LuckyRoulette2014; map button dailyRouletteBtn):
 * spins a day per account, the prize multiplied by the consecutive login day.
 * Settings: config game.lucky_spin.
 *
 * The panel finds the wheel slot by dividing the prize by today's multiplier, adds gold and
 * stones itself and shows tokens as extraData.totalToken + prize, so the reply sends the
 * balance before the prize as update_inventory.total_token.
 */
class LuckySpinService
{
    private const KEY = 'lucky_spin';   // per account: {date, day, used}

    /** RouletteService.luckySpin(key) -> reward ["token_10"|"gold_2000"|"item_1144"], remaining_spin */
    public function luckySpin(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $cfg = config('game.lucky_spin');
        if ((int) $c->level > (int) $cfg['max_level']) {
            throw new GameError('The Daily Lucky Spin is for ninjas up to level ' . (int) $cfg['max_level'] . '.');
        }
        $spins = self::spins($user);

        return GameDb::transaction(function () use ($c, $user, $cfg, $spins) {
            $day = State::userUpdate($user->id, self::KEY, function ($s) use ($spins) {
                $s = self::today($s);
                if ($s['used'] >= $spins) {
                    throw new GameError('Come back tomorrow for another FREE spin.');
                }
                $s['used']++;

                return $s;
            });
            $before = Wallet::tokens($user->id);
            $prize = self::grant($c, self::roll($cfg), self::payMultiplier($day));

            return [
                'status' => 1,
                'reward' => [$prize],
                'remaining_spin' => max(0, $spins - $day['used']),
                'update_inventory' => ['total_token' => $before],
            ];
        });
    }

    /** extraData lucky_spin_*: the wheel button, today's spins and the consecutive login bonus. */
    public static function forClient(Character $c, User $user): array
    {
        $cfg = config('game.lucky_spin');
        // the day the wheel shows: a spin pays with its multiplier (see payMultiplier)
        $day = State::userUpdate($user->id, self::KEY, function ($s) {
            $t = self::today($s);

            return ['shown' => $t['day'], 'shown_date' => $t['date']] + $t;
        });

        return [
            'lucky_spin_show_wheel' => (int) $c->level <= (int) $cfg['max_level'] ? 1 : 0,
            'lucky_spin_remaining_spin' => max(0, self::spins($user) - $day['used']),
            'lucky_spin_consecutive_day' => $day['day'],
            'lucky_spin_multiplier' => array_map('intval', array_values((array) $cfg['multiplier'])),
        ];
    }

    // ---------------------------------------------------------------------

    private static function spins(User $user): int
    {
        return (int) ((array) config('game.lucky_spin.spins', [1, 2]))[$user->isPremium() ? 1 : 0];
    }

    /** Today's counters: a new day resets the spins and continues (or restarts) the login run. */
    private static function today(?array $s): array
    {
        $tz = config('genjutsu.game_timezone');
        $today = now($tz)->toDateString();
        if (($s['date'] ?? null) === $today) {
            return $s;
        }
        $yesterday = now($tz)->subDay()->toDateString();

        return ['date' => $today, 'day' => ($s['date'] ?? null) === $yesterday ? (int) $s['day'] + 1 : 1, 'used' => 0]
            + array_intersect_key((array) $s, ['shown' => 1, 'shown_date' => 1]);
    }

    /**
     * The wheel finds its slot by dividing the prize by the multiplier of the login day it showed
     * (LuckyRoulette2014, from getExtraData). A game left open past midnight shows yesterday's day
     * while the run moved on, so the light stopped on a wrong slot and the bar named the old
     * multiplier (a player report). A spin pays with the day the wheel showed, never with more than
     * today's: the run only grows from one day to the next.
     */
    private static function payMultiplier(array $s): int
    {
        $tz = config('genjutsu.game_timezone');
        $recent = in_array($s['shown_date'] ?? null, [now($tz)->toDateString(), now($tz)->subDay()->toDateString()], true);

        return $recent && isset($s['shown'])
            ? min(self::multiplier((int) $s['shown']), self::multiplier((int) $s['day']))
            : self::multiplier((int) $s['day']);
    }

    private static function multiplier(int $day): int
    {
        $m = array_values((array) config('game.lucky_spin.multiplier'));

        return max(1, (int) ($m[min(max($day, 1), count($m)) - 1] ?? 1));
    }

    private static function roll(array $cfg): string
    {
        $table = array_values(array_filter((array) $cfg['prizes'], fn ($p) => $p[0] !== 'itemrock' || Calendar::active(Gauntlet::EVENT)));
        $pick = random_int(1, max(1, array_sum(array_column($table, 1))));
        foreach ($table as [$slot, $weight]) {
            if (($pick -= $weight) <= 0) {
                return $slot;
            }
        }

        return 'gold_500';
    }

    /** Gives the prize and returns it as the panel reads it. */
    private static function grant(Character $c, string $slot, int $mult): string
    {
        if ($slot === 'itemrock') {
            $rocks = (array) config('game.lucky_spin.rocks');
            $item = $rocks[array_rand($rocks)];
            [$cat, $num] = Inventory::parse($item) ?? throw new GameError('Unknown reward.');
            $c->inventory()->add($cat, $num);
            Ledger::record($c, 'luckyspin', 0, 0, [$item]);

            return 'item_' . substr($item, 4);
        }
        [$type, $amount] = explode('_', $slot);
        $amount = (int) $amount * $mult;
        if ($type === 'token') {
            Wallet::addTokens($c->user_id, $amount, 'luckyspin');
        } else {
            Wallet::addGold($c, $amount, 'luckyspin');
        }

        return $type . '_' . $amount;
    }
}
