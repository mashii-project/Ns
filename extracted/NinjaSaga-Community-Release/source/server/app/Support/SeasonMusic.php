<?php

namespace App\Support;

use Carbon\CarbonImmutable;
use Carbon\CarbonInterface;

/**
 * Seasonal music of the game (config genjutsu.music): the season running now, the tracks the client
 * loads (extraData.gj_music) and the music options it gets back (extraData.option_data).
 */
final class SeasonMusic
{
    /** The client's track index of a season's theme (Panel.GJ_SEASON_INDEX). */
    public const SEASON_INDEX = 10;

    public const DIR = 'gj/sounds/season/';

    /** @return array{key: string, name: string, village: string, battle: array, from: string, to: string, start: CarbonImmutable}|null */
    public static function current(?CarbonInterface $now = null): ?array
    {
        $seasons = (array) config('genjutsu.music.seasons', []);
        $now = CarbonImmutable::instance($now ?? now())->setTimezone((string) config('genjutsu.game_timezone'));
        $force = (string) config('genjutsu.music.force', '');
        if ($force !== '' && isset($seasons[$force])) {
            return ['key' => $force, 'start' => $now->startOfDay()] + $seasons[$force];
        }
        $md = $now->format('m-d');
        foreach ($seasons as $key => $s) {
            // the Event Calendar's "theme.<key>" event decides when it runs (edited or switched off there)
            $run = self::calendar((string) $key, $now);
            if ($run !== false) {
                if ($run !== null) {
                    return ['key' => (string) $key, 'start' => CarbonImmutable::instance($run['start'])] + $s;
                }
                continue;
            }
            $from = (string) $s['from'];
            $to = (string) $s['to'];
            $in = $from <= $to ? ($md >= $from && $md <= $to) : ($md >= $from || $md <= $to);   // over the new year
            if ($in) {
                // the day it started: this year, or last year for the days after the new year
                $start = CarbonImmutable::createFromFormat('Y-m-d H:i:s', $now->year . '-' . $from . ' 00:00:00', $now->timezone);
                if ($start->greaterThan($now)) {
                    $start = $start->subYear();
                }

                return ['key' => (string) $key, 'start' => $start] + $s;
            }
        }

        return null;
    }

    /**
     * The running occurrence of the calendar event "theme.<key>": null when it is not on now, false
     * when the calendar has no such event (a fresh install before events:seed): the config dates then.
     */
    private static function calendar(string $key, CarbonImmutable $now): array|null|false
    {
        $event = 'theme.' . $key;
        $known = \Illuminate\Support\Facades\Cache::remember('theme-event:' . $event, 60,
            fn () => \App\Game\Support\GameDb::table('game_events')->where('key', $event)->exists() ? 1 : 0);
        if (!$known) {
            return false;
        }

        return \App\Game\Events\Calendar::run($event, $now);
    }

    /** extraData.gj_music: the season's name and tracks, or null outside the seasons. */
    public static function forClient(): ?array
    {
        $s = self::current();
        if ($s === null) {
            return null;
        }
        $battle = array_values((array) $s['battle']);

        return [
            'season' => $s['key'],
            'name' => (string) $s['name'],
            'village' => self::DIR . $s['village'],
            'battle' => $battle ? self::DIR . $battle[random_int(0, count($battle) - 1)] : '',
        ];
    }

    /**
     * extraData.option_data from the saved options (OptionData.setOption): a season's theme is the
     * pick while its season runs, unless the player chose a track after the season started.
     * @param array{music?: int, music_volume?: float, sound_volume?: float, at?: int} $saved
     */
    public static function options(array $saved, ?CarbonInterface $now = null): array
    {
        $season = self::current($now);
        $index = (int) ($saved['music'] ?? 0);
        if ($season !== null && (int) ($saved['at'] ?? 0) < $season['start']->getTimestamp()) {
            $index = self::SEASON_INDEX;
        }
        if ($season === null && $index === self::SEASON_INDEX) {
            $index = 0;
        }

        return [
            'music_index' => $index,
            'music_volume' => (float) ($saved['music_volume'] ?? 1),
            'sfx' => (int) round((float) ($saved['sound_volume'] ?? 1)) > 0 ? 1 : 0,
        ];
    }
}
