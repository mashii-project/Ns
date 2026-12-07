<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class SitePlayTest extends TestCase
{
    use RefreshDatabase;

    private const ANDROID = 'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0 Mobile Safari/537.36';
    private const IPHONE = 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Mobile/15E148 Safari/604.1';
    private const DESKTOP = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/129.0 Safari/537.36';

    public function test_play_requires_login(): void
    {
        $this->get('/play')->assertRedirect();
    }

    public function test_every_device_plays_in_the_browser(): void
    {
        $this->actingAs(User::factory()->create());

        foreach ([self::ANDROID, self::IPHONE, self::DESKTOP] as $agent) {
            $this->withHeader('User-Agent', $agent)->get('/play/classic')->assertOk()->assertSee('data-game-slot', false);
        }
        // with no app offered, only Apple visitors get a Download link (the Add to Home Screen steps)
        $this->withHeader('User-Agent', self::DESKTOP)->get('/play/classic')->assertDontSee('>Download</a>', false);
        $this->withHeader('User-Agent', self::ANDROID)->get('/play/classic')->assertDontSee('>Download</a>', false);
        $this->withHeader('User-Agent', self::IPHONE)->get('/play/classic')->assertSee('>Download</a>', false);
    }

    public function test_the_download_page_always_offers_the_browser(): void
    {
        $this->get('/download')->assertOk()->assertSee('Play in browser');
    }
}
