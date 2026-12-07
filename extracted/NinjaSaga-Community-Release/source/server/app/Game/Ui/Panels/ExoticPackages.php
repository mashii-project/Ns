<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;

/**
 * Exotic Packages (Ninja Sage ExoticPackage and its ten set screens, SpiritOfOrientSet ...
 * DesertDwellerSet, ported to the client with their own art): each set is the costume with the
 * hairstyle and gear of its theme, cheaper than the pieces, once per account. The client asks
 * for the sets through this window ("exotic", cards with key / items / price / owned) and buys
 * with the action "buy" and the set's key. Account state "exotic:sets": [keys bought].
 */
class ExoticPackages extends Panel
{
    public const KEY = 'exotic';

    /**
     * Ninja Sage's ten sets (its ExoticPackage pages, in order), made of the items ported from it.
     * Hairstyles are the boy's; each character gets its own gender's version.
     */
    public const SETS = [
        'spiritoforient' => ['Spirit of Orient', ['set24778', 'hair24698', 'wpn22385', 'back22371', 'acsy22126']],
        'necromancer' => ['Necromancer', ['set24756', 'hair24676', 'wpn22373']],
        'tearsofkingdom' => ['Tears of Kingdom', ['set24754', 'hair24674', 'acsy22123']],
        'ancientruins' => ['Ancient Ruins', ['set24752', 'hair24672']],
        'mechbuser' => ['Mechbuser', ['set24776', 'hair24696', 'wpn22384', 'back22370', 'acsy22125']],
        'firebeast' => ['Fire Beast', ['set24444', 'hair24366', 'wpn22242', 'back22227', 'acsy22112']],
        'nightingale' => ['Nightingale', ['set24440', 'hair24362', 'back22225']],
        'monolith' => ['Monolith', ['set24442', 'hair24364', 'wpn22241', 'back22226', 'acsy22111']],
        'hanyaoni' => ['Hanyaoni', ['set24468', 'hair24390']],
        'desertdweller' => ['Desert Dweller', ['set24584', 'hair24504', 'acsy22116']],
    ];

    public function title(): string
    {
        return 'Exotic Packages';
    }

    public function available(): bool
    {
        return Calendar::run((string) config('gjui.exotic.event')) !== null;
    }

    /** The sets with their prices: key => ['title', 'items', 'free', 'emblem', 'full']. */
    public static function packages(): array
    {
        $cfg = config('gjui.exotic');
        $out = [];
        foreach (self::SETS as $key => [$title, $items]) {
            $sum = 0;
            foreach ($items as $id) {
                $kind = preg_replace('/\d+$/', '', $id);
                $sum += (int) ($cfg['prices'][$kind] ?? 300);
            }
            $free = (int) (ceil($sum * (100 - (int) $cfg['discount']) / 100 / 100) * 100 - 10);
            $out[$key] = ['title' => $title, 'items' => $items, 'free' => $free,
                'emblem' => (int) (round($free * (100 - (int) $cfg['emblem_discount']) / 100 / 10) * 10), 'full' => $sum];
        }

        return $out;
    }

    private function bought(): array
    {
        return array_map('strval', (array) State::userGet($this->user->id, 'exotic:sets', []));
    }

    private function owned(string $key, array $p): bool
    {
        return in_array($key, $this->bought(), true) || count(array_filter($p['items'], fn ($r) => $this->owns($r))) === count($p['items']);
    }

    public function hubCard(): ?array
    {
        if (!$this->available()) {
            return null;
        }
        $first = self::SETS[array_key_first(self::SETS)][1][0];

        return $this->card([$first], 'Exotic Packages', 'Ten theme sets, cheaper than the pieces', $this->button('Open', '@open', self::KEY));
    }

    public function view(string $tab): array
    {
        $cards = [];
        foreach (self::packages() as $key => $p) {
            $price = $this->premium() ? $p['emblem'] : $p['free'];
            $owned = $this->owned($key, $p);
            $text = count($p['items']) . ' pieces · ' . round(100 - $price * 100 / max(1, $p['full'])) . '% off';
            $card = $owned
                ? $this->card($p['items'], $p['title'] . ' Set', $text, $this->button('Owned'), 'done')
                : $this->card($p['items'], $p['title'] . ' Set', $text,
                    $this->button("Buy · $price Tokens", 'buy', $key, "Buy the {$p['title']} Set for $price Tokens?", 'gold'));
            // for the Ninja Sage set screens
            $cards[] = $card + ['key' => $key, 'price' => $price, 'owned' => $owned];
        }

        return [
            'info' => 'Costume, hairstyle and gear of one theme together, cheaper than the pieces.' . ($this->premium() ? '' : ' Ninja Emblem: 20% off.'),
            'stats' => '',
            'ends' => 0,
            'cols' => 3,
            'cards' => $cards,
        ];
    }

    public function act(string $action, string $arg): array
    {
        $packages = self::packages();
        if ($action !== 'buy' || !isset($packages[$arg])) {
            throw new GameError('Invalid request.');
        }
        $p = $packages[$arg];
        if ($this->owned($arg, $p)) {
            throw new GameError('You already have everything in this set.');
        }
        State::userUpdate($this->user->id, 'exotic:sets', function ($s) use ($arg) {
            $s = array_map('strval', (array) $s);
            if (in_array($arg, $s, true)) {
                throw new GameError('You have already bought this set.');
            }
            $s[] = $arg;

            return $s;
        }, []);
        Wallet::spend($this->c, 0, $this->premium() ? $p['emblem'] : $p['free'], 'exotic.' . $arg);

        return ['granted' => Rewards::grant($this->c, $p['items'], 'exotic.' . $arg)];
    }
}
