<?php

namespace App\Support;

use App\Game\Amf\GameError;
use App\Models\Character;
use App\Models\CharacterMail;
use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\DB;

/**
 * The free Ninja Emblem trial: every account may take the Emblem free once, for
 * genjutsu.emblem_trial.days days (Site Settings). The game offers it with its own trial popup
 * (3.3's TrialEmblemPanel: extraData.claim_fowte, SpecialReward.claimTrialEmblem) and reminds in
 * the last days (extraData.trial_emblem_expire_time).
 *
 * A trial is the Emblem itself (users.account_type 2 with users.emblem_expires_at), so every game
 * benefit follows User::isPremium(). Kept for the bought Emblem: its daily tokens and the one-time
 * Secret Scroll of Wisdom (currency and a whole element of jutsu, nothing to hand out for free).
 * When it ends nothing is deleted: ninjas above the free slot wait locked until the Emblem is bought
 * (CharacterDAO), learned jutsu stay, and the player gets a mail (job emblem_trial).
 */
final class EmblemTrial
{
    public static function enabled(): bool
    {
        return (bool) config('genjutsu.emblem_trial.enabled', true) && self::days() > 0;
    }

    public static function days(): int
    {
        return max(0, min(30, (int) config('genjutsu.emblem_trial.days', 7)));
    }

    /** The account may take the trial now: offered, never taken, and no Emblem running. */
    public static function eligible(User $user): bool
    {
        return self::enabled() && $user->emblem_trial_at === null && !$user->isPremium();
    }

    /** The account's Emblem is the trial and still runs. */
    public static function running(User $user): bool
    {
        return $user->emblem_trial_at !== null && $user->emblem_expires_at !== null && $user->isPremium();
    }

    /** Takes the trial (one transaction, the account row locked); returns its end. */
    public static function claim(User $user): CarbonImmutable
    {
        return DB::transaction(function () use ($user) {
            /** @var User $locked */
            $locked = User::whereKey($user->id)->lockForUpdate()->firstOrFail();
            if (!self::enabled()) {
                throw new GameError('The free Ninja Emblem trial is not offered right now.');
            }
            if ($locked->isPremium()) {
                throw new GameError('Your account already has the Ninja Emblem.');
            }
            if ($locked->emblem_trial_at !== null) {
                throw new GameError('This account already used its free Ninja Emblem trial.');
            }
            $ends = CarbonImmutable::now()->addDays(self::days());
            $locked->forceFill([
                'account_type' => User::TYPE_EMBLEM,
                'emblem_expires_at' => $ends,
                'emblem_trial_at' => now(),
                'emblem_trial_ended_at' => null,
            ])->save();
            $user->setRawAttributes($locked->getAttributes(), true);

            return $ends;
        });
    }

    /** The getExtraData flags the trial popup reads. */
    public static function extraData(User $user): array
    {
        $data = ['claim_fowte' => self::eligible($user) ? 1 : 0];
        if ($data['claim_fowte']) {
            $data['trial_emblem_days'] = self::days();   // the offer's text (TrialEmblemPanel patch)
        }
        if (self::running($user)) {
            $left = (int) max(0, now()->diffInSeconds($user->emblem_expires_at, false));
            if ($left <= (int) config('genjutsu.emblem_trial.remind_days', 2) * 86400) {
                $data['trial_emblem_expire_time'] = max(1, $left);
                $data['trial_emblem_expire_date_14'] = $user->emblem_expires_at->copy()
                    ->setTimezone((string) config('genjutsu.game_timezone'))->format('j M Y H:i');
            }
        }

        return $data;
    }

    /**
     * Ended trials not told yet: a mail to the account's first ninja (the one that stays open) and
     * the account marked. Accounts that bought the Emblem meanwhile are only marked. Returns mails sent.
     */
    public static function mailEnded(int $limit = 200): int
    {
        $sent = 0;
        $users = User::whereNotNull('emblem_trial_at')->whereNull('emblem_trial_ended_at')
            ->whereNotNull('emblem_expires_at')->where('emblem_expires_at', '<=', now())
            ->orderBy('id')->limit($limit)->get();
        foreach ($users as $user) {
            DB::transaction(function () use ($user, &$sent) {
                $u = User::whereKey($user->id)->lockForUpdate()->first();
                if (!$u || $u->emblem_trial_ended_at !== null || $u->isPremium()) {
                    return;
                }
                $u->forceFill(['emblem_trial_ended_at' => now()])->save();
                $first = Character::where('user_id', $u->id)->orderBy('id')->value('id');
                if ($first) {
                    CharacterMail::send((int) $first, 'Your free Ninja Emblem has ended',
                        "Your free Ninja Emblem trial is over. Nothing was deleted: your other ninjas wait for you, "
                        . "and every jutsu and item you got stays yours.\n\nGet the Ninja Emblem in the Store to play all your ninjas again "
                        . 'and keep every Emblem benefit for good.');
                    $sent++;
                }
            });
        }

        return $sent;
    }
}
