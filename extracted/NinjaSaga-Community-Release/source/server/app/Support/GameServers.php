<?php

namespace App\Support;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cookie;

/**
 * The game servers of the site (config genjutsu.servers). Pages that differ per
 * server (news, store, rankings, play) read the choice from ?server=, then from the
 * player's last choice (cookie), then fall back to the first open server.
 */
final class GameServers
{
    public const COOKIE = 'gj_server';

    /** key => settings + 'key', open servers only. */
    public static function enabled(): array
    {
        $out = [];
        foreach ((array) config('genjutsu.servers') as $key => $s) {
            if (!empty($s['enabled'])) {
                $out[$key] = ['key' => $key] + $s;
            }
        }

        return $out;
    }

    public static function get(string $key): ?array
    {
        return self::enabled()[$key] ?? null;
    }

    public static function default(): string
    {
        return (string) array_key_first(self::enabled());
    }

    public static function name(string $key): string
    {
        $s = (array) config("genjutsu.servers.$key");

        return $s ? $s['name'] . (filled($s['version']) ? ' (' . $s['version'] . ')' : '') : 'All servers';
    }

    /** The server this request is about; an explicit ?server= is remembered for next time. */
    public static function resolve(Request $request): string
    {
        $asked = (string) $request->query('server', '');
        if ($asked !== '' && self::get($asked)) {
            Cookie::queue(self::COOKIE, $asked, 60 * 24 * 365);

            return $asked;
        }
        $remembered = (string) $request->cookie(self::COOKIE, '');

        return self::get($remembered) ? $remembered : self::default();
    }
}
