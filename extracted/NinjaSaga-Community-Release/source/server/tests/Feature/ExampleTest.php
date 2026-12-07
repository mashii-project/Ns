<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class ExampleTest extends TestCase
{
    use RefreshDatabase;

    public function test_home_page_renders(): void
    {
        $this->get('/')->assertOk()->assertSee('GENJUTSU')->assertSee('not affiliated', false);
    }

    public function test_site_pages_render(): void
    {
        foreach (['/news', '/leaderboard/pve', '/leaderboard/pvp', '/clans', '/clan-war', '/terms', '/login'] as $path) {
            $this->get($path)->assertOk();
        }
    }
}
