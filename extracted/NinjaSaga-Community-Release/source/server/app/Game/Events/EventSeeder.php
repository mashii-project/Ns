<?php

namespace App\Game\Events;

use App\Game\Support\GameDb;

/**
 * Writes the default events of config/events.php into game_events. Rows that already
 * exist (same key) are left alone, so schedules edited in the admin panel survive.
 */
final class EventSeeder
{
    /** @return int rows added */
    public static function seed(): int
    {
        $added = 0;
        foreach (config('events') as $key => $event) {
            if ($key === 'play' || !is_array($event) || !isset($event['recurrence'])) {
                continue;
            }
            if (GameDb::table('game_events')->where('key', $key)->exists()) {
                continue;
            }
            GameDb::table('game_events')->insert([
                'key' => $key,
                'name' => $event['name'],
                'recurrence' => $event['recurrence'],
                'rule' => json_encode($event['rule'] ?? []),
                'starts_at' => $event['starts_at'] ?? null,
                'ends_at' => $event['ends_at'] ?? null,
                'params' => json_encode($event['params'] ?? [], JSON_UNESCAPED_UNICODE),
                'enabled' => true,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $added++;
        }
        Calendar::forget();

        return $added;
    }

    /** Gameplay settings of an event (config events.play.<key>). */
    public static function play(string $key): array
    {
        $play = ((array) config('events.play', []))[$key] ?? null;   // keys may hold dots ("offer.childrens_day")
        if ($play === null && str_starts_with($key, 'gj.') && config('gjui.events.' . substr($key, 3))) {
            return \App\Game\Ui\Panels\SeasonEvent::play($key);   // season events of the Events window
        }

        return (array) ($play ?? []);
    }
}
