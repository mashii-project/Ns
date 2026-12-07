<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Item shop (ShopPanel) and PvP shop. Prices come from the client data: items
 * with a token price ("crystal") cost tokens, the rest cost gold. Selling pays
 * half the gold price, or 10 gold per token of a token item.
 */
class ShopService
{
    public const MAX_PER_BUY = 10;   // ShopPanel.MAX_ITEM_BUY
    public const STACKABLE = ['item', 'essence', 'material', 'currency'];

    /** Inventory space per tab, free / emblem, before upgrades (Data.INV_SPACE_*). */
    private const SPACE = [
        'weapon' => [200, 300, 10], 'set' => [200, 300, 10], 'back' => [200, 300, 10], 'accessory' => [200, 300, 10],
        'essence' => [200, 300, 10], 'material' => [200, 400, 10], 'item' => [40, 80, 5],
    ];
    private const SPACE_KEY = ['weapon' => 'weapon', 'set' => 'body_set', 'back' => 'back', 'accessory' => 'accessory', 'essence' => 'essence', 'material' => 'material', 'item' => 'item'];

    /** Upgrades the client lets you buy per tab, free / emblem (Data.INV_SPACE_*_MAXNUM). */
    public const UPGRADE_MAX = [
        'weapon' => [10, 30], 'body_set' => [10, 30], 'back' => [10, 30], 'accessory' => [10, 30],
        'essence' => [10, 30], 'material' => [10, 20], 'item' => [12, 24], 'pet' => [10, 35],
    ];
    public const UPGRADE_TOKENS = [100, 75];   // per upgrade, free / emblem (MapMenu.buyInvAmount)

    /** Token Buy Gold packages: [tokens, gold incl. bonus] (TokenBuyGold.packageItem). */
    public const CRYSTAL_TO_GOLD = 20;   // Ninja Association exchange

    public const GOLD_PACKAGES = [1 => [50, 3000], 2 => [250, 17000], 3 => [1000, 70000], 4 => [5000, 370000]];

    /** CharacterDAO.buyItem(key, itemId, amount) */
    public function buyItem(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20);
        $amount = $ctx->int(2, 1, self::MAX_PER_BUY);
        [$category, $num, $data] = self::lookup($c, $id);
        if (empty($data['vendor'])) {
            throw new GameError('This item is not sold in the shop.');
        }
        $this->checkBuyable($c, $category, $num, $data, $amount);

        $tokenPrice = (int) ($data['crystal'] ?? 0);
        $gold = $tokenPrice > 0 ? 0 : (int) $data['gold'] * $amount;
        $tokens = $tokenPrice * $amount;

        GameDb::transaction(function () use ($c, $category, $num, $amount, $gold, $tokens, $id, $data) {
            Wallet::spend($c, $gold, $tokens, 'shop.' . $id);
            $c->inventory()->add($category, $num, $amount, self::expiry($data));
        });

        return ['status' => 1];
    }

    /** CharacterDAO.buyItemWithPvpPoint(key, itemId, amount) — PvP shop, paid with PvP points. */
    public function buyItemWithPvpPoint(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20);
        $amount = $ctx->int(2, 1, self::MAX_PER_BUY);
        [$category, $num, $data] = self::lookup($c, $id);
        $price = (int) ($data['pvp_point'] ?? 0) * $amount;
        if ($price <= 0) {
            throw new GameError('This item is not sold for PvP points.');
        }
        $this->checkBuyable($c, $category, $num, $data, $amount);

        GameDb::transaction(function () use ($c, $category, $num, $amount, $price, $id, $data) {
            $ok = GameDb::table('characters')->where('id', $c->id)->where('pvp_point', '>=', $price)->decrement('pvp_point', $price);
            if ($ok !== 1) {
                throw new GameError('Not enough PvP points.');
            }
            $c->inventory()->add($category, $num, $amount, self::expiry($data));
            Ledger::record($c, 'pvpshop.' . $id, 0, 0, [$id . '_' . $amount, 'pvp_point_-' . $price]);
        });

        return ['status' => 1];
    }

    /** CharacterDAO.buyItemWithPrestige(key, itemId, amount) — clan shop, paid with clan prestige. */
    public function buyItemWithPrestige(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20);
        $amount = $ctx->int(2, 1, self::MAX_PER_BUY);
        [$category, $num, $data] = self::lookup($c, $id);
        $price = (int) ($data['prestige'] ?? 0) * $amount;
        if ($price <= 0) {
            throw new GameError('This item is not sold for prestige.');
        }
        $this->checkBuyable($c, $category, $num, $data, $amount);

        GameDb::transaction(function () use ($c, $category, $num, $amount, $price, $id, $data) {
            $ok = GameDb::table('characters')->where('id', $c->id)->where('prestige', '>=', $price)->decrement('prestige', $price);
            if ($ok !== 1) {
                throw new GameError('Not enough prestige.');
            }
            $c->inventory()->add($category, $num, $amount, self::expiry($data));
            Ledger::record($c, 'clanshop.' . $id, 0, 0, [$id . '_' . $amount, 'prestige_-' . $price]);
        });

        return ['status' => 1];
    }

    /** CharacterDAO.sellItem(key, itemId, hash, amount) */
    public function sellItem(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20);
        $amount = $ctx->int(3, 1, 999);
        [$category, $num, $data] = self::lookup($c, $id);
        if (empty($data['sellable'])) {
            throw new GameError('This item cannot be sold.');
        }
        if (!in_array($category, self::STACKABLE, true) && $category !== 'weapon') {
            $amount = 1;
        }
        $inv = $c->inventory();
        $owned = $inv->count($category, $num);
        $equipped = self::isEquipped($c, $category, $num) ? 1 : 0;
        if ($owned - $equipped < $amount) {
            throw new GameError($equipped ? 'Unequip this item before selling it.' : 'You do not have this item.');
        }
        $price = (int) ($data['crystal'] ?? 0) > 0 ? (int) round($data['crystal'] * 20 / 2) : (int) round($data['gold'] / 2);
        $total = max(0, $price) * $amount;

        GameDb::transaction(function () use ($c, $inv, $category, $num, $amount, $total, $id) {
            $inv->remove($category, $num, $amount);
            Wallet::addGold($c, $total, 'shop.sell.' . $id);
        });

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** [category, number, data] for a client item id; gender-checked for clothing. */
    public static function lookup(Character $c, string $id): array
    {
        $p = Inventory::parse($id) ?? throw new GameError('Unknown item.');
        [$category, $num] = $p;
        $data = match ($category) {
            'weapon' => GameData::weapon($id),
            'back' => GameData::backItem($id),
            'accessory' => GameData::accessory($id),
            'set' => GameData::bodySet($id, (int) $c->gender),
            'hair' => GameData::hair($id),
            'skill' => GameData::skill($id),
            default => GameData::item($id),
        };
        if (!$data) {
            throw new GameError('Unknown item.');
        }

        return [$category, $num, $data];
    }

    private function checkBuyable(Character $c, string $category, int $num, array $data, int $amount): void
    {
        if (!in_array($category, ['weapon', 'back', 'accessory', 'set', ...self::STACKABLE], true)) {
            throw new GameError('This item is not sold in the shop.');
        }
        if (!empty($data['premium']) && !$c->user->isPremium()) {
            throw new GameError('This item needs a Ninja Emblem.');
        }
        if ((int) ($data['level'] ?? 1) > (int) $c->level) {
            throw new GameError('Your level is too low for this item.');
        }
        $inv = $c->inventory();
        if (!in_array($category, self::STACKABLE, true)) {
            if ($amount !== 1) {
                throw new GameError('Invalid amount.');
            }
            if ($category !== 'weapon' && $inv->has($category, $num)) {
                throw new GameError('You already have this item.');
            }
        }
        self::checkSpace($c, $category, $amount);
    }

    /** Inventory tabs are limited; upgrades (upgradeInvSlot) add room. */
    /** CharacterDAO.upgradeInvSlot(key, tab, times) — the client takes the tokens off its own display. */
    public function upgradeInvSlot(Context $ctx): array
    {
        $c = $ctx->character();
        $tab = $ctx->str(1, 12);
        $times = $ctx->int(2, 1, 35);
        if (!isset(self::UPGRADE_MAX[$tab])) {
            throw new GameError('Invalid inventory.');
        }
        $premium = $ctx->user()->isPremium();
        $price = self::UPGRADE_TOKENS[$premium ? 1 : 0] * $times;

        GameDb::transaction(function () use ($c, $tab, $times, $premium, $price) {
            $c = Character::whereKey($c->id)->lockForUpdate()->first();
            $slots = (array) ($c->inv_slots ?? []);
            $now = (int) ($slots[$tab] ?? 0);
            if ($now + $times > self::UPGRADE_MAX[$tab][$premium ? 1 : 0]) {
                throw new GameError('This inventory cannot be expanded any further.');
            }
            Wallet::spend($c, 0, $price, 'inventory.' . $tab);
            $slots[$tab] = $now + $times;
            $c->forceFill(['inv_slots' => $slots])->save();
        });

        return ['status' => 1];
    }

    /** CharacterService.exchangeTokenToGold(key, package 1-4) */
    public function exchangeTokenToGold(Context $ctx): array
    {
        $c = $ctx->character();
        [$tokens, $gold] = self::GOLD_PACKAGES[$ctx->int(1, 1, 4)];
        GameDb::transaction(function () use ($c, $tokens, $gold) {
            Wallet::spend($c, 0, $tokens, 'token_to_gold');
            Wallet::addGold($c, $gold, 'token_to_gold');
        });
        $c->refresh();
        $balance = Wallet::tokens($c->user_id);

        return ['status' => 1, 'update_inventory' => ['gold' => (int) $c->gold, 'token' => $balance, 'total_token' => $balance]];
    }

    /**
     * CharacterDAO.convertCrystal(key, tokens, hash(tokens), sequence) — the Ninja Association
     * exchange: 20 gold a token (Data.CRYSTAL_TO_GOLD_RATE; the panel adds tokens x 20 to the
     * shown gold itself, so the reply carries nothing else).
     */
    public function convertCrystal(Context $ctx): array
    {
        $c = $ctx->character();
        $tokens = $ctx->int(1, 1, 1000000);
        if (!$ctx->signed((string) $tokens, (string) $ctx->arg(2, ''))) {
            throw new GameError('Invalid request.');
        }
        GameDb::transaction(function () use ($c, $tokens) {
            Wallet::spend($c, 0, $tokens, 'convert_crystal');
            Wallet::addGold($c, $tokens * self::CRYSTAL_TO_GOLD, 'convert_crystal');
        });

        return ['status' => 1];
    }

    public static function checkSpace(Character $c, string $category, int $adding): void
    {
        if (!isset(self::SPACE[$category])) {
            return;
        }
        [$free, $premium, $perUpgrade] = self::SPACE[$category];
        $slots = (array) ($c->inv_slots ?? []);
        $upgrades = (int) ($slots[self::SPACE_KEY[$category]] ?? 0);
        $limit = ($c->user->isPremium() ? $premium : $free) + $upgrades * $perUpgrade;
        // The client counts one slot per unit (Character.calcInventoryUsage).
        $used = array_sum($c->inventory()->all()[$category]);
        if ($used + $adding > $limit) {
            throw new GameError('Your inventory is full.');
        }
    }

    public static function isEquipped(Character $c, string $category, int $num): bool
    {
        return match ($category) {
            'weapon' => (int) $c->equipped_weapon === $num,
            'back' => (int) $c->equipped_back_item === $num,
            'accessory' => (int) $c->equipped_accessory === $num,
            'set' => (int) $c->equipped_body_set === $num,
            default => false,
        };
    }

    /**
     * A rental's end: 3.3's time-limited gear has expiry_hour (the shop shows it in days). The
     * battle pills' expiry_day is their effect length in turns (Fire Gan: duration 21, "20 turns"),
     * not days: read as days it made pills bought with tokens vanish after 11 to 21 days.
     */
    private static function expiry(array $data): ?\DateTimeInterface
    {
        $hours = (int) ($data['expiry_hour'] ?? 0);

        return $hours > 0 ? now()->addHours($hours) : null;
    }
}
