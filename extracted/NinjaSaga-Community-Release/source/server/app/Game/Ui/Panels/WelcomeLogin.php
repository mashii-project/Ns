<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Ui\Panel;
use App\Models\User;
use Carbon\CarbonImmutable;

/**
 * Welcome Login (Ninja Sage WelcomeLogin): a gift for each of a new account's first seven login
 * days (gjui.welcome). Login days are counted when the account enters the game (touch()).
 * Account state "welcome": {days: ["Y-m-d", ...], claimed: [day index, ...]}.
 */
class WelcomeLogin extends Panel
{
    public const KEY = 'welcome';

    public function title(): string
    {
        return 'Welcome Login';
    }

    /** Count today as a login day of a new account (called on entering the game). */
    public static function touch(User $user): void
    {
        if (!self::inWindow($user)) {
            return;
        }
        $today = CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
        $s = (array) State::userGet($user->id, self::KEY, []);
        $days = (array) ($s['days'] ?? []);
        if (count($days) >= 7 || in_array($today, $days, true)) {
            return;
        }
        State::userUpdate($user->id, self::KEY, function ($s) use ($today) {
            $s = (array) $s;
            $days = (array) ($s['days'] ?? []);
            if (count($days) < 7 && !in_array($today, $days, true)) {
                $days[] = $today;
            }
            $s['days'] = $days;
            $s['claimed'] = (array) ($s['claimed'] ?? []);

            return $s;
        }, []);
    }

    /** The day 7 gift (shown on the card). */
    private static function lastPrize(): string
    {
        $days = (array) config('gjui.welcome.days');

        return (string) ($days[array_key_last($days)][0] ?? 'gold1000');
    }

    private static function inWindow(User $user): bool
    {
        return $user->created_at !== null && $user->created_at->copy()->addDays((int) config('gjui.welcome.window_days', 30))->isFuture();
    }

    private function state(): array
    {
        $s = (array) State::userGet($this->user->id, self::KEY, []);

        return ['days' => (array) ($s['days'] ?? []), 'claimed' => array_map('intval', (array) ($s['claimed'] ?? []))];
    }

    public function available(): bool
    {
        $s = $this->state();

        return count($s['claimed']) < 7 && (self::inWindow($this->user) || count($s['days']) > count($s['claimed']));
    }

    public function hubCard(): ?array
    {
        if (!$this->available()) {
            return null;
        }
        $s = $this->state();
        $ready = count($s['days']) - count($s['claimed']);

        return $this->card([self::lastPrize()], 'Welcome Login',
            $ready > 0 ? 'A gift is waiting for you!' : 'A gift for each of your first 7 login days.',
            $this->button('Open', '@open', self::KEY), $ready > 0 ? 'new' : '');
    }

    public function view(string $tab): array
    {
        $s = $this->state();
        $logins = count($s['days']);
        $cards = [];
        foreach (config('gjui.welcome.days') as $i => $rewards) {
            $title = 'Day ' . ($i + 1);
            if (in_array($i, $s['claimed'], true)) {
                $cards[] = $this->card($rewards, $title, 'Claimed', $this->button('Claimed'), 'done');
            } elseif ($i < $logins) {
                $cards[] = $this->card($rewards, $title, '', $this->button('Claim', 'claim', (string) $i), 'new');
            } else {
                $cards[] = $this->card($rewards, $title, $i === $logins ? 'Log in tomorrow' : 'Keep logging in', $this->button('Locked'), 'lock');
            }
        }
        $end = $this->user->created_at?->copy()->addDays((int) config('gjui.welcome.window_days', 30));

        return [
            'info' => 'Log in every day for a gift. Day 7: ' . self::rewardName(self::lastPrize(), (int) $this->c->gender) . '!',
            'stats' => "Login days: $logins / 7",
            'ends' => self::left($end),
            'cols' => 4,
            'cards' => $cards,
        ];
    }

    public function act(string $action, string $arg): array
    {
        $days = config('gjui.welcome.days');
        $i = (int) $arg;
        if ($action !== 'claim' || !ctype_digit($arg) || !isset($days[$i])) {
            throw new GameError('Invalid request.');
        }
        State::userUpdate($this->user->id, self::KEY, function ($s) use ($i) {
            $s = (array) $s;
            $claimed = array_map('intval', (array) ($s['claimed'] ?? []));
            if (in_array($i, $claimed, true)) {
                throw new GameError('You have already claimed this gift.');
            }
            if ($i >= count((array) ($s['days'] ?? []))) {
                throw new GameError('Log in on more days to claim this gift.');
            }
            $claimed[] = $i;
            $s['claimed'] = $claimed;

            return $s;
        }, []);

        return ['granted' => Rewards::grant($this->c, $days[$i], 'welcome.day' . ($i + 1))];
    }
}
