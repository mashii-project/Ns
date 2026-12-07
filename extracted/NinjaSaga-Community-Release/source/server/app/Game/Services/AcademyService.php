<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Academy: learning and upgrading jutsu (AcademyPanel, AcademyPanelUpgradeSkill,
 * SkillReduceProgress, Token.instantTrain).
 *
 * Free accounts train a skill for train_time hours; Ninja Emblem learns at once.
 * Free accounts may use two elements, emblem three (taijutsu/genjutsu are free).
 */
class AcademyService
{
    public const ELEMENTS = ['fire', 'wind', 'lightning', 'water', 'earth'];
    public const FREE_ELEMENTS = 2;
    public const PREMIUM_ELEMENTS = 3;
    public const INSTANT_TRAIN_TOKENS = 200;      // TokenData.TOKEN_FOR_INSTANT_TRAINING
    public const ESSENCE_SECONDS = 1800;          // item500 Ninja Essence: -30 minutes
    public const TRAINING_KEY = 'academy.training';

    /** CharacterDAO.trainSkill(key, skillId, seq[, currency]) -> result: 0 learned, >0 training seconds */
    public function trainSkill(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $skillId = $ctx->str(1, 20, '/^skill\d+$/');
        $skill = GameData::skill($skillId);
        if (!$skill || empty($skill['vendor'])) {
            throw new GameError('This jutsu cannot be learned here.');
        }
        $inv = $c->inventory();
        $num = (int) substr($skillId, 5);
        if ($inv->has('skill', $num)) {
            throw new GameError('You already know this jutsu.');
        }
        if ((int) $c->level < (int) $skill['level']) {
            throw new GameError('Your level is too low for this jutsu.');
        }
        if (!empty($skill['premium']) && !$user->isPremium()) {
            throw new GameError('This jutsu needs a Ninja Emblem.');
        }
        if (State::get($c->id, self::TRAINING_KEY)) {
            throw new GameError('You are already training a jutsu.');
        }

        $upgradeOf = (int) ($skill['upgrade_skill'] ?? 0);
        $isUpgrade = $upgradeOf > 0;
        if ($isUpgrade) {
            if (!$inv->has('skill', $upgradeOf)) {
                throw new GameError('Learn the previous level of this jutsu first.');
            }
        } else {
            $depend = (int) ($skill['depend_skill'] ?? 0);
            if ($depend > 0 && !$inv->has('skill', $depend)) {
                throw new GameError('You need to learn the required jutsu first.');
            }
            self::checkElementLimit($c, $inv, (string) $skill['type'], $user->isPremium());
        }

        $gold = (int) $skill['gold'];
        if (!$isUpgrade && Calendar::active('skill_half_gold')) {
            $gold = intdiv($gold, 2);
        }
        $tokens = (int) $skill['crystal'];
        $trainHours = (int) $skill['train_time'];
        $instant = $isUpgrade || $trainHours <= 0 || $user->isPremium();
        $seconds = $trainHours * 3600;
        if (Calendar::active('half_train_time')) {
            $seconds = intdiv($seconds, 2);
        }

        GameDb::transaction(function () use ($c, $user, $gold, $tokens, $inv, $num, $isUpgrade, $upgradeOf, $instant, $skillId, $seconds) {
            Wallet::spend($c, $gold, $tokens, 'academy.' . $skillId);
            if ($instant) {
                if ($isUpgrade) {
                    $inv->remove('skill', $upgradeOf);
                    self::replaceEquipped($c, $upgradeOf, null);
                }
                $inv->add('skill', $num);
            } else {
                State::put($c->id, self::TRAINING_KEY, ['id' => $skillId, 'end' => time() + $seconds]);
            }
        });

        return ['status' => 1, 'result' => $instant ? 0 : $seconds];
    }

    /** CharacterDAO.verifyTrainingSkill(key, skillId) -> result: 0 done (skill added), else seconds left */
    public function verifyTrainingSkill(Context $ctx): array
    {
        $c = $ctx->character();
        $left = $this->finishIfDue($c);

        return ['status' => 1, 'result' => $left ?? 0];
    }

    /** CharacterDAO.instantTrainByToken(key, balance, skillId) — 200 tokens finishes the training. */
    public function instantTrainByToken(Context $ctx): array
    {
        $c = $ctx->character();
        $training = State::get($c->id, self::TRAINING_KEY) ?? throw new GameError('No jutsu in training.');
        GameDb::transaction(function () use ($c, $training) {
            Wallet::spend($c, 0, self::INSTANT_TRAIN_TOKENS, 'academy.instant.' . $training['id']);
            State::put($c->id, self::TRAINING_KEY, ['id' => $training['id'], 'end' => time()]);
        });

        return ['status' => 1];
    }

    /** CharacterDAO.reduceTrainTime(key, essenceId, hash) — Ninja Essence -30 min, Rare Ninja Essence finishes. */
    public function reduceTrainTime(Context $ctx): array
    {
        $c = $ctx->character();
        $item = $ctx->str(1, 20);
        if (!in_array($item, ['item500', 'item501'], true)) {
            throw new GameError('Invalid item.');
        }
        $training = State::get($c->id, self::TRAINING_KEY) ?? throw new GameError('No jutsu in training.');
        GameDb::transaction(function () use ($c, $item, $training) {
            $c->inventory()->remove('essence', (int) substr($item, 4));
            $end = $item === 'item501' ? time() : (int) $training['end'] - self::ESSENCE_SECONDS;
            State::put($c->id, self::TRAINING_KEY, ['id' => $training['id'], 'end' => $end]);
            Ledger::record($c, 'academy.reduce', 0, 0, [$item]);
        });

        return ['status' => 1, 'result' => $this->finishIfDue($c) ?? 0];
    }

    /** extraData.training_skill: { id, time: seconds left } or null */
    public static function trainingForClient(Character $c): ?array
    {
        $t = State::get($c->id, self::TRAINING_KEY);

        return $t ? ['id' => (string) $t['id'], 'time' => max(0, (int) $t['end'] - time())] : null;
    }

    // ---------------------------------------------------------------------

    /** Finish a due training (adds the skill). Returns seconds left, 0 when finished now, null when none. */
    private function finishIfDue(Character $c): ?int
    {
        return GameDb::transaction(function () use ($c) {
            $t = State::get($c->id, self::TRAINING_KEY);
            if (!$t) {
                return null;
            }
            $left = (int) $t['end'] - time();
            if ($left > 0) {
                return $left;
            }
            $num = (int) substr((string) $t['id'], 5);
            $inv = $c->inventory();
            if (!$inv->has('skill', $num)) {
                $inv->add('skill', $num);
            }
            State::forget($c->id, self::TRAINING_KEY);

            return 0;
        });
    }

    public static function checkElementLimit(Character $c, Inventory $inv, string $type, bool $premium): void
    {
        if (!in_array($type, self::ELEMENTS, true)) {
            return;
        }
        $types = [];
        foreach (array_keys($inv->all()['skill']) as $id) {
            $t = GameData::skill('skill' . $id)['type'] ?? null;
            if (in_array($t, self::ELEMENTS, true)) {
                $types[$t] = true;
            }
        }
        $training = [State::get($c->id, self::TRAINING_KEY)['id'] ?? null, State::get($c->id, VisitFriendService::TRAINING_KEY)['skill'] ?? null];
        foreach (array_filter($training) as $id) {
            if (($t = GameData::skill($id)['type'] ?? null) && in_array($t, self::ELEMENTS, true)) {
                $types[$t] = true;
            }
        }
        $max = $premium ? self::PREMIUM_ELEMENTS : self::FREE_ELEMENTS;
        if (!isset($types[$type]) && count($types) >= $max) {
            throw new GameError($premium ? 'You already use three elements.' : 'Free accounts can use two elements. A Ninja Emblem unlocks a third.');
        }
    }

    /** Swap (or drop, when $new is null) a skill in the equipped list. */
    public static function replaceEquipped(Character $c, int $old, ?int $new): void
    {
        $ids = $c->equippedSkillIds();
        $pos = array_search($old, $ids, true);
        if ($pos === false) {
            return;
        }
        if ($new === null) {
            array_splice($ids, $pos, 1);
        } else {
            $ids[$pos] = $new;
        }
        $c->forceFill(['equipped_skills' => implode(',', $ids)])->save();
    }
}
