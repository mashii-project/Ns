<?php

/*
 * Bug Bounty and the Weekly Update gift (App\Support\BugBounties, App\Support\WeeklyUpdates,
 * App\Support\WeeklyGifts). Every Token amount staff enter is checked against these ranges, in the
 * admin form and again when the Tokens are paid.
 */
return [

    // Tokens for a confirmed bug report, by how bad the bug is. Staff may change the amount of one
    // report, but only within min_tokens..max_tokens.
    'severities' => [
        'minor' => 3000,
        'medium' => 5000,
        'major' => 8000,
        'critical' => 10000,
    ],
    'min_tokens' => 3000,
    'max_tokens' => 10000,

    // The thank-you gift of a Weekly Update, for every active real player (one account per device).
    'gift' => [
        'min_tokens' => 500,
        'max_tokens' => 2500,
        'default_tokens' => 1000,
        // seen on the website or in the game in the last N days before the update was published
        'active_days' => 14,
        // accounts that used the same browser (user_traces device mark) in the last N days are one
        // group, and only one account of a group gets the gift; 0 = any time
        'device_days' => 90,
        // accounts the job "weekly_gift" gives the gift to in one run (every minute)
        'batch' => 100,
    ],
];
