<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\FathersDay2015;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * FathersDay2015.* — Odin's Trial (Popup_FatherDay_Event_2015_Menu): Shrine Keys (free every
 * day, more for tokens), the key battle (startBattle: server-only, called by the patched
 * panel; the win comes back through ItemDAO.getBossReward and EventBattles), Holy Light for
 * tokens, the Event Shop and the Ultimate Reward. Settings: config events.play.fathersday2015.
 */
class FathersDay2015Service
{
    private const FREE_KEYS = 'fathersday2015.free_keys';   // date of the last free keys

    /** FathersDay2015.getBattleStatus(key) -> result.is_free (Odin's Armor: 1 free, 0 for tokens), z9f; today's free keys */
    public function getBattleStatus(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(FathersDay2015::EVENT);
        $cfg = FathersDay2015::cfg();
        $premium = $ctx->user()->isPremium();
        $out = ['status' => 1, 'result' => ['is_free' => $premium ? 1 : 0], 'z9f' => ''];

        $today = now(config('genjutsu.game_timezone'))->toDateString();
        $free = (int) ((array) $cfg['free_keys'])[$premium ? 1 : 0];
        $given = GameDb::transaction(function () use ($c, $today, $free, $cfg) {
            $first = false;
            State::update($c->id, self::FREE_KEYS, function ($last) use ($today, &$first) {
                $first = $last !== $today;

                return $today;
            });

            return $first && $free > 0 ? Rewards::grant($c, [$cfg['key'] . '_' . $free], 'fathersday2015.free_keys') : null;
        });
        if ($given) {
            $out['update_inventory'] = Rewards::updateBlock($c, $given);   // "Get Reward": today's keys
        }

        return $out;
    }

    /** FathersDay2015.startBattle(key) — server-only: one Shrine Key for a battle against Odin, Huginn and Muninn. */
    public function startBattle(Context $ctx): array
    {
        $c = $ctx->character();
        $level = (int) (EventBattles::occurrence(FathersDay2015::EVENT)['params']['level'] ?? 1);
        $cfg = FathersDay2015::cfg();
        if ((int) $c->level < $level) {
            throw new GameError("Odin's Trial is for ninjas of level $level and above.");
        }
        [$cat, $num] = Inventory::parse((string) $cfg['key']);
        GameDb::transaction(function () use ($c, $cat, $num) {
            if (!$c->inventory()->has($cat, $num)) {
                throw new GameError('You need a Shrine Key to battle.');
            }
            $c->inventory()->remove($cat, $num);
        });
        BattleGuard::start($c, 'event', FathersDay2015::EVENT . ':0');

        return ['status' => 1];
    }

    /** FathersDay2015.buyShrineKey(key, amount 1-10, hash(amount)) */
    public function buyShrineKey(Context $ctx): array
    {
        $cfg = FathersDay2015::cfg();

        return $this->buy($ctx, (string) $cfg['key'], (int) $cfg['key_price'], (int) $cfg['key_max'], 'fathersday2015.keys');
    }

    /** FathersDay2015.buyMotherMaterial(key, amount, hash(amount)): Holy Light, up to 25 held */
    public function buyMotherMaterial(Context $ctx): array
    {
        $cfg = FathersDay2015::cfg();
        [$cat, $num] = Inventory::parse((string) $cfg['light']);
        $room = (int) $cfg['light_max'] - $ctx->character()->inventory()->count($cat, $num);

        return $this->buy($ctx, (string) $cfg['light'], (int) $cfg['light_price'], $room, 'fathersday2015.light');
    }

    /** FathersDay2015.claimPackage(key, 1-3): the Event Shop */
    public function claimPackage(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->int(1, 1, 3);
        EventBattles::occurrence(FathersDay2015::EVENT);
        $cfg = FathersDay2015::cfg();
        [$reward, $tokens, $gold] = $cfg['shop'][$type] ?? throw new GameError('Unknown package.');
        if (str_contains($reward, '|')) {
            $reward = explode('|', $reward)[(int) $c->gender === 1 ? 1 : 0];
        }
        if ($type === (int) ($cfg['emblem_free'] ?? 0) && $ctx->user()->isPremium()) {
            $tokens = 0;
            $gold = 0;
        }
        [$cat, $num] = Inventory::parse($reward) ?? throw new GameError('Unknown package.');
        if ($cat === 'skill' && (int) (\App\Game\Support\GameData::skill($reward)['level'] ?? 1) > (int) $c->level) {
            throw new GameError('Your level is too low for this jutsu.');
        }
        $granted = GameDb::transaction(function () use ($c, $cat, $num, $reward, $tokens, $gold, $type) {
            if ($c->inventory()->has($cat, $num)) {
                throw new GameError('You already have it.');
            }
            Wallet::spend($c, (int) $gold, (int) $tokens, 'fathersday2015.shop' . $type);

            return Rewards::grant($c, [$reward], 'fathersday2015.shop' . $type);
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted)];
    }

    /** FathersDay2015.claimSecretReward(key): Little Sleipnir for 25 Holy Light + 25 Holy Thunder */
    public function claimSecretReward(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(FathersDay2015::EVENT);
        [$pet, $needs] = FathersDay2015::cfg()['ultimate'];
        PetService::checkSlots($c);
        $granted = GameDb::transaction(function () use ($c, $pet, $needs) {
            if (\App\Models\CharacterPet::where('character_id', $c->id)->where('pet_id', (int) substr($pet, 3))->exists()) {
                throw new GameError('You already have Little Sleipnir.');
            }
            $inv = $c->inventory();
            foreach ($needs as $item => $n) {
                [$cat, $num] = Inventory::parse($item);
                if (!$inv->has($cat, $num, (int) $n)) {
                    throw new GameError('Collect 25 Holy Light and 25 Holy Thunder first.');
                }
            }
            foreach ($needs as $item => $n) {
                [$cat, $num] = Inventory::parse($item);
                $inv->remove($cat, $num, (int) $n);
            }

            return Rewards::grant($c, [$pet], 'fathersday2015.ultimate');
        });
        $block = Rewards::updateBlock($c, $granted);
        $block['remove_item_id'] = array_map(fn ($item, $n) => $item . '_' . $n, array_keys($needs), $needs);

        return ['status' => 1, 'update_inventory' => $block];
    }

    // ---------------------------------------------------------------------

    private function buy(Context $ctx, string $item, int $price, int $max, string $reason): array
    {
        $c = $ctx->character();
        $n = $ctx->int(1, 1, 100);
        if (!$ctx->signed((string) $n, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        EventBattles::occurrence(FathersDay2015::EVENT);
        if ($n > $max) {
            throw new GameError($max > 0 ? "You can buy up to $max." : 'You have enough already.');
        }
        $granted = GameDb::transaction(function () use ($c, $item, $price, $n, $reason) {
            Wallet::spend($c, 0, $price * $n, $reason);

            return Rewards::grant($c, [$n > 1 ? "{$item}_{$n}" : $item], $reason);
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted)];
    }
}
