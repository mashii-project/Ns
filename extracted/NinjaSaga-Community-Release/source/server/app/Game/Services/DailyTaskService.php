<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\ClientHash;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\Wallet;
use App\Models\Character;
use Illuminate\Support\Facades\Log;

/**
 * Daily task (Mission.getDailyTask). The client rolls the task itself and sends
 * it with updateDailyTask; the server checks it against the client's rules,
 * counts progress from its own events and pays the reward once per game day.
 *
 * characters.daily_task = {type, total, amount, completeTime, date}
 */
class DailyTaskService
{
    public const MISSION = 'Mission Completed';
    public const XP = 'XP Gained';
    public const CHALLENGE = 'Challenge Done';
    public const RECRUIT = 'Friends Recruited';
    public const MIN_LEVEL = 3;

    /** CharacterDAO.updateDailyTask(key, characterId, {total, amount, completeTime, type}, hash, seq) */
    public function updateDailyTask(Context $ctx): array
    {
        $c = $ctx->character();
        $task = $ctx->arg(2);
        $task = is_object($task) ? (array) $task : (is_array($task) ? $task : []);
        $current = self::today($c);
        $replaceable = $current === null
            || ((int) $c->level >= 20 && $current['type'] === self::XP && (int) $current['completeTime'] === 0);

        if ($replaceable && (int) ($task['amount'] ?? -1) === 0 && (int) ($task['completeTime'] ?? -1) === 0) {
            $type = (string) ($task['type'] ?? '');
            $total = self::expectedTotal($type, (int) $c->level);
            if ($total !== null && (int) ($task['total'] ?? 0) === $total) {
                $c->forceFill(['daily_task' => [
                    'type' => $type, 'total' => $total, 'amount' => 0, 'completeTime' => 0, 'date' => self::date(),
                ]])->save();
            } else {
                Log::channel('game')->notice('daily task rejected', ['char' => $c->id, 'task' => $task]);
            }
        }
        // Progress updates are counted by the server itself (missions, xp, recruits, challenges).

        return ['status' => 1];
    }

    /**
     * CharacterService.completeDailyTask(key, petId, petLevel, hash, seq) -> dt_reward: {type, amount, id}
     * The client adds the reward to its own display, so no update_inventory here.
     */
    public function completeDailyTask(Context $ctx): array
    {
        $c = $ctx->character();
        $reward = GameDb::transaction(function () use ($c) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $task = self::today($c);
            if ($task === null || (int) $task['completeTime'] !== 0 || (int) $task['amount'] < (int) $task['total']) {
                throw new GameError('The daily task is not finished yet.');
            }
            $task['completeTime'] = time();
            $c->forceFill(['daily_task' => $task])->save();

            $level = (int) $c->level;
            // Characters at their rank's level cap always get gold (xp would be lost).
            if (random_int(0, 1) === 0 || $level >= $c->levelCap()) {
                $gold = $level * (int) config('game.daily_task.gold_per_level', 150);
                Wallet::addGold($c, $gold, 'daily_task');

                return ['type' => 'gold', 'amount' => $gold, 'id' => ''];
            }
            $xp = $level * (int) config('game.daily_task.xp_per_level', 50);
            Leveling::addXp($c, $xp);

            return ['type' => 'reward_xp', 'amount' => $xp, 'id' => ''];
        });

        return ['status' => 1, 'dt_reward' => $reward];
    }

    /** FriendReward.getFriendReward(key, type, ...) — share bonuses are not used. */
    public function getFriendReward(Context $ctx): array
    {
        $ctx->character();
        $r = ['status' => 1, 'reward_type' => '', 'reward_amount' => 0, 'reward_id' => '', 'wallfeed_id' => 0];
        // DailyTask.respondFriendReward checks getHash(status + type + amount + id + wallfeed_id).
        $r['hash_str'] = $ctx->hash(implode('', array_map([ClientHash::class, 'str'], $r)));

        return $r;
    }

    // ---------------------------------------------------------------------

    /** Count progress for today's task (called by missions, xp gains, recruits, challenges). */
    public static function progress(Character $c, string $type, int $amount = 1): void
    {
        $task = self::today($c);
        if ($task === null || $task['type'] !== $type || (int) $task['completeTime'] !== 0 || $amount <= 0) {
            return;
        }
        $task['amount'] = min((int) $task['total'], (int) $task['amount'] + $amount);
        $c->forceFill(['daily_task' => $task])->save();
    }

    /** Today's task, or null (none yet, or yesterday's). */
    public static function today(Character $c): ?array
    {
        $task = $c->daily_task;

        return is_array($task) && ($task['date'] ?? null) === self::date() ? $task : null;
    }

    /**
     * Today's task is given by the server when the character is loaded, so it is the
     * same all day (the client would otherwise roll a new one at every login until
     * the first progress). Same odds as Mission.getRandomDailyTask: XP 1/4 (below
     * level 15), recruit 1/4, mission the rest.
     */
    public static function assign(Character $c): void
    {
        if ((int) $c->level < self::MIN_LEVEL || self::today($c) !== null) {
            return;
        }
        do {
            $type = [self::XP, self::RECRUIT, self::MISSION, self::MISSION][random_int(0, 3)];
        } while ((int) $c->level >= 15 && $type === self::XP);
        $c->forceFill(['daily_task' => [
            'type' => $type, 'total' => self::expectedTotal($type, (int) $c->level), 'amount' => 0, 'completeTime' => 0, 'date' => self::date(),
        ]])->save();
    }

    /** Mission.getRandomDailyTask */
    public static function expectedTotal(string $type, int $level): ?int
    {
        if ($level < self::MIN_LEVEL) {
            return null;
        }

        return match ($type) {
            self::CHALLENGE => max(2, min(5, $level)),
            self::XP => $level < 15 ? min(400, $level * 20) : null,
            self::RECRUIT => max(2, min(6, $level)),
            self::MISSION => max(2, min(4, $level)),
            default => null,
        };
    }

    private static function date(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }
}
