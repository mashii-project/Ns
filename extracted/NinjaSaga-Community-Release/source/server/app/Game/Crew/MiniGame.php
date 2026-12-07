<?php

namespace App\Game\Crew;

use App\Game\Amf\GameError;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * Ninja Sage's crew mini game (CrewMiniGame: watch the steps, click them in order; 3 stages,
 * 3 hearts). Plays a day: game.crew.minigame.plays + the crew's Tea House; the day turns at 00:00
 * game time. A play is started here (a code and the time) and finished with that code: clearing
 * all stages (no sooner than the steps can be shown) gives a Vitality Gourd or a Golden Stamina Roll
 * (Ninja Sage's minigame_rewards). Extra time (5 tokens) and hearts (10 tokens) only while playing.
 */
final class MiniGame
{
    private const KEY = 'crew.minigame';

    private const MIN_SECONDS = 15;   // the three stages' steps take this long to show

    private static function today(): string
    {
        return CarbonImmutable::now(config('genjutsu.game_timezone'))->toDateString();
    }

    /** Plays left today. */
    public static function energy(Character $c): int
    {
        $row = Crews::char($c);
        $plays = (int) Crews::cfg('minigame.plays') + Crews::building(Crews::crewOf($c), 'tea_house');
        $used = (string) ($row->mg_day ?? '') === self::today() ? (int) $row->mg_used : 0;

        return max(0, $plays - $used);
    }

    public static function state(Character $c): array
    {
        return ['energy' => self::energy($c), 'rewards' => (array) Crews::data()['minigame_rewards'],
            'prices' => ['time' => (int) Crews::cfg('minigame.time_tokens'), 'heart' => (int) Crews::cfg('minigame.heart_tokens')]];
    }

    /** player/minigame/start -> {c, t} */
    public static function start(Character $c): array
    {
        if (!Crews::member((int) $c->id)) {
            throw new GameError('Join a crew first.');
        }
        $row = Crews::char($c, true);
        if (self::energy($c) < 1) {
            throw new GameError('No plays left today. More plays come at 00:00 server time (and with the Tea House).');
        }
        $today = self::today();
        GameDb::table(Crews::CHARS)->where('character_id', $c->id)->update(['mg_day' => $today,
            'mg_used' => ((string) ($row->mg_day ?? '') === $today ? (int) $row->mg_used : 0) + 1, 'updated_at' => now()]);
        $code = bin2hex(random_bytes(6));
        State::put($c->id, self::KEY, ['c' => $code, 't' => now()->getTimestamp()]);

        return ['c' => $code, 't' => now()->getTimestamp()];
    }

    /** player/minigame/finish "<code>-<1 cleared | 0 lost>" -> r (the reward) */
    public static function finish(Character $c, string $arg): array
    {
        if (!preg_match('/^([0-9a-f]{12})-([01])$/', $arg, $m)) {
            throw new GameError('Invalid request.');
        }
        $s = (array) State::get($c->id, self::KEY, []);
        State::forget($c->id, self::KEY);
        if (($s['c'] ?? '') !== $m[1]) {
            throw new GameError('This game is over.');
        }
        if ($m[2] !== '1' || now()->getTimestamp() - (int) ($s['t'] ?? 0) < self::MIN_SECONDS) {
            return ['client' => ['r' => '']];
        }
        $pool = (array) Crews::data()['minigame_rewards'];
        $caps = ['item939' => 50, 'item941' => 30];   // 3.3's "Item Maximum"
        $room = array_values(array_filter($pool, function ($id) use ($c, $caps) {
            [$cat, $num] = Inventory::parse($id) ?? ['', 0];

            return $cat !== '' && $c->inventory()->count($cat, $num) < ($caps[$id] ?? PHP_INT_MAX);
        }));
        if ($room === []) {
            Crews::addMerit($c, 500);

            return ['client' => ['r' => 'merit_500'], 'message' => 'Your bag is full of them: +500 merit instead.'];
        }
        $item = $room[random_int(0, count($room) - 1)];
        $granted = Rewards::grant($c, [$item], 'crew.minigame');
        Ledger::record($c, 'crew.minigame', 0, 0, [$item]);

        return ['granted' => $granted, 'client' => ['r' => $item]];
    }

    /** player/minigame/buy/{1 time | 2 heart}: tokens, only while a game runs. */
    public static function buy(Character $c, string $arg = '1'): array
    {
        $s = (array) State::get($c->id, self::KEY, []);
        if (empty($s['c'])) {
            throw new GameError('Start a game first.');
        }
        $price = (int) Crews::cfg($arg === '2' ? 'minigame.heart_tokens' : 'minigame.time_tokens');
        Wallet::spend($c, 0, $price, 'crew.minigame');
        Pool::spent($price);

        return ['t' => Wallet::tokens((int) $c->user_id)];
    }
}
