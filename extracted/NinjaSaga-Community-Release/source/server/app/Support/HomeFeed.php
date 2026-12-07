<?php

namespace App\Support;

use App\Game\Events\Calendar;
use App\Game\Events\EventRuns;
use App\Game\Support\PvpRecords;
use App\Models\NewsPost;
use App\Models\User;
use Illuminate\Support\Facades\Cache;

/**
 * What the v2 home page shows: the running event, the latest news, the Arena top 5 and the
 * coming events. Cached for two minutes; every part fails soft (an empty list, never an error page).
 */
final class HomeFeed
{
    public static function get(): array
    {
        return Cache::remember('home:feed:v2', 120, fn () => [
            'news' => self::safe(fn () => NewsPost::published()->forServer('classic')
                ->orderByDesc('is_pinned')->orderByDesc('published_at')->limit(4)
                ->get(['id', 'title', 'slug', 'summary', 'image_path', 'source_key', 'published_at'])
                ->map(fn (NewsPost $p) => [
                    'title' => $p->title, 'summary' => $p->summary, 'url' => route('site.news.show', $p->slug),
                    'image' => $p->image_path ? $p->imageUrl() : null, 'date' => $p->published_at,
                    'tag' => self::tag($p->title, $p->source_key),
                ])->all()),
            'arena' => self::safe(function () {
                $out = array_flip(User::whereNotNull('banned_at')->orWhere('role', '!=', User::ROLE_PLAYER)->pluck('id')->all());

                return array_slice(array_values(array_map(fn ($r) => ['name' => $r->name, 'points' => (int) $r->season_points],
                    array_filter(PvpRecords::ranking(15), fn ($r) => !isset($out[$r->user_id])))), 0, 5);
            }),
            'events' => self::safe(function () {
                $now = Calendar::now();
                $items = array_values(array_filter(EventRuns::calendar($now, $now->addDays(30)),
                    fn ($i) => $i['kind'] !== 'weekly' && in_array($i['state'], ['active', 'closing', 'scheduled'], true)));
                usort($items, fn ($a, $b) => [$a['state'] === 'scheduled', $a['start']] <=> [$b['state'] === 'scheduled', $b['start']]);
                $seen = [];
                $items = array_values(array_filter($items, function ($i) use (&$seen) {
                    if (isset($seen[$i['key']])) {
                        return false;
                    }

                    return $seen[$i['key']] = true;
                }));

                return array_map(fn ($i) => [
                    'name' => $i['name'], 'running' => $i['state'] !== 'scheduled', 'start' => $i['start'], 'end' => $i['end'],
                    // share of the event's time already gone (0 for a coming one)
                    'done' => $i['state'] === 'scheduled' || !$i['end'] ? 0
                        : (int) round(100 * max(0, min(1, ($now->getTimestamp() - $i['start']->getTimestamp()) / max(1, $i['end']->getTimestamp() - $i['start']->getTimestamp())))),
                ], array_slice($items, 0, 4));
            }),
        ]);
    }

    /** The label on a news line: Hotfix, Update, Event or News. */
    private static function tag(string $title, ?string $source): string
    {
        return match (true) {
            str_starts_with(strtolower($title), 'hotfix') => 'Hotfix',
            stripos($title, 'update') !== false => 'Update',
            $source !== null && $source !== '' => 'Event',
            default => 'News',
        };
    }

    private static function safe(callable $fn): array
    {
        try {
            return (array) $fn();
        } catch (\Throwable $e) {
            report($e);

            return [];
        }
    }
}
