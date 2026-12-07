<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\GameData;
use App\Game\Support\NsPools;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use Carbon\CarbonImmutable;

/**
 * Jutsu Market (Ninja Sage LimitedStore / MysteriousMarket): jutsu picked for each ninja every
 * day from the jutsu ported from Ninja Sage that it can use and does not know yet; a refresh
 * brings new ones (free once a day, then tokens). Character state "market:<day>":
 * {offers: [skill ids], bought: [skill ids], refreshes: n}.
 */
class JutsuMarket extends Panel
{
    public const KEY = 'market';

    /** Ninja Emblem discount, percent. */
    private const EMBLEM_OFF = 20;

    public function title(): string
    {
        return 'Jutsu Market';
    }

    public function available(): bool
    {
        return Calendar::run((string) config('gjui.market.event')) !== null;
    }

    private static function today(): string
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
    }

    private function stateKey(): string
    {
        return 'market:' . self::today();
    }

    /**
     * Every jutsu the market can sell: the ones ported from Ninja Sage and 3.3's own package
     * kinjutsu players asked for (config gjui.market.extra: skill => price; never staff gear).
     */
    public static function skills(): array
    {
        $out = NsPools::ported('skills');
        foreach (array_keys((array) config('gjui.market.extra', [])) as $id) {
            $data = GameData::skill((string) $id);
            if ($data && !GameData::blocked('skill', (int) substr((string) $id, 5))) {
                $out[(string) $id] = $data;
            }
        }

        return $out;
    }

    /** Price of a jutsu: by its level, x90 (a 3.3 package kinjutsu: its own price); Ninja Emblem 20% less. */
    public function price(string $skill): int
    {
        return $this->prices($skill)[$this->premium() ? 1 : 0];
    }

    /** [free user price, Ninja Emblem price] of a jutsu. */
    private function prices(string $skill): array
    {
        $cfg = config('gjui.market');
        $level = (int) (self::skills()[$skill]['level'] ?? 1);
        $free = isset($cfg['extra'][$skill]) ? (int) $cfg['extra'][$skill]
            : (int) (ceil(((int) $cfg['base'] + $level * (int) $cfg['per_level']) / 100) * 100 - 10);

        return [$free, (int) (round($free * (100 - self::EMBLEM_OFF) / 100 / 10) * 10)];
    }

    /**
     * Jutsu the market can show this ninja: up to its level, and only ones it has the CP to use
     * (3.3's package kinjutsu are level 1 but cost up to 1,200 CP: a level 5 ninja bought Perfect
     * Susanoo and could never press it).
     */
    private function pool(): array
    {
        $level = (int) $this->c->level;

        return array_filter(self::skills(), fn ($s) => (int) ($s['level'] ?? 1) <= $level && $this->canUse($s));
    }

    /** The ninja's CP without gear (Formula.calcCP: 100, 40 a level, 30 a water point). */
    public static function maxCp(\App\Models\Character $c): int
    {
        return 100 + 40 * (max(1, (int) $c->level) - 1) + 30 * max(0, (int) $c->water);
    }

    /** Whether the ninja has the CP to use this jutsu once. */
    private function canUse(array $skill): bool
    {
        return (int) ($skill['cp'] ?? 0) <= self::maxCp($this->c);
    }

    /** Skill numbers the ninja knows. */
    private function known(): array
    {
        return $this->c->inventory()->all()['skill'] ?? [];
    }

    /** New offers: jutsu up to the ninja's level, not known, different from the ones shown before. */
    private function pick(int $refreshes, array $except): array
    {
        $known = $this->known();
        $pool = array_filter($this->pool(), fn ($s) => !in_array($s['id'], $except, true)
            && !isset($known[(int) substr((string) $s['id'], 5)]));
        $seed = crc32($this->c->id . '|' . self::today() . '|' . $refreshes);

        return array_map(fn ($s) => (string) $s['id'], NsPools::pickMany($pool, $seed % 100000, $refreshes, (int) config('gjui.market.offers', 3)));
    }

    private function state(): array
    {
        $s = (array) State::get($this->c->id, $this->stateKey(), []);
        if (!isset($s['offers'])) {
            $s = State::update($this->c->id, $this->stateKey(), function ($s) {
                $s = (array) $s;
                $s['offers'] ??= $this->pick(0, []);
                $s['bought'] ??= [];
                $s['refreshes'] ??= 0;

                return $s;
            }, []);
        }

        return $s;
    }

    private function refreshPrice(array $s): int
    {
        $free = (int) config('gjui.market.free_refreshes', 1);

        return (int) $s['refreshes'] < $free ? 0 : (int) (config('gjui.market.refresh')[$this->premium() ? 1 : 0] ?? 50);
    }

    public function hubCard(): ?array
    {
        if (!$this->available()) {
            return null;
        }
        $s = $this->state();

        return $this->card([$s['offers'][0] ?? 'skill378'], 'Jutsu Market', 'Jutsu picked for you every day',
            $this->button('Open', '@open', self::KEY));
    }

    public function view(string $tab): array
    {
        if ($tab === 'ns') {
            return ['ns' => $this->nsData()];
        }
        if ($tab === 'nslist') {
            return ['ns' => $this->nsList()];
        }
        $s = $this->state();
        $cards = [];
        foreach ($s['offers'] as $skill) {
            $data = self::skills()[$skill] ?? null;
            if (!$data) {
                continue;
            }
            $text = 'Level ' . (int) ($data['level'] ?? 1) . ' · ' . ucfirst((string) ($data['type'] ?? 'jutsu'));
            if (in_array($skill, (array) $s['bought'], true) || $this->owns($skill)) {
                $cards[] = $this->card([$skill], (string) $data['name'], $text, $this->button('Learned'), 'done');
            } else {
                $price = $this->price($skill);
                $cards[] = $this->card([$skill], (string) $data['name'], $text,
                    $this->button("Buy · $price Tokens", 'buy', $skill, "Learn {$data['name']} for $price Tokens?", 'gold'));
            }
        }
        $refresh = $this->refreshPrice($s);

        return [
            'info' => 'Rare jutsu picked for you every day.' . ($this->premium() ? '' : ' Ninja Emblem: 20% off.'),
            'stats' => '',
            'ends' => self::left(CarbonImmutable::now(config('genjutsu.game_timezone'))->addDay()->startOfDay()),
            'cols' => 3,
            'cards' => $cards,
            'actions' => [$refresh > 0
                ? $this->button("New Jutsu · $refresh Tokens", 'refresh', '', "Show three new jutsu for $refresh Tokens?", 'blue')
                : $this->button('New Jutsu · Free', 'refresh', '', '', 'blue')],
        ];
    }

    /**
     * Ninja Sage's LimitedStore screen (MysteriousMarket.getPackageData): the day's jutsu with
     * their free and Emblem prices, the refresh and the time left.
     */
    private function nsData(): array
    {
        $s = $this->state();
        $items = [];
        foreach ($s['offers'] as $skill) {
            $data = self::skills()[$skill] ?? null;
            if ($data) {
                $items[] = ['code' => $skill, 'name' => (string) $data['name'], 'prices' => $this->prices($skill),
                    'owned' => in_array($skill, (array) $s['bought'], true) || $this->owns($skill)];
            }
        }

        return [
            'items' => $items,
            'tokens' => Wallet::tokens($this->c->user_id),
            'emblem' => $this->premium(),
            'discount' => self::EMBLEM_OFF,
            'refresh' => $this->refreshPrice($s),
            'free_refreshes' => max(0, (int) config('gjui.market.free_refreshes', 1) - (int) $s['refreshes']),
            'ends' => self::left(CarbonImmutable::now(config('genjutsu.game_timezone'))->addDay()->startOfDay()),
        ];
    }

    /** MysteriousMarket.getAllPackagesList: every jutsu the market can show this ninja, known or not. */
    private function nsList(): array
    {
        $known = $this->known();

        return ['list' => array_values(array_map(fn ($s) => ['code' => (string) $s['id'],
            'owned' => isset($known[(int) substr((string) $s['id'], 5)])], $this->pool()))];
    }

    public function act(string $action, string $arg): array
    {
        $s = $this->state();
        if ($action === 'refresh') {
            $price = $this->refreshPrice($s);
            State::update($this->c->id, $this->stateKey(), function ($st) use ($s) {
                $st = (array) $st;
                if ((int) ($st['refreshes'] ?? 0) !== (int) $s['refreshes']) {
                    throw new GameError('Please try again.');
                }
                $st['refreshes'] = (int) $st['refreshes'] + 1;
                $st['offers'] = $this->pick($st['refreshes'], (array) $st['offers']);

                return $st;
            }, []);
            if ($price > 0) {
                Wallet::spend($this->c, 0, $price, 'market.refresh');
            }

            return ['spent' => true];
        }
        if ($action !== 'buy' || !in_array($arg, (array) $s['offers'], true)) {
            throw new GameError('This jutsu is not on offer any more.');
        }
        if ($this->owns($arg)) {
            throw new GameError('You already know this jutsu.');
        }
        $data = self::skills()[$arg] ?? null;
        if ($data !== null && !$this->canUse($data)) {
            throw new GameError("{$data['name']} needs {$data['cp']} CP to use. You have " . self::maxCp($this->c) . ' CP now: level up or add Water points first.');
        }
        State::update($this->c->id, $this->stateKey(), function ($st) use ($arg) {
            $st = (array) $st;
            $st['bought'] = [...(array) ($st['bought'] ?? []), $arg];

            return $st;
        }, []);
        Wallet::spend($this->c, 0, $this->price($arg), 'market.' . $arg);

        return ['granted' => Rewards::grant($this->c, [$arg], 'market.' . $arg)];
    }
}
