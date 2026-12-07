<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Leveling;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;

/**
 * Dragon Hunt (Ninja Sage DragonHunt, a permanent feature), fought as 3.3's own Easter dragon hunt:
 * a full set of the dragon's seven Dragon Balls opens a battle against it (Hard free, Normal for gold,
 * Easy for tokens). The battle is 3.3's special-HP battle: a Seal Reel used while the dragon's HP
 * is inside the capture range seals it and the dragon pet is won; a dragon beaten without the seal
 * drops Dragon Coins (Dragon Gacha), Dragon Balls and Pet Food. Data: gamedata ns/dragon.json
 * (tools/ninjasage/port_dragon.py). The running battle: BattleGuard "dragon", ref "<dragon>:<mode>".
 */
class DragonHunt extends Panel
{
    /** 3.3's special-HP battle modes (Main.battleModeSelected) and their capture range width. */
    public const MODES = ['difficult' => 5, 'normal' => 15, 'easy' => 25];

    public const SEAL = 'item774';
    public const SUSHI = 'item92';
    public const COIN = 'item773';
    public const NORMAL_GOLD = 250000;
    public const EASY_TOKENS = 100;
    public const ITEM_TOKENS = 10;
    public const MIN_LEVEL = 10;
    private const PET_FOOD = ['item200', 'item201', 'item202', 'item203', 'item204'];
    /** The boss page's line (Ninja Sage leaves "Enemy Description" there). */
    private const ABOUT = [
        'enemy338' => 'A wicked jester of a dragon. Its tricks hide real fire.',
        'enemy339' => 'Born in endless snow, it freezes all it breathes on.',
        'enemy341' => 'Three heads, one storm: lightning strikes wherever it looks.',
        'enemy340' => 'An ancient turtle-dragon with a shell harder than stone.',
        'enemy342' => 'Bound in burning chains, its rage never cools.',
    ];

    public function title(): string
    {
        return 'Dragon Hunt';
    }

    public function available(): bool
    {
        return (int) $this->c->level >= self::MIN_LEVEL;
    }

    public static function data(): array
    {
        static $data = null;

        return $data ??= (array) json_decode((string) @file_get_contents(GameData::dir() . '/ns/dragon.json'), true);
    }

    public function hubCard(): ?array
    {
        $boss = self::data()['bosses'][0] ?? null;

        return $boss ? $this->card([$boss['pet']], $this->title(), 'Collect seven Dragon Balls and seal a dragon!',
            $this->button('Open', '@open', $this->key)) : null;
    }

    /** One of the 35 Dragon Balls (dragon drops, Hunting House). */
    public static function randomBall(): string
    {
        $all = array_merge(...array_column(self::data()['bosses'], 'balls'));

        return $all[random_int(0, count($all) - 1)];
    }

    /** Ninja Sage's gold and XP of a dragon: level * 2500 / 60. */
    private static function prize(int $level): int
    {
        return intdiv($level * 2500, 60);
    }

    public function view(string $tab): array
    {
        $inv = $this->c->inventory();
        $count = function (string $code) use ($inv) {
            [$cat, $num] = Inventory::parse($code);

            return $inv->count($cat, $num);
        };
        $lv = (int) $this->c->level;
        $dragons = [];
        foreach (self::data()['bosses'] as $b) {
            $balls = array_map(fn ($code) => ['code' => $code, 'have' => $count($code)], $b['balls']);
            $dragons[] = [
                'name' => $b['name'], 'enemy' => $b['enemy'], 'desc' => self::ABOUT[$b['enemy']] ?? '',
                'art' => 'gj/ns/bosses/' . $b['enemy'] . '.png',   // tools/ninjasage/boss_art.py
                'level' => [$lv + (int) $b['levels'][0], $lv + (int) $b['levels'][1]],
                'gold' => self::prize($lv), 'xp' => self::prize($lv), 'balls' => $balls,
                'ready' => !in_array(0, array_column($balls, 'have'), true),
                'rewards' => $this->icons([$b['pet'], ...$b['drops']]),
            ];
        }
        $ns = [
            'dragons' => $dragons,
            'seal' => $count(self::SEAL), 'sushi' => $count(self::SUSHI), 'coins' => $count(self::COIN),
            'tokens' => Wallet::tokens($this->c->user_id), 'gold' => (int) $this->c->gold,
            'price' => ['normal' => self::NORMAL_GOLD, 'easy' => self::EASY_TOKENS, 'item' => self::ITEM_TOKENS],
            'pets' => array_map(fn ($ids) => $this->icons($ids), self::data()['pets']),
        ];
        if ($tab === 'ns') {
            return ['ns' => $ns];
        }

        return ['info' => 'Collect the seven Dragon Balls of a dragon, then fight it and seal it with a Seal Reel.',
            'cards' => array_map(fn ($d) => $this->card([$d['rewards'][0]['code']], $d['name'], $d['ready'] ? 'Ready to fight' : 'Dragon Balls missing'), $dragons),
            'actions' => []];
    }

    public function act(string $action, string $arg): array
    {
        switch ($action) {
            case 'buy':
                // DragonHunt.buyMaterial: Seal Reels or Futomaki Sushi for tokens
                if (!preg_match('/^(seal|sushi)\.(\d{1,2})$/', $arg, $m) || (int) $m[2] < 1) {
                    throw new GameError('Invalid request.');
                }
                $n = (int) $m[2];
                Wallet::spend($this->c, 0, self::ITEM_TOKENS * $n, 'dragon.buy.' . $m[1]);

                return ['granted' => Rewards::grant($this->c, [($m[1] === 'seal' ? self::SEAL : self::SUSHI) . ($n > 1 ? "_$n" : '')], 'dragon.buy')];
            case 'fight':
                // DragonHunt.startBattle: the seven balls, the mode's price, a capture range
                $bosses = self::data()['bosses'];
                if (!preg_match('/^(\d)\.([0-2])$/', $arg, $m) || !isset($bosses[(int) $m[1]])) {
                    throw new GameError('Invalid request.');
                }
                $i = (int) $m[1];
                $mode = (int) $m[2];
                $boss = $bosses[$i];
                $inv = $this->c->inventory();
                foreach ($boss['balls'] as $code) {
                    [$cat, $num] = Inventory::parse($code);
                    if (!$inv->has($cat, $num)) {
                        throw new GameError('You need all seven Dragon Balls of ' . $boss['name'] . '.');
                    }
                }
                if ($mode === 1) {
                    Wallet::spend($this->c, self::NORMAL_GOLD, 0, 'dragon.normal');
                } elseif ($mode === 2) {
                    Wallet::spend($this->c, 0, self::EASY_TOKENS, 'dragon.easy');
                }
                foreach ($boss['balls'] as $code) {
                    [$cat, $num] = Inventory::parse($code);
                    $inv->remove($cat, $num, 1);
                }
                $name = array_keys(self::MODES)[$mode];
                $over = random_int(10, 45);
                $less = $over + self::MODES[$name];
                BattleGuard::start($this->c, 'dragon', "$i:$mode:$over:$less");
                Ledger::record($this->c, 'dragon.fight', 0, 0, $boss['balls']);

                return ['spent' => true, 'removed' => $boss['balls'],
                    'battle' => ['enemies' => [$boss['enemy']], 'bg' => 2, 'special' => ['mode' => $name, 'over' => $over, 'less' => $less]]];
        }
        throw new GameError('Invalid request.');
    }

    /**
     * ItemDAO.getBossReward for a running dragon battle; null when the battle is not one.
     * Sealed (eventArray[5], 3.3's Battle.seal_enemy, after a Seal Reel went through
     * EasterFestival.sendBattleEvent or CharacterDAO.payMinigame): the dragon's pet. Beaten:
     * a Dragon Coin, and maybe a Dragon Ball and Pet Food.
     */
    public static function bossReward(Context $ctx, Character $c, array $bosses, bool $won): ?array
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'dragon') {
            return null;
        }
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        $sealUsed = !empty($live['seal']);
        $ref = BattleGuard::finishAny($c, 'dragon', $won ? 4.0 : 0.0);
        if ($ref === null || !$won || !\App\Game\Support\BattleAudit::check($ctx, $c, 'dragon', $ref, 5)) {
            return $none;
        }
        [$i] = explode(':', $ref);
        $boss = self::data()['bosses'][(int) $i] ?? null;
        if (!$boss || $bosses !== [$boss['enemy']]) {
            return $none;
        }
        $event = (array) $ctx->arg(4, []);
        $sealed = $sealUsed && (int) ($event[5] ?? 0) === 1;
        $items = [];
        if ($sealed) {
            $items[] = $boss['pet'];
        } else {
            $items[] = self::COIN;
            if (random_int(1, 100) <= 40) {
                $items[] = self::randomBall();
            }
            if (random_int(1, 100) <= 30) {
                $items[] = self::PET_FOOD[random_int(0, count(self::PET_FOOD) - 1)];
            }
        }
        $amount = DivineTree::boost($c, self::prize((int) $c->level));   // with the Divine Tree's bonus
        $xp = (int) $c->rank >= Character::RANK_TUTOR ? 0 : \App\Game\Support\MissionRewards::battleXp($amount);   // and the weekend Double XP
        $granted = GameDb::transaction(function () use ($c, $amount, $xp, $items) {
            Wallet::addGold($c, $amount, 'dragon.battle');
            Leveling::addXp($c, $xp);

            return Rewards::grant($c, $items, 'dragon.battle');
        });
        $got = array_map(fn ($id) => preg_replace('/^([a-z]+)(\d+)$/', '$1_$2', $id), $granted['add_item_id']);
        $out = ['status' => 1, 'reward' => array_merge(['xp_' . $xp, 'gold_' . $amount], $got), 'reward_get' => $got];
        if ($granted['pets']) {
            $out['player_pet'] = $granted['pets'][0];
        }

        return $out;
    }
}
