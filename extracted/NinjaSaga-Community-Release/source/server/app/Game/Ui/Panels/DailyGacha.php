<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\Deals;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\NsPools;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use Carbon\CarbonImmutable;

/**
 * Daily Gacha (Ninja Sage DailyGacha) and the seasonal gachas (ChristmasGacha, HalloweenGacha, ...):
 * spins for tokens, free spins every day (Daily Gacha), a prize pool that changes every week by
 * itself (pool()). Prizes owned already never drop again (the spin falls to the next tier).
 * Settings: gjui.gacha, merged with gjui.seasonal.<key> for a seasonal one (its own calendar
 * event, title and theme: only items whose name matches it, topped up from all items).
 * Account state "<key>:<week>": {spins, claimed: [bonus spins], free: {day, used}}.
 * Moyai Coins (Ninja Sage's coin of its Daily Gacha, dropped in Monster Hunter) are Daily Gacha
 * draws once the day's free spins are used.
 */
class DailyGacha extends Panel
{
    public const MOYAI = 'item20874';

    public function title(): string
    {
        return (string) ($this->cfg()['title'] ?? 'Daily Gacha');
    }

    protected function cfg(): array
    {
        $own = config("gjui.seasonal.{$this->key}");

        return $own ? array_replace((array) config('gjui.gacha'), (array) $own) : (array) config('gjui.gacha');
    }

    public static function week(): int
    {
        return intdiv(time(), Deals::WEEK);
    }

    public function available(): bool
    {
        return Calendar::run((string) $this->cfg()['event']) !== null;
    }

    /**
     * The week's prizes: ['grand' => [[rewards], ...], 'rare' => [[rewards], ...], 'common' => [[reward, weight], ...]].
     * Same week, same pool on every server process.
     */
    public function pool(int $week): array
    {
        $cfg = $this->cfg();
        $theme = (string) ($cfg['theme'] ?? '');
        $salt = $this->key === 'gacha' ? 0 : crc32($this->key) % 1000;
        // themed items first, the others after them (taken only when the theme has too few)
        $pick = function (array $pool, int $s, int $n) use ($week, $theme, $salt) {
            if ($theme === '') {
                return NsPools::pickMany($pool, $week, $s + $salt, $n);
            }
            $themed = array_filter($pool, fn ($x) => preg_match($theme, (string) $x['name']));
            $out = NsPools::pickMany($themed, $week, $s + $salt, $n);

            return count($out) < $n ? [...$out, ...NsPools::pickMany(array_diff_key($pool, $themed), $week, $s + $salt, $n - count($out))] : $out;
        };
        $grand = [];
        $sets = array_filter(NsPools::ported('body_sets_boy'), fn ($x) => (int) ($x['level'] ?? 1) <= 80);
        foreach ($pick($sets, 201, (int) ($cfg['grand']['costumes'] ?? 1)) as $set) {
            $hair = NsPools::matchingHair($set);
            $grand[] = $hair ? [$set['id'], $hair['id']] : [$set['id']];
        }
        foreach ($pick(NsPools::ported('skills'), 211, (int) ($cfg['grand']['skills'] ?? 1)) as $skill) {
            $grand[] = [$skill['id']];
        }
        // pets ported from Ninja Sage (data key "pet20001" -> reward id "pet20001")
        foreach ($pick(NsPools::ported('pets'), 231, (int) ($cfg['grand']['pets'] ?? 0)) as $pet) {
            $grand[] = ['pet' . $pet['id']];
        }
        $rare = [];
        foreach ((array) $cfg['rare'] as $set => $n) {
            foreach ($pick(NsPools::ported($set), 221 + crc32($set) % 97, (int) $n) as $item) {
                $rare[] = [$item['id']];
            }
        }

        return ['grand' => $grand, 'rare' => $rare, 'common' => array_values((array) $cfg['common'])];
    }

    private function stateKey(): string
    {
        return $this->key . ':' . self::week();
    }

    private function state(): array
    {
        $s = (array) State::userGet($this->user->id, $this->stateKey(), []);

        return ['spins' => (int) ($s['spins'] ?? 0), 'claimed' => array_map('intval', (array) ($s['claimed'] ?? [])), 'free' => (array) ($s['free'] ?? [])];
    }

    private static function today(): string
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
    }

    private function maxFree(): int
    {
        return (int) ($this->cfg()['free_daily'][$this->premium() ? 1 : 0] ?? 0);
    }

    /** A seasonal gacha's coins (dropped in its season event's battles), kept all season. */
    private function seasonCoins(): ?int
    {
        return empty($this->cfg()['coins_from']) ? null : (int) State::userGet($this->user->id, $this->key . ':coins', 0);
    }

    /** One of SeasonEvent's battles was won: maybe a coin for each gacha its event feeds. */
    public static function battleCoins(int $userId, string $eventKey, int $slot): void
    {
        foreach ((array) config('gjui.seasonal') as $key => $cfg) {
            if (($cfg['coins_from'] ?? '') !== $eventKey || Calendar::run((string) $cfg['event']) === null) {
                continue;
            }
            if (random_int(1, 100) <= (int) (((array) ($cfg['coin_drop'] ?? []))[$slot] ?? 0)) {
                State::userUpdate($userId, $key . ':coins', fn ($n) => (int) $n + 1, 0);
            }
        }
    }

    /** Coins of a seasonal gacha given by something else (the season event's minigame). */
    public static function addCoins(int $userId, string $gacha, int $n): void
    {
        if ($n > 0 && isset(((array) config('gjui.seasonal'))[$gacha])) {
            State::userUpdate($userId, $gacha . ':coins', fn ($c) => (int) $c + $n, 0);
        }
    }

    /** Moyai Coins owned (Daily Gacha only). */
    private function moyai(): int
    {
        if ($this->key !== 'gacha') {
            return 0;
        }
        [$cat, $num] = Inventory::parse(self::MOYAI);

        return $this->c->inventory()->count($cat, $num);
    }

    /** Draws without tokens left: today's free spins and Moyai Coins, or a seasonal gacha's coins. */
    private function freeLeft(array $s): int
    {
        if (($coins = $this->seasonCoins()) !== null) {
            return $coins;
        }
        return max(0, $this->maxFree() - (($s['free']['day'] ?? '') === self::today() ? (int) ($s['free']['used'] ?? 0) : 0)) + $this->moyai();
    }

    private function price(int $spins): int
    {
        return (int) ($this->cfg()['price'][$spins][$this->premium() ? 1 : 0] ?? 0);
    }

    /** End of this gacha's pool: the week's end, or the seasonal run's end when that comes first. */
    private function ends(): ?\DateTimeInterface
    {
        $week = CarbonImmutable::createFromTimestamp((self::week() + 1) * Deals::WEEK);
        $run = Calendar::run((string) $this->cfg()['event'])['end'] ?? null;

        return $run && $run->getTimestamp() < $week->getTimestamp() ? $run : $week;
    }

    public function hubCard(): ?array
    {
        if (!$this->available()) {
            return null;
        }
        $free = $this->freeLeft($this->state());
        $grand = $this->pool(self::week())['grand'];

        return $this->card($grand[0] ?? ['token100'], $this->title(),
            $free > 0 ? ($this->seasonCoins() !== null ? "$free coin" . ($free > 1 ? 's' : '') . ': draw for free!' : "$free free spin" . ($free > 1 ? 's' : '') . ' today!')
                : (string) ($this->cfg()['tagline'] ?? 'New prizes every week.'),
            $this->button('Open', '@open', $this->key), $free > 0 ? 'new' : '');
    }

    public function view(string $tab): array
    {
        if ($tab === 'ns') {
            return ['ns' => $this->nsData()];
        }
        $tab = in_array($tab, ['prizes', 'bonus', 'history'], true) ? $tab : 'prizes';
        $cfg = $this->cfg();
        $s = $this->state();
        $pool = $this->pool(self::week());
        $cards = [];
        if ($tab === 'prizes') {
            $tiers = $cfg['tiers'];
            $total = array_sum($tiers);
            foreach (['grand' => 'Grand Prize', 'rare' => 'Rare'] as $tier => $label) {
                $n = max(1, count($pool[$tier]));
                foreach ($pool[$tier] as $prize) {
                    $owned = $this->owns($prize[0]);
                    $cards[] = $this->card($prize, self::rewardName($prize[0], (int) $this->c->gender),
                        $owned ? 'Owned' : $label . ' · ' . self::percent($tiers[$tier] / $total / $n), null, $tier === 'grand' ? 'grand' : '');
                }
            }
            $weights = array_sum(array_column($pool['common'], 1));
            foreach ($pool['common'] as [$r, $w]) {
                $cards[] = $this->card([$r], self::rewardName($r, (int) $this->c->gender), 'Common · ' . self::percent($tiers['common'] / $total * $w / $weights));
            }
        } elseif ($tab === 'bonus') {
            foreach ($cfg['bonus'] as $spins => $rewards) {
                $rewards = $this->resolveBonus($rewards, $pool);
                $title = "$spins spins";
                if (in_array((int) $spins, $s['claimed'], true)) {
                    $cards[] = $this->card($rewards, $title, 'Claimed', $this->button('Claimed'), 'done');
                } elseif ($s['spins'] >= $spins) {
                    $cards[] = $this->card($rewards, $title, '', $this->button('Claim', 'bonus', (string) $spins), 'new');
                } else {
                    $cards[] = $this->card($rewards, $title, ($spins - $s['spins']) . ' more spins', $this->button('Locked'), 'lock');
                }
            }
        } else {
            $rows = GameDb::table('gj_feed')->where('kind', $this->key)->orderByDesc('id')->limit((int) ($cfg['history'] ?? 8))->get();
            foreach ($rows as $row) {
                $cards[] = $this->card([$row->reward], (string) $row->character_name,
                    self::rewardName($row->reward) . ' · ' . CarbonImmutable::parse($row->created_at)->diffForHumans(short: true));
            }
        }

        $free = $this->freeLeft($s);
        $actions = [];
        if ($free > 0) {
            $actions[] = $this->button("Free Spin ($free)", 'spin', 'free', '', 'gold');
        }
        foreach (array_keys((array) $cfg['price']) as $n) {
            $price = $this->price($n);
            $actions[] = $this->button("Spin x$n · $price Tokens", 'spin', (string) $n, "Spin $n time" . ($n > 1 ? 's' : '') . " for $price Tokens?");
        }

        return [
            'info' => (string) ($cfg['info'] ?? 'Costumes, jutsu and gear, with new prizes every week. Prizes you own never drop again.'),
            'stats' => 'Spins this week: ' . $s['spins'],
            'ends' => self::left($this->ends()),
            'tabs' => [['id' => 'prizes', 'label' => 'Prizes'], ['id' => 'bonus', 'label' => 'Bonus'], ['id' => 'history', 'label' => 'Lucky Ninjas']],
            'tab' => $tab,
            'cols' => $tab === 'prizes' ? 5 : 4,
            'cards' => $cards,
            'actions' => $actions,
        ];
    }

    /**
     * What Ninja Sage's DailyGacha screen shows (the client's port of it): free spins as its
     * gacha coins, token prices of 1 / 3 / 6 draws, the prize list by tier, the draw bonuses
     * and the global and personal prize history.
     */
    private function nsData(): array
    {
        $s = $this->state();
        $pool = $this->pool(self::week());
        $prize = fn (array $p) => ['items' => $this->icons($p), 'owned' => $this->owns($p[0])];
        $bonus = [];
        foreach ($this->cfg()['bonus'] as $spins => $rewards) {
            $bonus[] = ['items' => $this->icons($this->resolveBonus($rewards, $pool)), 'req' => (int) $spins,
                'claimed' => in_array((int) $spins, $s['claimed'], true)];
        }

        return [
            'title' => $this->key === 'gacha' ? 'Daily Lucky Draw' : $this->title(),
            // its two "How to get?" lines: where the coins (free spins, Moyai Coins) come from
            'how' => $this->key === 'gacha'
                ? ['1. Free daily (Emblem: ' . (int) ($this->cfg()['free_daily'][1] ?? 0) . ')', '2. Monster Hunter']
                : ['1. Free every day', '2. Ninja Emblem: ' . (int) ($this->cfg()['free_daily'][1] ?? 0) . ' a day'],
            'coins' => $this->freeLeft($s),
            'tokens' => Wallet::tokens($this->c->user_id),
            'price' => [$this->price(1), $this->price(3), $this->price(6)],   // tokenBtn_1, tokenBtn_3, tokenBtn_2
            'top' => array_map($prize, $pool['grand']),
            'mid' => array_map($prize, $pool['rare']),
            'common' => array_map(fn ($c) => $prize([$c[0]]), $pool['common']),
            'bonus' => $bonus,
            'spins' => $s['spins'],
            'global' => $this->history(false),
            'personal' => $this->history(true),
            'ends' => self::left($this->ends()),
        ];
    }

    /** Big prizes won, newest first: everyone's or this ninja's own. */
    private function history(bool $mine): array
    {
        $rows = GameDb::table('gj_feed as f')->leftJoin('characters as c', 'c.id', '=', 'f.character_id')
            ->where('f.kind', $this->key)->when($mine, fn ($q) => $q->where('f.character_id', $this->c->id))
            ->orderByDesc('f.id')->limit((int) ($this->cfg()['history'] ?? 30))
            ->get(['f.character_id', 'f.character_name', 'f.reward', 'f.currency', 'f.draws', 'f.created_at', 'c.level']);

        return $rows->map(fn ($r) => [
            'id' => (int) $r->character_id, 'name' => (string) $r->character_name, 'level' => (int) ($r->level ?? 0),
            'reward' => self::icon((string) $r->reward, (int) $this->c->gender),
            'at' => CarbonImmutable::parse($r->created_at)->setTimezone(config('genjutsu.game_timezone'))->format('d/m/Y H:i'),
            'draws' => (int) ($r->draws ?? 1), 'currency' => (string) ($r->currency ?? 'tokens'),
        ])->all();
    }

    private static function percent(float $p): string
    {
        $p *= 100;

        return ($p >= 10 ? round($p) : ($p >= 1 ? round($p, 1) : round($p, 2))) . '%';
    }

    /** 'rare' / 'grand' in a bonus = the first prize of that tier this week not owned yet. */
    private function resolveBonus(array $rewards, array $pool): array
    {
        $out = [];
        foreach ($rewards as $r) {
            if ($r === 'rare' || $r === 'grand') {
                $prize = collect($pool[$r])->first(fn ($p) => !$this->owns($p[0]));
                array_push($out, ...($prize ?? [$r === 'grand' ? 'token300' : 'token100']));
            } else {
                $out[] = $r;
            }
        }

        return $out;
    }

    public function act(string $action, string $arg): array
    {
        $cfg = $this->cfg();
        if ($action === 'bonus') {
            $spins = (int) $arg;
            $bonus = $cfg['bonus'];
            if (!ctype_digit($arg) || !isset($bonus[$spins])) {
                throw new GameError('Invalid request.');
            }
            $rewards = $this->resolveBonus($bonus[$spins], $this->pool(self::week()));
            State::userUpdate($this->user->id, $this->stateKey(), function ($s) use ($spins) {
                $s = (array) $s;
                $claimed = array_map('intval', (array) ($s['claimed'] ?? []));
                if (in_array($spins, $claimed, true)) {
                    throw new GameError('You have already claimed this bonus.');
                }
                if ((int) ($s['spins'] ?? 0) < $spins) {
                    throw new GameError("Spin $spins times this week to claim this bonus.");
                }
                $s['claimed'] = [...$claimed, $spins];

                return $s;
            }, []);

            return ['granted' => Rewards::grant($this->c, $rewards, $this->key . '.bonus' . $spins)];
        }
        // "free" / "free3": 1 or 3 of today's free spins; "1" / "3" / "6": draws for tokens
        $draws = array_map('strval', array_keys((array) $cfg['price']));
        if ($action !== 'spin' || !in_array($arg, ['free', 'free3', ...$draws], true)) {
            throw new GameError('Invalid request.');
        }
        $free = str_starts_with($arg, 'free');
        $n = $free ? ($arg === 'free3' ? 3 : 1) : (int) $arg;
        $today = self::today();
        $maxFree = $this->maxFree();
        if ($free && $this->seasonCoins() !== null) {
            State::userUpdate($this->user->id, $this->key . ':coins', function ($coins) use ($n) {
                if ((int) $coins < $n) {
                    throw new GameError("You need $n coin" . ($n > 1 ? 's' : '') . '. They drop in the battles of the season event.');
                }

                return (int) $coins - $n;
            }, 0);
        }
        $seasonal = $this->seasonCoins() !== null;
        $moyai = $this->moyai();
        $coins = 0;   // Moyai Coins used: the draws today's free spins do not cover
        State::userUpdate($this->user->id, $this->stateKey(), function ($s) use ($free, $n, $today, $maxFree, $seasonal, $moyai, &$coins) {
            $s = (array) $s;
            if ($free && !$seasonal) {
                $used = ($s['free']['day'] ?? '') === $today ? (int) ($s['free']['used'] ?? 0) : 0;
                $daily = max(0, min($n, $maxFree - $used));
                $coins = $n - $daily;
                if ($coins > $moyai) {
                    $left = $daily + $moyai;
                    throw new GameError($left === 0 ? 'No free spins left today. Come back tomorrow, or win Moyai Coins in Monster Hunter!'
                        : "You have $left free draw" . ($left > 1 ? 's' : '') . ' left.');
                }
                $s['free'] = ['day' => $today, 'used' => $used + $daily];
            }
            $s['spins'] = (int) ($s['spins'] ?? 0) + $n;

            return $s;
        }, []);
        if ($coins > 0) {
            [$cat, $num] = Inventory::parse(self::MOYAI);
            $this->c->inventory()->remove($cat, $num, $coins);
        }
        if (!$free) {
            Wallet::spend($this->c, 0, $this->price($n), $this->key . '.spin' . $n);
        }

        $pool = $this->pool(self::week());
        $won = [];
        $big = [];
        for ($i = 0; $i < $n; $i++) {
            [$tier, $prize] = $this->roll($pool, $won);
            array_push($won, ...$prize);
            if ($tier !== 'common') {
                $big[] = $prize[0];
            }
        }
        $granted = Rewards::grant($this->c, $won, $this->key . '.spin');
        foreach ($big as $r) {
            GameDb::table('gj_feed')->insert(['kind' => $this->key, 'character_id' => $this->c->id,
                'character_name' => mb_substr((string) $this->c->name, 0, 40), 'reward' => $r,
                'currency' => $free ? 'coins' : 'tokens', 'draws' => $n, 'created_at' => now()]);
        }

        return ['granted' => $granted, 'removed' => array_fill(0, $coins, self::MOYAI)];
    }

    /** One spin: [tier, rewards]. Owned (or just won) prizes are skipped; an empty tier falls to the next. */
    private function roll(array $pool, array $won): array
    {
        $tiers = $this->cfg()['tiers'];
        $x = random_int(1, array_sum($tiers));
        $tier = 'common';
        foreach ($tiers as $t => $w) {
            if (($x -= $w) <= 0) {
                $tier = $t;
                break;
            }
        }
        foreach (['grand', 'rare'] as $t) {
            if ($tier !== $t) {
                continue;
            }
            $left = array_values(array_filter($pool[$t], fn ($p) => !$this->owns($p[0]) && !in_array($p[0], $won, true)));
            if ($left) {
                return [$t, $left[random_int(0, count($left) - 1)]];
            }
            $tier = $t === 'grand' ? 'rare' : 'common';
        }
        $x = random_int(1, array_sum(array_column($pool['common'], 1)));
        foreach ($pool['common'] as [$r, $w]) {
            if (($x -= $w) <= 0) {
                return ['common', [$r]];
            }
        }

        return ['common', [$pool['common'][0][0]]];
    }
}
