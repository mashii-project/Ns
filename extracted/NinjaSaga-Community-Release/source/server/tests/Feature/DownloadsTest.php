<?php

namespace Tests\Feature;

use App\Filament\Pages\SiteSettings;
use App\Models\User;
use App\Support\ClientReleases;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Facades\Storage;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The app shells: the Download page, the signed version check they ask at start, the update page an
 * outdated shell gets instead of the game, and the release settings (a file's SHA-256 is measured).
 */
class DownloadsTest extends TestCase
{
    use RefreshDatabase;

    private string $key;

    protected function setUp(): void
    {
        parent::setUp();
        // a release key of the test's own, never the real one in storage/app/private
        $this->key = storage_path('framework/testing/release-' . bin2hex(random_bytes(4)) . '.pem');
        config(['downloads.key' => $this->key]);
        Storage::fake('public');
    }

    protected function tearDown(): void
    {
        File::delete($this->key);
        parent::tearDown();
    }

    private function offer(string $platform, array $values = []): void
    {
        Storage::disk('public')->put("downloads/Genjutsu-$platform.bin", 'app bytes');
        config(["downloads.$platform" => $values + ['enabled' => true, 'version' => '1.2.0', 'min_version' => '1.1.0',
            'file' => "downloads/Genjutsu-$platform.bin", 'url' => '', 'sha256' => hash('sha256', 'app bytes'), 'size' => 9, 'notes' => 'Faster start.']]);
    }

    public function test_the_version_check_is_signed_and_only_for_offered_apps(): void
    {
        $this->getJson('/api/client/version?platform=android')->assertNotFound();
        $this->getJson('/api/client/version?platform=ios')->assertNotFound();

        $this->offer('android');
        $json = $this->getJson('/api/client/version?platform=android')->assertOk()
            ->assertJson(['platform' => 'android', 'version' => '1.2.0', 'min_version' => '1.1.0', 'sha256' => hash('sha256', 'app bytes')])
            ->assertHeader('Cache-Control', 'no-store, private')->json();
        $this->assertTrue(ClientReleases::verify(ClientReleases::payload($json), $json['signature']));
        // a changed answer no longer matches its signature
        $this->assertFalse(ClientReleases::verify(ClientReleases::payload(['min_version' => '0.0.0'] + $json), $json['signature']));
        // the keys the shells carry are the same key
        $this->assertStringContainsString('<Modulus>', ClientReleases::publicKeyXml());
        $this->assertMatchesRegularExpression('/^MII[A-Za-z0-9+\/=]+$/', ClientReleases::publicKeyDer());
    }

    public function test_the_download_page_offers_what_is_on(): void
    {
        $this->get('/download')->assertOk()->assertSee('Play in browser')->assertDontSee('Version 1.2.0');
        // with nothing to download, desktop visitors see no Download link
        $this->get('/')->assertOk()->assertDontSee('>Download</a>', false);

        $this->offer('windows');
        $page = $this->get('/download')->assertOk();
        $page->assertSee('Windows')->assertSee('Version 1.2.0')->assertSee('Faster start.')->assertSee(hash('sha256', 'app bytes'));
        $page->assertSee(Storage::disk('public')->url('downloads/Genjutsu-windows.bin'), false);
        $this->get('/')->assertSee('>Download</a>', false);

        // inside an app the Download link is not shown
        $this->get('/', ['User-Agent' => 'Mozilla/5.0 GenjutsuShell/windows/1.2.0'])->assertDontSee('>Download</a>', false);
        // iPhone visitors get the Add to Home Screen steps
        config(['downloads.windows.enabled' => false]);
        $this->get('/', ['User-Agent' => 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X)'])->assertSee('>Download</a>', false);
        $this->get('/download')->assertSee('Add to Home Screen');
    }

    public function test_an_outdated_app_must_update_before_it_plays(): void
    {
        $this->offer('android');
        $user = User::factory()->create();

        $this->actingAs($user)->get('/play', ['User-Agent' => 'Mozilla/5.0 (Linux; Android 14) GenjutsuShell/android/1.0.3'])
            ->assertStatus(426)->assertSee('Update the app')->assertSee('Download 1.2.0');
        $this->post('/play/token', [], ['User-Agent' => 'Mozilla/5.0 GenjutsuShell/android/1.0.3'])->assertStatus(426);

        // the minimum version and newer play; browsers are never asked
        $this->get('/play', ['User-Agent' => 'Mozilla/5.0 (Linux; Android 14) GenjutsuShell/android/1.1.0'])->assertDontSee('Update the app');
        $this->get('/play', ['User-Agent' => 'Mozilla/5.0 (Windows NT 10.0)'])->assertDontSee('Update the app');
    }

    public function test_the_shell_cookie_covers_pages_the_service_worker_fetches(): void
    {
        $this->offer('android');
        $user = User::factory()->create();
        // a service worker's fetch carries the phone's own User-Agent; the shell's cookie still tells
        $this->actingAs($user)->withUnencryptedCookie(ClientReleases::COOKIE, 'android/1.0.3')
            ->get('/play', ['User-Agent' => 'Mozilla/5.0 (Linux; Android 14)'])
            ->assertStatus(426)->assertSee('Update the app');
        // the play page's token call gets a short answer and shows the update link itself
        $this->withCredentials()->postJson('/play/token')->assertStatus(426)->assertJson(['error' => 'update']);
        // the app's pages leave out the Download link
        $this->get('/')->assertDontSee('>Download</a>', false);
        // an up to date app plays; a made-up cookie is no app
        $this->withUnencryptedCookie(ClientReleases::COOKIE, 'android/1.2.0')->get('/play')->assertDontSee('Update the app');
        $this->withUnencryptedCookie(ClientReleases::COOKIE, 'ios/0.0.1')->get('/play')->assertDontSee('Update the app');
    }

    public function test_saving_a_release_measures_its_file(): void
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        Storage::disk('public')->put('downloads/Genjutsu-android-1.apk', 'apk bytes');

        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        Livewire::test(SiteSettings::class)
            ->set('data.downloads__android__enabled', true)
            ->set('data.downloads__android__version', '1.0.0')
            ->set('data.downloads__android__min_version', '1.0.0')
            ->set('data.downloads__android__file', ['downloads/Genjutsu-android-1.apk'])
            ->call('save')
            ->assertHasNoErrors();

        $this->assertSame(hash('sha256', 'apk bytes'), config('downloads.android.sha256'));
        $this->assertSame(9, (int) config('downloads.android.size'));
        $this->assertNotNull(ClientReleases::get('android'));
    }
}
