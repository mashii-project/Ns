<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use Carbon\CarbonImmutable;

/**
 * Dragon Gacha (Ninja Sage DragonGacha, a permanent feature): draws for Dragon Coins (3.3's
 * item773, dropped by the dragons of Dragon Hunt) or tokens, from Ninja Sage's three prize lists
 * moved to 3.3's items (gamedata ns/dragon.json "gacha"). Gear owned already never drops again.
 * Big prizes (top and middle list) go to the global history (gj_feed "gacha_dragon").
 */
class DragonGacha extends Panel
{
    /** DragonGacha.PRICE_TOKENS / PRICE_COINS: [price, draws] by button. */
    public const TOKENS = [1 => 25, 2 => 50, 6 => 125];   // six draws for the price of five (Ninja Sage's 250 was ten draws' price)
    public const COINS = [1 => 1, 2 => 2];
    /** Chances of the lists in a draw (of 100). */
    public const TIERS = ['top' => 3, 'mid' => 17, 'common' => 80];

    public function title(): string
    {
        return 'Dragon Gacha';
    }

    public function available(): bool
    {
        return (int) $this->c->level >= DragonHunt::MIN_LEVEL;
    }

    private static function pool(): array
    {
        return (array) (DragonHunt::data()['gacha'] ?? []);
    }

    private function coins(): int
    {
        [$cat, $num] = Inventory::parse(DragonHunt::COIN);

        return $this->c->inventory()->count($cat, $num);
    }

    public function hubCard(): ?array
    {
        $top = self::pool()['top'] ?? [];

        return $this->card([$top[1] ?? 'token100'], $this->title(), 'Dragon pets, zodiac gear and Dragon Balls.',
            $this->button('Open', '@open', $this->key));
    }

    public function view(string $tab): array
    {
        $prizes = fn (array $ids) => array_map(fn ($r) => ['items' => $this->icons([$r]), 'owned' => $this->owns($r)], $ids);
        $pool = self::pool();
        $ns = [
            'title' => 'Dragon Gacha Draw', 'subtitle' => 'Permanent Feature',
            'coins' => $this->coins(), 'tokens' => Wallet::tokens($this->c->user_id),
            'price_tokens' => array_values(self::TOKENS), 'price_coins' => array_values(self::COINS),
            'top' => $prizes($pool['top'] ?? []), 'mid' => $prizes($pool['mid'] ?? []), 'common' => $prizes($pool['common'] ?? []),
            'global' => $this->history(),
        ];
        if ($tab === 'ns') {
            return ['ns' => $ns];
        }

        return ['info' => 'Draw with Dragon Coins or tokens.', 'cards' => [], 'actions' => []];
    }

    private function history(): array
    {
        $rows = GameDb::table('gj_feed as f')->leftJoin('characters as c', 'c.id', '=', 'f.character_id')
            ->where('f.kind', $this->key)->orderByDesc('f.id')->limit(35)
            ->get(['f.character_id', 'f.character_name', 'f.reward', 'f.created_at', 'c.level']);

        return $rows->map(fn ($r) => [
            'id' => (int) $r->character_id, 'name' => (string) $r->character_name, 'level' => (int) ($r->level ?? 0),
            'reward' => self::icon((string) $r->reward, (int) $this->c->gender),
            'at' => CarbonImmutable::parse($r->created_at)->setTimezone(config('genjutsu.game_timezone'))->format('d/m/Y H:i'),
        ])->all();
    }

    public function act(string $action, string $arg): array
    {
        // DragonHuntEvent.getGachaRewards(type, qty)
        if ($action !== 'draw' || !preg_match('/^(coins|tokens)\.(\d)$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $n = (int) $m[2];
        if ($m[1] === 'coins') {
            if (!isset(self::COINS[$n])) {
                throw new GameError('Invalid request.');
            }
            [$cat, $num] = Inventory::parse(DragonHunt::COIN);
            if ($this->coins() < self::COINS[$n]) {
                throw new GameError('You need ' . self::COINS[$n] . ' Dragon Coin' . (self::COINS[$n] > 1 ? 's' : '') . '. Dragons drop them in Dragon Hunt.');
            }
            $this->c->inventory()->remove($cat, $num, self::COINS[$n]);
            $removed = array_fill(0, self::COINS[$n], DragonHunt::COIN);
        } else {
            if (!isset(self::TOKENS[$n])) {
                throw new GameError('Invalid request.');
            }
            Wallet::spend($this->c, 0, self::TOKENS[$n], 'gacha_dragon.draw' . $n);
            $removed = [];
        }

        $won = [];
        $big = [];
        for ($i = 0; $i < $n; $i++) {
            [$tier, $r] = $this->roll($won);
            $won[] = $r;
            if ($tier !== 'common') {
                $big[] = $r;
            }
        }
        $granted = Rewards::grant($this->c, $won, 'gacha_dragon.' . $m[1]);
        foreach ($big as $r) {
            GameDb::table('gj_feed')->insert(['kind' => $this->key, 'character_id' => $this->c->id,
                'character_name' => mb_substr((string) $this->c->name, 0, 40), 'reward' => $r,
                'currency' => $m[1], 'draws' => $n, 'created_at' => now()]);
        }

        return ['granted' => $granted, 'removed' => $removed, 'client' => ['rewards' => $this->icons($won)]];
    }

    /** One draw: [tier, reward]. Gear owned (or just won) is skipped; an empty list falls to the next. */
    private function roll(array $won): array
    {
        $pool = self::pool();
        $x = random_int(1, array_sum(self::TIERS));
        $tier = 'common';
        foreach (self::TIERS as $t => $w) {
            if (($x -= $w) <= 0) {
                $tier = $t;
                break;
            }
        }
        foreach (['top', 'mid', 'common'] as $t) {
            if ($t !== $tier) {
                continue;
            }
            $left = array_values(array_filter($pool[$t] ?? [], fn ($r) => !$this->owns($r) && !in_array($r, $won, true)));
            if ($left) {
                return [$t, $left[random_int(0, count($left) - 1)]];
            }
            $tier = $t === 'top' ? 'mid' : 'common';
        }
        $common = $pool['common'];

        return ['common', $common[random_int(0, count($common) - 1)]];
    }
}
