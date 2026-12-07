<?php

use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
        then: function () {
            // The installer wizard, only on a copy that is not installed yet (App\Install\InstallState).
            if (\App\Install\InstallState::active()) {
                require __DIR__ . '/../routes/install.php';
            }

            // Payment provider callbacks: no session, cookies or CSRF (requests are signed instead).
            \Illuminate\Support\Facades\Route::post('/payments/nowpayments/ipn', \App\Http\Controllers\Payments\NowPaymentsIpnController::class)
                ->middleware('throttle:120,1')
                ->name('payments.nowpayments.ipn');
            \Illuminate\Support\Facades\Route::get('/payments/card/{gateway}/callback', \App\Http\Controllers\Payments\CardCallbackController::class)
                ->where('gateway', implode('|', \App\Payments\CardGateway::NAMES))
                ->middleware('throttle:120,1')
                ->name('payments.card.callback');

            // Event calendar as JSON (no session or cookies): App\Http\Controllers\Site\EventCalendarController::api.
            \Illuminate\Support\Facades\Route::get('/api/events/calendar', [\App\Http\Controllers\Site\EventCalendarController::class, 'api'])
                ->middleware('throttle:60,1')
                ->name('api.events.calendar');

            // The news as RSS (no session or cookies): Zapier posts it on the Facebook Page. NewsController::rss.
            \Illuminate\Support\Facades\Route::get('/news/rss.xml', [\App\Http\Controllers\Site\NewsController::class, 'rss'])
                ->middleware('throttle:60,1')
                ->name('site.news.rss');

            // Coin logos of the crypto checkout (CryptoCoins::logo): public pictures with no session or
            // cookies, so Cloudflare keeps them and a checkout with hundreds of coins never reaches us.
            \Illuminate\Support\Facades\Route::get('/store/coins/{code}.svg', [\App\Http\Controllers\Site\StoreController::class, 'coinLogo'])
                ->where('code', '[a-z0-9]{2,20}')
                ->middleware('throttle:600,1,coin-logos')
                ->name('site.store.coin');

            // The app shells' version check, signed (no session or cookies): DownloadController::version.
            \Illuminate\Support\Facades\Route::get('/api/client/version', [\App\Http\Controllers\Site\DownloadController::class, 'version'])
                ->middleware('throttle:60,1')
                ->name('api.client.version');

            // News e-mails: one-click unsubscribe from mail apps (RFC 8058: a POST with no session or
            // CSRF), and bounce and spam reports from the mail providers (App\Mailing).
            \Illuminate\Support\Facades\Route::post('/news-mail/off/{user}/{token}', [\App\Http\Controllers\Site\NewsletterController::class, 'oneClick'])
                ->whereNumber('user')->where('token', '[a-f0-9]{40}')
                ->middleware('throttle:60,1')
                ->name('site.newsletter.one-click');
            \Illuminate\Support\Facades\Route::post('/mail/events/{provider}/{token}', \App\Http\Controllers\Mailing\MailEventsController::class)
                ->where('provider', implode('|', \App\Mailing\Providers::WEBHOOKS))->where('token', '[a-f0-9]{32}')
                ->middleware('throttle:600,1')
                ->name('mail.events');

            // Discord slash commands (signed by Discord; App\Social\DiscordCommands).
            \Illuminate\Support\Facades\Route::post('/discord/interactions', \App\Http\Controllers\Social\DiscordInteractionsController::class)
                ->middleware('throttle:600,1')
                ->name('discord.interactions');

            // PvP socket server -> game server (localhost + shared secret; see Internal\PvpController).
            \Illuminate\Support\Facades\Route::post('/internal/pvp/auth', [\App\Http\Controllers\Internal\PvpController::class, 'auth'])
                ->middleware('throttle:600,1');
            \Illuminate\Support\Facades\Route::post('/internal/pvp/result', [\App\Http\Controllers\Internal\PvpController::class, 'result'])
                ->middleware('throttle:600,1');
            \Illuminate\Support\Facades\Route::post('/internal/pvp/characters', [\App\Http\Controllers\Internal\PvpController::class, 'characters'])
                ->middleware('throttle:600,1');
            \Illuminate\Support\Facades\Route::post('/internal/pve/quests', [\App\Http\Controllers\Internal\PveController::class, 'quests'])
                ->middleware('throttle:600,1');
            \Illuminate\Support\Facades\Route::post('/internal/pve/start', [\App\Http\Controllers\Internal\PveController::class, 'start'])
                ->middleware('throttle:600,1');
            \Illuminate\Support\Facades\Route::post('/internal/pve/finish', [\App\Http\Controllers\Internal\PveController::class, 'finish'])
                ->middleware('throttle:600,1');
            // In-game chat (Internal\ChatController): sign-in, history, message log, friend requests.
            foreach (['auth' => 'auth', 'profile' => 'profile', 'friends' => 'friends', 'log' => 'log', 'history' => 'history', 'friend-request' => 'friendRequest'] as $path => $action) {
                \Illuminate\Support\Facades\Route::post('/internal/chat/' . $path, [\App\Http\Controllers\Internal\ChatController::class, $action])
                    ->middleware('throttle:3000,1');
            }
        },
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // A copy that is not installed yet answers only through the installer wizard.
        $middleware->prepend(\App\Http\Middleware\InstallMode::class);

        $middleware->validateCsrfTokens(except: [
            'amf',
        ]);

        // Website sign-in lives at /login (route site.login); signed-in players
        // opening guest pages (login, register) go to their panel.
        $middleware->redirectGuestsTo(fn () => route('site.login'));
        $middleware->redirectUsersTo(fn () => route('site.play'));

        // Banned accounts are signed out of the website on their next request.
        $middleware->appendToGroup('web', \App\Http\Middleware\EnsureNotBanned::class);
        // A signed-in visit keeps the account in use (inactive accounts are removed).
        $middleware->appendToGroup('web', \App\Http\Middleware\TouchLastSeen::class);

        // Behind Cloudflare (CLOUDFLARE_PROXY=true): its addresses are the only trusted proxies, so the
        // player's real IP is read from X-Forwarded-For (config/cloudflare.php).
        $cloudflare = require __DIR__ . '/../config/cloudflare.php';
        if ($cloudflare['proxy']) {
            $middleware->trustProxies(at: $cloudflare['ips'], headers: \Illuminate\Http\Request::HEADER_X_FORWARDED_FOR | \Illuminate\Http\Request::HEADER_X_FORWARDED_PROTO);
        }

        // One official address (APP_URL) for every page.
        $middleware->prependToGroup('web', \App\Http\Middleware\CanonicalHost::class);

        // Where signed-in accounts come from (IP and browser fingerprint "gj_dev", set by site.js).
        $middleware->appendToGroup('web', \App\Http\Middleware\RecordTrace::class);
        // gj_cdn: the pass for the game's files, read by the web server itself (App\Support\CdnPass).
        // gj_shell: set by the app shells themselves (App\Support\ClientReleases).
        $middleware->encryptCookies(except: ['gj_dev', \App\Support\CdnPass::COOKIE, \App\Support\ClientReleases::COOKIE]);

        $middleware->alias(['resellers.on' => \App\Http\Middleware\ResellersOn::class]);

    })
    ->withExceptions(function (Exceptions $exceptions): void {
        //
    })->create();