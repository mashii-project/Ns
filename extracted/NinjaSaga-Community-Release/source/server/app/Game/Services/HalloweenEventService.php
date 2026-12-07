<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\EventEnergy;
use App\Game\Events\EventSeeder;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;

/**
 * HalloweenEvent2016.* — the Halloween battle panel (Halloween_battle_2016). Battle
 * Hearts limit the battles; a win gives Silver Pumpkin Treats (ItemDAO.getBossReward,
 * EventBattles) that the Material House turns into the Halloween prizes.
 */
class HalloweenEventService
{
    private const EVENT = 'halloween2016';

    /** HalloweenEvent2016.getBattleStatus(key) -> result {remain_heart, heart_refill_remain}, reward_list per slot */
    public function getBattleStatus(Context $ctx): array
    {
        $c = $ctx->character();
        $occ = EventBattles::occurrence(self::EVENT);
        $cfg = EventSeeder::play(self::EVENT);
        $e = EventEnergy::status($c, $ctx->user(), self::EVENT, $cfg, EventBattles::occurrenceId($occ));

        return [
            'status' => 1,
            'result' => ['remain_heart' => $e['n'], 'heart_refill_remain' => $e['refill']],
            'reward_list' => array_map(fn ($slot) => (string) $slot['reward'], $cfg['slots']),   // "item1027_2" as the panel's own list
            'z9f' => '',
        ];
    }

    /** HalloweenEvent2016.buyBattleHeart(key, 3, hash) — hearts back to full for tokens. */
    public function buyBattleHeart(Context $ctx): array
    {
        $c = $ctx->character();
        $set = (string) $ctx->arg(1, '');
        if (!$ctx->signed($set, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $occ = EventBattles::occurrence(self::EVENT);
        $cfg = EventSeeder::play(self::EVENT);
        $occId = EventBattles::occurrenceId($occ);
        $e = EventEnergy::status($c, $ctx->user(), self::EVENT, $cfg, $occId);
        if ($e['n'] >= $e['max']) {
            throw new GameError('Your Battle Hearts are already full.');
        }
        Wallet::spend($c, 0, (int) $cfg['heart_set_tokens'], 'event.' . self::EVENT . '.hearts');
        EventEnergy::fill($c, $ctx->user(), self::EVENT, $cfg, $occId);

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, ['add_item_id' => [], 'pets' => [], 'xp' => 0])];
    }

    /** HalloweenEvent2016.startBattle(key, "enemy534", hash) — one heart; the battle follows. */
    public function startBattle(Context $ctx): array
    {
        $c = $ctx->character();
        $enemies = $ctx->str(1, 60);
        if (!$ctx->signed($enemies, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        $slot = EventBattles::slotFor(self::EVENT, $enemies);
        EventBattles::start($c, $ctx->user(), self::EVENT, $slot);

        return ['status' => 1, 'z9f' => ''];
    }
}
