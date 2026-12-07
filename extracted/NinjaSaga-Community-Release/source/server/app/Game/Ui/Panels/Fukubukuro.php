<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Ui\Panel;

/**
 * Fukubukuro (Ninja Sage's Anniversary lucky bags, game_data anniv2025.fukubukuro): the Seven Lucky
 * Gods' treasures, which the Anniversary Festival's bosses drop (one each a win), open lucky bags.
 * A bag takes the treasures it names and gives its four rewards; any bag opens as often as the
 * treasures last. Ninja Sage's own bag screen is in no file we have: the bags are shown in the GjUi
 * window over the Anniversary menu (its Material Market button) while the festival runs.
 * Data: ns/events.json ev_anniversary.fukubukuro (tools/ninjasage/port_events.py).
 */
class Fukubukuro extends Panel
{
    public const EVENT = 'gj.ev_anniversary';

    private const COLORS = ['red' => 'Red', 'brown' => 'Brown', 'grey' => 'Grey', 'gold' => 'Gold', 'rainbow' => 'Rainbow'];

    public function title(): string
    {
        return 'Fukubukuro';
    }

    public function available(): bool
    {
        return Calendar::run(self::EVENT) !== null && !empty(self::data()['bags']);
    }

    /** {materials: [item ids], bags: [{color, rewards, need: {item: n}}]} */
    private static function data(): array
    {
        return (array) (SeasonEvent::ns('ev_anniversary')['fukubukuro'] ?? []);
    }

    private function have(string $item): int
    {
        $parsed = Inventory::parse($item);

        return $parsed ? $this->c->inventory()->count($parsed[0], $parsed[1]) : 0;
    }

    private static function name(string $item): string
    {
        return (string) (GameData::item($item)['name'] ?? $item);
    }

    public function view(string $tab): array
    {
        $data = self::data();
        $colors = array_values(array_unique(array_map(fn ($b) => (string) $b['color'], (array) ($data['bags'] ?? []))));
        $tab = in_array($tab, $colors, true) ? $tab : (string) ($colors[0] ?? 'red');
        $have = [];
        foreach ((array) ($data['materials'] ?? []) as $m) {
            $have[$m] = $this->have((string) $m);
        }
        $cards = [];
        $n = 0;
        $count = count(array_filter((array) $data['bags'], fn ($b) => $b['color'] === $tab));
        foreach ((array) $data['bags'] as $i => $bag) {
            if ($bag['color'] !== $tab) {
                continue;
            }
            $n++;
            $need = (array) $bag['need'];
            $ready = true;
            foreach ($need as $m => $q) {
                $ready = $ready && ($have[$m] ?? $this->have((string) $m)) >= (int) $q;
            }
            $same = count(array_unique(array_values($need))) === 1 && count($need) === count($have);
            $needs = $same ? reset($need) . ' of each treasure'
                : implode(', ', array_map(fn ($m, $q) => self::name((string) $m) . ' ' . $q, array_keys($need), $need));
            $title = (self::COLORS[$tab] ?? ucfirst($tab)) . ' Bag' . ($count > 1 ? ' ' . $n : '');
            $cards[] = $this->card((array) $bag['rewards'], $title, 'Needs ' . $needs, $ready
                ? $this->button('Open', 'open', (string) $i, 'Open the ' . $title . '? It takes ' . $needs . '.', 'gold')
                : $this->button('Need more'));
        }
        $run = Calendar::run(self::EVENT);

        return [
            // one line: it must fit the window
            'info' => 'The Lucky Gods drop their treasures. You have: '
                . implode(', ', array_map(fn ($m, $q) => self::name((string) $m) . ' ' . $q, array_keys($have), $have)) . '.',
            'ends' => self::left($run['end'] ?? null),
            'tabs' => array_map(fn ($c) => ['id' => $c, 'label' => (self::COLORS[$c] ?? ucfirst($c)) . ' Bags'], $colors),
            'tab' => $tab,
            'cols' => 2,
            'cards' => $cards,
        ];
    }

    /** open "3": the treasures of bag 3 go, its rewards come. */
    public function act(string $action, string $arg): array
    {
        if ($action !== 'open' || !ctype_digit($arg)) {
            throw new GameError('Invalid request.');
        }
        $bag = self::data()['bags'][(int) $arg] ?? throw new GameError('This bag is not available.');
        $parts = [];
        foreach ((array) $bag['need'] as $m => $q) {
            $parsed = Inventory::parse((string) $m) ?? throw new GameError('This bag is not available.');
            if (!$this->c->inventory()->has($parsed[0], $parsed[1], (int) $q)) {
                throw new GameError('You need more treasures for this bag. The Anniversary Festival bosses drop them.');
            }
            $parts[] = [$parsed, (int) $q, (string) $m];
        }
        $removed = [];
        foreach ($parts as [[$cat, $num], $q, $m]) {
            // fails (and undoes the whole bag) when another request took them first
            $this->c->inventory()->remove($cat, $num, $q);
            array_push($removed, ...array_fill(0, $q, $m));
        }
        $granted = Rewards::grant($this->c, (array) $bag['rewards'], 'fukubukuro.' . $bag['color']);

        return ['granted' => $granted, 'removed' => $removed];
    }
}
