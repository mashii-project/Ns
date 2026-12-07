<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Support\Deals;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\NsPools;
use App\Game\Ui\Panel;
use App\Models\Character;
use App\Models\CharacterMail;
use Carbon\CarbonImmutable;

/**
 * Giveaway Center (Ninja Sage GiveawayCenter): free raffles every week (gjui.giveaway.slots).
 * Prizes rotate by themselves (prizes()); joining is free, once per account and raffle, from
 * the raffle's level. When the week is over, draw() (scheduled, giveaway:draw) picks the winners
 * and mails them the prize; every raffle is drawn once (gj_giveaway_draws).
 */
class Giveaway extends Panel
{
    public const KEY = 'giveaway';

    public function title(): string
    {
        return 'Giveaway Center';
    }

    public static function week(): int
    {
        return intdiv(time(), Deals::WEEK);
    }

    /** Mystery prizes ("?" cards): title, the ported pool, what the card says. */
    public const MYSTERY = [
        'mystery_weapon' => ['Mystery Weapon', 'weapons', 'A weapon for your level you do not have yet.'],
        'mystery_skill' => ['Mystery Jutsu', 'skills', 'A jutsu for your level you do not know yet.'],
        'mystery_costume' => ['Mystery Costume', 'body_sets_boy', 'A costume for your level you do not have yet.'],
    ];

    /**
     * A mystery prize made real for its winner: a ported piece of its kind the winner can use (level
     * at most its own, the closest 20 levels first) and does not have; a costume comes with its
     * hairstyle. Anything else is returned as it is; 500 Tokens when nothing fits.
     */
    public static function resolve(array $rewards, Character $c): array
    {
        $kind = (string) ($rewards[0] ?? '');
        if (!isset(self::MYSTERY[$kind])) {
            return $rewards;
        }
        $level = (int) $c->level;
        $gender = (int) $c->gender;
        $owned = [];
        foreach (GameDb::table('character_items')->where('character_id', $c->id)->get(['category', 'item_id']) as $it) {
            $owned[$it->category . ':' . (int) $it->item_id] = true;
        }
        $category = ['mystery_weapon' => 'weapon', 'mystery_skill' => 'skill', 'mystery_costume' => 'set'][$kind];
        $usable = [];
        foreach (NsPools::ported(self::MYSTERY[$kind][1]) as $x) {
            $id = (string) $x['id'];
            if ($category === 'set') {
                $id = GameData::forGender($id, $gender) ?? $id;
            }
            $num = (int) preg_replace('/\D/', '', $id);
            if ((int) ($x['level'] ?? 1) > $level || isset($owned["$category:$num"]) || GameData::blocked($category, $num)) {
                continue;
            }
            $usable[] = $x + ['gj_id' => $id];
        }
        $near = array_values(array_filter($usable, fn ($x) => (int) ($x['level'] ?? 1) >= $level - 20));
        $pool = $near ?: $usable;
        if (!$pool) {
            return ['token500'];
        }
        $pick = $pool[random_int(0, count($pool) - 1)];
        $out = [$pick['gj_id']];
        if ($category === 'set' && ($hair = NsPools::matchingHair($pick)) !== null) {
            $hairId = GameData::forGender((string) $hair['id'], $gender) ?? (string) $hair['id'];
            if (!isset($owned['hair:' . (int) preg_replace('/\D/', '', $hairId)])) {
                $out[] = $hairId;
            }
        }

        return $out;
    }

    public function available(): bool
    {
        return Calendar::run((string) config('gjui.giveaway.event')) !== null;
    }

    /** slot => ['title', 'rewards', 'winners', 'level'] of a week (same week, same prizes). */
    public static function prizes(int $week): array
    {
        $out = [];
        foreach ((array) config('gjui.giveaway.slots') as $i => $slot) {
            $prize = $slot['prize'];
            if (is_string($prize) && isset(self::MYSTERY[$prize])) {
                $out[$i] = [
                    'title' => (string) ($slot['title'] ?? self::MYSTERY[$prize][0]),
                    'rewards' => [$prize],
                    'winners' => max(1, (int) ($slot['winners'] ?? 1)),
                    'level' => max(1, (int) ($slot['level'] ?? 1)),
                ];
                continue;
            }
            if ($prize === 'costume') {
                $sets = array_filter(NsPools::ported('body_sets_boy'), fn ($x) => (int) ($x['level'] ?? 1) <= 80);
                $set = NsPools::pick($sets, $week, 301 + $i);
                $hair = $set ? NsPools::matchingHair($set) : null;
                $rewards = $set ? ($hair ? [$set['id'], $hair['id']] : [$set['id']]) : ['token300'];
            } elseif ($prize === 'skill') {
                $skill = NsPools::pick(NsPools::ported('skills'), $week, 311 + $i);
                $rewards = $skill ? [$skill['id']] : ['token300'];
            } else {
                $rewards = array_values((array) $prize);
            }
            $out[$i] = [
                'title' => (string) ($slot['title'] ?? self::rewardName($rewards[0])),
                'rewards' => $rewards,
                'winners' => max(1, (int) ($slot['winners'] ?? 1)),
                'level' => max(1, (int) ($slot['level'] ?? 1)),
            ];
        }

        return $out;
    }

    public function hubCard(): ?array
    {
        if (!$this->available()) {
            return null;
        }
        $prizes = self::prizes(self::week());
        $joined = GameDb::table('gj_giveaway_entries')->where(['period' => self::week(), 'user_id' => $this->user->id])->count();
        $open = count(array_filter($prizes, fn ($p) => (int) $this->c->level >= $p['level'])) - $joined;

        return $this->card($prizes[0]['rewards'] ?? ['token100'], 'Giveaway Center',
            $open > 0 ? 'Join for free and win!' : 'Winners are drawn when the week ends.',
            $this->button('Open', '@open', self::KEY), $open > 0 ? 'new' : '');
    }

    public function view(string $tab): array
    {
        if ($tab === 'ns') {
            return ['ns' => $this->nsData()];
        }
        $tab = $tab === 'winners' ? 'winners' : 'raffles';
        $week = self::week();
        $cards = [];
        if ($tab === 'raffles') {
            $joined = GameDb::table('gj_giveaway_entries')->where(['period' => $week, 'user_id' => $this->user->id])->pluck('slot')->map(fn ($s) => (int) $s)->all();
            $counts = GameDb::table('gj_giveaway_entries')->where('period', $week)->groupBy('slot')->selectRaw('slot, count(*) as n')->pluck('n', 'slot');
            foreach (self::prizes($week) as $i => $p) {
                $text = $p['winners'] . ' winner' . ($p['winners'] > 1 ? 's' : '') . ' · ' . (int) ($counts[$i] ?? 0) . ' joined';
                if (in_array($i, $joined, true)) {
                    $cards[] = $this->card($p['rewards'], $p['title'], $text, $this->button('Joined'), 'done');
                } elseif ((int) $this->c->level < $p['level']) {
                    $cards[] = $this->card($p['rewards'], $p['title'], $text, $this->button('Level ' . $p['level']), 'lock');
                } else {
                    $cards[] = $this->card($p['rewards'], $p['title'], $text, $this->button('Join', 'join', (string) $i), 'new');
                }
            }
        } else {
            $draws = GameDb::table('gj_giveaway_draws')->orderByDesc('period')->orderBy('slot')->limit(6)->get();
            foreach ($draws as $d) {
                $names = array_column((array) json_decode((string) $d->winners, true), 'name');
                $prize = (array) json_decode((string) $d->prize, true);
                $cards[] = $this->card($prize, self::rewardName((string) ($prize[0] ?? '')),
                    $names ? implode(', ', $names) : 'Nobody joined');
            }
        }
        $tickets = $this->premium() ? (int) config('gjui.giveaway.emblem_tickets', 1) : 1;

        return [
            'info' => 'Free raffles every week. Winners get the prize by in-game mail.' . ($tickets > 1 ? " Ninja Emblem: $tickets tickets each!" : ''),
            'stats' => '',
            'ends' => self::left(CarbonImmutable::createFromTimestamp(($week + 1) * Deals::WEEK)),
            'tabs' => [['id' => 'raffles', 'label' => 'This Week'], ['id' => 'winners', 'label' => 'Winners']],
            'tab' => $tab,
            'cols' => 3,
            'cards' => $cards,
        ];
    }

    /** "Giveaway #<n>": a raffle's number, counting up week by week. */
    private static function number(int $week, int $slot): int
    {
        return $week * max(1, count((array) config('gjui.giveaway.slots'))) + $slot + 1;
    }

    /**
     * What Ninja Sage's GiveawayCenter screen shows (the client's port of it): this week's raffles
     * (requirements, participants, time left, joined) and last week's with their winners, plus
     * the history of past draws.
     */
    private function nsData(): array
    {
        $week = self::week();
        $tickets = $this->premium() ? max(1, (int) config('gjui.giveaway.emblem_tickets', 1)) : 1;
        $joined = GameDb::table('gj_giveaway_entries')->where(['period' => $week, 'user_id' => $this->user->id])->pluck('slot')->map(fn ($s) => (int) $s)->all();
        $counts = GameDb::table('gj_giveaway_entries')->where('period', $week)->groupBy('slot')->selectRaw('slot, count(*) as n')->pluck('n', 'slot');
        $left = self::left(CarbonImmutable::createFromTimestamp(($week + 1) * Deals::WEEK));
        $list = [];
        foreach (self::prizes($week) as $i => $p) {
            $mystery = self::MYSTERY[(string) ($p['rewards'][0] ?? '')] ?? null;
            $list[] = [
                'id' => self::number($week, $i), 'slot' => $i, 'title' => $p['title'], 'prizes' => $this->icons($p['rewards']),
                // a mystery card's text is shorter: the card's tooltip tells the rest
                'desc' => ($mystery ? $mystery[2] . ' ' . $p['winners'] . ' winner' . ($p['winners'] > 1 ? 's' : '') . ', free to join!'
                    : $p['winners'] . ' winner' . ($p['winners'] > 1 ? 's' : '') . '. Free to join! The prize comes by in-game mail.')
                    . ($tickets > 1 ? " Ninja Emblem: $tickets tickets!" : ''),
                'participants' => (int) ($counts[$i] ?? 0), 'joined' => in_array($i, $joined, true), 'timestamp' => $left,
                'requirements' => [['name' => 'Reach level ' . $p['level'], 'progress' => min((int) $this->c->level, $p['level']), 'total' => $p['level']]],
            ];
        }
        $draws = GameDb::table('gj_giveaway_draws')->orderByDesc('period')->orderBy('slot')->limit(24)->get();
        $history = [];
        foreach ($draws as $d) {
            $winners = (array) json_decode((string) $d->winners, true);
            $prize = (array) json_decode((string) $d->prize, true);
            // the prize the draw kept (the slots of an older week may mean something else today)
            $title = self::rewardName((string) ($prize[0] ?? ''), (int) $this->c->gender);
            $entry = ['id' => self::number((int) $d->period, (int) $d->slot), 'title' => $title, 'prizes' => $this->icons($prize),
                'description' => $winners ? 'Winners: ' . implode(', ', array_column($winners, 'name')) : 'Nobody joined.',
                'ended_at' => CarbonImmutable::parse($d->drawn_at)->setTimezone(config('genjutsu.game_timezone'))->format('d/m/Y')];
            $history[] = $entry;
            // last week's raffles stay in the list with their winners, as Ninja Sage's ended ones
            if ((int) $d->period === $week - 1) {
                $list[] = $entry + ['slot' => (int) $d->slot, 'desc' => $entry['description'], 'participants' => GameDb::table('gj_giveaway_entries')
                    ->where(['period' => $d->period, 'slot' => $d->slot])->count(), 'winners' => $winners, 'requirements' => [],
                    'joined' => GameDb::table('gj_giveaway_entries')->where(['period' => $d->period, 'slot' => $d->slot, 'user_id' => $this->user->id])->exists()];
            }
        }

        return ['giveaways' => $list, 'history' => $history];
    }

    public function act(string $action, string $arg): array
    {
        $week = self::week();
        $prizes = self::prizes($week);
        $i = (int) $arg;
        if ($action !== 'join' || !ctype_digit($arg) || !isset($prizes[$i])) {
            throw new GameError('Invalid request.');
        }
        if ((int) $this->c->level < $prizes[$i]['level']) {
            throw new GameError('Reach level ' . $prizes[$i]['level'] . ' to join this giveaway.');
        }
        $inserted = GameDb::table('gj_giveaway_entries')->insertOrIgnore([
            'period' => $week, 'slot' => $i, 'user_id' => $this->user->id, 'character_id' => $this->c->id,
            'tickets' => $this->premium() ? max(1, (int) config('gjui.giveaway.emblem_tickets', 1)) : 1,
            'created_at' => now(),
        ]);
        if (!$inserted) {
            throw new GameError('You have already joined this giveaway.');
        }

        return ['message' => 'You joined the giveaway. Good luck! The winners are drawn when the week ends.'];
    }

    /**
     * Draws every finished raffle not drawn yet: winners by tickets, prize by mail. Safe to run
     * any number of times (the draw row is written first, in the same transaction). Returns the
     * number of raffles drawn.
     */
    public static function draw(): int
    {
        $done = 0;
        $weeks = GameDb::table('gj_giveaway_entries')->where('period', '<', self::week())->distinct()->pluck('period');
        foreach ($weeks as $week) {
            foreach (self::prizes((int) $week) as $slot => $p) {
                $done += GameDb::transaction(function () use ($week, $slot, $p) {
                    if (!GameDb::table('gj_giveaway_draws')->insertOrIgnore(['period' => $week, 'slot' => $slot,
                        'prize' => json_encode($p['rewards']), 'winners' => '[]', 'drawn_at' => now()])) {
                        return 0;   // drawn already
                    }
                    $entries = GameDb::table('gj_giveaway_entries')->where(['period' => $week, 'slot' => $slot])->get(['character_id', 'tickets'])->all();
                    $winners = [];
                    while ($entries && count($winners) < $p['winners']) {
                        $x = random_int(1, array_sum(array_map(fn ($e) => max(1, (int) $e->tickets), $entries)));
                        foreach ($entries as $k => $e) {
                            if (($x -= max(1, (int) $e->tickets)) <= 0) {
                                $winners[] = (int) $e->character_id;
                                array_splice($entries, $k, 1);
                                break;
                            }
                        }
                    }
                    $list = [];
                    foreach (Character::whereIn('id', $winners)->get() as $c) {
                        // a mystery prize becomes a piece for this winner's level
                        $rewards = self::resolve($p['rewards'], $c);
                        $names = implode(' + ', array_map(fn ($r) => self::rewardName((string) $r, (int) $c->gender), $rewards));
                        CharacterMail::send($c->id, 'You won the giveaway!',
                            isset(self::MYSTERY[(string) ($p['rewards'][0] ?? '')])
                                ? "Congratulations! You won the \"{$p['title']}\" giveaway. Picked for you: $names. Your prize is attached."
                                : "Congratulations! You won the \"{$p['title']}\" giveaway. Your prize is attached.",
                            $rewards, 'Giveaway Center');
                        \App\Social\Discord::dmCharacter((int) $c->id, "🎉 You won the **{$p['title']}** giveaway in the Genjutsu Giveaway Center! Your prize ($names) is in your in-game mail.");
                        GameDb::table('gj_feed')->insert(['kind' => self::KEY, 'character_id' => $c->id,
                            'character_name' => mb_substr((string) $c->name, 0, 40), 'reward' => $rewards[0], 'created_at' => now()]);
                        $list[] = ['id' => $c->id, 'name' => (string) $c->name, 'prize' => $rewards];
                    }
                    GameDb::table('gj_giveaway_draws')->where(['period' => $week, 'slot' => $slot])->update(['winners' => json_encode($list)]);

                    return 1;
                });
            }
        }

        return $done;
    }
}
