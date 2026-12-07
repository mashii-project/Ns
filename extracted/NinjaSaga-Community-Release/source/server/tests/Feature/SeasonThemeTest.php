<?php

namespace Tests\Feature;

use App\Support\Season;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

/** The seasonal look (App\Support\Season): by the music seasons' dates, off, or forced. */
class SeasonThemeTest extends TestCase
{
    use RefreshDatabase;

    private function at(string $date): void
    {
        $this->travelTo(CarbonImmutable::parse($date . ' 12:00', (string) config('genjutsu.game_timezone')));
    }

    public function test_auto_follows_the_season_dates_over_the_new_year(): void
    {
        config(['genjutsu.season_theme' => 'auto', 'genjutsu.music.force' => '']);
        $this->at('2026-11-30');
        $this->assertNull(Season::theme());
        $this->at('2026-12-01');
        $this->assertSame('christmas', Season::theme());
        $this->at('2027-01-06');
        $this->assertSame('christmas', Season::theme());
        $this->at('2027-01-07');
        $this->assertNull(Season::theme());
        $this->at('2026-10-20');
        $this->assertSame('halloween', Season::theme());
    }

    public function test_the_event_calendar_runs_the_seasons_and_the_christmas_roofs(): void
    {
        config(['genjutsu.season_theme' => 'auto', 'genjutsu.music.force' => '']);
        \App\Game\Events\EventSeeder::seed();
        $this->at('2026-12-01');
        $this->assertSame('christmas', Season::theme());
        $this->assertSame('Christmas', \App\Support\SeasonMusic::forClient()['name']);
        $this->at('2026-10-02');
        $this->assertSame('halloween', Season::theme());   // with the Halloween Event

        // edited in the calendar: Christmas from 5 December; switched off: no Christmas at all
        \App\Game\Support\GameDb::table('game_events')->where('key', 'theme.christmas')
            ->update(['rule' => json_encode(['from' => '12-05', 'to' => '01-06'])]);
        \App\Game\Events\Calendar::forget();
        $this->at('2026-12-03');
        $this->assertNull(Season::theme());
        $this->at('2026-12-06');
        $this->assertSame('christmas', Season::theme());
        \App\Game\Support\GameDb::table('game_events')->where('key', 'theme.christmas')->update(['enabled' => false]);
        \App\Game\Events\Calendar::forget();
        $this->assertNull(Season::theme());
        $this->assertNull(\App\Support\SeasonMusic::forClient());
    }

    public function test_off_and_forced_themes(): void
    {
        $this->at('2026-12-10');
        config(['genjutsu.season_theme' => 'off']);
        $this->assertNull(Season::theme());
        config(['genjutsu.season_theme' => 'halloween']);
        $this->assertSame('halloween', Season::theme());
        config(['genjutsu.season_theme' => 'summer']);   // no such season
        $this->assertNull(Season::theme());
        $this->assertArrayHasKey('christmas', Season::options());
    }

    public function test_the_website_wears_the_season(): void
    {
        config(['genjutsu.season_theme' => 'christmas']);
        $this->get('/')->assertOk()->assertSee('class="season-christmas"', false);
        config(['genjutsu.season_theme' => 'off']);
        $this->get('/')->assertOk()->assertDontSee('season-christmas', false);
    }

    public function test_the_roof_scan_is_for_local_development_only(): void
    {
        config(['genjutsu.season_scan' => true]);
        $this->assertFalse(Season::scan());   // tests run in the testing environment
    }
}
