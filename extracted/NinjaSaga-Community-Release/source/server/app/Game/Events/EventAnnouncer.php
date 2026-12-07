<?php

namespace App\Game\Events;

use App\Models\NewsPost;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Log;

/**
 * Publishes a news post on the website when an event of the calendar starts
 * (params.news: title, summary, body, optional image = public disk path). One post
 * per occurrence: back-to-back days (Saturday + Sunday) count as one, and the post
 * remembers its source so re-runs never post twice.
 */
final class EventAnnouncer
{
    public const SERVER = 'classic';

    /** @return string[] titles posted now */
    public static function run(): array
    {
        $posted = [];
        foreach (Calendar::running() as $key => $occ) {
            $news = (array) ($occ['params']['news'] ?? []);
            if (empty($news['title']) || empty($news['body'])) {
                continue;
            }
            ['start' => $start, 'end' => $end] = Calendar::run($key);
            // an event that runs every day has no start within Calendar::run's look-back, which slides
            // day by day: it is announced once a week (Special Deals bring a new set every week)
            $since = Calendar::active($key, $start->subSecond()) ? $occ['start']->format('o-\WW') : $start->format('Y-m-d');
            $post = self::publish(self::SERVER . ':event:' . $key . ':' . $since, $news, $end);
            if ($post) {
                Log::info('event news posted', ['event' => $key, 'post' => $post->slug]);
                $posted[] = $post->title;
            }
        }
        if ($post = SoccerFever::announce()) {
            $posted[] = $post->title;
        }

        return $posted;
    }

    /** Posts news once per source key (null when already posted). */
    public static function publish(string $source, array $news, ?CarbonImmutable $end = null): ?NewsPost
    {
        if (NewsPost::where('source_key', $source)->exists()) {
            return null;
        }
        $post = new NewsPost([
            'title' => mb_substr((string) $news['title'], 0, 150),
            'server' => self::SERVER,
            'summary' => isset($news['summary']) ? mb_substr((string) $news['summary'], 0, 300) : null,
            'body' => self::body((string) $news['body'], $end),
            'image_path' => $news['image'] ?? null,
            'is_pinned' => false,
            'published_at' => now(),
        ]);
        $post->source_key = $source;
        $post->save();

        return $post;
    }

    /** The post body plus when the event ends (server time). */
    private static function body(string $body, ?CarbonImmutable $end): string
    {
        if ($end !== null) {
            $body .= "\n\n*Ends " . $end->subSecond()->format('l, j F Y \a\t H:i') . ' (server time).*';
        }

        return $body;
    }
}
