<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * Divine Tree (Ninja Sage DivineTree, a permanent feature; settings config game.divine_tree): plant
 * one of six trees, water it until it reaches level 3, harvest its reward, plant again. Waterings:
 * a few free every game day, more for tokens. Total harvests unlock the XP & Gold bonus of every
 * battle (boost()), the Harvest Milestone rewards and a place on the Harvest Leaderboard.
 * Character state "divine.tree": {tree, level, xp, day, used, bought, extra, claimed};
 * "divine.harvests": the total (a number, so the leaderboard can sort it).
 */
class DivineTree extends Panel
{
    public const MIN_LEVEL = 10;

    public function title(): string
    {
        return 'Divine Tree';
    }

    public function available(): bool
    {
        return (int) $this->c->level >= self::MIN_LEVEL;
    }

    private static function cfg(): array
    {
        return (array) config('game.divine_tree');
    }

    public function hubCard(): ?array
    {
        return $this->card([self::cfg()['milestones'][2][1]], $this->title(), 'Plant, water and harvest your own tree!', $this->button('Open', '@open', $this->key));
    }

    private static function today(): string
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
    }

    /** The tree's state, with today's waterings counted from zero on a new game day. */
    private static function state(array $s): array
    {
        $s += ['tree' => '', 'level' => 0, 'xp' => 0, 'day' => '', 'used' => 0, 'bought' => 0, 'extra' => 0, 'claimed' => []];
        if ($s['day'] !== self::today()) {
            $s = array_merge($s, ['day' => self::today(), 'used' => 0, 'bought' => 0]);
        }

        return $s;
    }

    public static function harvests(int $characterId): int
    {
        return (int) State::get($characterId, 'divine.harvests', 0);
    }

    /** The XP & Gold bonus of a ninja's battles in percent (Ninja Sage "buffs"). */
    public static function bonus(Character $c): int
    {
        $n = self::harvests($c->id);
        $pct = 0;
        foreach ((array) self::cfg()['buffs'] as $req => $p) {
            if ($n >= (int) $req) {
                $pct = (int) $p;
            }
        }

        return $pct;
    }

    /** XP or gold of a battle with the Divine Tree bonus. */
    public static function boost(Character $c, int $amount): int
    {
        return $amount + intdiv($amount * self::bonus($c), 100);
    }

    private function free(): int
    {
        return (int) self::cfg()['waterings'][$this->premium() ? 1 : 0];
    }

    private function chances(array $s): int
    {
        return max(0, $this->free() - (int) $s['used']) + (int) $s['extra'];
    }

    /** A tree's harvest reward as a reward code ("xp%2" = 2% of the level's XP, "petfood" = one of the Pet Foods). */
    private function harvestReward(string $r): string
    {
        if (preg_match('/^xp%(\d+)$/', $r, $m)) {
            $level = (int) $this->c->level;

            return 'xp_' . max(1, intdiv((Leveling::xpForLevel($level + 1) - Leveling::xpForLevel($level)) * (int) $m[1], 100));
        }
        if ($r === 'petfood') {
            $food = (array) self::cfg()['pet_food'];

            return $food[random_int(0, count($food) - 1)];
        }

        return $r;
    }

    /** What a tree's reward shows: the Pet Food for "petfood", the XP of today's level for "xp%". */
    private function rewardIcon(string $r): array
    {
        $code = $r === 'petfood' ? (string) self::cfg()['pet_food'][0] : $this->harvestReward($r);
        $name = $r === 'petfood' ? 'Random Pet Food' : self::rewardName($code);

        return self::icon($code, (int) $this->c->gender) + ['name' => $name];
    }

    /** "boy|girl" rewards: this ninja's. */
    private function pick(string $r): string
    {
        return explode('|', $r)[(int) $this->c->gender] ?? $r;
    }

    /** The top of the Harvest Leaderboard: [{id, name, level, harvest}]. */
    public static function leaderboard(int $limit = 50): array
    {
        return GameDb::table('character_states as s')->join('characters as c', 'c.id', '=', 's.character_id')
            ->where('s.key', 'divine.harvests')->whereRaw('CAST(s.value AS UNSIGNED) > 0')
            ->orderByRaw('CAST(s.value AS UNSIGNED) DESC')->orderBy('s.updated_at')->limit($limit)
            ->get(['c.id', 'c.name', 'c.level', 's.value'])
            ->map(fn ($r) => ['id' => (int) $r->id, 'name' => (string) $r->name, 'level' => (int) $r->level, 'harvest' => (int) json_decode($r->value)])
            ->all();
    }

    public function view(string $tab): array
    {
        $cfg = self::cfg();
        $s = self::state((array) State::get($this->c->id, 'divine.tree', []));
        $harvests = self::harvests($this->c->id);
        $trees = [];
        foreach ($cfg['trees'] as [$key, $name, $desc, $reward]) {
            $trees[] = ['key' => $key, 'name' => $name, 'desc' => $desc, 'reward' => $this->rewardIcon($reward)];
        }
        $milestones = [];
        foreach ($cfg['milestones'] as $i => [$req, $reward]) {
            $r = $this->pick($reward);
            $milestones[] = ['req' => (int) $req, 'item' => self::icon($r, (int) $this->c->gender) + ['name' => self::rewardName($r, (int) $this->c->gender)],
                'claimed' => in_array($i, $s['claimed'], true), 'owned' => $this->owns($r)];
        }
        $buffs = [['req' => 0, 'pct' => 0]];
        foreach ($cfg['buffs'] as $req => $pct) {
            $buffs[] = ['req' => (int) $req, 'pct' => (int) $pct];
        }
        $level = (int) $s['level'];
        $ns = [
            'tree' => (string) $s['tree'], 'level' => $level, 'xp' => (int) $s['xp'],
            'need' => $level >= 1 && $level <= 2 ? (int) $cfg['levels'][$level - 1] : 0,
            'chances' => $this->chances($s), 'free' => $this->free(), 'price' => (int) $cfg['water_tokens'],
            'harvests' => $harvests, 'bonus' => self::bonus($this->c), 'buffs' => $buffs,
            'trees' => $trees, 'milestones' => $milestones,
            'tokens' => Wallet::tokens($this->c->user_id), 'gold' => (int) $this->c->gold,
            // the ninja frame's XP line, as the HUD shows it (this level's part)
            'me' => ['xp' => (int) $this->c->xp - Leveling::xpForLevel((int) $this->c->level),
                'need' => Leveling::xpForLevel((int) $this->c->level + 1) - Leveling::xpForLevel((int) $this->c->level)],
        ];
        if ($tab === 'nsboard') {
            $top = self::leaderboard();
            $mine = array_search($this->c->id, array_column($top, 'id'), true);

            return ['ns' => ['top' => $top, 'rank' => $mine === false ? 0 : $mine + 1, 'harvests' => $harvests]];
        }
        if ($tab === 'ns') {
            return ['ns' => $ns];
        }

        return ['info' => 'Plant a tree, water it and harvest it.', 'cards' => [], 'actions' => []];
    }

    public function act(string $action, string $arg): array
    {
        $cfg = self::cfg();
        $result = [];
        $grant = [];
        $milestone = null;
        $spend = 0;
        State::update($this->c->id, 'divine.tree', function ($s) use ($action, $arg, $cfg, &$result, &$grant, &$milestone, &$spend) {
            $s = self::state((array) $s);
            switch ($action) {
                case 'plant':
                    // DivineTree tree list: a seed when nothing grows
                    if (!ctype_digit($arg) || !isset($cfg['trees'][(int) $arg])) {
                        throw new GameError('Invalid request.');
                    }
                    if ((int) $s['level'] > 0) {
                        throw new GameError('A tree is already growing here.');
                    }

                    return array_merge($s, ['tree' => $cfg['trees'][(int) $arg][0], 'level' => 1, 'xp' => 0]);
                case 'water':
                    // DivineTree.watering: tree XP, the next level when it is full
                    if ((int) $s['level'] < 1) {
                        throw new GameError('Plant a seed first.');
                    }
                    if ((int) $s['level'] >= 3) {
                        throw new GameError('Your tree is ready: harvest it!');
                    }
                    if ($this->chances($s) < 1) {
                        throw new GameError('No watering chances left today. Buy water or come back tomorrow.');
                    }
                    if ((int) $s['used'] < $this->free()) {
                        $s['used']++;
                    } else {
                        $s['extra']--;
                    }
                    $s['xp'] += random_int((int) $cfg['xp'][0], (int) $cfg['xp'][1]);
                    while ($s['level'] < 3 && $s['xp'] >= (int) $cfg['levels'][$s['level'] - 1]) {
                        $s['xp'] -= (int) $cfg['levels'][$s['level'] - 1];
                        $s['level']++;
                    }
                    if ($s['level'] >= 3) {
                        $s['xp'] = 0;
                    }
                    $result = ['watered' => true, 'level' => (int) $s['level']];

                    return $s;
                case 'buy':
                    // DivineTree.buyWater: one watering for tokens
                    if ((int) $s['bought'] >= (int) $cfg['water_max']) {
                        throw new GameError('You cannot buy more water today.');
                    }
                    $s['bought']++;
                    $s['extra']++;
                    $spend = (int) $cfg['water_tokens'];

                    return $s;
                case 'harvest':
                    // DivineTree.claimRewards: the grown tree's reward, the ground is free again
                    if ((int) $s['level'] < 3) {
                        throw new GameError('Your tree is not grown yet.');
                    }
                    foreach ($cfg['trees'] as $t) {
                        if ($t[0] === $s['tree']) {
                            $grant = [$this->harvestReward($t[3])];
                        }
                    }

                    return array_merge($s, ['tree' => '', 'level' => 0, 'xp' => 0]);
                case 'claim':
                    // ...claimBonusRewards: a Harvest Milestone reached
                    $i = ctype_digit($arg) ? (int) $arg : -1;
                    if (!isset($cfg['milestones'][$i])) {
                        throw new GameError('Invalid request.');
                    }
                    if (in_array($i, $s['claimed'], true)) {
                        throw new GameError('You have already claimed this reward.');
                    }
                    if (self::harvests($this->c->id) < (int) $cfg['milestones'][$i][0]) {
                        throw new GameError('Harvest ' . $cfg['milestones'][$i][0] . ' times to claim this reward.');
                    }
                    $s['claimed'][] = $i;
                    $milestone = $cfg['milestones'][$i][1];

                    return $s;
            }
            throw new GameError('Invalid request.');
        }, []);

        if ($spend > 0) {
            Wallet::spend($this->c, 0, $spend, 'divine.water');
            $result['spent'] = true;
        }
        if ($grant) {
            State::update($this->c->id, 'divine.harvests', fn ($n) => (int) $n + 1, 0);
            $result['granted'] = Rewards::grant($this->c, $grant, 'divine.harvest');
        }
        if ($milestone !== null) {
            $result['granted'] = Rewards::grant($this->c, [$this->pick($milestone)], 'divine.milestone');
        }

        return $result + ['client' => ['action' => $action]];
    }
}
