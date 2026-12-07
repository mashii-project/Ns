<?php

namespace App\Game\Events;

use App\Game\Support\State;
use App\Models\Character;
use App\Models\NewsPost;
use Carbon\CarbonImmutable;
use Random\Engine\Mt19937;
use Random\Randomizer;

/**
 * Soccer Fever: a simulated cup over one run of the "soccer_fever" event. The teams are
 * ranked by a weighted draw seeded with the app key and the run's start (secret, the same
 * for every request); stage by stage only the top of the ranking stays in, and at the
 * result point the first two are the champion and the runner-up.
 * A character's guesses: State "soccer_fever.cards" {run, cards: [[c1, c2, cost, date]], claimed}.
 * Settings: config events.play.soccer_fever.
 */
final class SoccerFever
{
    public const EVENT = 'soccer_fever';
    private const CARDS = 'soccer_fever.cards';

    public static function cfg(): array
    {
        return EventSeeder::play(self::EVENT);
    }

    /** The running cup: {start, end, price, teams (ids still in, sorted), open, result: [champion, runner-up]|null} or null. */
    public static function status(?CarbonImmutable $at = null): ?array
    {
        $at ??= Calendar::now();
        $run = Calendar::run(self::EVENT, $at);
        if (!$run) {
            return null;
        }
        $cfg = self::cfg();
        $start = $run['start'];
        $end = $run['end'] ?? $start->addDays(40);
        $part = ($at->getTimestamp() - $start->getTimestamp()) / max(1, $end->getTimestamp() - $start->getTimestamp());
        $stage = $cfg['stages'][0];
        foreach ((array) $cfg['stages'] as $s) {
            if ($part >= (float) $s[0]) {
                $stage = $s;
            }
        }
        $ranking = self::ranking($start);
        $teams = array_slice($ranking, 0, (int) $stage[2]);
        sort($teams);
        $result = $part >= (float) $cfg['result'] ? [$ranking[0], $ranking[1]] : null;

        $at = fn (float $part) => $start->addSeconds((int) round(($end->getTimestamp() - $start->getTimestamp()) * $part));
        $stages = array_values((array) $cfg['stages']);
        $periods = [];
        foreach ($stages as $i => $s) {
            $to = $at((float) ($stages[$i + 1][0] ?? $cfg['close']))->subSecond();
            $periods[] = ['date' => $at((float) $s[0])->format('j M') . ' - ' . $to->format('j M'), 'price' => (int) $s[1]];
        }

        return [
            'start' => $start, 'end' => $end, 'price' => (int) $stage[1], 'teams' => $teams, 'periods' => $periods,
            'open' => $part < (float) $cfg['close'], 'result' => $result,
            'result_at' => $at((float) $cfg['result']),
        ];
    }

    /** @return int[] team ids, best first */
    public static function ranking(CarbonImmutable $start): array
    {
        $seed = hash_hmac('sha256', self::EVENT . ':' . $start->format('Y-m-d H:i'), (string) config('app.key'), true);
        $rand = new Randomizer(new Mt19937(unpack('V', $seed)[1]));
        $left = array_map('intval', (array) self::cfg()['teams']);
        $out = [];
        while ($left) {
            $pick = $rand->getInt(1, max(1, array_sum($left)));
            foreach ($left as $id => $w) {
                if (($pick -= $w) <= 0) {
                    $out[] = (int) $id;
                    unset($left[$id]);
                    break;
                }
            }
        }

        return $out;
    }

    /** This run's guesses of a character. */
    public static function cards(Character $c, array $status): array
    {
        $s = (array) State::get($c->id, self::CARDS, []);

        return ($s['run'] ?? null) === $status['start']->toDateString() ? $s : ['run' => $status['start']->toDateString(), 'cards' => [], 'claimed' => false];
    }

    public static function putCards(Character $c, array $cards): void
    {
        State::put($c->id, self::CARDS, $cards);
    }

    /** Prize tier to claim: 1 champion and runner-up right, 2 champion right, 3 took part; 0 none. */
    public static function tier(Character $c, ?array $status = null): int
    {
        $status ??= self::status();
        if (!$status || !$status['result']) {
            return 0;
        }
        $mine = self::cards($c, $status);
        if (!empty($mine['claimed']) || !$mine['cards']) {
            return 0;
        }
        [$w1, $w2] = $status['result'];
        $tier = 3;
        foreach ($mine['cards'] as [$c1, $c2]) {
            if ((int) $c1 === $w1) {
                $tier = min($tier, (int) $c2 === $w2 ? 1 : 2);
            }
        }

        return $tier;
    }

    public static function teamName(int $id): string
    {
        return (string) (self::cfg()['names'][$id] ?? ('Team ' . $id));
    }

    /** News post with the results, once per run (from EventAnnouncer). */
    public static function announce(): ?NewsPost
    {
        $s = self::status();
        if (!$s || !$s['result']) {
            return null;
        }
        [$w1, $w2] = array_map([self::class, 'teamName'], $s['result']);

        return EventAnnouncer::publish(EventAnnouncer::SERVER . ':event:' . self::EVENT . ':result:' . $s['start']->format('Y-m-d'), [
            'title' => "$w1 win the Genjutsu Cup!",
            'summary' => "$w1 beat $w2 in the final. Open Soccer Fever in the game to claim your prize.",
            'body' => "The **Genjutsu Cup** is over: **$w1** are the champions, **$w2** the runners-up!\n\n"
                . "- Guessed **$w1** and **$w2**: First Prize, with **Kinjutsu: Flame Ball Shot**.\n"
                . "- Guessed **$w1** as champion: Second Prize.\n"
                . "- Every ninja who guessed gets the **Golden Football**.\n\n"
                . 'Open the **Soccer Fever** button in the village to claim your prize before the event ends.',
        ], $s['end']);
    }
}
