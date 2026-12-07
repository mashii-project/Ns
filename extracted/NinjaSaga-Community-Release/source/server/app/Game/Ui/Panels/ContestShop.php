<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;

/**
 * Design Contest shop (Ninja Sage ContestShop, a button of its HUD): the weapons and back items of
 * Ninja Sage's design contest winners (ported as wpn22xxx / back22xxx) at Ninja Sage's prices, the
 * items' own token or gold price. The client draws Ninja Sage's screen from view() ("weapons" /
 * "backs": id, name, price, currency, owned) and buys with the action "buy" and the item's id.
 */
class ContestShop extends Panel
{
    /** ContestShop.wpnArray / backArray, in Ninja Sage's order */
    public const WEAPONS = ['wpn22078', 'wpn22077', 'wpn22079', 'wpn22080', 'wpn22081', 'wpn22051', 'wpn22052', 'wpn22053', 'wpn22054',
        'wpn22055', 'wpn22056', 'wpn22057', 'wpn22058', 'wpn22059', 'wpn22060', 'wpn22061', 'wpn22062'];
    public const BACKS = ['back22075', 'back22076', 'back22078', 'back22077', 'back22055', 'back22056', 'back22057', 'back22058',
        'back22059', 'back22060', 'back22061', 'back22062', 'back22063', 'back22064', 'back22065', 'back22066'];

    public function title(): string
    {
        return 'Design Contest';
    }

    private static function item(string $id): ?array
    {
        return str_starts_with($id, 'wpn') ? GameData::weapon($id) : GameData::backItem($id);
    }

    /** [price, 'gold' | 'token']: a gold price wins, as in ContestShop.loadItem */
    private static function price(array $d): array
    {
        return (int) ($d['gold'] ?? 0) > 0 ? [(int) $d['gold'], 'gold'] : [(int) ($d['crystal'] ?? 0), 'token'];
    }

    private function has(string $id): bool
    {
        [$cat, $num] = Inventory::parse($id);

        return $this->c->inventory()->has($cat, $num);
    }

    public function view(string $tab): array
    {
        $list = function (array $ids): array {
            $out = [];
            foreach ($ids as $id) {
                if ($d = self::item($id)) {
                    [$price, $currency] = self::price($d);
                    $out[] = ['id' => $id, 'name' => (string) $d['name'], 'price' => $price, 'currency' => $currency, 'owned' => $this->has($id)];
                }
            }

            return $out;
        };

        return ['weapons' => $list(self::WEAPONS), 'backs' => $list(self::BACKS)];
    }

    public function act(string $action, string $arg): array
    {
        $d = in_array($arg, [...self::WEAPONS, ...self::BACKS], true) ? self::item($arg) : null;
        if ($action !== 'buy' || $d === null) {
            throw new GameError('Invalid request.');
        }
        if ($this->has($arg)) {
            throw new GameError('You already own this item.');
        }
        [$price, $currency] = self::price($d);
        if ($price <= 0) {
            throw new GameError('This item is not for sale.');
        }
        Wallet::spend($this->c, $currency === 'gold' ? $price : 0, $currency === 'token' ? $price : 0, 'contest.' . $arg);

        return ['granted' => Rewards::grant($this->c, [$arg], 'contest.' . $arg)];
    }
}
