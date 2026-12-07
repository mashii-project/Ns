<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\Inventory;
use App\Game\Support\Leveling;
use App\Game\Support\Rewards;
use App\Game\Ui\Panel;

/**
 * Justice Badge (Ninja Sage JusticeBadge, a permanent feature here): Justice Badges (Ninja Sage's
 * material_2110, ported as item22110 by tools/ninjasage/port_materials.py) dropped by the Eudemon
 * Garden bosses are exchanged for XP (2% of the level's XP), gold, TP or SS, at Ninja Sage's prices
 * (game_data justice_badge).
 */
class JusticeBadge extends Panel
{
    public const BADGE = 'item22110';
    /** [reward, badges]: xp in % of the level's XP */
    public const EXCHANGE = [['xp', 2, 20], ['gold', 50000, 15], ['tp', 100, 25], ['sp', 100, 30]];

    public function title(): string
    {
        return 'Justice Badge';
    }

    public function available(): bool
    {
        return (int) $this->c->level >= 10;
    }

    public function hubCard(): ?array
    {
        return $this->card([self::BADGE], $this->title(), 'Exchange the badges of the Eudemon Garden.', $this->button('Open', '@open', $this->key));
    }

    /**
     * The badge a Hunting House or Eudemon Garden win drops (Ninja Sage's rules on the screen: the
     * first 15 a game day are certain, then a lower chance). Counted per character and game day.
     */
    public static function drop(\App\Models\Character $c): array
    {
        [$daily, $chance] = (array) config('game.justice_badge');
        $today = now(config('genjutsu.game_timezone'))->toDateString();
        $got = false;
        \App\Game\Support\State::update($c->id, 'justice.badges', function ($s) use ($today, $daily, $chance, &$got) {
            $s = (array) $s;
            $n = ($s['day'] ?? '') === $today ? (int) ($s['n'] ?? 0) : 0;
            $got = $n < (int) $daily || random_int(1, 100) <= (int) $chance;

            return ['day' => $today, 'n' => $n + ($got ? 1 : 0)];
        }, []);

        return $got ? [self::BADGE] : [];
    }

    private function badges(): int
    {
        [$cat, $num] = Inventory::parse(self::BADGE);

        return $this->c->inventory()->count($cat, $num);
    }

    /** The reward code of an exchange row ("xp_1234", "gold_50000", ...). */
    private function reward(int $i): string
    {
        [$kind, $n] = self::EXCHANGE[$i];
        if ($kind === 'xp') {
            $level = (int) $this->c->level;
            $n = intdiv((Leveling::xpForLevel($level + 1) - Leveling::xpForLevel($level)) * $n, 100);
        }

        return $kind . '_' . max(1, $n);
    }

    public function view(string $tab): array
    {
        $rows = [];
        foreach (self::EXCHANGE as $i => [, , $price]) {
            $rows[] = ['label' => self::rewardName($this->reward($i)), 'price' => $price];
        }
        $ns = ['badges' => $this->badges(), 'end' => 'Permanent', 'rows' => $rows];

        return $tab === 'ns' ? ['ns' => $ns] : ['info' => 'Exchange Justice Badges.', 'cards' => [], 'actions' => []];
    }

    public function act(string $action, string $arg): array
    {
        // JusticeBadgeEvent2024.exchange
        if ($action !== 'exchange' || !ctype_digit($arg) || !isset(self::EXCHANGE[(int) $arg])) {
            throw new GameError('Invalid request.');
        }
        $i = (int) $arg;
        $price = self::EXCHANGE[$i][2];
        if ($this->badges() < $price) {
            throw new GameError("You need $price Justice Badges. The Eudemon Garden bosses drop them.");
        }
        [$cat, $num] = Inventory::parse(self::BADGE);
        $this->c->inventory()->remove($cat, $num, $price);
        $granted = Rewards::grant($this->c, [$this->reward($i)], 'justice.exchange');

        return ['granted' => $granted, 'removed' => array_fill(0, $price, self::BADGE)];
    }
}
