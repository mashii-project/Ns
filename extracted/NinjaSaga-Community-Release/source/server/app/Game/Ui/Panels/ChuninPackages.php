<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;
use App\Support\StorePackages;

/**
 * Chunin Packages (Ninja Sage ChuninPackages, on its HUD for a Genin at the level cap, beside the
 * Chunin Exam): the Chunin Package (a kinjutsu, a weapon and a back item for tokens, once per ninja,
 * PackageEvent.buyChuninPackage) and the Chakra Ancestor Package, sold in the Store
 * (App\Support\StorePackages 'ns.ancestor'; the screen's Buy opens its checkout).
 * Character state "chunin:bought" marks the Chunin Package as bought.
 */
class ChuninPackages extends Panel
{
    public const ANCESTOR = 'ns.ancestor';

    public function title(): string
    {
        return 'Chunin Packages';
    }

    /** Ninja Sage's HUD shows it at level 20, rank Genin: the Chunin Exam's moment. */
    public function available(): bool
    {
        return (int) $this->c->rank === Character::RANK_GENIN && (int) $this->c->level >= 20;
    }

    private function bought(): bool
    {
        if (State::get($this->c->id, 'chunin:bought', false)) {
            return true;
        }
        $items = (array) config('gjui.chunin.items');

        return count(array_filter($items, fn ($r) => $this->ownsAny((string) $r))) === count($items);
    }

    /** owns() for gear, hair and jutsu; weapons count too here (the package is once per ninja) */
    private function ownsAny(string $r): bool
    {
        if (str_starts_with($r, 'wpn')) {
            [$cat, $num] = \App\Game\Support\Inventory::parse($r);

            return $this->c->inventory()->has($cat, $num);
        }

        return $this->owns($r);
    }

    public function view(string $tab): array
    {
        $ancestor = StorePackages::forGame(self::ANCESTOR, $this->user);

        return [
            'chunin' => ['items' => array_values((array) config('gjui.chunin.items')), 'price' => (int) config('gjui.chunin.price'), 'owned' => $this->bought()],
            // id 0 while the Store does not sell it
            'ancestor' => [
                'items' => $ancestor['rewards'] ?? array_values((array) (StorePackages::definitions()[self::ANCESTOR]['rewards'] ?? [])),
                'price' => $ancestor['price'] ?? '-', 'id' => $ancestor['id'] ?? 0,
            ],
        ];
    }

    public function act(string $action, string $arg): array
    {
        if ($action !== 'buy' || $arg !== 'chunin') {
            throw new GameError('Invalid request.');
        }
        if ($this->bought()) {
            throw new GameError('You already have the Chunin Package.');
        }
        State::update($this->c->id, 'chunin:bought', function ($s) {
            if ($s) {
                throw new GameError('You already have the Chunin Package.');
            }

            return true;
        }, false);
        Wallet::spend($this->c, 0, (int) config('gjui.chunin.price'), 'chunin.package');

        return ['granted' => Rewards::grant($this->c, (array) config('gjui.chunin.items'), 'chunin.package')];
    }
}
