<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\CharacterFriend;

/**
 * Learning a jutsu from a friend (VisitFriendPanel2 "Learn", UIModule_TrainTimer).
 *
 * Any gold jutsu of the Academy that the visited friend knows can be learned for free;
 * it takes twice the Academy training time (one hour for instant ones). One friend jutsu
 * at a time, next to the Academy training. The client counts the time down from
 * [target, skill, progress, lastVisitTime, serverTime]; the jutsu is given here once the
 * time is over, so it is never lost even when "Practice" is clicked late.
 */
class VisitFriendService
{
    public const TRAINING_KEY = 'friendskill.training';

    /** VisitFriendService.learnSkillFromFriend(key, friendCharacterId, skillId) -> result: status array */
    public function learnSkillFromFriend(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        $friendId = $ctx->int(1, 1, PHP_INT_MAX);
        $skillId = $ctx->str(2, 20, '/^skill\d+$/');
        $num = (int) substr($skillId, 5);
        $skill = GameData::skill($skillId);
        if (!$skill || empty($skill['vendor']) || (int) ($skill['crystal'] ?? 0) > 0 || (int) ($skill['upgrade_skill'] ?? 0) > 0) {
            throw new GameError('This jutsu cannot be learned from a friend.');
        }
        if (!CharacterFriend::where('character_id', $c->id)->where('friend_id', $friendId)->exists()) {
            throw new GameError('You can only learn from your friends.');
        }
        $friend = Character::find($friendId);
        if (!$friend || !$friend->inventory()->has('skill', $num)) {
            throw new GameError('Your friend does not know this jutsu.');
        }
        $inv = $c->inventory();
        if ($inv->has('skill', $num)) {
            throw new GameError('You already know this jutsu.');
        }
        if ((int) $c->level < (int) $skill['level']) {
            throw new GameError('Your level is too low for this jutsu.');
        }
        if (!empty($skill['premium']) && !$user->isPremium()) {
            throw new GameError('This jutsu needs a Ninja Emblem.');
        }
        $depend = (int) ($skill['depend_skill'] ?? 0);
        if ($depend > 0 && !$inv->has('skill', $depend)) {
            throw new GameError('You need to learn the required jutsu first.');
        }
        if (State::get($c->id, self::TRAINING_KEY)) {
            throw new GameError('You are already learning a jutsu from a friend.');
        }
        if ((State::get($c->id, 'academy.training')['id'] ?? null) === $skillId) {
            throw new GameError('You are already training this jutsu at the Academy.');
        }
        AcademyService::checkElementLimit($c, $inv, (string) $skill['type'], $user->isPremium());

        $seconds = self::hours($skillId) * 3600;
        if (Calendar::active('half_train_time')) {
            $seconds = intdiv($seconds, 2);
        }
        GameDb::transaction(function () use ($c, $friendId, $skillId, $seconds) {
            State::put($c->id, self::TRAINING_KEY, ['target' => $friendId, 'skill' => $skillId, 'start' => time(), 'end' => time() + $seconds]);
            Ledger::record($c, 'friend.learn.' . $skillId, 0, 0, []);
        });

        return ['status' => 1, 'result' => self::status($c)];
    }

    /** VisitFriendService.learn(key, target, skillId) — "Learn" again while a friend jutsu is in training. */
    public function learn(Context $ctx): array
    {
        $c = $ctx->character();
        $t = State::get($c->id, self::TRAINING_KEY);
        if (!$t || (int) $t['target'] !== (int) $ctx->arg(1, 0) || $t['skill'] !== (string) $ctx->arg(2, '')) {
            throw new GameError('You are not learning this jutsu.');
        }

        return ['status' => 1, 'result' => self::status($c)];
    }

    /** VisitFriendService.getLearningStatus(key) -> result [target, skill, progress, lastVisitTime, serverTime] + hash, or null */
    public function getLearningStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $status = self::status($c);
        if (!$status) {
            return ['status' => 1, 'result' => null];
        }

        return ['status' => 1, 'result' => $status, 'hash' => $ctx->hash(implode(',', $status))];
    }

    /** VisitFriendService.getLearnedSkill(key) — "Practice": the training is over, the client adds the jutsu. */
    public function getLearnedSkill(Context $ctx): array
    {
        $c = $ctx->character();
        GameDb::transaction(function () use ($c) {
            $t = State::get($c->id, self::TRAINING_KEY) ?? throw new GameError('You are not learning a jutsu from a friend.');
            if ((int) $t['end'] > time()) {
                throw new GameError('The training is not finished yet.');
            }
            self::grant($c, $t);
            State::forget($c->id, self::TRAINING_KEY);
        });

        return ['status' => 1];
    }

    /** VisitFriendService.unlearn(key) — stop learning the friend jutsu. */
    public function unlearn(Context $ctx): array
    {
        $c = $ctx->character();
        if (!State::get($c->id, self::TRAINING_KEY)) {
            throw new GameError('You are not learning a jutsu from a friend.');
        }
        State::forget($c->id, self::TRAINING_KEY);

        return ['status' => 1];
    }

    /**
     * The training as the client reads it (also extraData.get_learning_status), or null.
     * lastVisitTime is chosen so that the client's own countdown ends at the server's end
     * time and never shows "expired"; a finished jutsu is given right away.
     */
    public static function status(Character $c): ?array
    {
        $t = State::get($c->id, self::TRAINING_KEY);
        if (!$t) {
            return null;
        }
        $now = time();
        $total = self::hours($t['skill']) * 3600;
        $left = max(0, (int) $t['end'] - $now);
        if ($left === 0) {
            GameDb::transaction(fn () => self::grant($c, $t));
        }
        $span = max(1, (int) $t['end'] - (int) $t['start']);
        $progress = (int) floor(100 * min($span, $now - (int) $t['start']) / $span);

        return [(int) $t['target'], (string) $t['skill'], $progress, $now + $left - $total, $now];
    }

    /** The client's training time: twice the Academy time in hours, at least one hour. */
    private static function hours(string $skillId): int
    {
        return max(1, (int) (GameData::skill($skillId)['train_time'] ?? 0) * 2);
    }

    private static function grant(Character $c, array $t): void
    {
        $num = (int) substr((string) $t['skill'], 5);
        $inv = $c->inventory();
        if (!$inv->has('skill', $num)) {
            $inv->add('skill', $num);
            Ledger::record($c, 'friend.learned.' . $t['skill'], 0, 0, [(string) $t['skill']]);
        }
    }
}
