<?php

namespace Tests\Feature;

use App\Game\Services\PvpService;
use App\Models\User;
use App\Support\CdnPass;
use App\Support\ClientSeal;
use App\Support\WebClient;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class WebClientTest extends TestCase
{
    use RefreshDatabase;

    private string $file;

    protected function setUp(): void
    {
        parent::setUp();
        $this->file = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'gj-build-' . uniqid() . '.json';
        config([
            'genjutsu.client.build_file' => $this->file,
            'game.pvp.enabled' => true,
            'game.pvp.host' => 'pvp.genjutsu.internal',
            'game.pvp.port' => 3000,
        ]);
    }

    protected function tearDown(): void
    {
        @unlink($this->file);
        parent::tearDown();
    }

    private function writeBuild(array $info): void
    {
        file_put_contents($this->file, json_encode($info));
    }

    public function test_no_build_means_no_web_client(): void
    {
        $this->assertNull(WebClient::config());

        $this->actingAs(User::factory()->create())
            ->withHeader('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/130.0')
            ->get('/play/classic')->assertOk()->assertSee('not installed on this server yet');
    }

    public function test_config_uses_versioned_swf_and_site_tunnel(): void
    {
        $this->writeBuild(['build' => '3.3.00810', 'base' => 'https://genjutsu.test', 'generated' => '2026-10-11T00:00:00Z',
            'patched' => ['ninja_saga.swf' => ['sha1' => str_repeat('ab', 20)]]]);
        $cfg = WebClient::config();

        // Same-origin paths, so the page works on whatever address it was opened on; ?v= changes with every build.
        $this->assertSame('/cdn/swf/3.3.00810/ninja_saga.swf?v=abababababab', $cfg['swf']);
        $this->assertSame('/cdn/swf/3.3.00810/', $cfg['base']);
        $this->assertSame('/ruffle/ruffle.js', $cfg['ruffle']);
        $this->assertSame('/play/token', $cfg['tokenUrl']);
        // The Arena socket goes through the site's WebSocket tunnel.
        $this->assertSame([['host' => 'pvp.genjutsu.internal', 'port' => 3000, 'path' => '/ws-proxy/pvp']], $cfg['socketProxy']);

        config(['game.pvp.enabled' => false]);
        $this->assertSame([], WebClient::config()['socketProxy']);
    }

    public function test_an_open_game_learns_of_a_new_build(): void
    {
        $user = User::factory()->create();
        $this->writeBuild(['build' => '3.3.00810', 'stamp' => 'aaaaaaaa11', 'patched' => ['ninja_saga.swf' => ['sha1' => str_repeat('ab', 20)]]]);
        $running = WebClient::config()['swf'];
        $this->actingAs($user)->getJson('/play/version')->assertOk()->assertExactJson(['swf' => $running])
            ->assertHeader('Cache-Control', 'no-store, private');

        // a new client build: the page's swf is not the live one anymore
        $this->writeBuild(['build' => '3.3.00810', 'stamp' => 'bbbbbbbb22', 'patched' => ['ninja_saga.swf' => ['sha1' => str_repeat('cd', 20)]]]);
        $this->assertNotSame($running, $this->actingAs($user)->getJson('/play/version')->json('swf'));
    }

    public function test_the_arena_and_chat_address_is_the_sites_own_unless_set(): void
    {
        $this->writeBuild(['build' => '3.3.00810', 'generated' => 'A', 'patched' => []]);
        config(['game.pvp.host' => '', 'game.pvp.port' => 0, 'game.pvp.secure' => null]);

        // a live https site: the game joins https://genjutsu.test:443 and Ruffle tunnels that host:port
        config(['app.url' => 'https://genjutsu.test']);
        $this->assertSame([['ip' => 'https://genjutsu.test', 'port' => 443, 'name' => 'Genjutsu']], PvpService::serverList());
        $this->assertSame([['host' => 'genjutsu.test', 'port' => 443, 'path' => '/ws-proxy/pvp']], WebClient::config()['socketProxy']);

        // the local site keeps its port and plain http
        config(['app.url' => 'http://127.0.0.1:8080']);
        $this->assertSame([['ip' => '127.0.0.1', 'port' => 8080, 'name' => 'Genjutsu']], PvpService::serverList());
        $this->assertSame([['host' => '127.0.0.1', 'port' => 8080, 'path' => '/ws-proxy/pvp']], WebClient::config()['socketProxy']);

        // values set in .env still win, each on its own
        config(['game.pvp.host' => 'play.genjutsu.test', 'game.pvp.port' => 8443, 'game.pvp.secure' => true]);
        $this->assertSame([['ip' => 'https://play.genjutsu.test', 'port' => 8443, 'name' => 'Genjutsu']], PvpService::serverList());
        $this->assertSame([['host' => 'play.genjutsu.test', 'port' => 8443, 'path' => '/ws-proxy/pvp']], WebClient::config()['socketProxy']);
        config(['app.url' => 'https://genjutsu.test', 'game.pvp.host' => '', 'game.pvp.port' => 0, 'game.pvp.secure' => false]);
        $this->assertSame(['host' => 'genjutsu.test', 'port' => 80, 'secure' => false], PvpService::address());
    }

    public function test_a_protected_build_gives_its_key_to_signed_in_game_sessions_only(): void
    {
        // the same values protect.mjs `wrap` gives
        $this->assertSame('03171a3c89b416ec95f3767233f255f5', ClientSeal::wrap('00112233445566778899aabbccddeeff', 'AbCdEfGhIjKlMnOpQrStUvWxYz0123456789abcdefghijkl'));
        $this->assertSame('fa282a1847b3530acd1557a34abfbc6c', ClientSeal::wrap('ffffffff00000000deadbeef01234567', ''));

        $seal = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'gj-seal-' . uniqid() . '.json';
        config(['genjutsu.client.seal_file' => $seal]);
        $key = '00112233445566778899aabbccddeeff';
        $user = User::factory()->create();
        try {
            // an open build: a token, no key
            $this->writeBuild(['build' => '3.3.00810', 'generated' => 'A', 'patched' => []]);
            $this->actingAs($user)->postJson('/play/token')->assertOk()->assertJsonMissingPath('key');
            $this->assertFalse(WebClient::config()['sealed']);

            // a sealed build: the key, wrapped with this session's token
            $this->writeBuild(['build' => '3.3.00810', 'generated' => 'A', 'patched' => [], 'sealed' => ['swf/library/code_library.swf']]);
            file_put_contents($seal, json_encode(['build' => 'A', 'key' => $key]));
            $this->assertTrue(WebClient::config()['sealed']);
            $got = $this->actingAs($user)->postJson('/play/token')->assertOk()->json();
            $this->assertSame(ClientSeal::wrap($key, $got['token']), $got['key']);
            $this->assertNotSame($key, $got['key']);

            // the key of another build is not handed out
            file_put_contents($seal, json_encode(['build' => 'B', 'key' => $key]));
            $this->actingAs($user)->postJson('/play/token')->assertOk()->assertJsonMissingPath('key');
        } finally {
            @unlink($seal);
        }

        // nobody gets it without signing in
        auth()->logout();
        $this->postJson('/play/token')->assertUnauthorized();
    }

    public function test_signed_in_players_get_the_pass_for_the_games_files(): void
    {
        $user = User::factory()->create();

        // no secret: no pass, and the pages do not ask for one
        config(['genjutsu.client.cdn_secret' => '']);
        $this->writeBuild(['build' => '3.3.00810', 'generated' => 'A', 'patched' => []]);
        $this->assertNull(WebClient::config()['passUrl']);
        $this->actingAs($user)->postJson('/play/token')->assertOk()->assertCookieMissing(CdnPass::COOKIE);

        config(['genjutsu.client.cdn_secret' => 'secret']);
        $this->assertSame('/play/pass', WebClient::config()['passUrl']);
        // the form the web server checks: base64url(md5("<expires> <secret>")), no padding
        $this->assertSame('2000000000.' . rtrim(strtr(base64_encode(md5('2000000000 secret', true)), '+/', '-_'), '='), CdnPass::value(2000000000));

        foreach (['/play/token' => 200, '/play/pass' => 204] as $url => $status) {
            $cookie = $this->actingAs($user)->postJson($url)->assertStatus($status)->getCookie(CdnPass::COOKIE, false);
            $this->assertNotNull($cookie, $url);
            [$expires] = explode('.', $cookie->getValue());
            $this->assertSame(CdnPass::value((int) $expires), $cookie->getValue());
            $this->assertEqualsWithDelta(time() + CdnPass::TTL_SECONDS, (int) $expires, 5);
            $this->assertSame('/cdn', $cookie->getPath());
            $this->assertTrue($cookie->isHttpOnly());
        }

        auth()->logout();
        $this->postJson('/play/pass')->assertUnauthorized();
    }

    public function test_other_hostnames_are_sent_to_the_official_address(): void
    {
        config(['app.url' => 'http://127.0.0.1:8080']);

        $this->get('http://localhost:8080/news?page=2')->assertRedirect('http://127.0.0.1:8080/news?page=2');
        $this->get('http://127.0.0.1:8080/news')->assertOk();
        // The admin panel too, or its sign-in cookie would belong to another address.
        $this->get('http://localhost:8080/' . config('genjutsu.admin_path'))->assertRedirect('http://127.0.0.1:8080/' . config('genjutsu.admin_path'));
    }
}
