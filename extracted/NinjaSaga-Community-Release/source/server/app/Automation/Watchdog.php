<?php

namespace App\Automation;

use App\Models\AutomationDeadLetter;
use App\Models\AutomationRun;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

/**
 * Runs every minute (its own run is the scheduler's heartbeat):
 *  - a run that stopped without finishing (process killed, server restarted) is closed as failed;
 *  - a job with no good run for twice its interval is run again now (at most every 10 minutes);
 *  - the game services (config automation.services) are asked if they are up; one down twice in a
 *    row becomes a dead letter, which closes by itself when it comes back;
 *  - mail: when no provider set up can send (all resting after errors or at their daily limit),
 *    a dead letter "service:mail" that closes by itself;
 *  - backups: a failed one, or no good one for automation.backup.max_hours, is a dead letter
 *    "service:backup" that the next good backup closes;
 *  - once a day, runs older than 14 days are removed.
 */
final class Watchdog
{
    /** @return list<string> what it did, for the log */
    public static function run(): array
    {
        $done = [];

        $stale = AutomationRun::where('status', 'running')->where('started_at', '<', now()->subMinutes(30))->get();
        foreach ($stale as $run) {
            $run->update(['status' => 'failed', 'error' => 'Stopped without finishing (the process ended).', 'finished_at' => now()]);
            Automation::deadLetter($run->module, 'A run stopped without finishing (the process ended).', 1);
            $done[] = "closed a stopped {$run->module} run";
        }

        foreach (Modules::list() as $m) {
            if ($m['key'] === 'watchdog' || Automation::paused($m['key'])) {
                continue;
            }
            $s = Automation::status($m['key']);
            if ($s['state'] === 'bad' && str_starts_with($s['why'], 'Late') && Cache::add('automation:rerun:' . $m['key'], true, 600)) {
                $done[] = "reran late {$m['key']}: " . Automation::run($m['key']);
            }
        }

        foreach ((array) config('automation.services') as $key => $service) {
            $done[] = self::checkService((string) $key, (string) $service['url']);
        }
        $done[] = self::checkMail();
        $done[] = self::checkBackup();

        if (Cache::add('automation:prune:' . now()->toDateString(), true, 86400)) {
            $n = AutomationRun::where('started_at', '<', now()->subDays(14))->delete();
            \App\Mailing\Providers::prune();
            $done[] = "removed $n old run(s)";
        }

        return $done;
    }

    /** Asks a service if it is up; keeps the answer for the status page. */
    public static function checkService(string $key, string $url): string
    {
        $started = microtime(true);
        try {
            $response = Http::timeout(3)->connectTimeout(2)->get($url);
            $ok = $response->successful();
            $info = $ok ? (array) ($response->json() ?? []) : [];
            $error = $ok ? null : 'HTTP ' . $response->status();
        } catch (\Throwable $e) {
            $ok = false;
            $info = [];
            $error = mb_substr($e->getMessage(), 0, 200);
        }

        $before = (array) Cache::get('automation:service:' . $key, []);
        $fails = $ok ? 0 : (int) ($before['fails'] ?? 0) + 1;
        Cache::put('automation:service:' . $key, [
            'ok' => $ok, 'at' => now()->timestamp, 'ms' => (int) round((microtime(true) - $started) * 1000),
            'info' => array_filter($info, fn ($v) => is_scalar($v)), 'error' => $error, 'fails' => $fails,
            'since' => ($before['ok'] ?? null) === $ok ? ($before['since'] ?? now()->timestamp) : now()->timestamp,
        ], 86400);

        if ($fails >= 2) {
            Automation::deadLetter('service:' . $key, (string) $error, 1);
        } elseif ($ok) {
            AutomationDeadLetter::open()->where('module', 'service:' . $key)->update(['resolution' => 'recovered', 'resolved_at' => now(), 'updated_at' => now()]);
        }

        return "$key " . ($ok ? 'up' : "down ($error)");
    }

    /**
     * The server's backups (deploy/genjutsu-backup writes automation.backup.status_file after each
     * one): a failed backup, or no good one for max_hours, is a dead letter "service:backup", closed
     * by the next good one. No status file = not set up on this copy: nothing to report.
     */
    public static function checkBackup(): string
    {
        $b = self::backup();
        if ($b === null) {
            return 'backup: not set up here';
        }
        $max = max(1, (int) config('automation.backup.max_hours', 8));
        $problem = match (true) {
            !$b['ok'] => 'The last backup failed (' . ($b['error'] ?: 'no reason given') . '). On the server: systemctl status genjutsu-backup',
            $b['at'] === null || $b['at']->lt(now()->subHours($max)) => "No backup for $max hours (the last one " . ($b['at']?->diffForHumans() ?? 'unknown')
                . '). On the server: systemctl list-timers genjutsu-backup',
            default => null,
        };
        if ($problem !== null) {
            Automation::deadLetter('service:backup', $problem, 1);

            return $b['ok'] ? 'backup late' : 'backup failed';
        }
        AutomationDeadLetter::open()->where('module', 'service:backup')->update(['resolution' => 'recovered', 'resolved_at' => now(), 'updated_at' => now()]);

        return 'backup ok';
    }

    /**
     * The last backup as the server's backup script wrote it, or null when backups are not set up here.
     *
     * @return array{ok: bool, at: ?\Carbon\CarbonImmutable, bytes: int, kept: int, file: string, error: ?string}|null
     */
    public static function backup(): ?array
    {
        $file = (string) config('automation.backup.status_file', '');
        if ($file === '' || !is_file($file)) {
            return null;
        }
        $s = json_decode((string) @file_get_contents($file), true);
        if (!is_array($s)) {
            return ['ok' => false, 'at' => null, 'bytes' => 0, 'kept' => 0, 'file' => '', 'error' => 'the status file cannot be read'];
        }
        try {
            $at = isset($s['at']) ? \Carbon\CarbonImmutable::parse((string) $s['at']) : null;
        } catch (\Throwable) {
            $at = null;
        }

        return ['ok' => (bool) ($s['ok'] ?? false), 'at' => $at, 'bytes' => (int) ($s['bytes'] ?? 0), 'kept' => (int) ($s['kept'] ?? 0),
            'file' => (string) ($s['file'] ?? ''), 'error' => isset($s['error']) ? (string) $s['error'] : null];
    }

    /** Mail providers: none can send = a dead letter (closed when one can again). */
    public static function checkMail(): string
    {
        $set = \App\Mailing\Providers::configured();
        if ($set === []) {
            return 'mail: no provider set up';
        }
        if (\App\Mailing\Providers::chain(false) === []) {
            Automation::deadLetter('service:mail', 'No mail provider can send: each one is resting after errors or used its daily limit (Settings, Mail).', 1);

            return 'mail down';
        }
        AutomationDeadLetter::open()->where('module', 'service:mail')->update(['resolution' => 'recovered', 'resolved_at' => now(), 'updated_at' => now()]);

        return 'mail up';
    }

    /** The last answer of a service, or null before the first check. */
    public static function service(string $key): ?array
    {
        $s = Cache::get('automation:service:' . $key);

        return is_array($s) ? $s : null;
    }

    /** The database answers (and how fast). */
    public static function database(): array
    {
        $started = microtime(true);
        try {
            DB::select('select 1');
            \App\Game\Support\GameDb::table('characters')->limit(1)->count();

            return ['ok' => true, 'ms' => (int) round((microtime(true) - $started) * 1000), 'error' => null];
        } catch (\Throwable $e) {
            return ['ok' => false, 'ms' => null, 'error' => mb_substr($e->getMessage(), 0, 200)];
        }
    }
}
