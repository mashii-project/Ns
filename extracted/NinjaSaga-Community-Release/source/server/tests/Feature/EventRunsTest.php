<?php

namespace Tests\Feature;

use App\Filament\Resources\EventRuns\Pages\ListEventRuns;
use App\Game\Events\Calendar;
use App\Game\Events\EventRuns;
use App\Game\Support\GameDb;
use App\Models\AutomationDeadLetter;
use App\Models\EventRun;
use App\Models\User;
use Carbon\CarbonImmutable;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * Events and seasons as runs (scheduled > active > closing > ended > rewarded, every change
 * logged), the website's Event Calendar and /api/events/calendar.
 */
class EventRunsTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        config(['genjutsu.game_timezone' => 'Asia/Kuala_Lumpur', 'game.seasons.start' => '2026-10-01']);
        $rows = [
            ['gj.ev_test', 'Test Festival', 'yearly', ['from' => '11-10', 'to' => '11-12']],
            ['double_xp', 'Weekend Double XP', 'weekly', ['days' => [6, 0]]],
            ['store_sale.test', 'Test Sale', 'yearly', ['from' => '11-20', 'to' => '11-22']],
            ['gj.always', 'Always Feature', 'weekly', ['days' => [0, 1, 2, 3, 4, 5, 6]]],
        ];
        foreach ($rows as [$key, $name, $recurrence, $rule]) {
            GameDb::table('game_events')->insert(['key' => $key, 'name' => $name, 'recurrence' => $recurrence, 'rule' => json_encode($rule),
                'params' => '{}', 'enabled' => true, 'created_at' => now(), 'updated_at' => now()]);
        }
        Calendar::forget();
    }

    private function at(string $time): CarbonImmutable
    {
        $t = CarbonImmutable::parse($time, 'Asia/Kuala_Lumpur');
        $this->travelTo($t);

        return $t;
    }

    private function latest(string $key): EventRun
    {
        return EventRun::where('key', $key)->orderByDesc('starts_at')->firstOrFail();
    }

    private function toggle(string $key, bool $on): void
    {
        GameDb::table('game_events')->where('key', $key)->update(['enabled' => $on]);
        Calendar::forget();
    }

    public function test_runs_walk_through_their_states_and_every_change_is_logged(): void
    {
        $this->at('2026-11-09 12:00');
        EventRuns::tick();
        $run = $this->latest('gj.ev_test');
        $this->assertSame(['scheduled', 'event'], [$run->state, $run->kind]);
        $this->assertSame('2026-11-10 00:00', $run->starts_at->setTimezone('Asia/Kuala_Lumpur')->format('Y-m-d H:i'));
        $this->assertSame('2026-11-12 06:00', $run->closing_at->setTimezone('Asia/Kuala_Lumpur')->format('Y-m-d H:i'));   // the last quarter, at most a day
        $this->assertFalse(EventRun::where('key', 'gj.always')->exists());   // always open: not an event

        // Saturday and Sunday are one weekend run
        $weekend = EventRun::where('key', 'double_xp')->orderBy('starts_at')->first();
        $this->assertSame(2.0, $weekend->starts_at->diffInDays($weekend->ends_at));
        $this->assertSame('weekly', $weekend->kind);

        $this->at('2026-11-12 07:00');
        $this->assertContains('Test Festival: closing', EventRuns::tick());
        $log = $this->latest('gj.ev_test')->transitions->map(fn ($t) => [$t->from, $t->to, $t->at->setTimezone('Asia/Kuala_Lumpur')->format('m-d H:i')])->all();
        $this->assertSame([[null, 'scheduled', '11-09 12:00'], ['scheduled', 'active', '11-10 00:00'], ['active', 'closing', '11-12 06:00']], $log);
        $this->assertSame([], EventRuns::tick());   // nothing new: nothing written

        $this->at('2026-11-13 01:00');
        EventRuns::tick();
        $this->assertSame('ended', $this->latest('gj.ev_test')->state);
    }

    public function test_runs_taken_off_the_calendar_are_cancelled_or_stopped_and_come_back(): void
    {
        $this->at('2026-11-09 12:00');
        EventRuns::tick();
        $this->toggle('gj.ev_test', false);
        $this->assertContains('Test Festival: cancelled', EventRuns::tick());
        $this->toggle('gj.ev_test', true);
        EventRuns::tick();
        $run = $this->latest('gj.ev_test');
        $this->assertSame('scheduled', $run->state);
        $this->assertSame('Back on the calendar', $run->transitions->last()->note);

        $now = $this->at('2026-11-11 08:00');
        EventRuns::tick();
        $this->toggle('gj.ev_test', false);
        $this->assertContains('Test Festival: stopped early', EventRuns::tick());
        $run = $this->latest('gj.ev_test');
        $this->assertSame('ended', $run->state);
        $this->assertSame($now->getTimestamp(), $run->ends_at->getTimestamp());
        $this->assertSame(1, EventRun::where('key', 'gj.ev_test')->count());
    }

    public function test_season_rewards_are_tracked_and_late_ones_warn_staff(): void
    {
        $this->at('2026-10-30 04:00');   // clan season 1 ended at midnight; the 24 h season check came first
        EventRuns::tick();
        $season = EventRun::where(['key' => 'season.clan', 'ref' => '1'])->firstOrFail();
        $this->assertSame('ended', $season->state);
        $letter = AutomationDeadLetter::open()->where('module', 'clan_season')->firstOrFail();
        $this->assertStringStartsWith('Clan Season 1 ended 28 hours ago', $letter->error);
        $this->assertSame('active', EventRun::where(['key' => 'season.clan', 'ref' => '2'])->value('state'));

        GameDb::table('clan_season_results')->insert([
            ['season' => 1, 'rank' => 0, 'clan_id' => 0, 'name' => '', 'master_id' => null, 'master' => null, 'reputation' => 0, 'members' => 0, 'created_at' => now()],
            ['season' => 1, 'rank' => 1, 'clan_id' => 7, 'name' => 'Akatsuki', 'master_id' => 1, 'master' => 'Pain', 'reputation' => 5000, 'members' => 3, 'created_at' => now()],
        ]);
        $this->assertContains('Clan Season 1: rewarded', EventRuns::tick());
        $season->refresh();
        $this->assertSame('rewarded', $season->state);
        $this->assertSame([['name' => 'Akatsuki', 'note' => 'Master Pain', 'score' => '5,000 reputation']], $season->summary['top']);
        $this->assertSame('recovered', $letter->fresh()->resolution);

        // a hunting season nobody played has nothing to send
        $this->at('2026-11-01 05:00');
        EventRuns::tick();
        $this->assertSame('rewarded', EventRun::where(['key' => 'season.pve', 'ref' => '2026-10'])->value('state'));
    }

    public function test_calendar_api_and_page(): void
    {
        $this->at('2026-11-09 12:00');
        EventRuns::tick();

        $names = array_column(EventRuns::calendar(Calendar::now(), Calendar::now()->addDays(30)), 'name');
        $this->assertContains('Test Festival', $names);
        $this->assertNotContains('Test Sale', $names);        // sales are not shown before they start
        $this->assertNotContains('Always Feature', $names);

        $json = $this->getJson('/api/events/calendar?tz=UTC&from=2026-11-01&to=2026-11-30')->assertOk()->json();
        $fest = collect($json['runs'])->firstWhere('key', 'gj.ev_test');
        $this->assertSame(['scheduled', '2026-11-09T16:00:00Z', '2026-11-09T16:00:00+00:00'], [$fest['state'], $fest['start_utc'], $fest['start']]);
        $this->assertSame(['Always Feature'], $json['always_open']);
        $this->assertNotNull(collect($json['runs'])->firstWhere('name', 'Clan Season 2'));
        $this->getJson('/api/events/calendar?tz=Mars/Base')->assertStatus(422);
        $this->getJson('/api/events/calendar?from=2026-11-10&to=2026-11-01')->assertStatus(422);

        $this->get('/events')->assertOk()->assertSee('Running now')->assertSee('Clan Season 2')->assertSee('Test Festival')
            ->assertSee('Saturday and Sunday')->assertSee('Always Feature')->assertDontSee('Test Sale');

        $this->at('2026-11-21 12:00');   // the sale runs: shown now
        $this->get('/events')->assertSee('Test Sale');

        $this->at('2026-11-14 01:00');
        EventRuns::tick();
        $this->get('/events?tab=past')->assertOk()->assertSee('Test Festival')->assertSee('10 Nov to 12 Nov 2026');
    }

    public function test_admin_event_history(): void
    {
        $this->at('2026-11-09 12:00');
        EventRuns::tick();
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_ADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));

        Livewire::test(ListEventRuns::class)->assertCanSeeTableRecords(EventRun::where('key', 'gj.ev_test')->get())
            ->mountAction(TestAction::make('log')->table($this->latest('gj.ev_test')))->assertMountedActionModalSee('On the calendar');
    }
}
