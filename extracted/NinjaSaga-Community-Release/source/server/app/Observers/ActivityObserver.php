<?php

namespace App\Observers;

use App\Models\Character;
use App\Models\CharacterFriend;
use App\Support\ActivityFeed;
use Illuminate\Database\Eloquent\Model;

/**
 * Turns character progress into website Activity feed posts. The change is read when the model is
 * saved (after a commit the model's original values already equal the new ones, so a level-up
 * inside a game transaction was never seen), and the post is written after the transaction
 * commits, so a failed action never shows up in the feed.
 * Skill/item/clan posts are made by the game services directly (ActivityFeed::post).
 */
class ActivityObserver
{
    public function created(Model $model): void
    {
        if ($model instanceof CharacterFriend && ActivityFeed::enabled()) {
            $ids = [(int) $model->character_id, (int) $model->friend_id];
            self::afterCommit($model, function () use ($ids) {
                $a = Character::find($ids[0]);
                $b = Character::find($ids[1]);
                if ($a && $b && $a->id < $b->id) { // one post per friendship
                    ActivityFeed::post($a, 'social', $a->name . ' and ' . $b->name . ' are now friends!', false);
                }
            });
        }
    }

    public function updated(Model $model): void
    {
        if (!$model instanceof Character || !ActivityFeed::enabled()) {
            return;
        }

        $rank = (int) $model->rank;
        if ($model->wasChanged('rank') && $rank > (int) $model->getOriginal('rank')) {
            $message = $model->name . ' has been promoted to ' . Character::rankName($rank) . '!';
            self::afterCommit($model, fn () => ActivityFeed::post($model, 'level', $message, true, 'rank'));
            return;
        }

        if ($model->wasChanged('level')) {
            $level = (int) $model->level;
            $old = (int) $model->getOriginal('level');
            // every 5 levels (also when one gain jumps past one), every level from 60
            if ($level > $old && (intdiv($level, 5) > intdiv($old, 5) || $level >= 60)) {
                $message = $model->name . ' reached level ' . $level . '!';
                self::afterCommit($model, fn () => ActivityFeed::post($model, 'level', $message));
            }
        }
    }

    /** Runs now outside a transaction, else once the transaction commits (dropped on rollback). */
    private static function afterCommit(Model $model, \Closure $post): void
    {
        $model->getConnection()->afterCommit($post);
    }
}
