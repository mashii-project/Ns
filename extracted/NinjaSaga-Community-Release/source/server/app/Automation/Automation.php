<?php

namespace App\Automation;

use App\Models\AutomationDeadLetter;
use App\Models\AutomationRun;
use Carbon\CarbonImmutable;
use Cron\CronExpression;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Log;

/**
 * Runs the scheduled jobs (App\Automation\Modules) so nothing stops by itself:
 *  - every run is written down (automation_runs): when, how long, what it did or why it failed;
 *  - a failure is tried twice more (1 s, then 2 s later); after the third it becomes a dead letter
 *    staff see on the System status page;
 *  - a job runs once at a time, under a lock that expires in 15 minutes (a crashed run never blocks
 *    the job for long);
 *  - the kill switch (all jobs, or one) skips runs until it is turned off.
 */
final class Automation
{
    private const ATTEMPTS = 3;
    private const LOCK_SECONDS = 900;

    public static function paused(string $key): bool
    {
        return (bool) config('automation.paused') || in_array($key, (array) config('automation.paused_modules', []), true);
    }

    /** Runs one job now. $manual: started by staff (runs even while paused). @return string what happened */
    public static function run(string $key, bool $manual = false): string
    {
        $m = Modules::get($key) ?? throw new \InvalidArgumentException("Unknown automation job $key.");
        if (!$manual && self::paused($key)) {
            AutomationRun::create(['module' => $key, 'status' => 'skipped', 'output' => 'Paused', 'started_at' => now(), 'finished_at' => now()]);

            return 'paused';
        }

        $lock = Cache::lock('automation:' . $key, self::LOCK_SECONDS);
        if (!$lock->get()) {
            return 'already running';
        }

        $started = microtime(true);
        $run = AutomationRun::create(['module' => $key, 'status' => 'running', 'manual' => $manual, 'started_at' => now()]);
        $error = null;
        try {
            for ($attempt = 1; $attempt <= self::ATTEMPTS; $attempt++) {
                try {
                    Artisan::call($m['command']);
                    $out = trim(Artisan::output());
                    $run->update(['status' => 'ok', 'attempts' => $attempt, 'output' => mb_substr($out, 0, 500) ?: null,
                        'finished_at' => now(), 'duration_ms' => self::ms($started)]);

                    return 'ok' . ($out !== '' ? ": $out" : '');
                } catch (\Throwable $e) {
                    $error = $e;
                    Log::warning("Automation $key failed (try $attempt): " . $e->getMessage());
                    if ($attempt < self::ATTEMPTS && !app()->runningUnitTests()) {
                        usleep(500_000 * 2 ** ($attempt - 1));
                    }
                }
            }

            $message = mb_substr(class_basename($error) . ': ' . $error->getMessage(), 0, 1000);
            $run->update(['status' => 'failed', 'attempts' => self::ATTEMPTS, 'error' => $message, 'finished_at' => now(), 'duration_ms' => self::ms($started)]);
            self::deadLetter($key, $message, self::ATTEMPTS);
            Log::error("Automation $key failed " . self::ATTEMPTS . " times: $message");

            return 'failed: ' . $message;
        } finally {
            $lock->release();
        }
    }

    private static function ms(float $started): int
    {
        return (int) round((microtime(true) - $started) * 1000);
    }

    /** Minutes between two runs of a cron line. */
    public static function interval(string $cron): int
    {
        $c = new CronExpression($cron);
        $tz = (string) config('app.timezone');
        $next = $c->getNextRunDate('now', 0, false, $tz);

        return max(1, (int) round(abs($c->getNextRunDate($next, 0, false, $tz)->getTimestamp() - $next->getTimestamp()) / 60));
    }

    public static function nextRun(string $cron): CarbonImmutable
    {
        return CarbonImmutable::instance((new CronExpression($cron))->getNextRunDate('now', 0, false, (string) config('app.timezone')));
    }

    /** A dead letter for a job or service: the open one is updated, so a job that keeps failing makes one. */
    public static function deadLetter(string $module, string $error, int $attempts): void
    {
        $open = AutomationDeadLetter::open()->where('module', $module)->latest('id')->first();
        if ($open) {
            $open->update(['error' => $error, 'attempts' => min(255, $open->attempts + $attempts)]);
        } else {
            AutomationDeadLetter::create(['module' => $module, 'error' => $error, 'attempts' => $attempts]);
        }
    }

    /**
     * A job's state for the status page:
     * ok (green), warn (yellow: retried, or paused), bad (red: failed, or late), unknown (never ran).
     *
     * @return array{state: string, why: string, last: ?AutomationRun, lastOk: ?AutomationRun, next: CarbonImmutable, errors: int, avg: ?int, runs: int}
     */
    public static function status(string $key): array
    {
        $m = Modules::get($key);
        $last = AutomationRun::where('module', $key)->where('status', '!=', 'skipped')->latest('id')->first();
        $lastOk = AutomationRun::where('module', $key)->where('status', 'ok')->latest('id')->first();
        $day = AutomationRun::where('module', $key)->where('started_at', '>=', now()->subDay());
        $late = max(5, self::interval($m['cron']) * 2 + 2);

        [$state, $why] = match (true) {
            self::paused($key) => ['warn', 'Paused by staff'],
            $last === null => ['unknown', 'Has not run yet'],
            $last->status === 'failed' => ['bad', 'Last run failed'],
            $last->status === 'running' && $last->started_at->lt(now()->subMinutes(30)) => ['bad', 'A run stopped without finishing'],
            $lastOk !== null && $lastOk->started_at->lt(now()->subMinutes($late)) => ['bad', 'Late: no good run for ' . $lastOk->started_at->diffForHumans(null, true)],
            $last->status === 'ok' && $last->attempts > 1 => ['warn', 'Worked on try ' . $last->attempts],
            default => ['ok', 'Working'],
        };

        return [
            'state' => $state,
            'why' => $why,
            'last' => $last,
            'lastOk' => $lastOk,
            'next' => self::nextRun($m['cron']),
            'errors' => (clone $day)->where('status', 'failed')->count(),
            'avg' => ($avg = (clone $day)->where('status', 'ok')->avg('duration_ms')) !== null ? (int) round((float) $avg) : null,
            'runs' => (clone $day)->whereIn('status', ['ok', 'failed'])->count(),
        ];
    }
}
