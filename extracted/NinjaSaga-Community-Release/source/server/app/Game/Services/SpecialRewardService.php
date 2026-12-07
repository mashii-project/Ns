<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;
use App\Support\EmblemTrial;

/**
 * Newbie level-up gifts (levels 2-8, ConfirmationDoc.lvupreward_Obj), the Ninja Emblem daily
 * gifts (tokens + a skill scroll, EmblemUserDailyLoginGift) and the free Emblem trial.
 */
class SpecialRewardService
{
    /** level => reward, as the client shows it. Level 8: 50 tokens once per account, else 2000 gold. */
    public const LEVEL_UP = [
        2 => 'gold500', 3 => 'skill3', 4 => 'wpn3', 5 => 'skill306', 6 => 'gold2500', 7 => ['set7', 'set5'], 8 => 'token50',
    ];
    public const LEVEL_8_GOLD = 2000;
    public const EMBLEM_DAILY_TOKENS = 10;
    public const EMBLEM_DAILY_SCROLL = 503;   // item503, an essence

    /** SpecialReward.getLvUpReward(key) -> result {haslvupreward, lvuprewardtype, lvuptokenclaimed} */
    public function getLvUpReward(Context $ctx): array
    {
        $c = $ctx->character();
        $next = self::nextLevelGift($c);

        return ['status' => 1, 'result' => [
            'haslvupreward' => $next !== null,
            'lvuprewardtype' => $next ?? 0,
            'lvuptokenclaimed' => (bool) State::userGet($c->user_id, 'lvup.tokens', false),
        ]];
    }

    /** SpecialReward.claimLvUpReward(key) — the client adds the reward to its own display. */
    public function claimLvUpReward(Context $ctx): array
    {
        $c = $ctx->character();
        GameDb::transaction(function () use ($c) {
            $level = self::nextLevelGift($c) ?? throw new GameError('There is no level-up gift to claim.');
            $claimed = (array) State::get($c->id, 'lvup.claimed', []);
            $claimed[] = $level;
            State::put($c->id, 'lvup.claimed', array_values(array_unique($claimed)));

            $reward = self::LEVEL_UP[$level];
            if (is_array($reward)) {
                $reward = $reward[(int) $c->gender === 0 ? 0 : 1];
            }
            if ($reward === 'token50') {
                if (State::userGet($c->user_id, 'lvup.tokens', false)) {
                    Wallet::addGold($c, self::LEVEL_8_GOLD, 'lvup.' . $level);

                    return;
                }
                State::userPut($c->user_id, 'lvup.tokens', true);
                Wallet::addTokens($c->user_id, 50, 'lvup.' . $level);

                return;
            }
            if (str_starts_with($reward, 'gold')) {
                Wallet::addGold($c, (int) substr($reward, 4), 'lvup.' . $level);

                return;
            }
            [$cat, $num] = Inventory::parse($reward) ?? throw new GameError('Unknown reward.');
            if (!$c->inventory()->has($cat, $num) || $cat === 'weapon') {
                $c->inventory()->add($cat, $num);
            }
            Ledger::record($c, 'lvup.' . $level, 0, 0, [$reward]);
        });

        return ['status' => 1];
    }

    /**
     * SpecialReward.claimTrialEmblem(key, 1, hash("1")) — the free Ninja Emblem trial from the game's
     * trial popup (TrialEmblemPanel.getEmblem); the client then reloads the game (refreshNS).
     */
    public function claimTrialEmblem(Context $ctx): array
    {
        if ((string) $ctx->arg(1) !== '1' || !$ctx->signed('1', (string) $ctx->arg(2))) {
            throw new GameError('Invalid request.');
        }
        EmblemTrial::claim($ctx->user());
        \App\Support\FreeTokens::welcome($ctx->user());   // the welcome Free Tokens come with it (once per account)

        return ['status' => 1];
    }

    /** SpecialReward.premiumDailyToken(key) — emblem accounts, once per game day per account. */
    public function premiumDailyToken(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $this->boughtEmblemUser($ctx);
        GameDb::transaction(function () use ($c, $user) {
            if (State::userGet($user->id, 'emblem.daily_token') === self::today()) {
                throw new GameError('You already collected today\'s emblem tokens.');
            }
            State::userPut($user->id, 'emblem.daily_token', self::today());
            Wallet::addTokens($user->id, self::EMBLEM_DAILY_TOKENS, 'emblem.daily');
        });

        return ['status' => 1];
    }

    /** SpecialReward.premiumClaimSkillSet(key) — one Secret Scroll of Wisdom (item503) per emblem account ("One Time Reward"). */
    public function premiumClaimSkillSet(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $this->boughtEmblemUser($ctx);
        GameDb::transaction(function () use ($c, $user) {
            if (State::userGet($user->id, 'emblem.scroll_claimed')) {
                throw new GameError('This account already received its Secret Scroll of Wisdom.');
            }
            State::userPut($user->id, 'emblem.scroll_claimed', self::today());
            $c->inventory()->add('essence', self::EMBLEM_DAILY_SCROLL);
            Ledger::record($c, 'emblem.daily_scroll', 0, 0, ['item' . self::EMBLEM_DAILY_SCROLL]);
        });

        return ['status' => 1];
    }

    /** Flags of CharacterDAO.getExtraData (the free trial has no daily tokens and no scroll). */
    public static function extraData(Character $c, User $user): array
    {
        $emblem = $user->isPremium() && !EmblemTrial::running($user);

        return [
            'premium_daily_token' => $emblem && State::userGet($user->id, 'emblem.daily_token') !== self::today(),
            'premium_claim_skill_set' => $emblem && !State::userGet($user->id, 'emblem.scroll_claimed'),
        ];
    }

    // ---------------------------------------------------------------------

    /** Lowest unclaimed gift level the character has reached (2-8), or null. */
    private static function nextLevelGift(Character $c): ?int
    {
        $claimed = (array) State::get($c->id, 'lvup.claimed', []);
        for ($lv = 2; $lv <= min(8, (int) $c->level); $lv++) {
            if (!in_array($lv, $claimed, true)) {
                return $lv;
            }
        }

        return null;
    }

    /** The Emblem's gifts of currency and jutsu: for the bought Emblem, not the free trial. */
    private function boughtEmblemUser(Context $ctx): User
    {
        $user = $ctx->user();
        if (!$user->isPremium()) {
            throw new GameError('This gift is for Ninja Emblem members.');
        }
        if (EmblemTrial::running($user)) {
            throw new GameError('This gift comes with the Ninja Emblem from the Store, not with the free trial.');
        }

        return $user;
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }
}
