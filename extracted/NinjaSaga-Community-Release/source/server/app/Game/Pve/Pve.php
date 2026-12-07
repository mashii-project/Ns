<?php

namespace App\Game\Pve;

use App\Game\Seasons\Audit;
use App\Game\Amf\GameError;
use App\Game\Events\EventDrops;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\Ledger;
use App\Game\Support\Inventory;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use Illuminate\Support\Facades\Cache;

/**
 * Cooperative Hunting (PvE): quests, energy, battle rewards and the monthly score season.
 * The rooms and battles run on pvp-server, which calls start() and finish() through the
 * internal API (Internal\PveController). Settings: config game.pve.
 */
final class Pve
{
    private const ENERGY = 'pve.energy';   // {e: energy, at: time of the last refill tick}

    public static function cfg(): array
    {
        return (array) config('game.pve');
    }

    /** The panel's quest_list: one entry per boss, its four difficulties as quest_obj. */
    public static function questList(): array
    {
        $cfg = self::cfg();
        $out = [];
        foreach ((array) $cfg['bosses'] as $n => $boss) {
            $quests = [];
            foreach ((array) $cfg['difficulty'] as $d => $diff) {
                $quests[] = [
                    'quest' => (int) $n * 10 + (int) $d,
                    'energy' => array_map('intval', $diff['energy']),
                    'score' => array_map('intval', $diff['score']),
                    'xp' => (int) $diff['xp'],
                    'gold' => (int) $diff['gold'],
                    'reward' => array_values(array_merge($boss['materials'], (int) $d === 3 ? self::extremeExtras() : [])),
                ];
            }
            $out[] = ['display_boss' => [(string) $boss['enemy']], 'quest_obj' => $quests];
        }

        return $out;
    }

    /** {boss, difficulty, enemy, level, ...} of a quest id, or null. */
    public static function quest(int $quest): ?array
    {
        $cfg = self::cfg();
        $boss = $cfg['bosses'][intdiv($quest, 10)] ?? null;
        $diff = $cfg['difficulty'][$quest % 10] ?? null;
        if (!$boss || !$diff) {
            return null;
        }

        return $diff + ['quest' => $quest, 'boss' => intdiv($quest, 10), 'difficulty' => $quest % 10, 'enemy' => $boss['enemy'], 'materials' => $boss['materials']];
    }

    /** Running event pieces that drop in the hardest difficulty (Gauntlet stones), for the reward list. */
    private static function extremeExtras(): array
    {
        $out = [];
        foreach (array_keys(\App\Game\Events\Calendar::running()) as $key) {
            $drop = \App\Game\Events\EventSeeder::play($key)['drops']['pve_extreme'] ?? null;   // [[items], [min, max]]
            foreach ((array) ($drop[0] ?? []) as $item) {
                $out[] = (string) $item;
            }
        }

        return array_values(array_unique($out));
    }

    // ---- energy ------------------------------------------------------------------------------

    public static function maxEnergy(bool $premium): int
    {
        return (int) ((array) self::cfg()['energy'])[$premium ? 1 : 0];
    }

    /** ['energy' => int, 'remain' => seconds to the next refill (0 when full)] */
    public static function energy(Character $c, bool $premium): array
    {
        $s = self::refilled($c, $premium);

        return ['energy' => $s['e'], 'remain' => $s['e'] >= self::maxEnergy($premium) ? 0 : max(0, (int) self::cfg()['refill_seconds'] - (time() - $s['at']))];
    }

    private static function refilled(Character $c, bool $premium, ?array $s = null): array
    {
        $cfg = self::cfg();
        $max = self::maxEnergy($premium);
        $s ??= (array) State::get($c->id, self::ENERGY, []);
        $e = (int) ($s['e'] ?? $max);
        $at = (int) ($s['at'] ?? time());
        $every = max(1, (int) $cfg['refill_seconds']);
        if ($e >= $max) {
            return ['e' => max($e, 0), 'at' => time()];
        }
        $ticks = intdiv(time() - $at, $every);
        $e = min($max, $e + $ticks * (int) $cfg['refill_amount']);

        return ['e' => $e, 'at' => $e >= $max ? time() : $at + $ticks * $every];
    }

    /** Takes energy (throws when there is not enough). */
    public static function spendEnergy(Character $c, bool $premium, int $amount): void
    {
        State::update($c->id, self::ENERGY, function ($s) use ($c, $premium, $amount) {
            $now = self::refilled($c, $premium, (array) $s);
            if ($now['e'] < $amount) {
                throw new GameError('Energy not enough!');
            }
            $full = $now['e'] >= self::maxEnergy($premium);

            return ['e' => $now['e'] - $amount, 'at' => $full ? time() : $now['at']];
        });
    }

    public static function refillEnergy(Character $c, bool $premium): void
    {
        State::put($c->id, self::ENERGY, ['e' => self::maxEnergy($premium), 'at' => time()]);
    }

    // ---- battles -----------------------------------------------------------------------------

    /**
     * A room starts its battle: everyone must be able to fight; the host pays the create
     * energy, the others the join energy. Returns the boss and its level.
     *
     * @param  int[]  $members  character ids, the host first
     */
    public static function start(int $quest, array $members): array
    {
        $q = self::quest($quest) ?? throw new GameError('Unknown quest.');
        $chars = Character::with('user')->whereIn('id', $members)->get()->keyBy('id');
        $min = (int) self::cfg()['min_level'];
        foreach ($members as $id) {
            $c = $chars[$id] ?? throw new GameError('A ninja of this room cannot fight.');
            if ((int) $c->level < $min || $c->user?->isBanned()) {
                throw new GameError("{$c->name} cannot join Cooperative Hunting.");
            }
        }
        GameDb::transaction(function () use ($members, $chars, $q) {
            foreach ($members as $i => $id) {
                $c = $chars[$id];
                self::spendEnergy($c, $c->user->isPremium(), (int) $q['energy'][$i === 0 ? 0 : 1]);
            }
        });

        return ['enemy' => $q['enemy'], 'level' => (int) $q['level']];
    }

    /**
     * A battle ended. Winners still in the battle get gold, xp, drops and score.
     * matchKey makes a repeated report harmless. Returns the client's reward/score maps.
     *
     * @param  int[]  $members  everyone who started (the host first)
     * @param  int[]  $stayed   those still in the battle at the end
     */
    public static function finish(string $matchKey, int $quest, array $members, array $stayed, bool $won): array
    {
        $done = Cache::get('pve.finish.' . $matchKey);
        if ($done !== null) {
            return $done;
        }
        $q = self::quest($quest) ?? throw new GameError('Unknown quest.');
        $out = ['reward' => (object) [], 'score' => (object) []];
        if ($won) {
            $chars = Character::whereIn('id', $members)->get()->keyBy('id');
            $levels = $chars->pluck('level')->map(fn ($l) => (int) $l);
            [$gap, $percent] = self::cfg()['gap_bonus'];
            $bonus = $levels->count() > 1 && $levels->max() - $levels->min() >= (int) $gap ? 1 + (int) $percent / 100 : 1.0;
            $rewards = [];
            $scores = [];
            foreach ($members as $i => $id) {
                $c = $chars[$id] ?? null;
                if (!$c || !in_array($id, $stayed, true)) {
                    continue;
                }
                [$rewards[$id], $scores[$id]] = self::reward($c, $q, $i === 0, $bonus);
            }
            $out = ['reward' => (object) $rewards, 'score' => (object) $scores];
            // the party and its scores, for the season check (Seasons\Rules\SameDeviceHunting)
            GameDb::table('pve_battles')->insertOrIgnore(['season' => self::season(), 'match_key' => substr($matchKey, 0, 60), 'quest' => $quest,
                'members' => json_encode(array_values(array_map('intval', $members))), 'scores' => json_encode($scores), 'bonus' => $bonus, 'created_at' => now()]);
        }
        Cache::put('pve.finish.' . $matchKey, $out, now()->addDay());

        return $out;
    }

    /** @return array{0: string[], 1: int} the client's reward strings and the score */
    private static function reward(Character $c, array $q, bool $host, float $bonus): array
    {
        $gold = \App\Game\Ui\Panels\DivineTree::boost($c, (int) round($q['gold'] * $bonus));   // with the Divine Tree's bonus
        $xp = \App\Game\Support\MissionRewards::battleXp(\App\Game\Ui\Panels\DivineTree::boost($c, (int) round($q['xp'] * $bonus)));   // and the weekend Double XP
        [$min, $max] = $q['drops'];
        $count = random_int((int) $min, (int) $max);
        if ($bonus > 1 && random_int(1, 100) <= 50) {
            $count++;
        }
        $drops = [];
        for ($i = 0; $i < $count; $i++) {
            $drops[] = $q['materials'][array_rand($q['materials'])];
        }
        if (!empty($q['event_drops'])) {
            $drops = array_merge($drops, EventDrops::roll((string) $q['event_drops']));
        }
        $score = (int) round($q['score'][$host ? 0 : 1] * $bonus);

        GameDb::transaction(function () use ($c, $gold, $xp, $drops, $score, $q) {
            Wallet::addGold($c, $gold, 'pve.' . $q['quest']);
            if ((int) $c->rank < Character::RANK_TUTOR) {
                Leveling::addXp($c, $xp);
            }
            $inv = $c->inventory();
            foreach ($drops as $item) {
                [$cat, $num] = Inventory::parse($item) ?? throw new GameError('Unknown reward.');
                $inv->add($cat, $num);
            }
            Ledger::record($c, 'pve.reward', 0, 0, $drops);
            self::addScore($c->id, $score);
        });

        return [array_merge(['xp' . $xp, 'gold' . $gold], $drops), $score];
    }

    // ---- season ------------------------------------------------------------------------------

    public static function season(?\DateTimeInterface $at = null): string
    {
        return ($at ? \Carbon\CarbonImmutable::instance($at) : now(config('genjutsu.game_timezone')))->format('Y-m');
    }

    public static function addScore(int $characterId, int $score): void
    {
        $season = self::season();
        $now = now();
        GameDb::table('pve_scores')->upsert(
            [['season' => $season, 'character_id' => $characterId, 'score' => $score, 'battles' => 1, 'created_at' => $now, 'updated_at' => $now]],
            ['season', 'character_id'],
            ['score' => GameDb::conn()->raw('score + ' . (int) $score), 'battles' => GameDb::conn()->raw('battles + 1'), 'updated_at' => $now],
        );
    }

    /** {ranking_list: [{character_id, character_name, score}], player_own_ranking, player_score} */
    public static function ranking(string $season, ?int $characterId = null): array
    {
        $rows = GameDb::table('pve_scores as s')->join('characters as c', 'c.id', '=', 's.character_id')
            ->where('s.season', $season)->whereNull('c.deleted_at')->where('s.score', '>', 0)
            ->orderByDesc('s.score')->orderBy('s.updated_at')->limit((int) self::cfg()['ranking_size'])
            ->get(['s.character_id', 'c.name', 's.score']);
        $list = [];
        $own = 0;
        foreach ($rows as $i => $r) {
            $list[] = ['character_id' => (int) $r->character_id, 'character_name' => (string) $r->name, 'score' => (int) $r->score];
            if ($characterId !== null && (int) $r->character_id === $characterId) {
                $own = $i + 1;
            }
        }

        $score = $characterId === null ? 0 : (int) GameDb::table('pve_scores')
            ->where('season', $season)->where('character_id', $characterId)->value('score');

        return ['ranking_list' => $list, 'player_own_ranking' => $own, 'player_score' => $score];
    }

    /** The panel's reward list: [{ranking: "2-3", reward_list: ["token300", ...]}] */
    public static function seasonRewardList(): array
    {
        return array_map(fn ($t) => [
            'ranking' => $t['ranks'][0] === $t['ranks'][1] ? (string) $t['ranks'][0] : $t['ranks'][0] . '-' . $t['ranks'][1],
            'reward_list' => array_map(fn ($r) => str_replace('_', '', (string) $r), $t['rewards']),
        ], (array) self::cfg()['season_rewards']);
    }

    /** Season rewards go out through the season check (App\Game\Seasons\Audit, Kinds\HuntingKind). */
    public static function paySeasons(): int
    {
        return count(Audit::run('pve'));
    }

    // ---- reward upgrade (forge house) --------------------------------------------------------

    /** Recipes with the gender's hair: [{target, base, material: {item: n}, gold}] */
    public static function forge(Character $c): array
    {
        return array_map(function ($r) use ($c) {
            if (str_contains($r['target'], '|')) {
                $r['target'] = explode('|', $r['target'])[(int) $c->gender === 1 ? 1 : 0];
            }

            return $r + ['base' => null];
        }, (array) self::cfg()['forge']);
    }

    /** "item951" -> "item_951" (the panel's id style) */
    public static function clientId(string $id): string
    {
        return preg_replace('/^([a-z]+)(\d+)$/', '$1_$2', $id);
    }

    /** The character's PvE materials: ["item_951:12", ...] */
    public static function materials(Character $c): array
    {
        $out = [];
        $inv = $c->inventory();
        foreach ((array) self::cfg()['bosses'] as $boss) {
            foreach ($boss['materials'] as $item) {
                [$cat, $num] = Inventory::parse($item);
                $n = $inv->count($cat, $num);
                if ($n > 0) {
                    $out[] = self::clientId($item) . ':' . $n;
                }
            }
        }

        return $out;
    }

    public static function enemyName(string $enemy): string
    {
        return (string) (GameData::get('enemies')[$enemy]['name'] ?? $enemy);
    }
}
