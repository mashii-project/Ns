<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Ui\Panel;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * Mission Spin (Ninja Sage SpinMission, "Grade S Mission Reward"): missions won today give spins
 * (one per gjui.mission_spin.per_spin wins, at most max_daily [free, Emblem]); a spin wins one of
 * the wheel's prizes, gold and xp scaled by level. Character state "mspin:<day>": {won, used}.
 */
class MissionSpin extends Panel
{
    public const KEY = 'spin';

    public function title(): string
    {
        return 'Mission Spin';
    }

    private static function stateKey(): string
    {
        return 'mspin:' . CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
    }

    /** A mission won (CharacterService::finishMission). */
    public static function missionWon(Character $c): void
    {
        State::update($c->id, self::stateKey(), function ($s) {
            $s = (array) $s;
            $s['won'] = (int) ($s['won'] ?? 0) + 1;

            return $s;
        }, []);
    }

    private function state(): array
    {
        $s = (array) State::get($this->c->id, self::stateKey(), []);
        $cfg = config('gjui.mission_spin');
        $max = (int) ($cfg['max_daily'][$this->premium() ? 1 : 0] ?? 5);
        $won = (int) ($s['won'] ?? 0);
        $used = (int) ($s['used'] ?? 0);
        $earned = min($max, intdiv($won, max(1, (int) $cfg['per_spin'])));

        return ['won' => $won, 'used' => $used, 'max' => $max, 'left' => max(0, $earned - $used), 'earned' => $earned];
    }

    /** The wheel at this level: [[reward, weight], ...] ("L*n" = level x n). */
    private function wheel(): array
    {
        $level = max(1, (int) $this->c->level);

        return array_map(fn ($p) => [preg_replace_callback('/L\*(\d+)/', fn ($m) => (string) ($level * (int) $m[1]), (string) $p[0]), (int) $p[1]],
            (array) config('gjui.mission_spin.wheel'));
    }

    public function hubCard(): ?array
    {
        $s = $this->state();

        return $this->card(['gold' . (max(1, (int) $this->c->level) * 400)], 'Mission Spin',
            $s['left'] > 0 ? $s['left'] . ' spin' . ($s['left'] > 1 ? 's' : '') . ' waiting!' : 'Win missions to earn spins.',
            $this->button('Open', '@open', self::KEY), $s['left'] > 0 ? 'new' : '');
    }

    public function view(string $tab): array
    {
        $s = $this->state();
        $per = (int) config('gjui.mission_spin.per_spin');
        $wheel = $this->wheel();
        $total = array_sum(array_column($wheel, 1));
        $cards = [];
        foreach ($wheel as [$r, $w]) {
            $p = $w * 100 / $total;
            $cards[] = $this->card([$r], self::rewardName($r, (int) $this->c->gender), ($p >= 10 ? round($p) : round($p, 1)) . '%');
        }
        if ($s['left'] > 0) {
            $action = $this->button('Spin (' . $s['left'] . ')', 'spin', '', '', 'gold');
        } elseif ($s['earned'] >= $s['max']) {
            $action = $this->button('No more spins today');
        } else {
            $action = $this->button('Win ' . ($per - $s['won'] % $per) . ' more mission' . ($per - $s['won'] % $per > 1 ? 's' : ''));
        }

        return [
            'info' => "Every $per missions you win today give a spin (up to {$s['max']} a day" . ($this->premium() ? '' : ', 8 with the Ninja Emblem') . ').',
            'stats' => "Spins today: {$s['used']} / {$s['max']}",
            'ends' => self::left(CarbonImmutable::now(config('genjutsu.game_timezone'))->addDay()->startOfDay()),
            'cols' => 4,
            'cards' => $cards,
            'actions' => [$action],
            // Ninja Sage's screen: "Chance: left/max"
            'spin' => ['left' => $s['left'], 'max' => $s['max']],
        ];
    }

    public function act(string $action, string $arg): array
    {
        if ($action !== 'spin') {
            throw new GameError('Invalid request.');
        }
        $s = $this->state();
        State::update($this->c->id, self::stateKey(), function ($st) use ($s) {
            $st = (array) $st;
            if ((int) ($st['used'] ?? 0) >= $s['earned']) {
                throw new GameError('Win more missions to earn a spin.');
            }
            $st['used'] = (int) ($st['used'] ?? 0) + 1;

            return $st;
        }, []);
        $wheel = $this->wheel();
        $x = random_int(1, array_sum(array_column($wheel, 1)));
        $prize = $wheel[0][0];
        $index = 0;
        foreach ($wheel as $i => [$r, $w]) {
            if (($x -= $w) <= 0) {
                [$prize, $index] = [$r, $i];
                break;
            }
        }

        // the client's wheel stops on the prize ("client.prize")
        return ['granted' => Rewards::grant($this->c, [$prize], 'mission_spin'), 'client' => ['prize' => $index]];
    }
}
