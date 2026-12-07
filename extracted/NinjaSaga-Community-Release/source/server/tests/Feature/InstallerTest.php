<?php

namespace Tests\Feature;

use App\Install\EnvFile;
use App\Install\Installer;
use App\Install\InstallState;
use App\Install\Requirements;
use Dotenv\Dotenv;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class InstallerTest extends TestCase
{
    private string $tmp;

    protected function setUp(): void
    {
        parent::setUp();
        $this->tmp = storage_path('framework/testing/install-' . bin2hex(random_bytes(4)));
        File::ensureDirectoryExists($this->tmp);
    }

    protected function tearDown(): void
    {
        InstallState::fake(null);
        InstallState::useDir(null);
        InstallState::useEnvPath(null);
        File::deleteDirectory($this->tmp);
        parent::tearDown();
    }

    /** A fresh upload: no .env, the wizard's state in a folder of its own. */
    private function freshCopy(): void
    {
        InstallState::useDir($this->tmp . '/state');
        InstallState::useEnvPath($this->tmp . '/.env');
        InstallState::fake(true);
        $this->refreshApplication(); // the wizard's routes are added at boot
    }

    public function test_env_values_read_back_the_same_through_phpdotenv(): void
    {
        $values = ['PLAIN' => 'abc123', 'SPACES' => 'Genjutsu Server', 'QUOTE' => 'pa"ss', 'DOLLAR' => 'p$ss${APP_KEY}',
            'BACKSLASH' => 'a\\b\\', 'HASH' => 'x #not a comment', 'URL' => 'https://genjutsu.cc/pvp', 'EMPTY' => ''];
        $file = $this->tmp . '/.env';
        EnvFile::load($file)->setMany($values)->set('FLAG', true)->save();

        $parsed = Dotenv::parse((string) file_get_contents($file));
        foreach ($values as $key => $value) {
            $this->assertSame($value, $parsed[$key], $key);
            $this->assertSame($value, EnvFile::load($file)->get($key), $key);
        }
        $this->assertSame('true', $parsed['FLAG']);
    }

    public function test_env_keeps_comments_and_replaces_in_place(): void
    {
        $file = $this->tmp . '/.env';
        file_put_contents($file, "# top\nAPP_NAME=Old\n\n# db\nDB_HOST=localhost\n");
        EnvFile::load($file)->setMany(['DB_HOST' => '127.0.0.1', 'NEW_KEY' => 'x'])->save();

        $this->assertSame("# top\nAPP_NAME=Old\n\n# db\nDB_HOST=127.0.0.1\nNEW_KEY=x\n", str_replace("\r\n", "\n", (string) file_get_contents($file)));
    }

    public function test_an_installed_server_has_no_wizard(): void
    {
        $this->get('/install')->assertNotFound();
        $this->get('/')->assertOk();
    }

    public function test_a_fresh_upload_starts_the_wizard_behind_its_code(): void
    {
        $this->freshCopy();

        // first request: a starting .env with a new key and the install code
        $this->get('/')->assertRedirect('/install');
        $env = (string) file_get_contents($this->tmp . '/.env');
        $this->assertMatchesRegularExpression('/^APP_KEY=base64:\S{40,}$/m', $env);
        $this->assertStringContainsString('SESSION_DRIVER=file', $env);
        $code = trim((string) file_get_contents($this->tmp . '/state/code.txt'));
        $this->assertMatchesRegularExpression('/^([0-9A-F]{4} ){4}[0-9A-F]{4}$/', $code);

        // every other page leads to the wizard; game calls are refused meanwhile
        $this->get('/play')->assertRedirect('/install');
        $this->post('/amf', [], ['Accept' => 'application/x-amf'])->assertStatus(503);

        $this->get('/install')->assertOk()->assertSee('install code', false);
        $this->get('/install/site')->assertRedirect(route('install.index'));
        $this->post('/install/unlock', ['code' => 'AAAA BBBB CCCC DDDD EEEE'])->assertSessionHasErrors('code');
        $this->post('/install/unlock', ['code' => strtolower(str_replace(' ', '-', $code))])->assertRedirect(route('install.index'));

        // unlocked: the steps go in order
        $this->get('/install')->assertRedirect(route('install.step', 'check'));
        $this->get('/install/admin')->assertRedirect(route('install.step', 'check'));
    }

    public function test_the_code_tries_are_limited(): void
    {
        $this->freshCopy();
        $this->get('/');
        for ($i = 0; $i < 5; $i++) {
            $this->post('/install/unlock', ['code' => '0000 0000 0000 0000 000' . $i]);
        }
        $this->post('/install/unlock', ['code' => 'whatever'])->assertSessionHasErrors(['code' => 'Too many tries. Wait 60 seconds.']);
    }

    public function test_steps_are_kept_and_the_review_shows_no_secret(): void
    {
        $this->freshCopy();
        $this->get('/');
        $this->withSession(['install.unlocked' => true, 'install.data' => [
            'check' => ['passed_at' => now()->toIso8601String()],
            'site' => ['name' => 'Genjutsu', 'url' => 'https://genjutsu.test', 'admin_path' => 'staff-abcd1234', 'cloudflare' => true, 'season_start' => '2026-12-01'],
            'database' => ['host' => '127.0.0.1', 'port' => 3306, 'username' => 'gj', 'password' => 'db-secret-1', 'site_db' => 'genjutsu', 'game_db' => 'genjutsu_classic', 'redis' => null],
            'admin' => ['username' => 'boss', 'email' => 'boss@genjutsu.test', 'password' => 'admin-secret-12'],
            'services' => ['api_url' => 'http://127.0.0.1'],
            'mail' => ['from_address' => 'noreply@genjutsu.test', 'brevo_key' => 'brevo-secret-9'],
            'payments' => ['card_wallet' => '0x' . str_repeat('a', 40)],
        ]]);

        $this->post('/install/admin', ['username' => 'b!', 'email' => 'x', 'password' => 'short', 'password_confirmation' => 'other'])
            ->assertSessionHasErrors(['username', 'email', 'password']);
        $this->post('/install/security', ['captcha_provider' => 'turnstile'])->assertSessionHasErrors(['captcha_site_key', 'captcha_secret']);
        $this->post('/install/security', ['captcha_provider' => 'none'])->assertRedirect(route('install.index'));

        $page = $this->get('/install/review')->assertOk();
        $page->assertSee('staff-abcd1234')->assertSee('Brevo')->assertSee('Card gateways')->assertSee('Starts 1 December 2026');
        foreach (['db-secret-1', 'admin-secret-12', 'brevo-secret-9'] as $secret) {
            $page->assertDontSee($secret);
        }
    }

    public function test_the_launch_day_must_be_near_today(): void
    {
        $this->freshCopy();
        $this->get('/');
        $this->withSession(['install.unlocked' => true, 'install.data' => ['check' => ['passed_at' => now()->toIso8601String()]]]);
        $site = ['name' => 'Genjutsu', 'url' => 'https://genjutsu.test/', 'admin_path' => 'staff-abcd1234', 'cloudflare' => '1'];
        $today = now((string) config('genjutsu.game_timezone'));

        $this->get('/install/site')->assertOk()->assertSee('value="' . $today->toDateString() . '"', false);
        $this->post('/install/site', $site + ['season_start' => $today->copy()->addDays(200)->toDateString()])
            ->assertSessionHasErrors(['season_start' => 'Pick a day from 30 days ago to 90 days ahead.']);
        $this->post('/install/site', $site + ['season_start' => $today->toDateString()])->assertRedirect(route('install.index'));
        $this->assertSame($today->toDateString(), session('install.data.site.season_start'));
        $this->assertSame('https://genjutsu.test', session('install.data.site.url'));
    }

    public function test_the_env_gets_the_domain_and_the_launch_day(): void
    {
        InstallState::useEnvPath($this->tmp . '/.env');
        $installer = new Installer([
            'site' => ['name' => 'Genjutsu', 'url' => 'https://www.genjutsu.test', 'admin_path' => 'staff-abcd1234', 'cloudflare' => true, 'season_start' => '2026-12-01'],
            'database' => ['host' => '127.0.0.1', 'port' => 3306, 'username' => 'gj', 'password' => 'p$ss "x"', 'site_db' => 'gj_site', 'game_db' => 'gj_game', 'redis' => null],
            'services' => ['api_url' => 'http://127.0.0.1'],
        ]);
        (new \ReflectionMethod($installer, 'writeEnv'))->invoke($installer, ['PVP_INTERNAL_SECRET' => 'aa', 'CDN_PASS_SECRET' => 'bb']);

        $env = Dotenv::parse((string) file_get_contents($this->tmp . '/.env'));
        $this->assertSame('genjutsu.test', $env['SITE_DOMAIN']);
        $this->assertSame('2026-12-01', $env['GAME_SEASON_START']);
        $this->assertSame('https://www.genjutsu.test', $env['APP_URL']);
        $this->assertSame('p$ss "x"', $env['DB_PASSWORD']);
        $this->assertSame('gj_game', $env['DB_CLASSIC_DATABASE']);
        $this->assertSame('true', $env['SESSION_SECURE_COOKIE']);
        $this->assertSame('file', $env['SESSION_DRIVER']);
        $this->assertArrayNotHasKey('CHAT_ADMIN_SECRET', $env);
    }

    public function test_the_socket_tunnel_lets_in_both_site_addresses(): void
    {
        $this->assertSame('https://genjutsu.test,https://www.genjutsu.test', Installer::origins('https://genjutsu.test'));
        $this->assertSame('https://www.genjutsu.test,https://genjutsu.test', Installer::origins('https://WWW.Genjutsu.test'));
        $this->assertSame('http://127.0.0.1:8090', Installer::origins('http://127.0.0.1:8090'));
        $this->assertSame('http://localhost:8080', Installer::origins('http://localhost:8080'));
        $this->assertSame('genjutsu.test', Installer::domain('https://www.genjutsu.test/'));
    }

    /**
     * Removes a link made by File::link without touching its target. On Windows it is a junction,
     * which PHP reports as neither a link nor a folder (file_exists only) and only rmdir removes.
     */
    private function unlinkDir(string $link): void
    {
        clearstatcache(true, $link);
        if (file_exists($link) || is_link($link)) {
            PHP_OS_FAMILY === 'Windows' ? @rmdir($link) : @unlink($link);
        }
        clearstatcache(true, $link);
        $this->assertFalse(file_exists($link) || is_link($link), 'the test link was not removed');
    }

    public function test_a_copied_storage_folder_becomes_the_link(): void
    {
        $link = $this->tmp . '/public/storage';
        $target = $this->tmp . '/app/public';
        File::ensureDirectoryExists($link . '/avatars');
        File::ensureDirectoryExists($target);
        file_put_contents($link . '/avatars/a.webp', 'picture');
        file_put_contents($link . '/.gitignore', 'old');
        file_put_contents($target . '/.gitignore', 'kept');

        try {
            $this->assertStringContainsString('1 file(s) moved', Installer::linkStorage($link, $target));
            $this->assertSame(realpath($target), realpath($link));
            $this->assertSame('picture', file_get_contents($target . '/avatars/a.webp'));
            $this->assertSame('kept', file_get_contents($target . '/.gitignore'));
            $this->assertSame('picture', file_get_contents($link . '/avatars/a.webp'));
            $this->assertSame('Already in place.', Installer::linkStorage($link, $target));
        } finally {
            $this->unlinkDir($link);
        }
    }

    public function test_a_storage_link_to_another_place_is_never_emptied(): void
    {
        $link = $this->tmp . '/public/storage';
        $other = $this->tmp . '/other';
        File::ensureDirectoryExists($other);
        File::ensureDirectoryExists(dirname($link));
        file_put_contents($other . '/keep.txt', 'mine');
        File::link($other, $link);

        try {
            Installer::linkStorage($link, $this->tmp . '/app/public');
            $this->fail('A link to another place was accepted.');
        } catch (\RuntimeException $e) {
            $this->assertStringContainsString('points somewhere else', $e->getMessage());
        } finally {
            $this->unlinkDir($link);
        }
        $this->assertSame('mine', file_get_contents($other . '/keep.txt'));
    }

    private function branchRow(): ?array
    {
        return collect(Requirements::liveChecks())->firstWhere('name', 'PHP ' . PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION . ' updates');
    }

    public function test_a_php_with_a_newer_security_release_is_refused(): void
    {
        $newer = PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION . '.' . (PHP_RELEASE_VERSION + 1);
        Http::fake(['www.php.net/*' => Http::response(['version' => $newer, 'date' => '19 Nov 2026'])]);

        $row = $this->branchRow();
        $this->assertFalse($row['ok']);
        $this->assertTrue($row['blocking']);
        $this->assertStringContainsString($newer, $row['detail']);
        $this->assertFalse(Requirements::passed([$row]));
    }

    public function test_the_newest_php_release_passes(): void
    {
        Http::fake(['www.php.net/*' => Http::response(['version' => PHP_VERSION, 'date' => 'today'])]);

        $this->assertTrue($this->branchRow()['ok']);
        $this->assertNull(collect(Requirements::liveChecks())->firstWhere('name', 'Newest PHP'));
    }

    public function test_a_newer_php_branch_is_pointed_out(): void
    {
        $next = PHP_MAJOR_VERSION . '.' . (PHP_MINOR_VERSION + 1) . '.0';
        Http::fake([
            'www.php.net/releases/index.php?json&version=' . PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION => Http::response(['version' => PHP_VERSION]),
            'www.php.net/*' => Http::response(['version' => $next]),
        ]);

        $newest = collect(Requirements::liveChecks())->firstWhere('name', 'Newest PHP');
        $this->assertFalse($newest['ok']);
        $this->assertFalse($newest['blocking']);
        $this->assertStringContainsString($next, $newest['detail']);
    }

    public function test_an_unreachable_php_net_only_warns(): void
    {
        Http::fake(['www.php.net/*' => Http::response('down', 500)]);

        $rows = Requirements::liveChecks();
        $this->assertCount(1, $rows);
        $this->assertFalse($rows[0]['ok']);
        $this->assertFalse($rows[0]['blocking']);
    }

    public function test_an_older_php_than_the_minimum_is_refused(): void
    {
        Http::fake(['www.php.net/*' => Http::response(['version' => PHP_VERSION])]);
        config(['install.php_min' => '99.0.0']);

        $row = Requirements::check()[0];
        $this->assertFalse($row['ok']);
        $this->assertTrue($row['blocking']);
    }
}
