<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Support\GameData;
use App\Game\Support\State;
use App\Game\Support\GameDb;
use Illuminate\Support\Facades\DB;

/**
 * Achievements (ninjasaga.Achievement). The client sends stat increments
 * ({ typeId: delta }); the server keeps the totals and decides which
 * achievements are earned. Increments are capped per flush so a modified
 * client cannot fake big numbers in one call.
 */
class AchievementService
{
    /** Type id => name (AchievementData.getAchievementTypeData). */
    public const TYPES = ['', 'BATTLE', 'USE_WEAPON', 'USE_SKILL', 'DODGE', 'CRITICAL', 'HIGHEST_DAMAGE', 'ENEMY_KILLED', 'DEATH',
        'RUN', 'LIVE_BATTLE', 'LIVE_BATTLE_WIN', 'GOLD_OBTAINED', 'FRIEND_VISITED', 'CHALLENGE_DONE', 'FRIEND_RECRUITED',
        'GIFT_SHARED', 'WEAPON_BOUGHT', 'CLOTHING_BOUGHT', 'WEAPON_FORGED', 'MISSION_COMPLETED', 'SPECIAL_MISSION_COMPLETED',
        'DAILY_MISSION_COMPLETED', 'MISSION_FAILED', 'SKILL_TRAINED', 'NINJA_EMBLEM', 'KINJUTSU_TRAINED', 'WALLFEED_POSTED',
        'WALLFEED_CLAIMED', 'FRIEND_INVITED', 'DAYS_PLAYED', 'SPECIFIC_MISSION_COMPLETED'];

    public const BATTLE_STATS = [1, 2, 3, 4, 5, 7, 8, 9, 10, 11];
    public const CHAR_STATS = [12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 27, 28, 29, 30];

    /** Largest believable increment per flush (gold can be large, counts are small). */
    private const MAX_DELTA = [12 => 5000000];
    private const DEFAULT_MAX_DELTA = 60;

    /** Achievement.flushBattleStat(key, seq, hash, {type: delta}) */
    public function flushBattleStat(Context $ctx): array
    {
        $this->addStats($ctx, 'stats.battle', self::BATTLE_STATS);

        return ['status' => 1];
    }

    /** Achievement.flushCharStat(key, seq, hash, {type: delta}) */
    public function flushCharStat(Context $ctx): array
    {
        $this->addStats($ctx, 'stats.char', self::CHAR_STATS);

        return ['status' => 1];
    }

    /** Achievement.validate(key, seq, hash, achievementId) -> { achievement_id, recent_achievement } */
    public function validate(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->int(3, 1, 100000);
        $data = GameData::get('achievements')[(string) $id] ?? null;
        if ($data === null) {
            return ['status' => 1];
        }
        $type = (int) $data['type'];
        $name = self::TYPES[$type] ?? '';
        $stats = in_array($type, self::BATTLE_STATS, true) ? State::get($c->id, 'stats.battle', []) : State::get($c->id, 'stats.char', []);
        if ((int) ($stats[$name] ?? 0) < (int) $data['requirement']) {
            return ['status' => 1];
        }

        $granted = GameDb::transaction(function () use ($c, $id) {
            $got = State::get($c->id, 'achievements', []);
            if (in_array($id, $got, true)) {
                return false;
            }
            $got[] = $id;
            State::put($c->id, 'achievements', $got);
            $recent = State::get($c->id, 'achievements.recent', []);
            array_unshift($recent, $id);
            State::put($c->id, 'achievements.recent', array_slice($recent, 0, 5));

            return true;
        });
        if (!$granted) {
            return ['status' => 1];
        }

        return [
            'status' => 1,
            'achievement_id' => $id,
            'recent_achievement' => State::get($c->id, 'achievements.recent', []),
        ];
    }

    /** Data for getExtraData: achievement, achievement_point, recent_achievement, statistic_battle, char_statistic. */
    public static function extraData(int $characterId): array
    {
        $got = State::get($characterId, 'achievements', []);
        $all = GameData::get('achievements');
        $points = 0;
        foreach ($got as $id) {
            $points += (int) ($all[(string) $id]['achievement_point'] ?? 0);
        }

        return [
            'achievement' => array_values(array_map('intval', $got)),
            'achievement_point' => $points,
            'recent_achievement' => State::get($characterId, 'achievements.recent', []),
            'statistic_battle' => (object) State::get($characterId, 'stats.battle', []),
            'char_statistic' => (object) State::get($characterId, 'stats.char', []),
        ];
    }

    private function addStats(Context $ctx, string $key, array $allowed): void
    {
        $c = $ctx->character();
        $deltas = $ctx->arg(3);
        if ($deltas instanceof \stdClass) {
            $deltas = (array) $deltas;
        }
        if (!is_array($deltas)) {
            return;
        }
        State::update($c->id, $key, function ($stats) use ($deltas, $allowed) {
            $stats = is_array($stats) ? $stats : [];
            foreach ($deltas as $type => $delta) {
                $type = (int) $type;
                $delta = is_numeric($delta) ? (int) $delta : 0;
                if ($delta <= 0 || !in_array($type, $allowed, true)) {
                    continue;
                }
                $delta = min($delta, self::MAX_DELTA[$type] ?? self::DEFAULT_MAX_DELTA);
                $name = self::TYPES[$type];
                $stats[$name] = (int) ($stats[$name] ?? 0) + $delta;
            }

            return $stats;
        }, []);
    }
}
