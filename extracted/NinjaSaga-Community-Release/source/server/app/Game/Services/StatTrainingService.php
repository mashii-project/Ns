<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Personal Training (Profile > Personal Training): HP, CP and AP training levels.
 * One training at a time; level N costs TrainingData.upgradeLevelArray[N] = [minutes,
 * gold] (emblem accounts train 20% faster); a level never passes the character level.
 * The 3.3 client shows the levels only; they do not change battle stats.
 */
class StatTrainingService
{
    private const KEY = 'training.stats';
    public const MIN_LEVEL = 9;
    public const STATS = ['hp', 'cp', 'ap'];
    /** verify_hp_cp_ap "status": which stat is training (MapMenu.personalTrainingGetStatusResponse). */
    private const STATUS = ['cp' => 1, 'ap' => 2, 'hp' => 3];
    /** TrainingData.upgradeLevelArray: [minutes, gold] per level. */
    public const LEVELS = [[2, 25], [3, 100], [6, 225], [9, 400], [14, 625], [19, 900], [26, 1225], [33, 1600], [42, 2025], [51, 2500],
        [62, 3025], [73, 3600], [86, 4225], [99, 4900], [114, 5625], [129, 6400], [146, 7225], [163, 8100], [182, 9025], [201, 10000],
        [222, 11025], [244, 12100], [266, 13225], [289, 14400], [314, 15625], [340, 16900], [366, 18225], [393, 19600], [422, 21025], [451, 22500],
        [482, 24025], [513, 25600], [546, 27225], [579, 28900], [614, 30625], [649, 32400], [686, 34225], [723, 36100], [762, 38025], [801, 40000],
        [842, 42025], [883, 44100], [926, 46225], [970, 48400], [1014, 50625], [1059, 52900], [1106, 55225], [1153, 57600], [1202, 60025], [1251, 62500],
        [1302, 65025], [1354, 67600], [1406, 70225], [1459, 72900], [1514, 75625], [1569, 78400], [1626, 81225], [1683, 84100], [1742, 87025], [1801, 90000]];

    /** CharacterDAO.verify_hp_cp_ap(key) -> learning {hp_lv, cp_lv, ap_lv, status, remaining_time} */
    public function verify(Context $ctx): array
    {
        $c = $ctx->character();
        $t = $this->settle($c);

        return ['status' => 1, 'learning' => [
            'hp_lv' => $t['hp'], 'cp_lv' => $t['cp'], 'ap_lv' => $t['ap'],
            'status' => $t['current'] ? self::STATUS[$t['current']] : 0,
            'remaining_time' => $t['current'] ? max(0, $t['end'] - time()) : 0,
        ]];
    }

    /** CharacterDAO.train_hp_cp_ap(key, "hp"|"cp"|"ap") — the client takes the gold off itself. */
    public function train(Context $ctx): array
    {
        $c = $ctx->character();
        $stat = $ctx->str(1, 2);
        if (!in_array($stat, self::STATS, true)) {
            throw new GameError('Invalid request.');
        }
        if ((int) $c->level < self::MIN_LEVEL) {
            throw new GameError('Personal training opens at level ' . self::MIN_LEVEL . '.');
        }
        $premium = $ctx->user()->isPremium();
        GameDb::transaction(function () use ($c, $stat, $premium) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $t = $this->settle($c);
            if ($t['current']) {
                throw new GameError('You are already training.');
            }
            $lv = $t[$stat];
            if ($lv >= count(self::LEVELS) || $lv >= (int) $c->level) {
                throw new GameError('Reach a higher level to train further.');
            }
            [$minutes, $gold] = self::LEVELS[$lv];
            Wallet::spend($c, $gold, 0, 'training.' . $stat . ($lv + 1));
            $t['current'] = $stat;
            $t['end'] = time() + (int) round($minutes * 60 * ($premium ? 0.8 : 1));
            State::put($c->id, self::KEY, $t);
        });

        return ['status' => 1];
    }

    /** Current state, with a finished training applied. */
    private function settle(Character $c): array
    {
        $t = (array) State::get($c->id, self::KEY, []) + ['hp' => 0, 'cp' => 0, 'ap' => 0, 'current' => null, 'end' => 0];
        if ($t['current'] && (int) $t['end'] <= time()) {
            $t[$t['current']]++;
            $t['current'] = null;
            $t['end'] = 0;
            State::put($c->id, self::KEY, $t);
        }

        return $t;
    }
}
