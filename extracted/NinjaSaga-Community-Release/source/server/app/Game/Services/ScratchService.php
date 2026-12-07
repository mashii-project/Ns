<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Leveling;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Daily Scratch cards (daily_login_4): free cards found after battles, token cards
 * any time. Rewards come from the weighted tables in config game.scratch.
 * The client adds the reward to its own display, so replies carry no update_inventory.
 */
class ScratchService
{
    /** RouletteService.randomAddScatchCard(key) -> bango: a free card was found */
    public function randomAddScatchCard(Context $ctx): array
    {
        $c = $ctx->character();
        $cfg = config('game.scratch');
        if ((int) $c->level < (int) $cfg['min_level']) {
            return ['status' => 1, 'bango' => false];
        }
        $found = GameDb::transaction(function () use ($c, $cfg) {
            $day = self::day($c);
            if ($day['earned'] >= (int) $cfg['free_per_day'] || random_int(1, 100) > (int) $cfg['chance']) {
                return false;
            }
            $day['earned']++;
            $day['free']++;
            State::put($c->id, 'scratch', $day);

            return true;
        });

        return ['status' => 1, 'bango' => $found];
    }

    /** RouletteService.getScratchCardData(key) -> dailyRoulette_remainTime (free cards), bouns_discount */
    public function getScratchCardData(Context $ctx): array
    {
        $c = $ctx->character();

        return ['status' => 1, 'dailyRoulette_remainTime' => self::day($c)['free'], 'bouns_discount' => Calendar::active('scratch_discount')];
    }

    /** RouletteService.scratchCardAtfer20Level(key, "free"|"token", slot 1-3, hash) -> reward_type, reward_amount, signature */
    public function scratchCardAtfer20Level(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->str(1, 5) === 'free' ? 'free' : 'token';
        $ctx->int(2, 1, 3);
        $cfg = config('game.scratch');
        if ((int) $c->level < (int) $cfg['min_level']) {
            throw new GameError('Daily Scratch opens after level 20.');
        }

        [$rewardType, $amount] = GameDb::transaction(function () use ($c, $type, $cfg) {
            if ($type === 'free') {
                $day = self::day($c);
                if ($day['free'] <= 0) {
                    throw new GameError('You have no free scratch card.');
                }
                $day['free']--;
                State::put($c->id, 'scratch', $day);
            } else {
                $price = Calendar::active('scratch_discount') ? (int) $cfg['discount_price'] : (int) $cfg['token_price'];
                Wallet::spend($c, 0, $price, 'scratch');
            }
            [$rewardType, $amount] = self::roll($c, (array) $cfg[$type]);
            self::grant($c, $rewardType, $amount);

            return [$rewardType, $amount];
        });

        return ['status' => 1, 'reward_type' => $rewardType, 'reward_amount' => $amount, 'signature' => $ctx->hash($rewardType . $amount)];
    }

    /**
     * RouletteService.scratchCard(key, "free"|"token", slot 1-3, hash(type)) — the Daily Scratch of
     * new ninjas (daily_login_3, level 20 and below): free cards every day (more with the
     * Ninja Emblem), token cards any time.
     */
    public function scratchCard(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->str(1, 5) === 'free' ? 'free' : 'token';
        $ctx->int(2, 1, 3);
        if (!$ctx->signed($type, (string) $ctx->arg(3, ''))) {
            throw new GameError('Invalid request.');
        }
        $cfg = config('game.scratch');
        if ((int) $c->level >= (int) $cfg['min_level']) {
            throw new GameError('Use the Daily Scratch of level 21 and above.');
        }
        $premium = $ctx->user()->isPremium();

        [$rewardType, $amount] = GameDb::transaction(function () use ($c, $type, $cfg, $premium) {
            if ($type === 'free') {
                $day = self::day($c);
                if (self::lowFreeLeft($day, $premium) <= 0) {
                    throw new GameError('You have no free scratch card.');
                }
                $day['low_used'] = (int) ($day['low_used'] ?? 0) + 1;
                State::put($c->id, 'scratch', $day);
            } else {
                Wallet::spend($c, 0, (int) $cfg['token_price'], 'scratch.low');
            }
            [$rewardType, $amount] = self::roll($c, (array) $cfg[$type]);
            self::grant($c, $rewardType, $amount);

            return [$rewardType, $amount];
        });

        return ['status' => 1, 'reward_type' => $rewardType, 'reward_amount' => $amount, 'signature' => $ctx->hash($rewardType . $amount)];
    }

    /** extraData.free_roulette_times: today's free cards of a level 20 and below ninja (0 above). */
    public static function lowFreeCards(Character $c, bool $premium): int
    {
        return (int) $c->level < (int) config('game.scratch.min_level') ? self::lowFreeLeft(self::day($c), $premium) : 0;
    }

    private static function lowFreeLeft(array $day, bool $premium): int
    {
        $per = (array) config('game.scratch.low_free_per_day', [3, 6]);

        return max(0, (int) $per[$premium ? 1 : 0] - (int) ($day['low_used'] ?? 0));
    }

    // ---------------------------------------------------------------------

    /** Today's card counters: {date, earned, free, low_used}; free cards do not carry over. */
    private static function day(Character $c): array
    {
        $today = now(config('genjutsu.game_timezone'))->toDateString();
        $s = (array) State::get($c->id, 'scratch', []);

        return ($s['date'] ?? null) === $today ? $s + ['earned' => 0, 'free' => 0] : ['date' => $today, 'earned' => 0, 'free' => 0];
    }

    /** @return array{0: string, 1: int} */
    private static function roll(Character $c, array $table): array
    {
        $total = array_sum(array_column($table, 2));
        $pick = random_int(1, max(1, $total));
        foreach ($table as [$type, $amount, $weight]) {
            if (($pick -= $weight) <= 0) {
                $n = is_string($amount) && str_starts_with($amount, 'L*') ? (int) $c->level * (int) substr($amount, 2) : (int) $amount;

                return [$type, $n];
            }
        }

        return ['GOLD', (int) $c->level * 100];
    }

    private static function grant(Character $c, string $type, int $amount): void
    {
        switch ($type) {
            case 'GOLD':
                Wallet::addGold($c, $amount, 'scratch');
                break;
            case 'XP%':   // daily_login4: percent of the xp between this level and the next
                $lv = (int) $c->level;
                Leveling::addXp($c, (int) round((Leveling::xpForLevel($lv + 1) - Leveling::xpForLevel($lv)) * $amount / 100));
                break;
            case 'XP':
                Leveling::addXp($c, $amount);
                break;
            case 'TOKEN':
                Wallet::addTokens($c->user_id, $amount, 'scratch');
                break;
            case 'TP':
                $c->forceFill(['bloodline' => (int) $c->bloodline + $amount])->save();
                break;
            case 'ITEM':
                [$cat, $num] = Inventory::parse('item' . $amount) ?? throw new GameError('Unknown reward.');
                $c->inventory()->add($cat, $num);
                break;
            default:
                throw new GameError('Unknown reward.');
        }
        Ledger::record($c, 'scratch.' . strtolower($type), 0, 0, [$type . ':' . $amount]);
    }
}
