<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\PackageShop;
use App\Game\Ui\Panel;

/**
 * The packages of 3.3 event screens whose package popup no archive kept (config packages.windows):
 * Mother's Day's kinjutsu (the Package button of Panel_MothersDay2016_special_enemy) and Soccer
 * Fever's Pet and Ninja Packages (soccerfever_mainmenu_2018). The client shows them in its GjUi
 * window over the event screen (Panel.gjUiOver). A card is one package of PackageShop: free and
 * Ninja Emblem prices or gold, upgrades that need and replace a jutsu; a jutsu needs its level.
 * Sold while the window's calendar event runs.
 */
class EventPackages extends Panel
{
    private function cfg(): array
    {
        return (array) (((array) config('packages.windows'))[$this->key] ?? []);
    }

    public function title(): string
    {
        return (string) ($this->cfg()['title'] ?? 'Packages');
    }

    public function available(): bool
    {
        $event = (string) ($this->cfg()['event'] ?? '');

        return $event !== '' && Calendar::active($event);
    }

    private function tabs(): array
    {
        return (array) ($this->cfg()['tabs'] ?? []);
    }

    private function tabKey(string $tab): string
    {
        $tabs = $this->tabs();

        return isset($tabs[$tab]) ? $tab : (string) array_key_first($tabs);
    }

    public function view(string $tab): array
    {
        $tab = $this->tabKey($tab);
        $tabs = $this->tabs();
        $cards = [];
        foreach ((array) ($tabs[$tab]['cards'] ?? []) as $i => $package) {
            $cards[] = $this->packageCard($tab, (int) $i, (array) $package);
        }
        $run = Calendar::run((string) $this->cfg()['event']);

        return [
            'info' => (string) ($this->cfg()['info'] ?? ''),
            'ends' => self::left($run['end'] ?? null),
            'tabs' => count($tabs) > 1 ? array_map(fn ($id) => ['id' => $id, 'label' => (string) $tabs[$id]['label']], array_keys($tabs)) : [],
            'tab' => $tab,
            'cols' => (int) ($this->cfg()['cols'] ?? 4),
            'cards' => $cards,
        ];
    }

    private function packageCard(string $tab, int $i, array $package): array
    {
        $gender = (int) $this->c->gender;
        $items = array_map(fn ($id) => PackageShop::forCharacter($this->c, (string) $id), PackageShop::items($this->c, $package));
        $main = $items[0];
        $name = self::rewardName($main, $gender);
        $level = self::level($main);
        $price = $this->price($package);

        // at most three short lines: they fit between the icons and the button
        $lines = [];
        $first = $level > 1 ? ['Level ' . $level] : [];
        $need = array_values(array_filter((array) ($package['requires'] ?? []), fn ($id) => !$this->c->inventory()->hasClientId((string) $id)));
        if (!empty($package['requires'])) {
            $first[] = ($first ? 'upgrade of ' : 'Upgrade of ') . self::shortName(self::rewardName((string) $package['requires'][0], $gender));
        }
        if ($first) {
            $lines[] = implode(', ', $first);
        }
        if (count($items) > 1) {
            $lines[] = 'Free: ' . implode(', ', array_map(fn ($id) => self::rewardName($id, $gender), array_slice($items, 1)));
        }
        $lines[] = $price['text'];

        $button = match (true) {
            PackageShop::owns($this->c, $main), $this->upgraded($tab, $main) => $this->button('Owned'),
            $need !== [] => $this->button('Locked'),
            $level > (int) $this->c->level => $this->button('Level ' . $level),
            default => $this->button('Buy', 'buy', $tab . '-' . $i, 'Buy ' . $name . ' for ' . $price['cost'] . '?', 'gold'),
        };

        return $this->card($items, $name, implode("\n", $lines), $button);
    }

    /** ['text' => price line, 'cost' => what this player pays]. */
    private function price(array $package): array
    {
        if (!empty($package['gold'])) {
            $gold = number_format((int) $package['gold']) . ' gold';

            return ['text' => $gold, 'cost' => $gold];
        }
        $tokens = (array) ($package['tokens'] ?? [0]);
        $free = (int) $tokens[0];
        $emblem = (int) ($tokens[1] ?? $free);
        $cost = number_format($this->premium() ? $emblem : $free) . ' tokens';
        if ($emblem === $free) {
            return ['text' => $cost, 'cost' => $cost];
        }

        return ['text' => $this->premium() ? $cost . ' (Emblem)' : $cost . ', Emblem: ' . number_format($emblem), 'cost' => $cost];
    }

    public function act(string $action, string $arg): array
    {
        if ($action !== 'buy' || !preg_match('/^([a-z0-9_]+)-(\d+)$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $package = $this->tabs()[$m[1]]['cards'][(int) $m[2]] ?? throw new GameError('This package is not available.');
        $items = PackageShop::items($this->c, (array) $package);
        if ($this->upgraded($m[1], (string) $items[0])) {
            throw new GameError('You already have its upgrade.');
        }
        foreach ($items as $id) {
            $level = self::level((string) $id);
            if ($level > (int) $this->c->level) {
                throw new GameError('Reach level ' . $level . ' to learn ' . self::rewardName((string) $id) . '.');
            }
        }
        $bought = PackageShop::buy($this->c, $this->user, (array) $package, 'package.' . $this->key . '.' . $arg);

        return ['granted' => $bought['granted'], 'removed' => $bought['replaced']];
    }

    /** Does the ninja own an upgrade (a card of the tab that requires $id), which replaced $id? */
    private function upgraded(string $tab, string $id): bool
    {
        foreach ((array) ($this->tabs()[$tab]['cards'] ?? []) as $package) {
            if (in_array($id, (array) ($package['requires'] ?? []), true)) {
                $upgrade = (string) PackageShop::items($this->c, (array) $package)[0];
                if (PackageShop::owns($this->c, $upgrade) || $this->upgraded($tab, $upgrade)) {
                    return true;
                }
            }
        }

        return false;
    }

    /** The level a jutsu needs (other items: none). */
    private static function level(string $id): int
    {
        return str_starts_with($id, 'skill') ? (int) (GameData::skill($id)['level'] ?? 1) : 0;
    }

    /** "Kinjutsu: Matriarchal Caress" -> "Matriarchal Caress" (card lines are narrow). */
    private static function shortName(string $name): string
    {
        return (string) preg_replace('/^Kinjutsu:\s*/', '', $name);
    }
}
