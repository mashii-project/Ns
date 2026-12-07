<?php

namespace App\Game\Ui\Panels;

use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Ui\Panel;
use App\Support\StorePackages;

/**
 * Ninja Sage's package sale (its ElementalArsPackage screen, opened by the HUD's package button
 * while Character.event_data.packages is set): up to four packages of tokens, the Ninja Emblem and
 * items, previewed on the ninja. They are sold in the Store while the calendar event
 * (gjui.ns_packages.event) runs (App\Support\StorePackages); the screen's Buy opens the checkout.
 * view(): title, date, packages [name, price, url, rewards (icon codes), outfits per gender].
 */
class NsPackages extends Panel
{
    public function title(): string
    {
        return (string) config('gjui.ns_packages.title', 'Packages');
    }

    public function available(): bool
    {
        return Calendar::run((string) config('gjui.ns_packages.event')) !== null && $this->packages() !== [];
    }

    /** The sale's packages the Store sells now, with their Store rows. */
    private function packages(): array
    {
        $out = [];
        foreach (StorePackages::sale() as $i => $p) {
            if ($store = StorePackages::forGame(StorePackages::saleCode($i), $this->user)) {
                $out[] = [$p, $store];
            }
        }

        return array_slice($out, 0, 4);
    }

    public function view(string $tab): array
    {
        $run = Calendar::run((string) config('gjui.ns_packages.event'));
        $packages = [];
        foreach ($this->packages() as [$p, $store]) {
            $outfits = [];
            foreach ([0, 1] as $g) {
                foreach ((array) $p['outfits'] as $tab => $ids) {
                    $outfits[$g][$tab] = array_map(fn ($id) => in_array($tab, ['hair', 'set'], true) ? (GameData::forGender((string) $id, $g) ?? (string) $id) : (string) $id, (array) $ids);
                }
            }
            $rewards = array_map(fn ($r) => self::icon((string) $r, (int) $this->c->gender)['code'], $store['rewards']);
            $names = array_map(fn ($r) => self::rewardName((string) $r, (int) $this->c->gender), $store['rewards']);
            if ($store['emblem']) {
                array_unshift($rewards, 'emblem');
                array_unshift($names, 'Permanent Ninja Emblem');
            }
            if ($store['tokens'] > 0) {
                array_unshift($rewards, 'token' . $store['tokens']);
                array_unshift($names, number_format($store['tokens']) . ' Tokens');
            }
            $packages[] = ['id' => $store['id'], 'name' => $store['name'], 'price' => $store['price'], 'rewards' => $rewards, 'names' => $names, 'outfits' => $outfits];
        }

        return [
            'date' => $run ? $run['start']->format('j M') . ' - ' . $run['end']->subSecond()->format('j M Y') : '',
            'packages' => $packages,
        ];
    }
}
