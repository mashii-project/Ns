<?php

namespace App\Http\Controllers\Site;

use App\Game\Events\Calendar;
use App\Game\Events\EventRuns;
use App\Http\Controllers\Controller;
use App\Models\EventRun;
use App\Support\GameClock;
use Carbon\CarbonImmutable;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\View\View;

/**
 * The Event Calendar (classic server): what runs now, what is coming and what ran, in server
 * time (SGT) and UTC; GET /api/events/calendar gives the same as JSON.
 */
class EventCalendarController extends Controller
{
    private const DAYS = [1 => 'Monday', 2 => 'Tuesday', 3 => 'Wednesday', 4 => 'Thursday', 5 => 'Friday', 6 => 'Saturday', 0 => 'Sunday'];

    public function page(Request $request): View
    {
        $now = Calendar::now();
        $data = ['tab' => $request->query('tab') === 'past' ? 'past' : 'upcoming', 'clock' => GameClock::forView(), 'now' => $now];

        if ($data['tab'] === 'past') {
            $page = EventRun::whereIn('state', ['ended', 'rewarded'])->where('kind', '!=', 'weekly')
                ->orderByDesc('ends_at')->orderBy('name')->paginate(20)->withQueryString();
            $data['past'] = $page->setCollection(collect(EventRuns::withNews($page->getCollection()->map(fn (EventRun $r) => EventRuns::item($r))->all())));

            return view('site.events', $data);
        }

        $items = EventRuns::calendar($now, $now->addDays(EventRuns::AHEAD));
        $running = array_filter($items, fn ($i) => in_array($i['state'], ['active', 'closing'], true));
        usort($running, fn ($a, $b) => [$a['end'] === null, $a['end'], $a['name']] <=> [$b['end'] === null, $b['end'], $b['name']]);
        $coming = [];
        foreach ($items as $i) {   // the next run of each event (monthly offers come back every month)
            if ($i['state'] === 'scheduled' && $i['kind'] !== 'weekly' && !isset($coming[$i['key']])) {
                $coming[$i['key']] = $i;
            }
        }

        return view('site.events', $data + [
            'running' => $running,
            'coming' => array_values($coming),
            'weekly' => array_map(fn ($w) => $w + ['when' => self::weekdays($w['days'])], EventRuns::weekly()),
            'always' => EventRuns::alwaysOpen(),
        ]);
    }

    /**
     * GET /api/events/calendar?from=&to=&tz=  (dates as YYYY-MM-DD or ISO 8601, read in tz;
     * tz an IANA name, default the server time zone). Runs overlapping from..to, at most 400 days.
     */
    public function api(Request $request): JsonResponse
    {
        $tzName = trim((string) $request->query('tz', ''));
        $tzName = match (strtoupper($tzName)) { '' => (string) config('genjutsu.game_timezone'), 'SGT' => 'Asia/Singapore', 'UTC', 'Z' => 'UTC', default => $tzName };
        if (!in_array($tzName, \DateTimeZone::listIdentifiers(), true) && $tzName !== 'UTC') {
            return response()->json(['error' => 'Unknown time zone. Use an IANA name such as Asia/Singapore or UTC.'], 422);
        }
        $tz = new \DateTimeZone($tzName);
        try {
            $today = CarbonImmutable::now($tz)->startOfDay();
            $from = $request->filled('from') ? CarbonImmutable::parse((string) $request->query('from'), $tz) : $today->subDays(30);
            $to = $request->filled('to') ? CarbonImmutable::parse((string) $request->query('to'), $tz) : $today->addDays(EventRuns::AHEAD + 1);
        } catch (\Throwable) {
            return response()->json(['error' => 'from and to must be dates such as 2026-11-01.'], 422);
        }
        if ($to->lte($from) || $from->diffInDays($to) > 400) {
            return response()->json(['error' => 'to must be after from, at most 400 days later.'], 422);
        }

        $body = Cache::remember('events-api:' . md5($tzName . '|' . $from->getTimestamp() . '|' . $to->getTimestamp()), 60, fn () => [
            'timezone' => $tzName,
            'from' => $from->toIso8601String(),
            'to' => $to->toIso8601String(),
            'runs' => array_map(fn ($i) => [
                'key' => $i['key'],
                'name' => $i['name'],
                'type' => $i['kind'],
                'state' => $i['state'],
                'season' => $i['kind'] === 'season' ? $i['ref'] : null,
                'start' => $i['start']->setTimezone($tz)->toIso8601String(),
                'end' => $i['end']?->setTimezone($tz)->toIso8601String(),
                'start_utc' => $i['start']->utc()->toIso8601ZuluString(),
                'end_utc' => $i['end']?->utc()->toIso8601ZuluString(),
                'rewards_sent_at' => $i['rewarded_at']?->utc()->toIso8601ZuluString(),
                'top' => $i['top'],
                'news' => $i['news'] ? route('site.news.show', $i['news']) : null,
            ], EventRuns::calendar($from, $to)),
            'always_open' => EventRuns::alwaysOpen(),
        ]);

        return response()->json(['now' => CarbonImmutable::now($tz)->toIso8601String()] + $body)
            ->header('Cache-Control', 'public, max-age=60');
    }

    /** [6, 0] → "Saturday and Sunday" (the week from Monday). */
    private static function weekdays(array $days): string
    {
        usort($days, fn ($a, $b) => ($a + 6) % 7 <=> ($b + 6) % 7);
        $names = array_map(fn ($d) => self::DAYS[$d] ?? '?', $days);
        $last = array_pop($names);

        return $names ? implode(', ', $names) . ' and ' . $last : (string) $last;
    }
}
