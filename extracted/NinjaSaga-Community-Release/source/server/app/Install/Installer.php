<?php

namespace App\Install;

use App\Models\User;
use App\Support\Settings;
use Carbon\CarbonImmutable;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;

/**
 * The wizard's last step: writes .env (and the Node services' .env files), creates the tables,
 * the game's calendar and Store packages, the super-admin and the admin settings given in the
 * wizard, then locks the wizard and caches the configuration. Each part is logged; when one
 * fails nothing is locked, so the wizard can run again (migrations go on where they stopped).
 */
final class Installer
{
    /** @var list<array{step: string, ok: bool, detail: string}> */
    private array $log = [];

    /** @param array<string, mixed> $d the wizard's answers (InstallController keeps them) */
    public function __construct(private array $d)
    {
    }

    /** @return array{ok: bool, log: list<array{step: string, ok: bool, detail: string}>, secrets: array<string, string>} */
    public function run(): array
    {
        @set_time_limit(0);
        $secrets = [
            'PVP_INTERNAL_SECRET' => bin2hex(random_bytes(32)),
            'CDN_PASS_SECRET' => bin2hex(random_bytes(32)),
        ];

        $ok = $this->step('Settings file (.env)', fn () => $this->writeEnv($secrets))
            && $this->step('Database connection', fn () => $this->useDatabases())
            && $this->step('Tables', fn () => $this->artisan('migrate', ['--force' => true]))
            && $this->step('Event calendar and Store packages', fn () => $this->artisan('events:seed'))
            && $this->step('Super-admin account', fn () => $this->admin())
            && $this->step('Admin settings', fn () => $this->settings())
            && $this->step('Arena server and socket tunnel', fn () => $this->services($secrets))
            && $this->step('Public storage link', fn () => self::linkStorage(public_path('storage'), storage_path('app/public')));

        if ($ok) {
            InstallState::finish(['php' => PHP_VERSION, 'url' => $this->d['site']['url']]);
            // after finish(): the cached route list leaves the wizard's pages out
            $this->step('Configuration, routes and views cached', fn () => $this->artisan('optimize'));
        }

        return ['ok' => $ok, 'log' => $this->log, 'secrets' => $secrets];
    }

    private function step(string $name, callable $work): bool
    {
        try {
            $detail = (string) ($work() ?? '');
            $this->log[] = ['step' => $name, 'ok' => true, 'detail' => $detail];

            return true;
        } catch (\Throwable $e) {
            report($e);
            $this->log[] = ['step' => $name, 'ok' => false, 'detail' => $e->getMessage()];

            return false;
        }
    }

    private function writeEnv(array $secrets): string
    {
        $site = $this->d['site'];
        $db = $this->d['database'];
        $redis = $this->d['database']['redis'] ?? null;
        $mail = $this->d['mail'] ?? [];
        $svc = $this->d['services'];
        $https = str_starts_with((string) $site['url'], 'https://');

        $env = EnvFile::load(InstallState::envPath(), base_path('.env.example'));
        $env->setMany([
            'APP_NAME' => $site['name'],
            'APP_ENV' => 'production',
            'APP_DEBUG' => false,
            'APP_URL' => rtrim((string) $site['url'], '/'),
            'LOG_LEVEL' => 'warning',
            'DB_CONNECTION' => 'mysql',
            'DB_HOST' => $db['host'],
            'DB_PORT' => (int) $db['port'],
            'DB_DATABASE' => $db['site_db'],
            'DB_USERNAME' => $db['username'],
            'DB_PASSWORD' => (string) $db['password'],
            'DB_CLASSIC_DATABASE' => $db['game_db'],
            'SESSION_DRIVER' => $redis ? 'redis' : 'file',
            'CACHE_STORE' => $redis ? 'redis' : 'file',
            'QUEUE_CONNECTION' => $redis ? 'redis' : 'database',
            'SESSION_SECURE_COOKIE' => $https,
            'REDIS_HOST' => $redis['host'] ?? '127.0.0.1',
            'REDIS_PORT' => (int) ($redis['port'] ?? 6379),
            'REDIS_PASSWORD' => (string) ($redis['password'] ?? ''),
            // mail leaves through the API providers set below (Site Settings); never this server's SMTP
            'MAIL_MAILER' => 'log',
            'MAIL_FROM_ADDRESS' => $mail['from_address'] ?? ('noreply@' . parse_url((string) $site['url'], PHP_URL_HOST)),
            'MAIL_FROM_NAME' => $site['name'],
            'ADMIN_PATH' => $site['admin_path'],
            'SITE_DOMAIN' => self::domain((string) $site['url']),
            // season 1 starts on the launch day (an old date would open the server at season 3 or 4)
            'GAME_SEASON_START' => (string) ($site['season_start'] ?? CarbonImmutable::now((string) config('genjutsu.game_timezone'))->toDateString()),
            'CLOUDFLARE_PROXY' => (bool) $site['cloudflare'],
        ] + $secrets)->save();

        return 'Written to ' . basename(InstallState::envPath()) . '.';
    }

    /** This request still runs on the starting .env: point both connections at the new databases. */
    private function useDatabases(): string
    {
        $db = $this->d['database'];
        foreach (['mysql' => $db['site_db'], 'classic' => $db['game_db']] as $name => $database) {
            $base = config('database.connections.mysql');
            config(["database.connections.$name" => array_merge($base, [
                'driver' => 'mysql', 'host' => $db['host'], 'port' => (int) $db['port'], 'database' => $database,
                'username' => $db['username'], 'password' => (string) $db['password'],
            ])]);
            DB::purge($name);
            DB::connection($name)->getPdo();
        }
        config(['database.default' => 'mysql']);

        return 'Site: ' . $db['site_db'] . ', game: ' . $db['game_db'] . '.';
    }

    private function artisan(string $command, array $args = [], bool $optional = false): string
    {
        try {
            $code = Artisan::call($command, $args);
        } catch (\Throwable $e) {
            if ($optional) {
                return 'Skipped: ' . $e->getMessage();
            }
            throw $e;
        }
        $out = trim(preg_replace('/\e\[[0-9;]*m/', '', Artisan::output()));
        if ($code !== 0 && !$optional) {
            throw new \RuntimeException($command . ' failed: ' . mb_substr($out, -400));
        }
        $lines = array_values(array_filter(array_map('trim', explode("\n", $out))));

        return $lines ? mb_substr(end($lines), 0, 200) : 'Done.';
    }

    private function admin(): string
    {
        $a = $this->d['admin'];
        if (User::where('role', User::ROLE_SUPERADMIN)->exists()) {
            return 'A super-admin exists already; it is kept.';
        }
        $user = User::firstOrNew(['email' => $a['email']]);
        $user->fill(['name' => $a['username'], 'username' => $a['username'], 'password' => $a['password'], 'account_type' => User::TYPE_EMBLEM]);
        $user->forceFill(['role' => User::ROLE_SUPERADMIN, 'email_verified_at' => now()])->save();

        return $a['username'] . ' (' . $a['email'] . ').';
    }

    /** Mail providers, payments and sign-up protection: Site Settings, stored encrypted. */
    private function settings(): string
    {
        $mail = $this->d['mail'] ?? [];
        $pay = $this->d['payments'] ?? [];
        $sec = $this->d['security'] ?? [];
        $values = [];
        $order = 1;
        foreach (['brevo' => ['key'], 'mailjet' => ['key', 'secret'], 'resend' => ['key']] as $provider => $fields) {
            if (!empty($mail[$provider . '_key'])) {
                $values["mail.$provider.enabled"] = true;
                $values["mail.$provider.order"] = $order++;
                foreach ($fields as $f) {
                    $values["mail.$provider.$f"] = (string) $mail[$provider . '_' . $f];
                }
            }
        }
        if (!empty($mail['from_address'])) {
            $values['mail.from_address'] = $mail['from_address'];
            $values['mail.from_name'] = $this->d['site']['name'];
        }
        if (!empty($pay['nowpayments_key'])) {
            $values += ['nowpayments.enabled' => true, 'nowpayments.sandbox' => false,
                'nowpayments.api_key' => $pay['nowpayments_key'], 'nowpayments.ipn_secret' => (string) ($pay['nowpayments_ipn'] ?? '')];
        }
        if (!empty($pay['card_wallet'])) {
            $values += ['card.enabled' => true, 'paygate.enabled' => true, 'paygate.wallet' => $pay['card_wallet'],
                'card2crypto.enabled' => true, 'card2crypto.wallet' => $pay['card_wallet']];
        }
        if (!empty($sec['captcha_provider']) && $sec['captcha_provider'] !== 'none') {
            $values += ['captcha.provider' => $sec['captcha_provider'], 'captcha.site_key' => (string) $sec['captcha_site_key'],
                'captcha.secret' => (string) $sec['captcha_secret']];
        } elseif (($sec['captcha_provider'] ?? '') === 'none') {
            $values['captcha.provider'] = 'none';
        }
        if ($values === []) {
            return 'Nothing given: set them later in Site Settings.';
        }
        $changed = Settings::save($values);

        return count($changed) . ' saved (mail ' . ($order - 1) . ' provider' . ($order - 1 === 1 ? '' : 's') . ').';
    }

    /** The site's domain for mails and pages (SITE_DOMAIN): its host without "www.". */
    public static function domain(string $url): string
    {
        $host = strtolower((string) parse_url($url, PHP_URL_HOST));

        return str_starts_with($host, 'www.') ? substr($host, 4) : $host;
    }

    /** The site's address, plus its www (or bare) twin for a domain: the socket tunnel lets only these in. */
    public static function origins(string $url): string
    {
        $scheme = (string) parse_url($url, PHP_URL_SCHEME);
        $host = strtolower((string) parse_url($url, PHP_URL_HOST));
        $port = parse_url($url, PHP_URL_PORT);
        $origin = fn (string $h) => $scheme . '://' . $h . ($port ? ':' . $port : '');
        $list = [$origin($host)];
        if (str_contains($host, '.') && !filter_var($host, FILTER_VALIDATE_IP)) {
            $list[] = $origin(str_starts_with($host, 'www.') ? substr($host, 4) : 'www.' . $host);
        }

        return implode(',', $list);
    }

    /**
     * public/storage must be a link to storage/app/public (avatars, news pictures, the app downloads).
     * A copied package can bring a plain folder there instead: its files move over, then the link.
     */
    public static function linkStorage(string $link, string $target): string
    {
        File::ensureDirectoryExists($target);
        clearstatcache(true, $link);
        $resolved = realpath($link);
        if ($resolved !== false && $resolved === realpath($target)) {
            return 'Already in place.';
        }
        // a link (or junction) to another place is never emptied: only a plain folder is
        $own = realpath(dirname($link)) . DIRECTORY_SEPARATOR . basename($link);
        if (is_link($link) || ($resolved !== false && $resolved !== $own)) {
            throw new \RuntimeException('public/storage points somewhere else: remove it, then try again.');
        }
        $moved = 0;
        if (is_dir($link)) {
            foreach (File::allFiles($link, true) as $file) {
                $dest = $target . DIRECTORY_SEPARATOR . $file->getRelativePathname();
                if (!file_exists($dest)) {
                    File::ensureDirectoryExists(dirname($dest));
                    File::move($file->getPathname(), $dest);
                    $moved++;
                }
            }
            File::deleteDirectory($link);
        }
        clearstatcache(true, $link);
        if (file_exists($link) || is_link($link)) {
            throw new \RuntimeException('public/storage is in the way: delete it, then try again.');
        }
        File::link($target, $link); // a symlink (a junction on Windows)
        clearstatcache(true, $link);
        if (!is_link($link) && realpath($link) !== realpath($target)) {
            throw new \RuntimeException('The link could not be made: run php artisan storage:link on the server.');
        }

        return 'public/storage links to storage/app/public' . ($moved ? ' (' . $moved . ' file(s) moved there from the old folder)' : '') . '.';
    }

    /** pvp-server/.env and socket-proxy/.env next to this server, when they are there and writable. */
    private function services(array $secrets): string
    {
        $svc = $this->d['services'];
        $files = [
            'pvp-server' => ['PVP_HOST' => '127.0.0.1', 'PVP_PORT' => '3000', 'API_URL' => $svc['api_url'], 'PVP_INTERNAL_SECRET' => $secrets['PVP_INTERNAL_SECRET']],
            'socket-proxy' => ['SOCKET_PROXY_HOST' => '127.0.0.1', 'SOCKET_PROXY_PORT' => '3010', 'ALLOWED_ORIGINS' => self::origins((string) $this->d['site']['url']),
                'PVP_HOST' => '127.0.0.1', 'PVP_PORT' => '3000'],
        ];
        $done = [];
        foreach ($files as $dir => $values) {
            $path = base_path('../' . $dir);
            if (!is_dir($path)) {
                $done[] = $dir . ': not here (set its .env by hand)';
                continue;
            }
            // plain KEY=value lines: the services read them without quotes
            $lines = [];
            foreach ($values as $k => $v) {
                if (preg_match('/[\s"\'#]/', (string) $v)) {
                    throw new \RuntimeException("$dir: $k cannot hold spaces, quotes or #.");
                }
                $lines[] = $k . '=' . $v;
            }
            if (@file_put_contents($path . '/.env', implode(PHP_EOL, $lines) . PHP_EOL) === false) {
                throw new \RuntimeException($dir . '/.env could not be written.');
            }
            @chmod($path . '/.env', 0600);
            $done[] = $dir . '/.env written';
        }

        return implode('; ', $done) . '.';
    }
}
