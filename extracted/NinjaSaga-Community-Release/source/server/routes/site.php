<?php

use App\Http\Controllers\Site\ActivityController;
use App\Http\Controllers\Site\AuthController;
use App\Http\Controllers\Site\AvatarController;
use App\Http\Controllers\Site\BanAppealController;
use App\Http\Controllers\Site\ClientPerfController;
use App\Http\Controllers\Site\DiscordController;
use App\Http\Controllers\Site\DownloadController;
use App\Http\Controllers\Site\EventCalendarController;
use App\Http\Controllers\Site\FriendsController;
use App\Http\Controllers\Site\GiveawayController;
use App\Http\Controllers\Site\NewsController;
use App\Http\Controllers\Site\NewsletterController;
use App\Http\Controllers\Site\PlayController;
use App\Http\Controllers\Site\RankingController;
use App\Http\Controllers\Site\RedeemController;
use App\Http\Controllers\Site\ResellerController;
use App\Http\Controllers\Site\SeasonCheckController;
use App\Http\Controllers\Site\SettingsController;
use App\Http\Controllers\Site\StoreController;
use App\Http\Controllers\Site\SupportController;
use Illuminate\Support\Facades\Route;

/*
| Public website and player panel (genjutsu.cc).
*/

// Public pages
Route::view('/', 'site.home')->name('site.home');
Route::get('/sitemap.xml', [\App\Http\Controllers\Site\SitemapController::class, 'sitemap'])->name('site.sitemap');
Route::get('/robots.txt', [\App\Http\Controllers\Site\SitemapController::class, 'robots'])->name('site.robots');
Route::get('/news', [NewsController::class, 'index'])->name('site.news');
Route::get('/news/{slug}', [NewsController::class, 'show'])->where('slug', '[a-z0-9-]{1,170}')->name('site.news.show');
// The app shells (Windows launcher, Android app) and the iPhone steps; the browser stays the main way in.
Route::get('/download', [DownloadController::class, 'page'])->name('site.download');
Route::get('/leaderboard/pve', [RankingController::class, 'pve'])->name('site.pve');
Route::get('/leaderboard/pvp', [RankingController::class, 'pvp'])->name('site.pvp');
Route::get('/clans', [RankingController::class, 'clans'])->name('site.clans');
Route::get('/clan-war', [RankingController::class, 'clanWar'])->name('site.clanwar');
Route::get('/events', [EventCalendarController::class, 'page'])->name('site.events');
// Free Token giveaways on Discord (App\Giveaways\TokenGiveaways): the running one, past winners, participants.
Route::get('/giveaways', [GiveawayController::class, 'index'])->name('site.giveaways');
Route::get('/giveaways/{giveaway}', [GiveawayController::class, 'show'])->where('giveaway', '[1-9][0-9]{0,9}')->name('site.giveaways.show');
Route::get('/season-check', [SeasonCheckController::class, 'index'])->name('site.seasons');
// A banned player's appeal: only through the signed link of the login screen (AntiCheat::notice).
Route::get('/ban-appeal/{ban}', [BanAppealController::class, 'show'])->whereNumber('ban')->middleware('signed')->name('site.ban.appeal');
Route::post('/ban-appeal/{ban}', [BanAppealController::class, 'store'])->whereNumber('ban')->middleware(['signed', 'throttle:5,1,ban-appeal'])->name('site.ban.appeal.store');
Route::view('/terms', 'site.terms')->name('site.terms');
Route::get('/bug-bounty', [\App\Http\Controllers\Site\BugBountyController::class, 'index'])->name('site.bounty');
// The game's Discord button: linking (Settings) when it is set up, else the server invite.
Route::get('/discord', [DiscordController::class, 'go'])->name('site.discord');
// The unsubscribe link of news e-mails (App\Mailing\Newsletter): no sign-in needed. Mail apps POST
// the same address for one-click unsubscribe (bootstrap/app.php).
Route::get('/news-mail/off/{user}/{token}', [NewsletterController::class, 'off'])->whereNumber('user')->where('token', '[a-f0-9]{40}')
    ->middleware('throttle:30,1')->name('site.newsletter.off');
Route::post('/news-mail/on/{user}/{token}', [NewsletterController::class, 'on'])->whereNumber('user')->where('token', '[a-f0-9]{40}')
    ->middleware('throttle:10,1')->name('site.newsletter.on');

// Account (guests)
Route::middleware('guest')->group(function () {
    Route::get('/login', [AuthController::class, 'showLogin'])->name('site.login');
    Route::post('/login', [AuthController::class, 'login'])->name('site.login.submit');
    Route::get('/login/two-factor', [AuthController::class, 'showTwoFactor'])->name('site.login.two-factor');
    Route::post('/login/two-factor', [AuthController::class, 'twoFactor'])->middleware('throttle:20,1')->name('site.login.two-factor.submit');
    Route::get('/register', [AuthController::class, 'showRegister'])->name('site.register');
    Route::post('/register', [AuthController::class, 'register'])->name('site.register.submit');

    Route::get('/verify-email', [AuthController::class, 'verifyNotice'])->name('site.verify.notice');
    Route::post('/verify-email/resend', [AuthController::class, 'resendVerification'])->middleware('throttle:6,1')->name('site.verify.resend');

    Route::get('/forgot-password', [AuthController::class, 'showForgot'])->name('site.password.request');
    Route::post('/forgot-password', [AuthController::class, 'sendResetLink'])->middleware('throttle:6,1')->name('site.password.email');
    Route::get('/reset-password/{token}', [AuthController::class, 'showReset'])->name('site.password.reset');
    Route::post('/reset-password', [AuthController::class, 'resetPassword'])->middleware('throttle:6,1')->name('site.password.update');
    Route::post('/forgot-password/code', [AuthController::class, 'resetWithCode'])->middleware('throttle:6,1,code-reset')->name('site.password.code');
});

// Verification links work whether or not the visitor is signed in.
Route::get('/verify-email/{id}/{hash}', [AuthController::class, 'verify'])
    ->middleware(['signed', 'throttle:12,1'])->whereNumber('id')->name('site.verify');

Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth')->name('site.logout');

// E-mail change links work whether or not the visitor is signed in.
Route::get('/settings/email/confirm/{token}', [SettingsController::class, 'confirmEmailChange'])
    ->middleware(['signed', 'throttle:12,1'])->name('site.settings.email.confirm');

// Player panel
Route::middleware('auth')->group(function () {
    // an app shell below its minimum version gets the update page instead (ShellUpdate)
    Route::middleware(\App\Http\Middleware\ShellUpdate::class)->group(function () {
        Route::get('/play', [PlayController::class, 'play'])->name('site.play');
        Route::get('/play/full', [PlayController::class, 'standalone'])->name('site.play.full');
        Route::get('/play/{server}', [PlayController::class, 'server'])->where('server', implode('|', array_keys((array) config('genjutsu.servers'))))->name('site.play.server');
        Route::post('/play/token', [PlayController::class, 'token'])->middleware('throttle:20,1')->name('site.play.token');
    });
    Route::post('/play/pass', [PlayController::class, 'pass'])->middleware('throttle:20,1')->name('site.play.pass');
    Route::get('/play/version', [PlayController::class, 'version'])->middleware('throttle:30,1')->name('site.play.version');
    Route::get('/play/friends', [PlayController::class, 'friends'])->middleware('throttle:30,1')->name('site.play.friends');
    Route::post('/play/requests', [PlayController::class, 'sendRequests'])->middleware('throttle:20,1')->name('site.play.requests');
    // the game's frame rate reports (site.js gjPerf; Admin > Client performance)
    Route::post('/play/perf', [ClientPerfController::class, 'store'])->middleware('throttle:6,1')->name('site.play.perf');
    Route::get('/activity', [ActivityController::class, 'index'])->name('site.activity');
    Route::post('/activity/{post}/claim', [ActivityController::class, 'claim'])->whereNumber('post')->middleware('throttle:30,1')->name('site.activity.claim');
    Route::get('/store', [StoreController::class, 'index'])->name('site.store');
    Route::get('/store/buy/{package}', [StoreController::class, 'checkout'])->whereNumber('package')->name('site.store.checkout');
    Route::post('/store/buy/{package}', [StoreController::class, 'purchase'])->whereNumber('package')->middleware('throttle:20,1')->name('site.store.purchase');
    Route::get('/store/package', [StoreController::class, 'package'])->name('site.store.package');
    Route::post('/store/package', [StoreController::class, 'choosePackage'])->middleware('throttle:10,1,store-package')->name('site.store.package.choose');
    Route::get('/store/orders/{publicId}', [StoreController::class, 'order'])->where('publicId', 'GJ-[A-Z0-9]{10}')->name('site.store.order');
    Route::get('/store/orders/{publicId}/status', [StoreController::class, 'status'])->where('publicId', 'GJ-[A-Z0-9]{10}')->middleware('throttle:30,1,order-status')->name('site.store.order.status');
    Route::post('/store/orders/{publicId}/coin', [StoreController::class, 'switchCoin'])->where('publicId', 'GJ-[A-Z0-9]{10}')->middleware('throttle:10,1,order-coin')->name('site.store.order.coin');
    Route::post('/store/orders/{publicId}/cancel', [StoreController::class, 'cancel'])->where('publicId', 'GJ-[A-Z0-9]{10}')->middleware('throttle:10,1,order-cancel')->name('site.store.order.cancel');

    // Resellers: becoming one, and the Reseller Panel (gift cards: cart, cards, profile).
    Route::middleware('resellers.on')->group(function () {
        Route::get('/resellers', [ResellerController::class, 'index'])->name('site.resellers');
        Route::post('/resellers/apply', [ResellerController::class, 'apply'])->middleware('throttle:5,1,rs-apply')->name('site.resellers.apply');
        Route::get('/resellers/panel', [ResellerController::class, 'panel'])->name('site.resellers.panel');
        Route::post('/resellers/panel/profile', [ResellerController::class, 'profile'])->middleware('throttle:20,1,rs-profile')->name('site.resellers.profile');
        Route::post('/resellers/panel/stock', [ResellerController::class, 'stock'])->middleware('throttle:10,1,rs-stock')->name('site.resellers.stock');
        Route::get('/resellers/panel/cards/{card}', [ResellerController::class, 'reveal'])->whereNumber('card')->middleware('throttle:120,1,rs-reveal')->name('site.resellers.reveal');
        Route::get('/resellers/panel/cards.txt', [ResellerController::class, 'export'])->middleware('throttle:5,1,rs-export')->name('site.resellers.export');
    });
    Route::post('/season-check/{entry}/appeal', [SeasonCheckController::class, 'appeal'])->whereNumber('entry')->middleware('throttle:5,1,season-appeal')->name('site.seasons.appeal');
    Route::get('/redeem', [RedeemController::class, 'show'])->name('site.redeem');
    Route::post('/redeem', [RedeemController::class, 'redeem'])->middleware('throttle:10,1')->name('site.redeem.store');
    Route::get('/friends', [FriendsController::class, 'index'])->name('site.friends');
    Route::middleware('throttle:30,1')->group(function () {
        Route::post('/friends/add', [FriendsController::class, 'add'])->name('site.friends.add');
        Route::post('/friends/accept', [FriendsController::class, 'accept'])->name('site.friends.accept');
        Route::post('/friends/decline', [FriendsController::class, 'decline'])->name('site.friends.decline');
        Route::post('/friends/remove', [FriendsController::class, 'remove'])->name('site.friends.remove');
    });
    Route::get('/settings', [SettingsController::class, 'show'])->name('site.settings');
    Route::middleware('throttle:12,1')->group(function () {
        Route::post('/settings/password', [SettingsController::class, 'updatePassword'])->name('site.settings.password');
        Route::post('/settings/email', [SettingsController::class, 'requestEmailChange'])->name('site.settings.email');
        Route::post('/settings/secure-code', [SettingsController::class, 'updateSecureCode'])->name('site.settings.secure-code');
        Route::post('/settings/two-factor/start', [SettingsController::class, 'startTwoFactor'])->name('site.settings.two-factor.start');
        Route::post('/settings/two-factor/confirm', [SettingsController::class, 'confirmTwoFactor'])->name('site.settings.two-factor.confirm');
        Route::post('/settings/two-factor/cancel', [SettingsController::class, 'cancelTwoFactor'])->name('site.settings.two-factor.cancel');
        Route::post('/settings/two-factor/disable', [SettingsController::class, 'disableTwoFactor'])->name('site.settings.two-factor.disable');
        Route::post('/settings/two-factor/recovery-codes', [SettingsController::class, 'newRecoveryCodes'])->name('site.settings.two-factor.recovery');
        Route::post('/settings/reset-method', [SettingsController::class, 'updateResetMethod'])->name('site.settings.reset-method');
        Route::post('/settings/news-mail', [SettingsController::class, 'updateNewsletter'])->name('site.settings.newsletter');
        // Discord linking (App\Social\DiscordLinks): sign in with Discord, daily reward, unlink.
        Route::get('/discord/link', [DiscordController::class, 'link'])->name('site.discord.link');
        Route::get('/discord/callback', [DiscordController::class, 'callback'])->name('site.discord.callback');
        Route::post('/discord/daily', [DiscordController::class, 'daily'])->name('site.discord.daily');
        Route::post('/discord/unlink', [DiscordController::class, 'unlink'])->name('site.discord.unlink');
        Route::post('/settings/avatar', [AvatarController::class, 'update'])->name('site.settings.avatar');
        Route::post('/settings/avatar/remove', [AvatarController::class, 'destroy'])->name('site.settings.avatar.remove');
    });
    Route::get('/support', [SupportController::class, 'index'])->name('site.support');
    Route::post('/support', [SupportController::class, 'store'])->middleware('throttle:10,1')->name('site.support.store');
    Route::post('/support/{ticket}/reply', [SupportController::class, 'reply'])->whereNumber('ticket')->middleware('throttle:20,1')->name('site.support.reply');
    Route::post('/support/{ticket}/close', [SupportController::class, 'close'])->whereNumber('ticket')->middleware('throttle:20,1')->name('site.support.close');
});
