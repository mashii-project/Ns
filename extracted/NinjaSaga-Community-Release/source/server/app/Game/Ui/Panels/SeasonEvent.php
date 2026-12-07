<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Events\EventBattles;
use App\Game\Events\EventEnergy;
use App\Game\Support\GameData;
use App\Game\Support\NsPools;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\Character;
use App\Models\User;

/**
 * A season event in the style of Ninja Sage's event menus (Christmas, Halloween, Feast of
 * Gratitude, Summer, Independence...): fight the event's enemies for Event Points (hearts as
 * energy, one back every refill_seconds), claim prizes for the points earned and spend them in
 * the event shop. Enemies and prizes are picked by themselves for every run of the event from the
 * enemies and items ported from Ninja Sage that match its theme. Settings: gjui.events.<key>
 * over gjui.event_defaults; the calendar row "gj.<key>" decides when it runs.
 * Battles go through EventBattles (energy, BattleGuard, ItemDAO.getBossReward), points through
 * battleDrops. Character state "season.<event>.<run>": {points, total, claimed: [...], bought: [...]}.
 */
class SeasonEvent extends Panel
{
    /** Events with a Ninja Sage menu of their own (client: Panel.GJ_NS_SEASON). */
    private const OWN_MENU = ['ev_halloween', 'ev_christmas', 'ev_underworld', 'ev_thanksgiving', 'ev_kyunoki'];

    public function title(): string
    {
        return (string) self::cfg($this->key)['title'];
    }

    public static function cfg(string $key): array
    {
        return array_replace((array) config('gjui.event_defaults'), (array) config("gjui.events.$key"));
    }

    private function eventKey(): string
    {
        return 'gj.' . $this->key;
    }

    public function available(): bool
    {
        return Calendar::run($this->eventKey()) !== null;
    }

    // ---- the run: enemies and prizes ---------------------------------------------------------

    /** [panel key, calendar occurrence, seed] of a running event, or null. */
    private static function run(string $eventKey): ?array
    {
        $occ = Calendar::current($eventKey);

        return $occ ? [substr($eventKey, 3), $occ, crc32($eventKey . EventBattles::occurrenceId($occ))] : null;
    }

    /**
     * Ninja Sage's own data of the event (tools/ninjasage/port_events.py, gamedata ns/events.json):
     * bosses, battle milestones, reward preview, training jutsu; null when it has no bosses.
     */
    public static function ns(string $key): ?array
    {
        static $all = null;
        if ($all === null) {
            $file = GameData::dir() . '/ns/events.json';
            $all = is_file($file) ? (array) json_decode((string) file_get_contents($file), true) : [];
        }
        $ev = $all[$key] ?? null;

        return $ev && !empty($ev['bosses']) ? $ev : null;
    }

    /** Points / coin tier of a battle: 0 easy, 1 hard, 2 the boss (the last battle). */
    public static function tier(int $slot, int $count): int
    {
        return $slot >= $count - 1 ? 2 : ($count > 2 && $slot * 2 >= $count - 1 ? 1 : 0);
    }

    /**
     * The battles of a run (enemy ids joined by ","): Ninja Sage's bosses of the event, or one
     * enemy, two enemies and a boss picked from the themed enemies.
     */
    public static function slots(string $key, int $seed): array
    {
        if ($ns = self::ns($key)) {
            return array_map(fn ($b) => ['enemy' => implode(',', $b['enemies'])], $ns['bosses']);
        }
        $cfg = self::cfg($key);
        $file = GameData::dir() . '/ns/enemies.json';
        $all = is_file($file) ? (array) json_decode((string) file_get_contents($file), true) : [];
        $themed = array_filter($all, fn ($e) => preg_match((string) $cfg['enemies'], (string) $e['name']));
        $pool = $themed ?: $all;
        // the event's own villain fights as the boss when it names one ('boss')
        $named = !empty($cfg['boss']) ? array_values(array_filter($all, fn ($e) => preg_match((string) $cfg['boss'], (string) $e['name']))) : [];
        $pool = array_filter($pool, fn ($e) => !in_array($e, $named, true));
        $normal = array_values(array_filter($pool, fn ($e) => empty($e['gj_boss'])));
        $boss = $named ?: array_values(array_filter($pool, fn ($e) => !empty($e['gj_boss'])));
        $normal = $normal ?: $boss;
        $boss = $boss ?: $normal;
        $one = NsPools::pickMany($normal, $seed % 100000, 1, 3);
        $a = $one[0]['id'] ?? 'enemy1';
        $b = $one[1]['id'] ?? $a;
        $c = $one[2]['id'] ?? $b;
        $big = NsPools::pick($boss, $seed % 100000, 7)['id'] ?? $c;

        return [['enemy' => $a], ['enemy' => "$b,$c"], ['enemy' => $big]];
    }

    /** The boss page line of a damage battle (Ninja Sage's "Total Damage" rewards). */
    private function damageLine(int $best): string
    {
        $d = self::damageCfg($this->key);
        $k = $this->premium() ? 1.2 : 1;
        $parts = [];
        foreach ($d['tiers'] as $i => $t) {
            $parts[] = number_format($t) . ' damage: +' . (int) round($d['points'][$i + 1] * $k);
        }

        return 'Alone, ' . $d['turns'] . ' turns: the damage you deal decides your Event Points (' . implode(', ', $parts)
            . '; less: +' . (int) round($d['points'][0] * $k) . '). Your best: ' . number_format($best) . '.';
    }

    /** events.play-style settings of a running season event (EventSeeder::play). */
    public static function play(string $eventKey): array
    {
        $key = substr($eventKey, 3);
        $cfg = self::cfg($key);
        $run = self::run($eventKey);

        return [
            'slots' => $run ? self::slots($key, $run[2]) : [],
            'hearts' => $cfg['hearts'], 'refill_seconds' => $cfg['refill_seconds'], 'energy_cost' => 1,
            'xp_per_level' => $cfg['xp_per_level'], 'gold_per_level' => $cfg['gold_per_level'],
            'drops' => self::class . '::battleDrops',
            'no_energy' => 'You have no Hearts left. They come back by themselves, or refill them in the event window.',
            'gj_points' => $cfg['points'], 'gj_event' => $eventKey,
        ] + (!empty(self::ns($key)['damage']) ? ['gj_damage' => self::damageCfg($key)] : []);
    }

    /**
     * A damage battle (Ninja Sage's Ramadhan): the ninja alone for 'turns' turns; Event Points by the
     * damage done ('tiers', Ninja Sage's; 'points': below the first tier, then at each tier).
     */
    public static function damageCfg(string $key): array
    {
        $ns = (array) (self::ns($key)['damage'] ?? []);

        return ['turns' => (int) ($ns['turns'] ?? 7), 'tiers' => array_map('intval', (array) ($ns['tiers'] ?? [])),
            'points' => array_map('intval', (array) (self::cfg($key)['damage_points'] ?? [10, 20, 35, 50]))];
    }

    /** Event Points of a damage battle: the highest tier the damage reached. */
    public static function damagePoints(array $dcfg, int $damage): int
    {
        $tier = count(array_filter($dcfg['tiers'], fn ($t) => $damage >= $t));

        return (int) ($dcfg['points'][$tier] ?? end($dcfg['points']));
    }

    /**
     * A won event battle (EventBattles::bossReward): Event Points, a kill and a battle; the items are
     * the boss's Ninja Sage drops (ns bosses[].drops: the Anniversary's Lucky Gods drop their treasure).
     */
    public static function battleDrops(Character $c, User $user, array $cfg, int $slot = 0): array
    {
        $run = self::run((string) $cfg['gj_event']);
        $drops = [];
        if ($run) {
            $drops = array_values((array) (self::ns(substr((string) $cfg['gj_event'], 3))['bosses'][$slot]['drops'] ?? []));
            $tier = self::tier($slot, count((array) ($cfg['slots'] ?? [])));
            $damage = isset($cfg['gj_damage_done']) ? (int) $cfg['gj_damage_done'] : null;
            $base = $damage !== null ? self::damagePoints((array) $cfg['gj_damage'], $damage) : (((array) $cfg['gj_points'])[$tier] ?? 10);
            $n = (int) round($base * ($user->isPremium() ? 1.2 : 1));
            $gift = (array) (self::ns(substr((string) $cfg['gj_event'], 3))['gift'] ?? []);
            $giftNow = false;
            State::update($c->id, self::stateKey((string) $cfg['gj_event'], $run), function ($s) use ($n, $slot, $damage, $gift, &$giftNow) {
                $s = (array) $s;
                if ($damage !== null) {
                    $s['best'] = max((int) ($s['best'] ?? 0), $damage);
                }
                // Ninja Sage's free outfit (and pet) of the event: once, with the first win
                if ($gift && empty($s['gift'])) {
                    $s['gift'] = true;
                    $giftNow = true;
                }
                $s['points'] = (int) ($s['points'] ?? 0) + $n;
                $s['total'] = (int) ($s['total'] ?? 0) + $n;
                $s['battles'] = (int) ($s['battles'] ?? 0) + 1;
                $kills = (array) ($s['kills'] ?? []);
                $kills[$slot] = (int) ($kills[$slot] ?? 0) + 1;
                $s['kills'] = $kills;

                return $s;
            }, []);
            // the season's gacha coins (Ninja Sage: "Drop item in Limited Event")
            DailyGacha::battleCoins($user->id, substr((string) $cfg['gj_event'], 3), $tier);
            if ($giftNow) {
                \App\Game\Services\MailService::send($c, 'Event gift', 'A free outfit for joining the '
                    . self::cfg(substr((string) $cfg['gj_event'], 3))['title'] . '. Enjoy it, ninja!', $gift);
            }
        }

        return $drops;
    }

    private static function stateKey(string $eventKey, array $run): string
    {
        return "season.$eventKey." . EventBattles::occurrenceId($run[1]);
    }

    /** A themed item for a prize word (NsPools::prize); any other id as it is. */
    private function prize(string $r, int $seed, int $salt): array
    {
        return NsPools::prize($r, $seed, $salt, (string) self::cfg($this->key)['items']);
    }

    /** points => rewards of this run */
    private function milestones(int $seed): array
    {
        $out = [];
        $i = 0;
        foreach ((array) self::cfg($this->key)['milestones'] as $points => $rewards) {
            $list = [];
            foreach ((array) $rewards as $r) {
                array_push($list, ...$this->prize((string) $r, $seed, 50 + $i++));
            }
            $out[(int) $points] = $list;
        }

        return $out;
    }

    /** [[rewards, price in points], ...] of this run */
    private function shop(int $seed): array
    {
        $out = [];
        foreach ((array) self::cfg($this->key)['shop'] as $i => [$r, $price]) {
            $out[] = [$this->prize((string) $r, $seed, 80 + $i), (int) $price];
        }

        return $out;
    }

    /** The run's event jutsu (Ninja Sage's event training shops): themed jutsu sold for tokens. */
    private function jutsu(int $seed): array
    {
        $out = [];
        for ($i = 0; $i < (int) self::cfg($this->key)['jutsu']; $i++) {
            $id = $this->prize('skill', $seed, 120 + $i)[0];
            if (!in_array($id, $out, true)) {
                $out[] = $id;
            }
        }

        return $out;
    }

    private function jutsuPrice(): int
    {
        return (int) (self::cfg($this->key)['jutsu_price'][$this->premium() ? 1 : 0] ?? 1490);
    }

    private function state(array $run): array
    {
        $s = (array) State::get($this->c->id, self::stateKey($this->eventKey(), $run), []);

        return ['points' => (int) ($s['points'] ?? 0), 'total' => (int) ($s['total'] ?? 0),
            'claimed' => array_map('intval', (array) ($s['claimed'] ?? [])), 'bought' => array_map('intval', (array) ($s['bought'] ?? [])),
            'battles' => (int) ($s['battles'] ?? 0), 'kills' => array_map('intval', (array) ($s['kills'] ?? [])),
            'mclaimed' => array_map('intval', (array) ($s['mclaimed'] ?? [])), 'pbought' => array_map('strval', (array) ($s['pbought'] ?? [])),
            'best' => (int) ($s['best'] ?? 0)];   // a damage battle's best damage
    }

    /** Ninja Sage locks the last boss (Halloween's Pumpkin King) until the others are beaten often enough. */
    private function finalLocked(array $s, int $count): bool
    {
        if ($count < 4) {
            return false;
        }
        $others = array_sum(array_map(fn ($i) => $s['kills'][$i] ?? 0, range(0, $count - 2)));

        return $others < (int) self::cfg($this->key)['final_unlock'];
    }

    /**
     * Battle milestones [{req, rewards}]: Ninja Sage's, or (events without its data) this run's
     * prizes at battle counts like Ninja Sage's.
     */
    private function nsMilestones(int $seed): array
    {
        if (!empty(self::ns($this->key)['milestones'])) {
            return self::ns($this->key)['milestones'];
        }
        $reqs = [10, 30, 60, 100, 150, 220, 300, 400];
        $out = [];
        foreach (array_values($this->milestones($seed)) as $i => $rewards) {
            $out[] = ['req' => $reqs[$i] ?? 400 + 100 * $i, 'rewards' => $rewards];
        }

        return $out;
    }

    /** The Reward List {hair, set, back, weapon, skill: [ids]}: Ninja Sage's, or themed items of this run. */
    private function nsPreview(int $seed): array
    {
        if (!empty(self::ns($this->key)['preview'])) {
            return self::ns($this->key)['preview'];
        }
        $out = [];
        foreach (['hair' => 'hair', 'set' => 'costume', 'back' => 'back', 'weapon' => 'weapon', 'skill' => 'skill'] as $cat => $word) {
            $ids = [];
            for ($i = 0; $i < 6 && count($ids) < 3; $i++) {
                $id = $this->prize($word, $seed, 300 + crc32($cat) % 50 + $i)[0] ?? null;
                if ($id !== null && !in_array($id, $ids, true) && preg_match('/^(hair|set|back|wpn|skill)\d+$/', $id)) {
                    $ids[] = $id;
                }
            }
            $out[$cat] = $ids;
        }

        return $out;
    }

    /** Reward List price in Event Points of a preview category (Ninja Sage sells these in its Material Market). */
    private function previewPrice(string $cat): int
    {
        return (int) (((array) self::cfg($this->key)['preview_price'])[$cat] ?? 500);
    }

    /** The event's training jutsu: [[id, name, tokens], ...] (Ninja Sage's own prices, else ours). */
    /**
     * A training jutsu the ninja has: in Ninja Sage's own training lists each jutsu after the
     * first is the one before it upgraded and takes its place, so a later one counts too.
     */
    private function trainingOwned(array $list, int $i): bool
    {
        foreach ($list as $j => $t) {
            if (($j === $i || ($j > $i && $this->trainingChain())) && $this->owns($t[0])) {
                return true;
            }
        }

        return false;
    }

    /** The running seasonal gacha whose coins this event's battles drop ('' = none). */
    private function seasonGacha(): string
    {
        foreach ((array) config('gjui.seasonal') as $gk => $g) {
            if (($g['coins_from'] ?? '') === $this->key && Calendar::run((string) $g['event']) !== null) {
                return $gk;
            }
        }

        return '';
    }

    // ---- the minigame (Ninja Sage's Pet Frenzy in ChristmasMenu): its own hearts, a round of
    // ---- seconds started here and finished with the score, rewards by its rank ----

    private static function mgCfg(): array
    {
        $cfg = (array) config('gjui.event_defaults.minigame');

        return $cfg + ['no_energy' => 'You have no minigame Hearts left. They come back by themselves, or refill them.'];
    }

    private function mgEnergy(array $run): array
    {
        return EventEnergy::status($this->c, $this->user, $this->eventKey() . '.minigame', self::mgCfg(), EventBattles::occurrenceId($run[1]));
    }

    /** Pet Frenzy.getRank */
    private static function mgRank(int $score): string
    {
        foreach (['E' => 20, 'D' => 40, 'C' => 60, 'B' => 80, 'A' => 120] as $rank => $top) {
            if ($score <= $top) {
                return $rank;
            }
        }

        return 'S';
    }

    private function minigameData(array $run): array
    {
        $e = $this->mgEnergy($run);

        // Pet Frenzy is Christmas's: the events that borrow it play on their bosses' Ninja Sage
        // battle background instead of its snow
        $bg = in_array($this->key, self::OWN_MENU, true) ? '' : (string) (self::ns($this->key)['bosses'][0]['bg'] ?? '');

        return ['energy' => $e['n'], 'max' => $e['max'], 'refill' => $e['refill'], 'refill_tokens' => (int) self::mgCfg()['refill_tokens'],
            'seconds' => (int) self::mgCfg()['seconds'], 'essence' => $this->icons(['item500']),
            'bg' => $bg !== '' ? 'gj/ns/bg/' . $bg . '.swf' : ''];
    }

    /** [{label, art, open}] of config 'extras' that work now (a window that is open, a minigame the event has). */
    private function extras(): array
    {
        $out = [];
        foreach ((array) (self::cfg($this->key)['extras'] ?? []) as $x) {
            $open = (string) ($x['open'] ?? '');
            $ok = match (true) {
                $open === 'minigame' => !empty(self::ns($this->key)['minigame']),
                str_starts_with($open, 'gjui:') => config('gjui.panels.' . substr($open, 5)) !== null
                    && \App\Game\Ui\Panels::get(substr($open, 5), $this->c, $this->user)->available(),
                $open === 'side:Panel_Sixth_Anniversary_2015_wishing_tree' => \App\Game\Services\WishingTreeService::out(),
                str_starts_with($open, 'side:') => true,
                default => false,
            };
            if ($ok) {
                $out[] = ['label' => (string) $x['label'], 'art' => (string) ($x['art'] ?? ''), 'open' => $open];
            }
        }

        return $out;
    }

    /** The New Year the gift is for (the coming one; in January this one) and whether it is New Year's Day (game time). */
    private static function newYear(): array
    {
        $now = Calendar::now();

        return ['year' => $now->month === 1 ? $now->year : $now->year + 1, 'today' => $now->month === 1 && $now->day === 1];
    }

    /** Is the training list Ninja Sage's own (an upgrade chain), not jutsu picked for the event? */
    private function trainingChain(): bool
    {
        return !empty(self::ns($this->key)['training']);
    }

    private function training(int $seed): array
    {
        if (!empty(self::ns($this->key)['training'])) {
            return array_map(fn ($t) => [$t['id'], $t['name'], (int) ($t['price'][$this->premium() ? 1 : 0] ?? $t['price'][0])], self::ns($this->key)['training']);
        }

        return array_map(fn ($id) => [$id, (string) (NsPools::ported('skills')[$id]['name'] ?? $id), $this->jutsuPrice()], $this->jutsu($seed));
    }

    /**
     * What Ninja Sage's event menus show (the client ports of HalloweenMenu, ChristmasMenu, ...):
     * bosses with level, gold, XP, kills and lock; hearts; battle milestones; the reward list
     * (bought with Event Points); training jutsu; the season gacha.
     */
    private function nsData(array $run): array
    {
        $cfg = self::cfg($this->key);
        $ns = self::ns($this->key);
        $s = $this->state($run);
        $e = $this->energy($run);
        $lv = (int) $this->c->level;
        $slots = self::slots($this->key, $run[2]);
        $bosses = [];
        foreach ($slots as $i => $slot) {
            $b = $ns['bosses'][$i] ?? null;
            $ids = explode(',', $slot['enemy']);
            $bosses[] = [
                'name' => (string) ($b['name'] ?? $this->enemyNames($slot['enemy'])), 'desc' => (string) ($b['desc'] ?? ''),
                'enemies' => $ids, 'level' => [$lv + (int) ($b['levels'][0] ?? 0), $lv + (int) ($b['levels'][1] ?? 5)],
                'gold' => (int) $cfg['gold_per_level'] * $lv, 'xp' => (int) $cfg['xp_per_level'] * $lv,
                'points' => (int) round(((array) $cfg['points'])[self::tier($i, count($slots))] * ($this->premium() ? 1.2 : 1)),
                'kills' => (int) ($s['kills'][$i] ?? 0),
                // a damage battle: its turns and tiers instead of a fixed number of points a win
                'line' => !empty($ns['damage']) ? $this->damageLine((int) ($s['best'] ?? 0)) : null,
                'locked' => $i === count($slots) - 1 && $this->finalLocked($s, count($slots)),
                // the boss drawn for the menus that borrow Ninja Sage's (tools/ninjasage/boss_art.py)
                'art' => 'gj/ns/bosses/' . $ids[0] . '.png',
                // what every win drops (Ninja Sage's boss rewards: the Lucky Gods' treasures)
                'drops' => $this->icons((array) ($b['drops'] ?? [])),
            ];
        }
        $milestones = [];
        foreach ($this->nsMilestones($run[2]) as $m) {
            $milestones[] = ['req' => (int) $m['req'], 'items' => $this->icons($m['rewards']), 'claimed' => in_array((int) $m['req'], $s['mclaimed'], true)];
        }
        $preview = [];
        foreach ($this->nsPreview($run[2]) as $cat => $ids) {
            $preview[$cat] = array_map(fn ($id) => ['items' => $this->icons([$id]), 'owned' => $this->owns($id), 'price' => $this->previewPrice($cat)], array_slice($ids, 0, 4));
        }
        $gacha = $this->seasonGacha();

        return [
            'title' => $this->title(), 'points' => $s['points'], 'battles' => $s['battles'],
            'energy' => $e['n'], 'energy_max' => $e['max'], 'refill' => (int) $cfg['refill_tokens'], 'next_heart' => $e['refill'],
            'final_unlock' => (int) $cfg['final_unlock'],
            'bosses' => $bosses, 'milestones' => $milestones, 'preview' => $preview,
            'training' => array_map(fn ($t, $i) => ['items' => $this->icons([$t[0]]), 'name' => $t[1], 'price' => $t[2], 'owned' => $this->trainingOwned($this->training($run[2]), $i),
                'prices' => array_map('intval', (array) ($ns['training'][$i]['price'] ?? [$t[2], $t[2]]))], $this->training($run[2]), array_keys($this->training($run[2]))),
            'tokens' => Wallet::tokens($this->c->user_id), 'emblem' => $this->premium(),
            'minigame' => !empty($ns['minigame']) ? $this->minigameData($run) : null,
            // Christmas's New Year gift (NewYear2026.claim): free, once; gone once any of it is owned
            'new_year' => !empty($ns['new_year']) ? ['items' => $this->icons($ns['new_year']), 'year' => self::newYear()['year'],
                'claimed' => !empty(State::get($this->c->id, self::stateKey($this->eventKey(), $run), [])['new_year'])
                    || collect($ns['new_year'])->contains(fn ($r) => $this->owns($r))] : null,
            'package' => !empty($ns['package']) ? ['name' => $ns['package']['name'], 'items' => $this->icons($ns['package']['rewards']),
                'prices' => array_map('intval', $ns['package']['price']), 'bought' => !empty(State::get($this->c->id, self::stateKey($this->eventKey(), $run), [])['package'])] : null,
            'gacha' => $gacha, 'ends' => self::left($run[1]['end'] ?? null),
            // Ninja Sage's extras of the event whose own buttons no file kept (config 'extras'):
            // planks in the borrowed menu's style, each only while it can be used
            'extras' => $this->extras(),
            // the season gacha's coin (tools/ninjasage/ns_icons.py), a chance drop of every win
            'coin' => $gacha !== '' ? 'gj/icons/ns_coin_' . $gacha . '.png' : '',
            // events without a Ninja Sage menu of their own get its Feast of Gratitude menu with
            // our picture of the event (tools/news-art, covers.json "menu")
            'skin' => in_array($this->key, self::OWN_MENU, true) ? '' : 'gj/ns/menus/' . $this->key . '.jpg',
            // ... its scene alone behind the bosses of the battle pages
            'scene' => in_array($this->key, self::OWN_MENU, true) ? '' : 'gj/ns/menus/' . $this->key . '_bg.jpg',
            // ... whose energy is drawn with a Ninja Sage material of the event's theme, not rice
            'energy_icon' => in_array($this->key, self::OWN_MENU, true) ? '' : 'gj/icons/ns_energy_' . $this->key . '.png',
            'rules' => 'Win battles for Event Points and milestone rewards. Hearts come back by themselves (one every '
                . intdiv((int) $cfg['refill_seconds'], 60) . ' minutes); the Ninja Emblem gives more Hearts and 20% more points.'
                . ($bosses && end($bosses)['locked'] ? ' Defeat the other bosses ' . (int) $cfg['final_unlock'] . ' times to face the last one.' : ''),
        ];
    }

    private function energy(array $run): array
    {
        return EventEnergy::status($this->c, $this->user, $this->eventKey(), self::play($this->eventKey()), EventBattles::occurrenceId($run[1]));
    }

    private function enemyNames(string $ids): string
    {
        $enemies = GameData::get('enemies');

        return implode(' & ', array_map(fn ($id) => (string) ($enemies[$id]['name'] ?? $id), explode(',', $ids)));
    }

    // ---- the window ----------------------------------------------------------------------

    public function hubCard(): ?array
    {
        $run = self::run($this->eventKey());
        if (!$run) {
            return null;
        }
        $slots = self::slots($this->key, $run[2]);
        $e = $this->energy($run);

        return $this->card([explode(',', end($slots)['enemy'])[0]], $this->title(),
            $e['n'] >= $e['max'] ? 'Your Hearts are full. Time to fight!' : (string) self::cfg($this->key)['tagline'],
            $this->button('Open', '@open', $this->key, '', 'gold'), $e['n'] >= $e['max'] ? 'new' : '');
    }

    public function view(string $tab): array
    {
        $run = self::run($this->eventKey()) ?? throw new GameError('This event is over. Watch the news for the next one!');
        if ($tab === 'ns') {
            return ['ns' => $this->nsData($run)];
        }
        $cfg = self::cfg($this->key);
        $tab = in_array($tab, ['battle', 'rewards', 'shop', 'jutsu'], true) ? $tab : 'battle';
        $s = $this->state($run);
        $e = $this->energy($run);
        $cards = [];
        $actions = [];
        if ($tab === 'battle') {
            $slots = self::slots($this->key, $run[2]);
            foreach ($slots as $i => $slot) {
                $tier = self::tier($i, count($slots));
                $points = (int) round(((array) $cfg['points'])[$tier] * ($this->premium() ? 1.2 : 1));
                $cards[] = $this->card(explode(',', $slot['enemy']), $this->enemyNames($slot['enemy']),
                    "+$points Event Points · " . ['Easy', 'Hard', 'Boss'][$tier],
                    $e['n'] > 0 ? $this->button('Fight · 1 Heart', 'fight', (string) $i, '', $tier === 2 ? 'gold' : 'green') : $this->button('No Hearts'),
                    $tier === 2 ? 'grand' : '');
            }
            if ($e['n'] < $e['max']) {
                $price = (int) $cfg['refill_tokens'];
                $actions[] = $this->button("Refill Hearts · $price Tokens", 'refill', '', "Fill your Hearts for $price Tokens?", 'blue');
            }
        } elseif ($tab === 'rewards') {
            foreach ($this->milestones($run[2]) as $points => $rewards) {
                $title = number_format($points) . ' points';
                if (in_array($points, $s['claimed'], true)) {
                    $cards[] = $this->card($rewards, $title, 'Claimed', $this->button('Claimed'), 'done');
                } elseif ($s['total'] >= $points) {
                    $cards[] = $this->card($rewards, $title, '', $this->button('Claim', 'claim', (string) $points), 'new');
                } else {
                    $cards[] = $this->card($rewards, $title, number_format($points - $s['total']) . ' more points', $this->button('Locked'), 'lock');
                }
            }
        } elseif ($tab === 'jutsu') {
            foreach ($this->training($run[2]) as $i => [$skill, , $price]) {
                $data = NsPools::ported('skills')[$skill] ?? [];
                $text = 'Level ' . (int) ($data['level'] ?? 1) . ' · ' . ucfirst((string) ($data['type'] ?? 'jutsu'));
                $cards[] = $this->owns($skill)
                    ? $this->card([$skill], (string) ($data['name'] ?? $skill), $text, $this->button('Learned'), 'done')
                    : $this->card([$skill], (string) ($data['name'] ?? $skill), $text,
                        $this->button("Learn · $price Tokens", 'learn', (string) $i, 'Learn ' . ($data['name'] ?? 'this jutsu') . " for $price Tokens?", 'gold'), 'grand');
            }
        } else {
            foreach ($this->shop($run[2]) as $i => [$rewards, $price]) {
                $name = self::rewardName($rewards[0], (int) $this->c->gender);
                if ($this->owns($rewards[0])) {
                    $cards[] = $this->card($rewards, $name, "$price points", $this->button('Owned'), 'done');
                } else {
                    $cards[] = $this->card($rewards, $name, "$price points",
                        $s['points'] >= $price ? $this->button('Buy', 'buy', (string) $i, "Buy $name for $price Event Points?") : $this->button('Not enough points'));
                }
            }
        }
        $refill = $e['refill'] > 0 ? ' · next in ' . intdiv($e['refill'], 60) . 'm' : '';

        return [
            'info' => (string) $cfg['tagline'],
            'stats' => "Points: {$s['points']} · Hearts: {$e['n']}/{$e['max']}$refill",
            'ends' => self::left($run[1]['end'] ?? null),
            'tabs' => [['id' => 'battle', 'label' => 'Battle'], ['id' => 'rewards', 'label' => 'Rewards'], ['id' => 'shop', 'label' => 'Event Shop'],
                ['id' => 'jutsu', 'label' => 'Event Jutsu']],
            'tab' => $tab,
            'cols' => in_array($tab, ['battle', 'jutsu'], true) ? 3 : 4,
            'cards' => $cards,
            'actions' => $actions,
        ];
    }

    public function act(string $action, string $arg): array
    {
        $run = self::run($this->eventKey()) ?? throw new GameError('This event is over. Watch the news for the next one!');
        $cfg = self::cfg($this->key);
        $key = self::stateKey($this->eventKey(), $run);
        switch ($action) {
            case 'fight':
                $slots = self::slots($this->key, $run[2]);
                $i = (int) $arg;
                if (!ctype_digit($arg) || !isset($slots[$i])) {
                    throw new GameError('Invalid request.');
                }
                if ($i === count($slots) - 1 && $this->finalLocked($this->state($run), count($slots))) {
                    throw new GameError('Defeat the other bosses ' . (int) $cfg['final_unlock'] . ' times to face this one.');
                }
                EventBattles::start($this->c, $this->user, $this->eventKey(), $i);
                $battle = ['enemies' => explode(',', $slots[$i]['enemy']), 'bg' => (int) $cfg['bg']];
                if (!empty(self::ns($this->key)['damage'])) {
                    $battle += ['turns' => self::damageCfg($this->key)['turns'], 'solo' => true];
                }
                // Ninja Sage's own background of the boss (tools/client-build/ns-panels.mjs BGS), the
                // Hunting House one when it cannot load
                $nsBg = explode(',', (string) (self::ns($this->key)['bosses'][$i]['bg'] ?? ''))[0];
                if (preg_match('/^mission_\d+$/', $nsBg)) {
                    $battle['nsbg'] = 'gj/ns/bg/' . $nsBg . '.swf';
                }

                return ['battle' => $battle];
            case 'refill':
                $occ = EventBattles::occurrenceId($run[1]);
                if (($e = $this->energy($run))['n'] >= $e['max']) {
                    throw new GameError('Your Hearts are full already.');
                }
                Wallet::spend($this->c, 0, (int) $cfg['refill_tokens'], $this->eventKey() . '.refill');
                EventEnergy::fill($this->c, $this->user, $this->eventKey(), self::play($this->eventKey()), $occ);

                return ['spent' => true];
            case 'claim':
                $points = (int) $arg;
                $rewards = $this->milestones($run[2])[$points] ?? throw new GameError('Invalid request.');
                State::update($this->c->id, $key, function ($s) use ($points) {
                    $s = (array) $s;
                    $claimed = array_map('intval', (array) ($s['claimed'] ?? []));
                    if (in_array($points, $claimed, true)) {
                        throw new GameError('You have already claimed this reward.');
                    }
                    if ((int) ($s['total'] ?? 0) < $points) {
                        throw new GameError('Earn more Event Points to claim this reward.');
                    }
                    $s['claimed'] = [...$claimed, $points];

                    return $s;
                }, []);

                return ['granted' => Rewards::grant($this->c, $rewards, $this->eventKey() . '.reward' . $points)];
            case 'learn':
                $list = $this->training($run[2]);
                $i = (int) $arg;
                if (!ctype_digit($arg) || !isset($list[$i])) {
                    throw new GameError('Invalid request.');
                }
                [$skill, , $price] = $list[$i];
                if ($this->trainingOwned($list, $i)) {
                    throw new GameError('You already know this jutsu.');
                }
                // Ninja Sage's training: an upgrade needs the jutsu before it and takes its place
                // (the client drops that one from its jutsu and its equipped jutsu)
                $base = $i > 0 && $this->trainingChain() ? $list[$i - 1] : null;
                if ($base && !$this->owns($base[0])) {
                    throw new GameError('Learn ' . $base[1] . ' first.');
                }
                Wallet::spend($this->c, 0, $price, $this->eventKey() . '.jutsu');
                $granted = Rewards::grant($this->c, [$skill], $this->eventKey() . '.jutsu');
                if (!$base) {
                    return ['granted' => $granted];
                }
                $id = (int) substr($base[0], 5);
                $this->c->inventory()->remove('skill', $id);
                $this->c->forceFill(['equipped_skills' => implode(',', array_diff($this->c->equippedSkillIds(), [$id]))])->save();

                return ['granted' => $granted, 'removed' => [$base[0]]];
            case 'milestone':
                // Ninja Sage's battle milestones: a reward for every so many battles won
                $req = (int) $arg;
                $m = collect($this->nsMilestones($run[2]))->firstWhere('req', $req) ?? throw new GameError('Invalid request.');
                State::update($this->c->id, $key, function ($s) use ($req) {
                    $s = (array) $s;
                    $claimed = array_map('intval', (array) ($s['mclaimed'] ?? []));
                    if (in_array($req, $claimed, true)) {
                        throw new GameError('You have already claimed this reward.');
                    }
                    if ((int) ($s['battles'] ?? 0) < $req) {
                        throw new GameError("Win $req battles to claim this reward.");
                    }
                    $s['mclaimed'] = [...$claimed, $req];

                    return $s;
                }, []);

                return ['granted' => Rewards::grant($this->c, $m['rewards'], $this->eventKey() . '.milestone' . $req)];
            case 'mg_start':
                // ChristmasEvent2025.startMinigame: a heart for a round, timed here
                if (empty(self::ns($this->key)['minigame'])) {
                    throw new GameError('This event has no minigame.');
                }
                EventEnergy::spend($this->c, $this->user, $this->eventKey() . '.minigame', self::mgCfg(), EventBattles::occurrenceId($run[1]));
                State::update($this->c->id, $key, function ($s) {
                    $s = (array) $s;
                    $s['mg'] = time();

                    return $s;
                }, []);

                return ['spent' => true];
            case 'mg_finish':
                // ChristmasEvent2025.finishMinigame: the round's score; once a round, not before its
                // time is up, never above what a round can reach
                $score = (int) $arg;
                $cfg = self::mgCfg();
                $started = 0;
                State::update($this->c->id, $key, function ($s) use (&$started) {
                    $s = (array) $s;
                    $started = (int) ($s['mg'] ?? 0);
                    unset($s['mg']);

                    return $s;
                }, []);
                $took = time() - $started;
                if (!ctype_digit($arg) || !$started || $took < (int) $cfg['seconds'] - 3 || $took > (int) $cfg['seconds'] + 600) {
                    throw new GameError('This round is not valid. Please play again.');
                }
                if ($score > (int) $cfg['max_score']) {
                    throw new GameError('This score is not possible.');
                }
                $rank = self::mgRank($score);
                [$coins, $essence] = $cfg['rewards'][$rank];
                $gacha = $this->seasonGacha();
                $points = 0;
                if ($gacha !== '') {
                    DailyGacha::addCoins($this->c->user_id, $gacha, $coins);
                } else {
                    // an event without a season gacha (the World Master Games): the coins' worth in
                    // Event Points, for its milestones and Reward List
                    $points = $coins * (int) $cfg['points_per_coin'];
                    State::update($this->c->id, $key, function ($s) use ($points) {
                        $s = (array) $s;
                        $s['points'] = (int) ($s['points'] ?? 0) + $points;
                        $s['total'] = (int) ($s['total'] ?? 0) + $points;

                        return $s;
                    }, []);
                }
                $granted = Rewards::grant($this->c, ['item500_' . $essence], $this->eventKey() . '.minigame');

                return ['granted' => $granted, 'client' => ['score' => $score, 'rank' => $rank, 'coins' => $gacha !== '' ? $coins : 0,
                    'points' => $points, 'rewards' => $this->icons(['item500_' . $essence])]];
            case 'mg_refill':
                if (($e = $this->mgEnergy($run))['n'] >= $e['max']) {
                    throw new GameError('Your Hearts are full already.');
                }
                Wallet::spend($this->c, 0, (int) self::mgCfg()['refill_tokens'], $this->eventKey() . '.minigame.refill');
                EventEnergy::fill($this->c, $this->user, $this->eventKey() . '.minigame', self::mgCfg(), EventBattles::occurrenceId($run[1]));

                return ['spent' => true];
            case 'new_year':
                // Christmas's New Year gift: free, once a run, not when any of it is owned already
                $gift = self::ns($this->key)['new_year'] ?? throw new GameError('This event has no New Year gift.');
                if (!self::newYear()['today']) {
                    throw new GameError("This gift can only be claimed on New Year's Day.");
                }
                if (collect($gift)->contains(fn ($r) => $this->owns($r))) {
                    throw new GameError('You have claimed this gift already.');
                }
                State::update($this->c->id, $key, function ($s) {
                    $s = (array) $s;
                    if (!empty($s['new_year'])) {
                        throw new GameError('You have claimed this gift already.');
                    }
                    $s['new_year'] = true;

                    return $s;
                }, []);

                return ['granted' => Rewards::grant($this->c, $gift, $this->eventKey() . '.new_year')];
            case 'package':
                // the event package (Feast of Gratitude's Thanksgiving Package): once a run, Ninja Sage's price
                $pack = self::ns($this->key)['package'] ?? throw new GameError('This event has no package.');
                State::update($this->c->id, $key, function ($s) {
                    $s = (array) $s;
                    if (!empty($s['package'])) {
                        throw new GameError('You have bought this package already.');
                    }
                    $s['package'] = true;

                    return $s;
                }, []);
                Wallet::spend($this->c, 0, (int) ($pack['price'][$this->premium() ? 1 : 0] ?? $pack['price'][0]), $this->eventKey() . '.package');

                return ['granted' => Rewards::grant($this->c, $pack['rewards'], $this->eventKey() . '.package')];
            case 'preview':
                // the Reward List: Ninja Sage's event items, bought with Event Points ("<category>.<n>")
                [$cat, $n] = explode('.', $arg) + [1 => ''];
                $id = ($this->nsPreview($run[2])[$cat] ?? [])[(int) $n] ?? null;
                if ($id === null || !ctype_digit($n) || (int) $n > 3) {
                    throw new GameError('Invalid request.');
                }
                if ($this->owns($id)) {
                    throw new GameError('You have this already.');
                }
                $price = $this->previewPrice($cat);
                State::update($this->c->id, $key, function ($s) use ($price, $arg) {
                    $s = (array) $s;
                    if ((int) ($s['points'] ?? 0) < $price) {
                        throw new GameError("You need $price Event Points. Win battles to earn more!");
                    }
                    $s['points'] = (int) $s['points'] - $price;
                    $s['pbought'] = [...(array) ($s['pbought'] ?? []), $arg];

                    return $s;
                }, []);

                return ['granted' => Rewards::grant($this->c, [$id], $this->eventKey() . '.preview')];
            case 'buy':
                $shop = $this->shop($run[2]);
                $i = (int) $arg;
                if (!ctype_digit($arg) || !isset($shop[$i])) {
                    throw new GameError('Invalid request.');
                }
                [$rewards, $price] = $shop[$i];
                if ($this->owns($rewards[0])) {
                    throw new GameError('You have this already.');
                }
                State::update($this->c->id, $key, function ($s) use ($price, $i) {
                    $s = (array) $s;
                    if ((int) ($s['points'] ?? 0) < $price) {
                        throw new GameError('You do not have enough Event Points.');
                    }
                    $s['points'] = (int) $s['points'] - $price;
                    $s['bought'] = [...(array) ($s['bought'] ?? []), $i];

                    return $s;
                }, []);

                return ['granted' => Rewards::grant($this->c, $rewards, $this->eventKey() . '.shop')];
        }
        throw new GameError('Invalid request.');
    }
}
