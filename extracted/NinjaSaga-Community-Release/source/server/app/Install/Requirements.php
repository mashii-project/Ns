<?php

namespace App\Install;

use Illuminate\Support\Facades\Http;

/**
 * What the server needs before the wizard may install: the newest PHP (never an older release:
 * new PHP flaws are found all the time), its extensions, writable folders and the game's files.
 * A failed "blocking" check stops the wizard; the others are warnings.
 */
final class Requirements
{
    /** @return list<array{name: string, ok: bool, blocking: bool, detail: string}> */
    public static function check(): array
    {
        $checks = [];
        $min = (string) config('install.php_min');
        $checks[] = self::row('PHP ' . PHP_VERSION, version_compare(PHP_VERSION, $min, '>='), true,
            version_compare(PHP_VERSION, $min, '>=') ? 'At least ' . $min . '.' : 'This server runs ' . PHP_VERSION . '; ' . $min . ' or newer is required.');
        foreach (self::liveChecks() as $row) {
            $checks[] = $row;
        }

        foreach ((array) config('install.extensions') as $ext) {
            $checks[] = self::row('PHP extension ' . $ext, extension_loaded($ext), true, extension_loaded($ext) ? 'Loaded.' : 'Missing: install and enable it.');
        }
        foreach ((array) config('install.recommended_extensions') as $ext) {
            $checks[] = self::row('PHP extension ' . $ext, extension_loaded($ext), false,
                extension_loaded($ext) ? 'Loaded.' : 'Recommended: sessions, cache and queues then run on Redis.');
        }

        $env = InstallState::envPath();
        foreach ([storage_path() => 'storage/', base_path('bootstrap/cache') => 'bootstrap/cache/', is_file($env) ? $env : dirname($env) => '.env'] as $path => $label) {
            $checks[] = self::row('Writable ' . $label, is_writable($path), true, is_writable($path) ? 'Yes.' : 'The web server must be able to write here.');
        }

        $gamedata = storage_path('app/gamedata');
        $hasData = is_dir($gamedata) && count(glob($gamedata . '/*') ?: []) > 0;
        $checks[] = self::row('Game data', $hasData, true, $hasData ? 'storage/app/gamedata is in place.' : 'storage/app/gamedata is missing: upload it with the server files.');

        $build = (string) config('genjutsu.client.build_file', base_path('../client/build/cdn/build.json'));
        $checks[] = self::row('Game client', is_file($build), false, is_file($build) ? 'The client build is in place.' : 'No client build yet: the game cannot start until it is uploaded.');

        foreach (['pvp-server' => 'Arena server', 'socket-proxy' => 'Socket tunnel'] as $dir => $label) {
            $ok = is_file(base_path('../' . $dir . '/index.js'));
            $checks[] = self::row($label, $ok, false, $ok ? $dir . ' is in place.' : $dir . ' is missing: Arena and chat need it.');
        }

        return $checks;
    }

    /** True when no blocking check failed. */
    public static function passed(array $checks): bool
    {
        foreach ($checks as $c) {
            if ($c['blocking'] && !$c['ok']) {
                return false;
            }
        }

        return true;
    }

    /**
     * php.net's release feed: a newer release of this PHP branch means a fixed flaw this server
     * still has (blocking); a newer branch is pointed out. Unreachable feed: a warning.
     *
     * @return list<array{name: string, ok: bool, blocking: bool, detail: string}>
     */
    public static function liveChecks(): array
    {
        $feed = (string) config('install.php_feed');
        $branch = PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION;
        try {
            $mine = Http::timeout(6)->acceptJson()->get(sprintf($feed, $branch))->json();
            $all = Http::timeout(6)->acceptJson()->get(sprintf($feed, (string) PHP_MAJOR_VERSION))->json();
        } catch (\Throwable) {
            $mine = $all = null;
        }
        if (!is_array($mine) || empty($mine['version'])) {
            return [self::row('PHP updates', false, false, 'php.net could not be reached: check by hand that ' . PHP_VERSION . ' is the newest release.')];
        }

        $rows = [];
        $latest = (string) $mine['version'];
        $behind = version_compare(PHP_VERSION, $latest, '<');
        $rows[] = self::row('PHP ' . $branch . ' updates', !$behind, true,
            $behind ? 'PHP ' . $latest . ' is out (' . ($mine['date'] ?? '') . '): update this server first.' : PHP_VERSION . ' is the newest ' . $branch . ' release.');
        $newest = is_array($all) ? (string) ($all['version'] ?? '') : '';
        if ($newest !== '' && version_compare(PHP_VERSION, $newest, '<') && !str_starts_with($newest, $branch . '.')) {
            $rows[] = self::row('Newest PHP', false, false, 'PHP ' . $newest . ' is out: move to it once Genjutsu\'s tests pass on it.');
        }

        return $rows;
    }

    private static function row(string $name, bool $ok, bool $blocking, string $detail): array
    {
        return compact('name', 'ok', 'blocking', 'detail');
    }
}
