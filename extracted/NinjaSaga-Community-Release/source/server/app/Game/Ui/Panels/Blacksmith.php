<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Services\ShopService;
use App\Game\Support\GameData;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;

/**
 * Blacksmith House: 3.3's weapon upgrade ("Upgrade your weapons with magatama or Tokens here!"), which
 * 3.3 later replaced with the Material House, on Ninja Sage's Blacksmith screen (client
 * gj/ns/Blacksmith.swf; opened from the Materials Market and 3.3's "Go to Blacksmith House").
 * Recipes: gamedata ns/blacksmith.json (tools/ninjasage/port_blacksmith.py). Ninja Sage's rules
 * (BlacksmithService.forgeItem): a weapon you own plus magatama and gold, or tokens instead of both,
 * gives the stronger weapon; the old one goes. Magatama drop in the Eudemon Garden.
 */
class Blacksmith extends Panel
{
    public static function data(): array
    {
        static $data;

        return $data ??= (array) json_decode((string) @file_get_contents(GameData::dir() . '/ns/blacksmith.json'), true);
    }

    public function title(): string
    {
        return 'Blacksmith House';
    }

    /** What the screen shows of a weapon (its icon comes from the client). */
    private static function weapon(string $id): array
    {
        $w = GameData::weapon($id) ?? [];

        return [
            'id' => $id,
            'name' => (string) ($w['name'] ?? $id),
            'level' => (int) ($w['level'] ?? 1),
            'damage' => (int) ($w['damage'] ?? 0),
            'description' => (string) ($w['description'] ?? ''),
            'premium' => (bool) ($w['premium'] ?? false),
        ];
    }

    private static function num(string $clientId): int
    {
        return (int) preg_replace('/^\D+/', '', $clientId);
    }

    public function view(string $tab): array
    {
        $inv = $this->c->inventory();
        $data = self::data();
        $magatama = (array) ($data['magatama'] ?? []);
        $recipes = [];
        foreach ((array) ($data['recipes'] ?? []) as $r) {
            $recipes[] = [
                'weapon' => self::weapon($r['weapon']),
                'req' => self::weapon($r['req']) + ['owned' => $inv->count('weapon', self::num($r['req']))],
                'owned' => $inv->count('weapon', self::num($r['weapon'])) > 0,
                // per magatama colour, the screen's six slots
                'mats' => array_map(fn ($m) => (int) ($r['mats'][$m] ?? 0), $magatama),
                'gold' => (int) $r['gold'],
                'tokens' => (int) $r['tokens'],
            ];
        }

        return ['ns' => [
            'recipes' => $recipes,
            'magatama' => array_map(fn ($m) => $this->count($m), $magatama),
            'gold' => (int) $this->c->gold,
            'tokens' => Wallet::tokens((int) $this->user->id),
        ]];
    }

    private function count(string $clientId): int
    {
        [$category, $id] = Inventory::parse($clientId) ?? ['material', 0];

        return $this->c->inventory()->count($category, $id);
    }

    public function act(string $action, string $arg): array
    {
        if ($action !== 'forge' || !preg_match('/^(wpn\d{1,6})-(gold|tokens)$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $recipe = null;
        foreach ((array) (self::data()['recipes'] ?? []) as $r) {
            if ($r['weapon'] === $m[1]) {
                $recipe = $r;
                break;
            }
        }
        if ($recipe === null) {
            throw new GameError('This weapon cannot be forged here.');
        }
        $byTokens = $m[2] === 'tokens';
        $inv = $this->c->inventory();
        $req = self::num($recipe['req']);

        $owned = $inv->count('weapon', $req);
        if ($owned < 1) {
            throw new GameError('You do not have the required weapon.');
        }
        if ($owned < 2 && ShopService::isEquipped($this->c, 'weapon', $req)) {
            throw new GameError('Take off the weapon you are upgrading before forging it.');
        }
        $mats = [];
        if (!$byTokens) {
            foreach ($recipe['mats'] as $mat => $n) {
                $p = Inventory::parse($mat) ?? throw new GameError('This recipe is not available.');
                if (!$inv->has($p[0], $p[1], (int) $n)) {
                    throw new GameError("You don't have enough magatama to forge this weapon!");   // 3.3's own words
                }
                $mats[] = [$p[0], $p[1], (int) $n, $mat];
            }
        }

        Wallet::spend($this->c, $byTokens ? 0 : (int) $recipe['gold'], $byTokens ? (int) $recipe['tokens'] : 0, 'blacksmith.' . $recipe['weapon']);
        $removed = [];
        foreach ($mats as [$category, $id, $n, $mat]) {
            $inv->remove($category, $id, $n);
            array_push($removed, ...array_fill(0, $n, $mat));
        }
        $inv->remove('weapon', $req);
        $removed[] = $recipe['req'];
        Ledger::record($this->c, 'blacksmith.' . $recipe['weapon'], 0, 0, array_merge(array_map(fn ($x) => $x[3] . '_' . $x[2], $mats), [$recipe['req']]));

        return [
            'granted' => Rewards::grant($this->c, [$recipe['weapon']], 'blacksmith'),
            'removed' => $removed,
            'client' => ['weapon' => $recipe['weapon']],
            'message' => 'Weapon Forged!',
        ];
    }
}
