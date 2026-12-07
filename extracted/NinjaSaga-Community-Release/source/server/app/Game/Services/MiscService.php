<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;

/** Small calls without a panel of their own. */
class MiscService
{
    public const FRIENDSHIP_BOX_GROUP = 11;

    /** CharacterService.reviveBattleCharacter(key) — tokens bring the fallen player back (30% HP) in a running battle. */
    public function reviveBattleCharacter(Context $ctx): array
    {
        $c = $ctx->character();
        if (!BattleGuard::peek($c)) {
            throw new GameError('You are not in a battle.');
        }
        Wallet::spend($c, 0, (int) config('game.revive_tokens'), 'battle.revive');
        $tokens = Wallet::tokens((int) $c->user_id);

        // The battle does not update the token display itself.
        return ['status' => 1, 'update_inventory' => ['token' => $tokens, 'total_token' => $tokens]];
    }

    /** CharacterService.useFriendshipBox(key, itemId, hash(itemId)) — opens a friendship box (essence, group 11). */
    public function useFriendshipBox(Context $ctx): array
    {
        $c = $ctx->character();
        $itemId = $ctx->str(1, 20, '/^item\d+$/');
        if (!$ctx->signed($itemId, (string) $ctx->arg(2))) {
            throw new GameError('Invalid request.');
        }
        $item = GameData::item($itemId);
        if (!$item || (int) $item['group_id'] !== self::FRIENDSHIP_BOX_GROUP) {
            throw new GameError('This item is not a box.');
        }
        $reward = self::pick((array) config('game.friendship_box'));
        $granted = GameDb::transaction(function () use ($c, $itemId, $reward) {
            $c->inventory()->remove('essence', (int) substr($itemId, 4));
            Ledger::record($c, 'box.' . $itemId, 0, 0, [$itemId . '_-1']);

            return Rewards::grant($c, [$reward], 'box.' . $itemId);
        });

        return ['status' => 1, 'reward' => $reward, 'update_inventory' => Rewards::updateBlock($c->fresh(), $granted)];
    }

    /**
     * CharacterService.getNewsfeedReward(key, charId, gold) — paid for a Facebook wall post
     * in the original. There is no wall post here, so nothing is paid.
     */
    public function getNewsfeedReward(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1];
    }

    /** CharacterService.checkFacebookFan(key, lang) -> result.is_fan (everyone counts as a fan). */
    public function checkFacebookFan(Context $ctx): array
    {
        $ctx->character();

        return ['status' => 1, 'result' => ['is_fan' => true]];
    }

    /** One entry of [[reward, weight], ...]. */
    public static function pick(array $table): string
    {
        $total = array_sum(array_column($table, 1));
        $roll = random_int(1, max(1, $total));
        foreach ($table as [$reward, $weight]) {
            if (($roll -= $weight) <= 0) {
                return (string) $reward;
            }
        }

        return (string) $table[0][0];
    }
}
