<?php

namespace App\Support;

/**
 * The seasonal look of the game and the website (config genjutsu.season_theme, Site Settings > Game):
 * the snowy village of Christmas, the pumpkins of Halloween. 'auto' follows the dates of the music
 * seasons (SeasonMusic), 'off' shows none, a season key shows that one now. The client gets it as
 * extraData.gj_season (Panel.gjTheme*), the website as a class on its body (season-<key>).
 */
final class Season
{
    public const MODES = ['auto', 'off'];

    /** The seasons a theme can show: the keys of genjutsu.music.seasons. @return list<string> */
    public static function keys(): array
    {
        return array_map('strval', array_keys((array) config('genjutsu.music.seasons', [])));
    }

    /** The season whose look shows now, or null. */
    public static function theme(): ?string
    {
        $mode = (string) config('genjutsu.season_theme', 'auto');
        if ($mode === 'off') {
            return null;
        }
        if ($mode !== 'auto') {
            return in_array($mode, self::keys(), true) ? $mode : null;
        }

        return SeasonMusic::current()['key'] ?? null;
    }

    /** Site Settings choices: auto, off and every season. @return array<string, string> */
    public static function options(): array
    {
        $out = ['auto' => 'By the Event Calendar (Christmas Village, Halloween Village)', 'off' => 'Off'];
        foreach ((array) config('genjutsu.music.seasons', []) as $key => $s) {
            $out[(string) $key] = 'Always ' . (string) ($s['name'] ?? $key);
        }

        return $out;
    }

    /** Local development only: the client measures the village roofs (Panel.gjThemeScan). */
    public static function scan(): bool
    {
        return (bool) config('genjutsu.season_scan', false) && app()->environment('local');
    }
}
