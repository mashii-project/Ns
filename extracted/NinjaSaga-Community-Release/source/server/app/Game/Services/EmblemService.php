<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Leveling;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Ninja Emblem daily gifts beyond the daily tokens (SpecialRewardService):
 *
 * Old emblem (type 1, popup_emblemClaim): one instant level-up per character per day,
 * up to level 80. New emblem (type 2, popup_emblemClaim_other): a daily 15-30% XP bonus
 * for 30 missions. The account switches to the new type once a day at most and back
 * to the old type every 3 days at most (the confirmations say so).
 *
 * Secret Scroll of Wisdom (item503): learns every jutsu of one element that the
 * character does not have yet (no token-upgrade or event jutsu).
 */
class EmblemService
{
    public const TYPE_OLD = 1;
    public const TYPE_NEW = 2;
    public const LEVEL_UP_MAX = 80;
    public const XP_BONUS_TIMES = 30;
    public const TO_NEW_DAYS = 1;
    public const TO_OLD_DAYS = 3;
    public const SCROLL = 503;
    /** EmblemUserSkillSet WIND_SKILL ... WATER_SKILL */
    public const SCROLL_SKILLS = [
        'wind' => [13, 16, 6, 17, 29, 30, 45, 46, 52, 39, 69, 67, 74, 82, 85, 92, 97, 140, 102, 161, 146, 123, 112, 118, 151, 156, 203, 171, 285, 126, 166, 178, 287, 215, 319, 314, 329, 324, 625],
        'fire' => [10, 20, 28, 11, 19, 18, 21, 47, 53, 36, 70, 65, 75, 79, 86, 93, 98, 141, 103, 162, 147, 130, 113, 117, 152, 157, 204, 172, 234, 127, 167, 179, 236, 216, 320, 315, 325, 330, 629],
        'lightning' => [1, 38, 14, 26, 5, 15, 27, 49, 54, 35, 71, 66, 76, 83, 87, 94, 100, 142, 104, 163, 148, 135, 114, 119, 153, 158, 205, 173, 302, 125, 168, 180, 304, 316, 217, 321, 331, 326, 633],
        'earth' => [12, 34, 7, 31, 32, 44, 48, 50, 55, 59, 72, 63, 77, 80, 88, 95, 99, 143, 105, 164, 149, 120, 115, 132, 154, 159, 206, 174, 251, 128, 169, 181, 253, 218, 322, 327, 317, 332, 637],
        'water' => [9, 24, 22, 33, 23, 58, 25, 40, 51, 56, 60, 73, 64, 78, 84, 81, 89, 96, 110, 101, 144, 111, 106, 165, 150, 196, 133, 116, 197, 121, 155, 160, 207, 198, 175, 268, 129, 199, 170, 182, 200, 270, 323, 318, 219, 371, 328, 333, 372, 641],
    ];

    /** CharacterDAO.claimLevelUp(key, "claim", hash("claim")) -> xp_reward (old emblem) */
    public function claimLevelUp(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $this->emblemUser($ctx);
        if ($ctx->arg(1) !== 'claim' || !$ctx->signed('claim', (string) $ctx->arg(2))) {
            throw new GameError('Invalid request.');
        }
        if (self::type($user) !== self::TYPE_OLD) {
            throw new GameError('The daily level-up belongs to the old emblem.');
        }
        $xp = GameDb::transaction(function () use ($c) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            if (!self::canLevelUp($c)) {
                throw new GameError('Come back tomorrow.');
            }
            State::put($c->id, 'emblem.level_up', self::today());
            $need = Leveling::xpForLevel((int) $c->level + 1) - (int) $c->xp;
            $added = Leveling::addXp($c, $need);
            Ledger::record($c, 'emblem.level_up', 0, 0, ['xp' . $added]);

            return $added;
        });

        return ['status' => 1, 'xp_reward' => $xp];
    }

    /** CharacterDAO.upgradeEmblemType(key) -> days_left (0 when switched) */
    public function upgradeEmblemType(Context $ctx): array
    {
        return $this->switchType($ctx, self::TYPE_NEW, self::TO_NEW_DAYS);
    }

    /** CharacterDAO.downgradeEmblemType(key) -> days_left (0 when switched) */
    public function downgradeEmblemType(Context $ctx): array
    {
        return $this->switchType($ctx, self::TYPE_OLD, self::TO_OLD_DAYS);
    }

    /** CharacterDAO.claimEmblemType2XpBonus(key) — new emblem: 30 boosted missions today. */
    public function claimEmblemType2XpBonus(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $this->emblemUser($ctx);
        if (self::type($user) !== self::TYPE_NEW) {
            throw new GameError('The XP bonus belongs to the new emblem.');
        }
        GameDb::transaction(function () use ($c) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $b = self::bonus($c);
            if ($b['claimed']) {
                throw new GameError('Come back tomorrow.');
            }
            State::put($c->id, 'emblem.xp_bonus', ['date' => self::today(), 'times' => self::XP_BONUS_TIMES]);
        });

        return ['status' => 1, 'emblem_xp_bonus_times' => self::XP_BONUS_TIMES];
    }

    /** CharacterDAO.learnFullSkillSet(key, "item503", element, hash("item503")) -> learn_skill_id: [ids] */
    public function learnFullSkillSet(Context $ctx): array
    {
        $c = $ctx->character();
        $element = $ctx->str(2, 12);
        if ($ctx->arg(1) !== 'item' . self::SCROLL || !$ctx->signed('item' . self::SCROLL, (string) $ctx->arg(3))) {
            throw new GameError('Invalid request.');
        }
        $list = self::SCROLL_SKILLS[$element] ?? throw new GameError('You can not learn from this element.');
        $premium = $ctx->user()->isPremium();

        $learned = GameDb::transaction(function () use ($c, $element, $list, $premium) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $inv = $c->inventory();
            if (!$inv->has('essence', self::SCROLL)) {
                throw new GameError('You have no Secret Scroll of Wisdom.');
            }
            AcademyService::checkElementLimit($c, $inv, $element, $premium);
            $owned = array_keys($inv->all()['skill'] ?? []);
            $groupsOwned = [];
            foreach ($owned as $id) {
                $g = (int) (GameData::skill('skill' . $id)['upgrade_group'] ?? 0);
                if ($g > 0) {
                    $groupsOwned[$g] = true;
                }
            }
            $new = [];
            foreach ($list as $id) {
                $skill = GameData::skill('skill' . $id);
                if (!$skill || in_array($id, $owned, true)) {
                    continue;
                }
                $g = (int) ($skill['upgrade_group'] ?? 0);
                if ($g > 0 && isset($groupsOwned[$g])) {
                    continue;   // an upgraded form is already learned
                }
                $new[] = $id;
            }
            if (!$new) {
                throw new GameError('You have learnt all skills from this element.');
            }
            $inv->remove('essence', self::SCROLL);
            foreach ($new as $id) {
                $inv->add('skill', $id);
            }
            Ledger::record($c, 'emblem.scroll.' . $element, 0, 0, array_map(fn ($id) => 'skill' . $id, $new));

            return $new;
        });

        return ['status' => 1, 'learn_skill_id' => $learned];
    }

    // ---------------------------------------------------------------------

    public static function type(User $user): int
    {
        return (int) State::userGet($user->id, 'emblem.type', self::TYPE_OLD);
    }

    /** CharacterDAO.getExtraData flags. */
    public static function extraData(Character $c, User $user): array
    {
        $emblem = $user->isPremium();
        $b = self::bonus($c);

        return [
            'emblem_type' => self::type($user),
            'emblem_xp_bonus_times' => $emblem ? $b['times'] : 0,
            'emblem_xp_bonus_claim' => $emblem && self::type($user) === self::TYPE_NEW && !$b['claimed'],
            'emblem_type_upgrade_display' => false,
            'premium_claim_level' => $emblem && self::type($user) === self::TYPE_OLD && self::canLevelUp($c),
        ];
    }

    /** New emblem bonus left for a mission now (MissionRewards allows it). */
    public static function xpBonusActive(Character $c): bool
    {
        return $c->user->isPremium() && self::type($c->user) === self::TYPE_NEW && self::bonus($c)['times'] > 0;
    }

    /** One boosted mission used; true when the client should count one down (reduce_xp_bonus_time). */
    public static function useXpBonus(Character $c): bool
    {
        if (!self::xpBonusActive($c)) {
            return false;
        }
        $b = self::bonus($c);
        State::put($c->id, 'emblem.xp_bonus', ['date' => self::today(), 'times' => $b['times'] - 1]);

        return true;
    }

    /** @return array{claimed: bool, times: int} for today */
    private static function bonus(Character $c): array
    {
        $s = (array) State::get($c->id, 'emblem.xp_bonus', []);
        $today = ($s['date'] ?? null) === self::today();

        return ['claimed' => $today, 'times' => $today ? (int) $s['times'] : 0];
    }

    private static function canLevelUp(Character $c): bool
    {
        return State::get($c->id, 'emblem.level_up') !== self::today()
            && (int) $c->level < min(self::LEVEL_UP_MAX, $c->levelCap());
    }

    private function switchType(Context $ctx, int $to, int $everyDays): array
    {
        $ctx->character();
        $user = $this->emblemUser($ctx);
        if (self::type($user) === $to) {
            throw new GameError('Your emblem already uses this system.');
        }
        $last = State::userGet($user->id, 'emblem.type_changed');
        if ($last) {
            $since = CarbonImmutable::parse($last)->diffInDays(CarbonImmutable::parse(self::today()));
            if ($since < $everyDays) {
                return ['status' => 1, 'days_left' => (int) ($everyDays - $since)];
            }
        }
        State::userPut($user->id, 'emblem.type', $to);
        State::userPut($user->id, 'emblem.type_changed', self::today());

        return ['status' => 1, 'days_left' => 0];
    }

    private function emblemUser(Context $ctx): User
    {
        $user = $ctx->user();
        if (!$user->isPremium()) {
            throw new GameError('This gift is for Ninja Emblem members.');
        }

        return $user;
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }
}
