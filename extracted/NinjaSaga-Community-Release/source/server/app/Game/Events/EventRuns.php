<?php

namespace App\Game\Events;

use App\Game\Pve\Pve;
use App\Game\Support\GameDb;
use App\Game\Support\Seasons;
use App\Models\AutomationDeadLetter;
use App\Models\EventRun;
use App\Models\EventTransition;
use App\Models\NewsPost;
use App\Models\SeasonAudit;
use App\Models\SeasonEntry;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

/**
 * Every run of a calendar event and every season, with a state:
 *   scheduled > active > closing (its last hours) > ended > rewarded (seasons: rewards sent)
 * or cancelled when it was taken off the calendar. The calendar (game_events, Seasons) decides
 * the times; events:tick writes the runs down, logs each change in event_transitions with the
 * time it happened by the calendar, and opens a dead letter when a season's rewards are late.
 * The website's Event Calendar and /api/events/calendar read the runs.
 */
final class EventRuns
{
    public const STATES = ['scheduled', 'active', 'closing', 'ended', 'rewarded'];

    /** How far ahead runs are written down (days). */
    public const AHEAD = 60;

    /** Seasons: key => [name, the automation job that sends their rewards] */
    public const SEASONS = [
        'season.clan' => ['Clan Season', 'clan_season'],
        'season.pvp' => ['Arena League Season', 'pvp_season'],
        'season.pve' => ['Cooperative Hunting', 'pve_season'],
    ];

    /** Hours after a season's check ends before missing rewards are a problem. */
    private const GRACE_HOURS = 3;

    /** Brings every run up to date. @return list<string> what changed */
    public static function tick(?CarbonImmutable $now = null): array
    {
        $now ??= Calendar::now();
        $from = $now->subDays(2);
        $to = $now->addDays(self::AHEAD);
        $expected = array_merge(self::events($from, $to), self::seasons(self::firstSeason(), $to));
        $rows = EventRun::where('kind', 'season')
            ->orWhereIn('state', ['scheduled', 'active', 'closing'])
            ->orWhereNull('ends_at')
            ->orWhere('ends_at', '>=', self::db($from->subDay()))
            ->get();

        $done = [];
        $used = [];
        foreach ($expected as $e) {
            $row = self::find($rows, $e, $used);
            $closing = self::closing($e['start'], $e['end']);
            if ($row === null) {
                $row = EventRun::create([
                    'key' => $e['key'], 'name' => $e['name'], 'kind' => $e['kind'], 'ref' => $e['ref'], 'state' => 'scheduled',
                    'starts_at' => self::db($e['start']), 'ends_at' => self::db($e['end']), 'closing_at' => self::db($closing),
                ]);
                self::log($row, null, 'scheduled', $e['start']->lt($now) ? $e['start'] : $now, 'On the calendar');
                $rows->push($row);
            } elseif (!self::same($row->starts_at, $e['start']) || !self::same($row->ends_at, $e['end'])) {
                $note = 'Dates changed from ' . self::span($row->starts_at, $row->ends_at) . ' to ' . self::span($e['start'], $e['end']);
                $row->update(['starts_at' => self::db($e['start']), 'ends_at' => self::db($e['end']), 'closing_at' => self::db($closing)]);
                self::log($row, $row->state, $row->state, $now, $note);
                $done[] = "{$row->name}: dates changed";
            }
            $used[$row->id] = true;
            array_push($done, ...self::advance($row, $now));
        }

        foreach ($rows as $row) {
            if (isset($used[$row->id]) || in_array($row->state, ['rewarded', 'cancelled'], true)) {
                continue;
            }
            if ($row->kind === 'season' || ($row->ends_at !== null && $row->ends_at->lte($from))) {
                array_push($done, ...self::advance($row, $now));   // left behind by the window: finish it by its own dates
            } elseif ($row->state === 'scheduled') {
                self::move($row, 'cancelled', $now, 'Taken off the calendar');
                $done[] = "{$row->name}: cancelled";
            } elseif (in_array($row->state, ['active', 'closing'], true)) {
                $row->update(['ends_at' => self::db($now), 'closing_at' => null]);
                self::move($row, 'ended', $now, 'Stopped early: taken off the calendar');
                $done[] = "{$row->name}: stopped early";
            }
        }

        foreach ($rows as $row) {
            if ($row->kind === 'season' && $row->state === 'ended' && ($late = self::lateRewards($row, $now))) {
                $done[] = $late;
            }
        }

        return $done;
    }

    /**
     * The calendar for the website and the API: what ran comes from event_runs, what runs now and
     * what is coming from the calendar itself (right to the second, between ticks too). Store
     * sales are not shown before they start, so nobody waits for one to buy.
     *
     * @return list<array<string, mixed>> runs overlapping $from..$to, by start
     */
    public static function calendar(CarbonImmutable $from, CarbonImmutable $to): array
    {
        $now = Calendar::now();
        $out = [];
        if ($from->lt($now)) {
            $past = EventRun::whereIn('state', ['ended', 'rewarded'])
                ->where('ends_at', '>', self::db($from))->where('starts_at', '<', self::db($to->lt($now) ? $to : $now))->get();
            foreach ($past as $r) {
                $out[] = self::item($r);
            }
        }
        if ($to->gt($now)) {
            $start = $from->gt($now) ? $from : $now;
            foreach (array_merge(self::events($start, $to), self::seasons($start, $to)) as $e) {
                $closing = self::closing($e['start'], $e['end']);
                $state = match (true) {
                    $now->lt($e['start']) => 'scheduled',
                    $closing === null || $now->lt($closing) => 'active',
                    default => 'closing',
                };
                if (($e['end'] !== null && $e['end']->lte($now)) || ($state === 'scheduled' && $e['kind'] === 'sale')) {
                    continue;
                }
                $out[] = $e + ['state' => $state, 'closing' => $closing, 'rewarded_at' => null, 'top' => []];
            }
        }
        usort($out, fn ($a, $b) => [$a['start'], $a['name']] <=> [$b['start'], $b['name']]);

        return self::withNews($out);
    }

    /** A written-down run in the shape calendar() returns. */
    public static function item(EventRun $r): array
    {
        $tz = config('genjutsu.game_timezone');

        return [
            'key' => $r->key, 'name' => $r->name, 'kind' => $r->kind, 'ref' => $r->ref, 'state' => $r->state,
            'start' => $r->starts_at->setTimezone($tz), 'end' => $r->ends_at?->setTimezone($tz),
            'closing' => $r->closing_at?->setTimezone($tz), 'rewarded_at' => $r->rewarded_at?->setTimezone($tz),
            'top' => (array) ($r->summary['top'] ?? []),
        ];
    }

    /** Adds 'news' (the slug of the post published for the run, or null) to calendar items. */
    public static function withNews(array $items): array
    {
        $keys = [];
        foreach ($items as $i => $it) {
            $keys[$i] = $it['kind'] === 'season'
                ? ["classic:season:" . substr($it['key'], 7) . ":{$it['ref']}:paid", "classic:season:" . substr($it['key'], 7) . ":{$it['ref']}:check",
                    ...($it['key'] === 'season.pvp' ? ["classic:pvp:season:{$it['ref']}:paid", "classic:pvp:season:{$it['ref']}:end"] : [])]
                : [EventAnnouncer::SERVER . ':event:' . $it['key'] . ':' . $it['start']->format('Y-m-d')];
        }
        $slugs = NewsPost::published()->whereIn('source_key', array_merge([], ...array_values($keys)))->pluck('slug', 'source_key');
        foreach ($items as $i => $it) {
            $items[$i]['news'] = collect($keys[$i])->map(fn ($k) => $slugs[$k] ?? null)->filter()->first();
        }

        return $items;
    }

    /** Names of the features that are open every day (not events). */
    public static function alwaysOpen(): array
    {
        $names = array_map(fn ($k) => Calendar::name($k), array_filter(Calendar::keys(), fn ($k) => Calendar::alwaysOn($k)));
        sort($names);

        return array_values(array_unique($names));
    }

    /** Events that run every week: [name, weekdays (0 = Sunday)], by name. */
    public static function weekly(): array
    {
        $out = [];
        foreach (Calendar::keys() as $key) {
            if (!Calendar::alwaysOn($key) && ($days = Calendar::weekdays($key)) !== null) {
                $out[] = ['name' => Calendar::name($key), 'days' => $days, 'key' => $key];
            }
        }
        usort($out, fn ($a, $b) => $a['name'] <=> $b['name']);

        return $out;
    }

    // ---------------------------------------------------------------------

    /** Calendar events in $from..$to (features that are always open left out). */
    private static function events(CarbonImmutable $from, CarbonImmutable $to): array
    {
        $out = [];
        foreach (Calendar::keys() as $key) {
            if (Calendar::alwaysOn($key)) {
                continue;
            }
            $kind = match (true) {
                str_starts_with($key, 'store_sale.') => 'sale',
                Calendar::weekdays($key) !== null => 'weekly',
                default => 'event',
            };
            foreach (Calendar::spans($key, $from, $to) as $s) {
                $out[] = ['key' => $key, 'name' => $s['name'], 'kind' => $kind, 'ref' => null, 'start' => $s['start'], 'end' => $s['end']];
            }
        }

        return $out;
    }

    /** Clan and Arena seasons (game.seasons) and the monthly Cooperative Hunting seasons in $from..$to. */
    private static function seasons(CarbonImmutable $from, CarbonImmutable $to): array
    {
        $out = [];
        foreach (['clan', 'pvp'] as $kind) {
            for ($n = Seasons::number($kind, $from), $last = Seasons::number($kind, $to); $n <= $last + 1; $n++) {
                $d = Seasons::dates($kind, $n);
                $out[] = ['key' => "season.$kind", 'name' => self::SEASONS["season.$kind"][0] . ' ' . $n, 'kind' => 'season', 'ref' => (string) $n] + $d;
            }
        }
        for ($m = $from->setTimezone(config('genjutsu.game_timezone'))->startOfMonth(); $m->lt($to); $m = $m->addMonthNoOverflow()) {
            $out[] = ['key' => 'season.pve', 'name' => self::SEASONS['season.pve'][0] . ' ' . $m->format('F Y'), 'kind' => 'season',
                'ref' => Pve::season($m), 'start' => $m, 'end' => $m->addMonthNoOverflow()];
        }

        return array_values(array_filter($out, fn ($s) => $s['start']->lt($to) && $s['end']->gt($from)));
    }

    private static function firstSeason(): CarbonImmutable
    {
        return CarbonImmutable::parse((string) config('game.seasons.start'), config('genjutsu.game_timezone'))->startOfDay();
    }

    /** The written-down run an expected one is: the same start (seasons: the same number), else one it overlaps. */
    private static function find(Collection $rows, array $e, array $used): ?EventRun
    {
        $free = $rows->filter(fn (EventRun $r) => !isset($used[$r->id]) && $r->key === $e['key']);
        if ($e['kind'] === 'season') {
            return $free->first(fn (EventRun $r) => $r->ref === $e['ref']);
        }

        return $free->first(fn (EventRun $r) => self::same($r->starts_at, $e['start']))
            ?? $free->first(fn (EventRun $r) => $r->state !== 'rewarded' && ($e['end'] === null || $r->starts_at->lt($e['end'])) && ($r->ends_at === null || $r->ends_at->gt($e['start'])));
    }

    /** Moves a run to the state its dates (and, for a season, its rewards) say, logging every step. */
    private static function advance(EventRun $row, CarbonImmutable $now): array
    {
        if ($row->kind === 'season' && $row->rewarded_at === null && $row->ends_at !== null && $now->gte($row->ends_at)
            && ($at = self::rewardedAt($row))) {
            $row->forceFill(['rewarded_at' => self::db($at), 'summary' => self::summary($row)]);
        }
        $target = match (true) {
            $now->lt($row->starts_at) => 'scheduled',
            $row->ends_at === null || $now->lt($row->closing_at ?? $row->ends_at) => 'active',
            $now->lt($row->ends_at) => 'closing',
            $row->rewarded_at !== null => 'rewarded',
            default => 'ended',
        };
        if ($target === $row->state) {
            if ($row->isDirty()) {
                $row->save();
            }

            return [];
        }
        $from = array_search($row->state, self::STATES, true);
        $to = array_search($target, self::STATES, true);
        if ($row->state === 'cancelled') {
            self::move($row, $target, $now, 'Back on the calendar');
        } elseif ($to > $from) {
            foreach (array_slice(self::STATES, $from + 1, $to - $from) as $state) {
                $at = match ($state) { 'active' => $row->starts_at, 'closing' => $row->closing_at, 'ended' => $row->ends_at, default => $row->rewarded_at };
                self::move($row, $state, $at !== null && $at->lt($now) ? $at : $now);
            }
        } elseif ($row->state !== 'rewarded') {
            self::move($row, $target, $now, 'Follows the new dates');
        } else {
            return [];
        }
        if ($target === 'rewarded') {
            // a late-rewards letter of this season closes itself
            AutomationDeadLetter::open()->where('module', self::SEASONS[$row->key][1])->where('error', 'like', $row->name . ' ended %')
                ->update(['resolution' => 'recovered', 'resolved_at' => now()]);
        }

        return ["{$row->name}: $target"];
    }

    private static function move(EventRun $row, string $to, CarbonImmutable $at, ?string $note = null): void
    {
        $from = $row->state;
        $row->state = $to;
        $row->save();
        self::log($row, $from, $to, $at, $note);
    }

    private static function log(EventRun $row, ?string $from, string $to, CarbonImmutable $at, ?string $note = null): void
    {
        EventTransition::create(['event_run_id' => $row->id, 'from' => $from, 'to' => $to, 'at' => self::db($at), 'note' => $note]);
    }

    /**
     * When the rewards of a season went out (null: not yet): its season check (App\Game\Seasons\Audit),
     * or for seasons paid before the check existed the old markers. A season nobody played has nothing to send.
     */
    private static function rewardedAt(EventRun $row): ?CarbonImmutable
    {
        $audit = SeasonAudit::where('kind', substr($row->key, 7))->where('ref', (string) $row->ref)->first();
        if ($audit !== null) {
            return $audit->paid_at;
        }
        $at = match ($row->key) {
            'season.clan' => GameDb::table('clan_season_results')->where('season', (int) $row->ref)->where('rank', 0)->value('created_at')
                ?? ((int) GameDb::table('clans')->min('season') > (int) $row->ref ? $row->ends_at : null),
            'season.pvp' => GameDb::table('pvp_seasons')->where('season', (int) $row->ref)->value('paid_at'),
            'season.pve' => GameDb::table('pve_seasons')->where('season', $row->ref)->value('paid_at')
                ?? (GameDb::table('pve_scores')->where('season', $row->ref)->exists() ? null : $row->ends_at),
            default => null,
        };

        return $at === null ? null : ($at instanceof CarbonImmutable ? $at : CarbonImmutable::parse((string) $at, config('app.timezone')));
    }

    /** The top 3 of a season when its rewards went out, kept as they were then. */
    private static function summary(EventRun $row): array
    {
        $audit = SeasonAudit::where('kind', substr($row->key, 7))->where('ref', (string) $row->ref)->first();
        if ($audit !== null) {
            $unit = $row->key === 'season.clan' ? ' reputation' : ' points';

            return ['top' => SeasonEntry::where('audit_id', $audit->id)->whereNotNull('final_rank')->orderBy('final_rank')->limit(3)->get()
                ->map(fn ($e) => ['name' => $e->name, 'note' => isset($e->data['master']) ? 'Master ' . $e->data['master'] : null,
                    'score' => number_format($e->finalPoints()) . $unit])->values()->all()];
        }
        $top = match ($row->key) {
            'season.clan' => GameDb::table('clan_season_results')->where('season', (int) $row->ref)->where('rank', '>', 0)->orderBy('rank')->limit(3)->get()
                ->map(fn ($r) => ['name' => (string) $r->name, 'note' => $r->master ? 'Master ' . $r->master : null, 'score' => number_format((int) $r->reputation) . ' reputation'])->all(),
            'season.pvp' => GameDb::table('pvp_season_results as r')->join('characters as c', 'c.id', '=', 'r.character_id')
                ->where('r.season', (int) $row->ref)->orderBy('r.rank')->limit(3)->get(['c.name', 'r.league', 'r.points'])
                ->map(fn ($r) => ['name' => (string) $r->name, 'note' => $r->league . ' League', 'score' => number_format((int) $r->points) . ' points'])->all(),
            'season.pve' => array_map(fn ($r) => ['name' => $r['character_name'], 'note' => null, 'score' => number_format($r['score']) . ' points'],
                array_slice(Pve::ranking((string) $row->ref)['ranking_list'], 0, 3)),
            default => [],
        };

        return ['top' => array_values($top)];
    }

    /** A dead letter for staff when a season ended a while ago and its rewards are not out (reported once). */
    private static function lateRewards(EventRun $row, CarbonImmutable $now): ?string
    {
        $grace = self::GRACE_HOURS + (int) config('game.season_audit.review_hours', 24);   // the season check runs first
        if ($row->ends_at === null || $row->ends_at->addHours($grace)->gt($now)) {
            return null;
        }
        $job = self::SEASONS[$row->key][1];
        $text = $row->name . ' ended ' . intdiv($now->getTimestamp() - $row->ends_at->getTimestamp(), 3600) . ' hours ago and its rewards are not sent yet. Run the job again or check its errors.';
        $open = AutomationDeadLetter::open()->where('module', $job)->latest('id')->first();
        if ($open === null) {
            AutomationDeadLetter::create(['module' => $job, 'error' => $text, 'attempts' => 1]);

            return "{$row->name}: rewards late";
        }
        if (str_starts_with($open->error, $row->name . ' ended ')) {
            $open->update(['error' => $text]);
        }   // else the job's own failure letter already tells staff

        return null;
    }

    /** A run's last hours: a quarter of it, at most a day. */
    private static function closing(CarbonImmutable $start, ?CarbonImmutable $end): ?CarbonImmutable
    {
        return $end === null ? null : $end->subSeconds(min(86400, intdiv(max(0, $end->getTimestamp() - $start->getTimestamp()), 4)));
    }

    /** A time as the database keeps it (the app time zone). */
    private static function db(?CarbonImmutable $t): ?CarbonImmutable
    {
        return $t?->setTimezone(config('app.timezone'));
    }

    private static function same(?CarbonImmutable $a, ?CarbonImmutable $b): bool
    {
        return $a === null || $b === null ? $a === $b : $a->getTimestamp() === $b->getTimestamp();
    }

    private static function span(?CarbonImmutable $start, ?CarbonImmutable $end): string
    {
        $tz = config('genjutsu.game_timezone');

        return ($start?->setTimezone($tz)->format('j M Y H:i') ?? '?') . ' until ' . ($end?->setTimezone($tz)->format('j M Y H:i') ?? 'open end');
    }
}
