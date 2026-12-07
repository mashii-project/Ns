<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventSeeder;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Leveling;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * Monster Hunter (Ninja Sage MonsterHunter, a permanent feature; calendar row gj.monster_hunter):
 * the day's mysterious boss, fought with energy that refills at 00:00 game time (10 battles a day,
 * the rules on Ninja Sage's screen). A win gives gold and XP of level * 2500 / 40 and the Monster
 * Hunter materials, which forge the Ninja Sage Monster Hunter gear in the Material House (events
 * play 'forge', through EventForge). The battle is a boss battle on Ninja Sage's mission_1024
 * background; the running battle: BattleGuard "monster", ref = the boss.
 */
class MonsterHunter extends Panel
{
    public const EVENT = 'gj.monster_hunter';
    public const MIN_LEVEL = 10;
    /** Ninja Sage's battle background (tools/client-build/ns-panels.mjs BGS) and a 3.3 one if it fails. */
    private const BG = 'gj/ns/bg/mission_1024.swf';

    public function title(): string
    {
        return 'Monster Hunter';
    }

    public function available(): bool
    {
        return (int) $this->c->level >= self::MIN_LEVEL && Calendar::active(self::EVENT);
    }

    public static function cfg(): array
    {
        return EventSeeder::play(self::EVENT);
    }

    public function hubCard(): ?array
    {
        return $this->card(array_column((array) self::cfg()['drops'], 0), $this->title(), 'Hunt the mysterious boss of the day!', $this->button('Open', '@open', $this->key));
    }

    private static function today(): CarbonImmutable
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone'))->startOfDay();
    }

    /** The day's boss ("Mysterious Boss Changed Everyday"): the same for everyone, the next one at 00:00. */
    public static function boss(?CarbonImmutable $day = null): string
    {
        $bosses = array_values((array) (self::cfg()['bosses'] ?? []));
        $n = intdiv(($day ?? self::today())->getTimestamp(), 86400);

        return $bosses ? (string) $bosses[$n % count($bosses)] : '';
    }

    /** Energy left today: full again at 00:00 game time. */
    private function energy(): int
    {
        $s = (array) State::get($this->c->id, 'monster.energy', []);

        return ($s['day'] ?? '') === self::today()->toDateString() ? (int) $s['energy'] : (int) self::cfg()['energy_max'];
    }

    /** Ninja Sage's gold and XP of a win: level * 2500 / 40. */
    private static function prize(int $level): int
    {
        return intdiv($level * 2500, 40);
    }

    public function view(string $tab): array
    {
        $boss = self::boss();
        $lv = (int) $this->c->level;
        $ns = [
            'energy' => $this->energy(), 'max' => (int) self::cfg()['energy_max'], 'cost' => (int) self::cfg()['energy_cost'],
            'boss' => ['id' => $boss, 'name' => (string) (GameData::get('enemies')[$boss]['name'] ?? ''), 'art' => 'gj/ns/bosses/' . $boss . '.png'],
            'level' => [$lv, $lv + 5], 'gold' => self::prize($lv), 'xp' => self::prize($lv),
            'rewards' => array_map(fn ($d) => self::icon($d[0], (int) $this->c->gender) + ['name' => self::rewardName($d[0])], self::cfg()['drops']),
            'tokens' => Wallet::tokens($this->c->user_id), 'gold_now' => (int) $this->c->gold,
        ];
        if ($tab === 'ns') {
            return ['ns' => $ns];
        }

        return ['info' => 'Fight the mysterious boss of the day: ' . $ns['boss']['name'] . '.',
            'cards' => [$this->card(array_column(self::cfg()['drops'], 0), $ns['boss']['name'], "Energy {$ns['energy']}/{$ns['max']}")],
            'actions' => []];
    }

    public function act(string $action, string $arg): array
    {
        // MonsterHunterEvent2023.startBattle: energy for one battle against the day's boss
        if ($action !== 'fight' || $arg !== '') {
            throw new GameError('Invalid request.');
        }
        $boss = self::boss();
        if ($boss === '' || !isset(GameData::get('enemies')[$boss])) {
            throw new GameError('The boss is not here today. Come back later!');
        }
        $cfg = self::cfg();
        $today = self::today()->toDateString();
        State::update($this->c->id, 'monster.energy', function ($s) use ($cfg, $today) {
            $s = (array) $s;
            $energy = ($s['day'] ?? '') === $today ? (int) $s['energy'] : (int) $cfg['energy_max'];
            if ($energy < (int) $cfg['energy_cost']) {
                throw new GameError('Not enough energy. It refills at 00:00 server time.');
            }

            return ['day' => $today, 'energy' => $energy - (int) $cfg['energy_cost']];
        }, []);
        BattleGuard::start($this->c, 'monster', $boss);
        Ledger::record($this->c, 'monster.fight', 0, 0, []);

        return ['battle' => ['enemies' => [$boss], 'bg' => 1, 'nsbg' => self::BG]];
    }

    /**
     * ItemDAO.getBossReward for a running Monster Hunter battle; null when the battle is not one.
     * A win: the gold and XP the screen shows and the drops (MonsterHunterEvent2023.finishBattle).
     */
    public static function bossReward(Context $ctx, Character $c, array $bosses, bool $won): ?array
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'monster') {
            return null;
        }
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        $ref = BattleGuard::finishAny($c, 'monster', $won ? 4.0 : 0.0);
        if ($ref === null || !$won || $bosses !== [$ref] || !\App\Game\Support\BattleAudit::check($ctx, $c, 'monster', $ref, 5)) {
            return $none;
        }
        $items = [];
        foreach ((array) self::cfg()['drops'] as [$item, $chance]) {
            if (random_int(1, 100) <= (int) $chance) {
                $items[] = $item;
            }
        }
        $amount = DivineTree::boost($c, self::prize((int) $c->level));   // with the Divine Tree's bonus
        $xp = (int) $c->rank >= Character::RANK_TUTOR ? 0 : \App\Game\Support\MissionRewards::battleXp($amount);   // and the weekend Double XP
        $granted = GameDb::transaction(function () use ($c, $amount, $xp, $items) {
            Wallet::addGold($c, $amount, 'monster.battle');
            Leveling::addXp($c, $xp);

            return Rewards::grant($c, $items, 'monster.battle');
        });
        $got = array_map(fn ($id) => preg_replace('/^([a-z]+)(\d+)$/', '$1_$2', $id), $granted['add_item_id']);

        return ['status' => 1, 'reward' => array_merge(['xp_' . $xp, 'gold_' . $amount], $got), 'reward_get' => $got];
    }
}
