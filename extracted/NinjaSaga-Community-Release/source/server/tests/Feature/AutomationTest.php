<?php

namespace Tests\Feature;

use App\Automation\Automation;
use App\Automation\Watchdog;
use App\Filament\Pages\SystemStatus;
use App\Models\AutomationDeadLetter;
use App\Models\AutomationRun;
use App\Models\User;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Livewire\Livewire;
use Tests\TestCase;

/**
 * The jobs that run by themselves: logged, retried, dead letters, kill switch, one run at a time,
 * the watchdog (stopped runs, late jobs, game services) and the System status page.
 */
class AutomationTest extends TestCase
{
    use RefreshDatabase;

    /** What the game services answer in these tests. */
    private bool $servicesUp = true;

    protected function setUp(): void
    {
        parent::setUp();
        Cache::flush();
        Http::fake(fn () => $this->servicesUp ? Http::response(['ok' => true, 'online' => 3, 'matches' => 1, 'chat' => 2]) : Http::response('', 503));
    }

    public function test_a_job_run_is_logged_and_a_failing_one_becomes_one_dead_letter(): void
    {
        $this->assertStringStartsWith('ok', Automation::run('referrals'));
        $run = AutomationRun::where('module', 'referrals')->firstOrFail();
        $this->assertSame(['ok', 1], [$run->status, (int) $run->attempts]);
        $this->assertStringContainsString('invite reward', (string) $run->output);
        $this->assertSame('ok', Automation::status('referrals')['state']);

        // The same job, broken: three tries, then one dead letter that later failures update.
        $this->app->make(\Illuminate\Contracts\Console\Kernel::class)->registerCommand(
            new \Illuminate\Foundation\Console\ClosureCommand('referrals:pay', fn () => throw new \RuntimeException('Mail server gone')));
        $this->assertStringStartsWith('failed', Automation::run('referrals'));
        Automation::run('referrals');
        $failed = AutomationRun::where('module', 'referrals')->where('status', 'failed')->latest('id')->firstOrFail();
        $this->assertSame(3, (int) $failed->attempts);
        $this->assertStringContainsString('Mail server gone', (string) $failed->error);
        $this->assertSame(1, AutomationDeadLetter::open()->count());
        $this->assertSame(6, (int) AutomationDeadLetter::open()->first()->attempts);
        $this->assertSame('bad', Automation::status('referrals')['state']);
    }

    public function test_the_kill_switch_and_the_lock_stop_runs(): void
    {
        config(['automation.paused_modules' => ['giveaway']]);
        $this->assertSame('paused', Automation::run('giveaway'));
        $this->assertSame('warn', Automation::status('giveaway')['state']);
        $this->assertStringStartsWith('ok', Automation::run('giveaway', true));   // staff can still run it

        config(['automation.paused' => true, 'automation.paused_modules' => []]);
        $this->assertSame('paused', Automation::run('activity_pvp'));

        config(['automation.paused' => false]);
        $lock = Cache::lock('automation:activity_pvp', 60);
        $lock->get();
        $this->assertSame('already running', Automation::run('activity_pvp'));
        $lock->release();

        $this->assertSame([5, 60], [Automation::interval('*/5 * * * *'), Automation::interval('0 * * * *')]);
    }

    public function test_watchdog_closes_stopped_runs_reruns_late_jobs_and_watches_services(): void
    {
        AutomationRun::create(['module' => 'payments_sweep', 'status' => 'running', 'started_at' => now()->subHour()]);
        AutomationRun::create(['module' => 'activity_pvp', 'status' => 'ok', 'attempts' => 1, 'started_at' => now()->subMinutes(40), 'finished_at' => now()->subMinutes(40)]);

        $done = Watchdog::run();

        $this->assertSame('failed', AutomationRun::where('module', 'payments_sweep')->first()->status);
        $this->assertTrue(AutomationDeadLetter::open()->where('module', 'payments_sweep')->exists());
        $this->assertTrue(collect($done)->contains(fn ($l) => str_starts_with($l, 'reran late activity_pvp')));
        $this->assertSame(2, AutomationRun::where('module', 'activity_pvp')->where('status', 'ok')->count());
        $this->assertTrue(Watchdog::service('pvp')['ok']);
        $this->assertSame(3, Watchdog::service('pvp')['info']['online']);

        // A service down twice in a row becomes a dead letter; it closes when the service is back.
        $this->servicesUp = false;
        Watchdog::checkService('pvp', 'http://127.0.0.1:3000/health');
        $this->assertFalse(AutomationDeadLetter::open()->where('module', 'service:pvp')->exists());
        Watchdog::checkService('pvp', 'http://127.0.0.1:3000/health');
        $this->assertTrue(AutomationDeadLetter::open()->where('module', 'service:pvp')->exists());

        $this->servicesUp = true;
        Watchdog::checkService('pvp', 'http://127.0.0.1:3000/health');
        $this->assertSame('recovered', AutomationDeadLetter::where('module', 'service:pvp')->first()->resolution);
    }

    public function test_status_page_runs_pauses_and_dismisses(): void
    {
        $admin = User::factory()->create();
        $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
        $this->actingAs($admin);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
        AutomationDeadLetter::create(['module' => 'clan_season', 'error' => 'Boom', 'attempts' => 3]);

        $this->get('/' . config('genjutsu.admin_path') . '/system-status')->assertOk()
            ->assertSee('Jobs that run by themselves')->assertSee('Invite rewards')->assertSee('Scheduler')->assertSee('Dead letters')->assertSee('Boom');

        $page = Livewire::test(SystemStatus::class);
        $page->call('runJob', 'referrals');
        $this->assertTrue(AutomationRun::where('module', 'referrals')->where('manual', true)->exists());

        $page->call('togglePause', 'giveaway');
        $this->assertSame(['giveaway'], config('automation.paused_modules'));
        $page->call('togglePause', 'giveaway');
        $this->assertSame([], config('automation.paused_modules'));

        $page->call('retryLetter', AutomationDeadLetter::first()->id);
        $this->assertSame('retried', AutomationDeadLetter::first()->resolution);

        $page->callAction(TestAction::make('killSwitch'));
        $this->assertTrue((bool) config('automation.paused'));
    }

    public function test_the_watchdog_and_the_status_page_watch_the_servers_backups(): void
    {
        $file = sys_get_temp_dir() . DIRECTORY_SEPARATOR . 'gj-backup-' . uniqid() . '.json';
        config(['automation.backup.status_file' => $file, 'automation.backup.max_hours' => 8]);
        $open = fn () => AutomationDeadLetter::open()->where('module', 'service:backup');
        $write = fn (bool $ok, $at, ?string $error = null) => file_put_contents($file, json_encode(['ok' => $ok,
            'at' => $at->copy()->utc()->format('Y-m-d\TH:i:s\Z'), 'file' => 'genjutsu-x.tar', 'bytes' => 3 * 1048576, 'kept' => 5, 'error' => $error]));

        try {
            // a copy without backups (local): nothing to report
            $this->assertSame('backup: not set up here', Watchdog::checkBackup());
            $this->assertSame(0, $open()->count());

            $write(true, now()->subHour());
            $this->assertSame('backup ok', Watchdog::checkBackup());
            $write(true, now()->subHours(9));
            $this->assertSame('backup late', Watchdog::checkBackup());
            $this->assertSame(1, $open()->count());
            $write(false, now(), 'line 40: mysqldump failed');
            $this->assertSame('backup failed', Watchdog::checkBackup());
            $this->assertSame(1, $open()->count());   // the same letter, now with the newest reason
            $this->assertStringContainsString('mysqldump failed', (string) $open()->value('error'));

            $admin = User::factory()->create();
            $admin->forceFill(['role' => User::ROLE_SUPERADMIN])->save();
            $this->actingAs($admin);
            Filament::setCurrentPanel(Filament::getPanel('admin'));
            $this->get('/' . config('genjutsu.admin_path') . '/system-status')->assertOk()->assertSee('Backups')->assertSee('Last backup failed');

            $write(true, now()->subMinutes(5));
            Livewire::test(SystemStatus::class)->call('retryLetter', $open()->value('id'));
            $this->assertSame(0, $open()->count());   // closed by the good backup
            $this->assertSame('recovered', AutomationDeadLetter::where('module', 'service:backup')->value('resolution'));
            $this->get('/' . config('genjutsu.admin_path') . '/system-status')->assertOk()->assertSee('3 MB, 5 kept on the server');
        } finally {
            @unlink($file);
        }
    }
}
