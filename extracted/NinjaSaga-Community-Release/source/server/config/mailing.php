<?php

/*
 * Outgoing mail through outside providers (App\Mailing\Providers), tried in their order: when one
 * fails, the next one sends. Keys, order and daily limits are set in the admin panel (Site
 * Settings, Email); the .env values here are only the fallback. The API providers are reached over
 * HTTPS and write the e-mail themselves, so the server's own address never appears in a message.
 */
return [

    'providers' => [
        // Brevo transactional API (app.brevo.com, SMTP & API, API keys). Free plan: 300 e-mails a day.
        'brevo' => [
            'enabled' => (bool) env('BREVO_ENABLED', false),
            'order' => 1,
            'key' => env('BREVO_API_KEY'),
            'daily' => 300,
        ],
        // Mailjet Send API v3.1 (API key + secret key). Free plan: 200 e-mails a day.
        'mailjet' => [
            'enabled' => (bool) env('MAILJET_ENABLED', false),
            'order' => 2,
            'key' => env('MAILJET_API_KEY'),
            'secret' => env('MAILJET_SECRET_KEY'),
            'daily' => 200,
        ],
        // Resend API (API key, sending access is enough). Free plan: 3,000 e-mails a month, 100 a day.
        'resend' => [
            'enabled' => (bool) env('RESEND_ENABLED', false),
            'order' => 4,
            'key' => env('RESEND_API_KEY'),
            'daily' => 100,
        ],
        // SendPulse SMTP service API (API ID + secret). Free plan: 12,000 e-mails a month, 400 a day,
        // 50 an hour. Its API takes no unsubscribe headers, so it sends account e-mails only.
        'sendpulse' => [
            'enabled' => (bool) env('SENDPULSE_ENABLED', false),
            'order' => 6,
            'id' => env('SENDPULSE_CLIENT_ID'),
            'secret' => env('SENDPULSE_CLIENT_SECRET'),
            'daily' => 400,
        ],
        // Any SMTP relay (the host and login in mail.mailers.smtp). SMTP relays usually write the
        // sending server's address into the e-mail, so it comes last and is off unless chosen.
        'smtp' => [
            'enabled' => (bool) env('MAIL_SMTP_PROVIDER', false),
            'order' => 9,
            'daily' => 0,
        ],
    ],

    // A provider that fails this many times in a row is skipped for this many minutes.
    'breaker' => ['failures' => 3, 'minutes' => 10],

    // Seconds to wait for a provider's answer.
    'timeout' => 8,

    // News e-mails to players who turned them on (App\Mailing\Newsletter, job "newsletter").
    'newsletter' => [
        'enabled' => true,
        // Posts set to "in the daily e-mail" go out together once a day at this hour (server time).
        'hour' => 18,
        // Automatic posts (event starts, sales) go in the daily e-mail too.
        'auto_posts' => true,
        // Of each provider's daily limit, this many stay for account e-mails (verification, resets).
        'reserve' => 50,
        // News e-mails sent per minute.
        'batch' => 100,
        // Posts shown in one e-mail; more are mentioned with a link to the news page.
        'max_posts' => 6,
    ],
];
