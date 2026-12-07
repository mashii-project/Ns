<?php

namespace App\Install;

use Illuminate\Http\Request;

/**
 * Whether this copy of the server still has to be installed, and the wizard's lock.
 *
 * A fresh upload has no .env (or one without APP_KEY). Its first request writes a starting .env
 * (a new APP_KEY, file sessions) and an install code that only someone with access to the server
 * can read: storage/app/install/code.txt, or `php artisan install:code`. Until the wizard is done
 * every page leads to /install; afterwards the wizard's pages do not exist any more.
 */
final class InstallState
{
    private static ?string $envPath = null;

    private static ?string $dir = null;

    private static ?bool $fake = null;

    public static function dir(): string
    {
        return self::$dir ?? storage_path((string) config('install.dir', 'app/install'));
    }

    /** Tests: another folder for the wizard's state. */
    public static function useDir(?string $dir): void
    {
        self::$dir = $dir;
    }

    public static function envPath(): string
    {
        return self::$envPath ?? base_path('.env');
    }

    /** Tests: another .env file, and a fixed answer for fresh(). */
    public static function useEnvPath(?string $path): void
    {
        self::$envPath = $path;
    }

    public static function fake(?bool $fresh): void
    {
        self::$fake = $fresh;
    }

    public static function installed(): bool
    {
        return is_file(self::dir() . '/installed.json');
    }

    public static function pending(): bool
    {
        return is_file(self::dir() . '/pending.json');
    }

    /** Never installed, and no .env or no key: the wizard has to run. */
    public static function fresh(): bool
    {
        if (self::$fake !== null) {
            return self::$fake;
        }
        if (app()->runningUnitTests()) {
            return false; // the test suite's own environment is not an upload
        }

        return !self::installed() && (!is_file(self::envPath()) || (string) config('app.key') === '');
    }

    /** The wizard is under way or has to start. */
    public static function active(): bool
    {
        return self::pending() || self::fresh();
    }

    /**
     * The first request of a fresh copy: a starting .env and the install code. The .env takes
     * effect from the next request (this one booted without it).
     */
    public static function begin(Request $request): void
    {
        $dir = self::dir();
        if (!is_dir($dir) && !@mkdir($dir, 0700, true) && !is_dir($dir)) {
            throw new \RuntimeException('storage/' . config('install.dir') . ' could not be made: storage/ must be writable.');
        }

        $env = EnvFile::load(self::envPath(), base_path('.env.example'));
        if ((string) $env->get('APP_KEY') === '') {
            $env->set('APP_KEY', 'base64:' . base64_encode(random_bytes(32)));
        }
        $env->setMany([
            'APP_ENV' => 'production',
            'APP_DEBUG' => false,
            'APP_URL' => $request->getSchemeAndHttpHost(),
            // nothing else runs yet: no database, no Redis
            'SESSION_DRIVER' => 'file',
            'CACHE_STORE' => 'file',
            'QUEUE_CONNECTION' => 'sync',
            'SESSION_SECURE_COOKIE' => $request->isSecure(),
        ])->save();

        if (!self::pending()) {
            self::newCode();
        }

        // a cached configuration or route list would hide the new .env and the wizard's pages
        foreach (['config.php', 'routes-v7.php'] as $cache) {
            @unlink(base_path('bootstrap/cache/' . $cache));
        }
    }

    /** A new install code (the old one stops working); returns it. */
    public static function newCode(): string
    {
        $code = strtoupper(bin2hex(random_bytes(10)));
        $dir = self::dir();
        if (!is_dir($dir)) {
            @mkdir($dir, 0700, true);
        }
        file_put_contents($dir . '/code.txt', self::format($code) . PHP_EOL);
        @chmod($dir . '/code.txt', 0600);
        $state = self::pending() ? (json_decode((string) file_get_contents($dir . '/pending.json'), true) ?: []) : [];
        $state['started_at'] ??= now()->toIso8601String();
        $state['code'] = hash('sha256', $code);
        file_put_contents($dir . '/pending.json', json_encode($state, JSON_PRETTY_PRINT));
        @chmod($dir . '/pending.json', 0600);

        return self::format($code);
    }

    public static function checkCode(string $input): bool
    {
        if (!self::pending()) {
            return false;
        }
        $state = json_decode((string) file_get_contents(self::dir() . '/pending.json'), true) ?: [];
        $given = strtoupper(preg_replace('/[^0-9A-Fa-f]/', '', $input));

        return isset($state['code']) && $given !== '' && hash_equals((string) $state['code'], hash('sha256', $given));
    }

    /** The wizard is done: the code and its state go, the marker stays. */
    public static function finish(array $info): void
    {
        $dir = self::dir();
        file_put_contents($dir . '/installed.json', json_encode($info + ['installed_at' => now()->toIso8601String()], JSON_PRETTY_PRINT));
        @unlink($dir . '/code.txt');
        @unlink($dir . '/pending.json');
    }

    private static function format(string $code): string
    {
        return implode(' ', str_split($code, 4));
    }
}
