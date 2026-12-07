<?php

/*
 * Automation: the scheduled jobs (App\Automation\Modules) run by themselves; the admin panel's
 * System status page shows them and can pause them (Site Settings keys automation.*).
 */
return [

    // Kill switch: no scheduled job runs while this is on (the watchdog still reports).
    'paused' => false,

    // Jobs paused one by one (module keys of App\Automation\Modules).
    'paused_modules' => [],

    // Game services the watchdog asks every minute (GET <url> must answer 200).
    'services' => [
        'pvp' => ['label' => 'PvP and chat server', 'url' => env('PVP_HEALTH_URL', 'http://127.0.0.1:3000/health')],
        'ws_proxy' => ['label' => 'Browser socket bridge', 'url' => env('WS_PROXY_HEALTH_URL', 'http://127.0.0.1:3010/health')],
    ],

    // Backups made on the server by deploy/genjutsu-backup (every 6 hours): the status file it writes,
    // and how old the last good one may get before the watchdog opens a dead letter. No file = backups
    // are not set up on this copy (a local one): nothing to report.
    'backup' => [
        'status_file' => storage_path('app/backup-status.json'),
        'max_hours' => (int) env('BACKUP_MAX_HOURS', 8),
    ],

];
