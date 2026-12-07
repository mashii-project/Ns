<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\Gauntlet;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\User;

/**
 * GodSnap.* — the Six-Element Gauntlet panel (Popup_Gauntlet_menu): the Gauntlet, the
 * Unstoppable Rage kinjutsu, implanting the six stones, the six Aspect jutsu and God's
 * Snap. Free accounts train the jutsu (Academy training slot); Ninja Emblem learns at once.
 */
class GodSnapService
{
    /** GodSnap.buyPackage(key, 1) — the Gauntlet for tokens. */
    public function buyPackage(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(Gauntlet::EVENT);
        $cfg = Gauntlet::cfg();
        if ($c->inventory()->hasClientId($cfg['weapon'])) {
            throw new GameError('You already have the Six-Element Gauntlet.');
        }
        $granted = GameDb::transaction(function () use ($c, $ctx, $cfg) {
            Wallet::spend($c, 0, (int) $cfg['weapon_price'][$ctx->user()->isPremium() ? 1 : 0], 'event.gauntlet.weapon');

            return Rewards::grant($c, [$cfg['weapon']], 'event.gauntlet.weapon');
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted), 'stateInv' => Gauntlet::stateInv($c)];
    }

    /** GodSnap.buySkillPackage(key, 1) — Kinjutsu: Unstoppable Rage. */
    public function buySkillPackage(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(Gauntlet::EVENT);
        $cfg = Gauntlet::cfg();

        return $this->learn($c, $ctx->user(), (string) $cfg['rage'], (int) $cfg['rage_price'][$ctx->user()->isPremium() ? 1 : 0], 0, [], 'event.gauntlet.rage');
    }

    /** GodSnap.upgradeWeapon(key, slot 1-6) — implant a stone (stones + gold). */
    public function upgradeWeapon(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(Gauntlet::EVENT);
        $slot = $ctx->int(1, 1, 6);
        $cfg = Gauntlet::cfg();
        [$stone, $need, $gold] = $cfg['gems'][$slot];
        if (!$c->inventory()->hasClientId($cfg['weapon'])) {
            throw new GameError('Get the Six-Element Gauntlet first.');
        }
        $removed = GameDb::transaction(function () use ($c, $slot, $stone, $need, $gold) {
            if (Gauntlet::gems($c)[$slot - 1] === 1) {
                throw new GameError('This stone is already implanted.');
            }
            $removed = $this->take($c, [$stone => (int) $need]);
            Wallet::spend($c, (int) $gold, 0, 'event.gauntlet.implant.' . $slot);
            Gauntlet::setGem($c, $slot);

            return $removed;
        });
        $block = Rewards::updateBlock($c, ['add_item_id' => [], 'pets' => [], 'xp' => 0]);
        $block['remove_item_id'] = $removed;

        return ['status' => 1, 'update_inventory' => $block, 'stateInv' => Gauntlet::stateInv($c)];
    }

    /** GodSnap.learnSlotSkill(key, slot 1-6) — the Aspect jutsu of an implanted stone. */
    public function learnSlotSkill(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(Gauntlet::EVENT);
        $slot = $ctx->int(1, 1, 6);
        $cfg = Gauntlet::cfg();
        [$skill, $need, $price] = $cfg['aspects'][$slot];
        if (!$c->inventory()->hasClientId($cfg['weapon']) || Gauntlet::gems($c)[$slot - 1] !== 1) {
            throw new GameError('Implant this stone in the Gauntlet first.');
        }

        return $this->learn($c, $ctx->user(), (string) $skill, (int) $price[$ctx->user()->isPremium() ? 1 : 0], 0,
            [$cfg['gems'][$slot][0] => (int) $need], 'event.gauntlet.aspect.' . $slot);
    }

    /** GodSnap.unlockPower(key, 1) — Kinjutsu: God's Snap (every stone and Aspect first). */
    public function unlockPower(Context $ctx): array
    {
        $c = $ctx->character();
        EventBattles::occurrence(Gauntlet::EVENT);
        $cfg = Gauntlet::cfg();
        $inv = $c->inventory();
        if (!$inv->hasClientId($cfg['weapon']) || in_array(0, Gauntlet::gems($c), true)) {
            throw new GameError('Implant all six stones first.');
        }
        foreach ($cfg['aspects'] as [$skill]) {
            if (!$inv->hasClientId($skill)) {
                throw new GameError('Learn all six Aspect jutsu first.');
            }
        }
        $stones = array_fill_keys(array_column($cfg['gems'], 0), (int) $cfg['snap_stones']);

        return $this->learn($c, $ctx->user(), (string) $cfg['snap'], (int) $cfg['snap_price'][$ctx->user()->isPremium() ? 1 : 0],
            (int) $cfg['snap_gold'], $stones, 'event.gauntlet.snap');
    }

    /** GodSnap.updateGodSnap(key, "", true = God's Snap / false = Unstoppable Rage) — used in battle. */
    public function updateGodSnap(Context $ctx): array
    {
        $c = $ctx->character();
        $snap = $ctx->arg(2) === true || $ctx->arg(2) === 1 || $ctx->arg(2) === 'true';
        $cfg = Gauntlet::cfg();
        if (!$c->inventory()->hasClientId($snap ? $cfg['snap'] : $cfg['rage'])) {
            return ['status' => 1, 'result' => Gauntlet::cooldowns($c)];
        }

        return ['status' => 1, 'result' => Gauntlet::use($c, $snap ? 'snap' : 'rage')];
    }

    // ---------------------------------------------------------------------

    /**
     * Pay and learn: Ninja Emblem gets the jutsu now, free accounts train it in the Academy
     * slot for the jutsu's train_time (result.train.remaining_time).
     */
    private function learn(Character $c, User $user, string $skill, int $tokens, int $gold, array $stones, string $reason): array
    {
        $num = (int) substr($skill, 5);
        $hours = (int) (GameData::skill($skill)['train_time'] ?? 0);
        $instant = $user->isPremium() || $hours <= 0;
        [$granted, $removed] = GameDb::transaction(function () use ($c, $skill, $num, $tokens, $gold, $stones, $reason, $instant, $hours) {
            if ($c->inventory()->has('skill', $num)) {
                throw new GameError('You already know this jutsu.');
            }
            if (State::get($c->id, AcademyService::TRAINING_KEY)) {
                throw new GameError('You are already training a jutsu.');
            }
            Wallet::spend($c, $gold, $tokens, $reason);
            $removed = $this->take($c, $stones);
            if ($instant) {
                return [Rewards::grant($c, [$skill], $reason), $removed];
            }
            State::put($c->id, AcademyService::TRAINING_KEY, ['id' => $skill, 'end' => time() + $hours * 3600]);

            return [['add_item_id' => [], 'pets' => [], 'xp' => 0], $removed];
        });
        $block = Rewards::updateBlock($c, $granted);
        if ($removed) {
            $block['remove_item_id'] = $removed;
        }

        return ['status' => 1, 'update_inventory' => $block, 'result' => ['train' => ['remaining_time' => $instant ? 0 : $hours * 3600]]];
    }

    /** Take stones: ['item1144' => 220] -> remove_item_id entries. */
    private function take(Character $c, array $stones): array
    {
        $inv = $c->inventory();
        $removed = [];
        foreach ($stones as $item => $n) {
            [$cat, $num] = Inventory::parse((string) $item);
            if (!$inv->has($cat, $num, (int) $n)) {
                throw new GameError('You do not have enough stone fragments.');
            }
        }
        foreach ($stones as $item => $n) {
            [$cat, $num] = Inventory::parse((string) $item);
            $inv->remove($cat, $num, (int) $n);
            $removed[] = $item . '_' . (int) $n;
        }

        return $removed;
    }
}
