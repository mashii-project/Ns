<?php

use Illuminate\Foundation\Inspiring;
use Illuminate\Support\Facades\Artisan;
use Illuminate\Support\Facades\Schedule;

Artisan::command('inspire', function () {
    $this->comment(Inspiring::quote());
})->purpose('Display an inspiring quote');

// The installer wizard's code (App\Install\InstallState), for the owner on the server's shell.
Artisan::command('install:code {--new : Make a new code; the old one stops working}', function () {
    if (\App\Install\InstallState::installed()) {
        $this->info('Genjutsu is installed: there is no install code any more.');

        return 0;
    }
    if (!\App\Install\InstallState::pending()) {
        $this->warn('Open the website once first: that starts the installer and makes the code.');

        return 1;
    }
    $file = \App\Install\InstallState::dir() . '/code.txt';
    $code = $this->option('new') || !is_file($file) ? \App\Install\InstallState::newCode() : trim((string) file_get_contents($file));
    $this->info('Install code: ' . $code);

    return 0;
})->purpose('Show the installer wizard\'s code');

// Game maintenance (App\Support\GameMaintenance): closes the game, the website stays open.
Artisan::command('game:maintenance {mode : on or off} {--message=} {--allow=* : user ids that still play}', function (string $mode) {
    if ($mode === 'on') {
        $ended = \App\Support\GameMaintenance::start($this->option('message'), (array) $this->option('allow'));
        $this->info("Game maintenance ON, $ended game session(s) ended.");
    } elseif ($mode === 'off') {
        \App\Support\GameMaintenance::stop();
        $this->info('Game maintenance OFF.');
    } else {
        $this->line(json_encode(\App\Support\GameMaintenance::state()));
    }
})->purpose('Close or open the game for maintenance');

// Invite rewards for friends who reached the required level.
Artisan::command('referrals:pay', function () {
    $this->info(\App\Support\Referrals::payOut() . ' invite reward(s) sent.');
})->purpose('Send invite rewards for invited players who reached the required level');

// The app shells' release key (App\Support\ClientReleases): made once; the shells carry its public half.
Artisan::command('client:key', function () {
    $path = \App\Support\ClientReleases::ensureKey();
    $this->info('Release key: ' . $path . ' (keep it with the server: the apps trust only this key).');
    $this->line('Windows launcher (RSAKeyValue):');
    $this->line(\App\Support\ClientReleases::publicKeyXml());
    $this->line('Android app (X.509, base64 DER):');
    $this->line(\App\Support\ClientReleases::publicKeyDer());
})->purpose('Show the public key the app shells carry (makes the release key once)');

// The free Ninja Emblem trial (App\Support\EmblemTrial): a mail when one ended.
Artisan::command('emblem:trials', function () {
    $this->info(\App\Support\EmblemTrial::mailEnded() . ' ended trial(s) told.');
})->purpose('Mail players whose free Ninja Emblem trial ended');

// Free Tokens (App\Support\FreeTokens): grants whose time is over close; an "ends soon" mail once per grant.
Artisan::command('freetokens:expire', function () {
    $this->info(\App\Support\FreeTokens::expire() . ' grant(s) ended, ' . \App\Support\FreeTokens::warnEnding() . ' ending soon mail(s) sent.');
})->purpose('End Free Tokens whose time is over and warn players before theirs end');

// Free Token giveaways on Discord (App\Giveaways\TokenGiveaways): weekly row, open, count, draw, deliver, announce.
Artisan::command('giveaways:run', function () {
    $done = \App\Giveaways\TokenGiveaways::run();
    $this->info($done ? implode(' | ', $done) : 'Nothing to do.');
})->purpose('Run the Free Token giveaways on Discord');

// The Weekly Update gift (App\Support\WeeklyGifts): one batch of active accounts a run. --dry-run
// counts who would get it and writes nothing (a draft counts as if it were published now).
Artisan::command('weekly:gifts {--dry-run : Count who would get the gift; nothing is written} {--update= : The weekly update id}', function () {
    $id = $this->option('update');
    if ($id !== null && !preg_match('/^[1-9]\d{0,9}$/', (string) $id)) {
        $this->error('--update takes the id of a weekly update.');

        return 1;
    }
    if ($this->option('dry-run')) {
        $u = $id !== null ? \App\Models\WeeklyUpdate::find((int) $id)
            : (\App\Models\WeeklyUpdate::where('gift_state', 'running')->orderBy('id')->first()
                ?? \App\Models\WeeklyUpdate::whereNull('published_at')->orderByDesc('id')->first());
        if ($u === null) {
            $this->error('No such weekly update.');

            return 1;
        }
        $p = \App\Support\WeeklyGifts::preview($u);
        $this->info('Dry run, nothing written. Weekly Update #' . $u->number . ': ' . number_format($p['accounts']) . ' account(s) would get '
            . number_format($p['each']) . ' Tokens each, ' . number_format($p['tokens']) . ' Tokens in all; ' . number_format($p['given']) . ' got it already.');

        return 0;
    }
    $done = \App\Support\WeeklyGifts::run($id !== null ? (int) $id : null);
    $this->info($done ? implode(' | ', $done) : 'Nothing to do.');

    return 0;
})->purpose('Give the Weekly Update gift to active players (--dry-run only counts)');


// Season check (App\Game\Seasons\Audit): ended seasons are frozen and checked; after the check
// their rewards go out by mail. One job per kind of season.
Artisan::command('clan:season', function () {
    $done = \App\Game\Seasons\Audit::run('clan');
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Check finished clan seasons and send their rewards');

// Default event calendar (config/events.php) for a fresh install, the starter Store packages
// (StorePackageSeeder) and the packages the game's Ninja Sage screens sell (App\Support\StorePackages);
// existing rows stay as edited.
Artisan::command('events:seed', function () {
    $this->info(\App\Game\Events\EventSeeder::seed() . ' event(s) added to the calendar.');
    $this->call('db:seed', ['--class' => \Database\Seeders\StorePackageSeeder::class, '--force' => true]);
    $this->info(\App\Support\StorePackages::sync() . ' store package(s) added.');
})->purpose('Add the default events to the game event calendar and the game\'s packages to the Store');

// Every event and season as a run: scheduled > active > closing > ended > rewarded, each change
// logged (EventRuns); late season rewards become a dead letter on System status.
Artisan::command('events:tick', function () {
    $done = \App\Game\Events\EventRuns::tick();
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Bring the event and season runs up to date');

// Website news for events that just started (once per occurrence; see EventAnnouncer).
Artisan::command('events:announce', function () {
    $posted = \App\Game\Events\EventAnnouncer::run();
    $this->info(count($posted) . ' event post(s) published.' . ($posted ? ' ' . implode(' | ', $posted) : ''));
})->purpose('Publish news posts for events that started');

// Arena wins on the website activity feed.
Artisan::command('activity:pvp', function () {
    $this->info(\App\Support\ActivityFeed::importPvpWins() . ' Arena win(s) posted.');
})->purpose('Post new Arena wins to the activity feed');

Artisan::command('pve:season', function () {
    $done = \App\Game\Seasons\Audit::run('pve');
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Check finished Cooperative Hunting seasons and send their rewards');

// Giveaway Center: draw the raffles of finished weeks and mail the prizes (each raffle once).
Artisan::command('giveaway:draw', function () {
    $this->info(\App\Game\Ui\Panels\Giveaway::draw() . ' giveaway(s) drawn.');
})->purpose('Draw finished giveaways and mail the prizes');

Artisan::command('pvp:season', function () {
    $done = \App\Game\Seasons\Audit::run('pvp');
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Check finished Arena seasons and send their rewards');

// Accounts nobody used for genjutsu.accounts.inactive_days: a warning e-mail, then removal.
Artisan::command('accounts:inactive', function () {
    $done = \App\Support\AccountSecurity::inactive();
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Warn and remove accounts nobody used for months');

// News posts to the Discord news channel (App\Social\Social).
Artisan::command('social:run', function () {
    $done = \App\Social\Social::run();
    $this->info($done ? implode(' | ', $done) : 'Nothing to share.');
})->purpose('Share new news posts on Discord');

// Discord: the emblem role follows linked players' emblems; the slash commands of the server.
Artisan::command('discord:roles', function () {
    $done = \App\Social\DiscordLinks::syncRoles();
    $this->info($done ? implode(' | ', $done) : 'Nothing to change.');
})->purpose('Give and take the Discord emblem role');
Artisan::command('discord:commands', function () {
    if (!\App\Social\Discord::botReady()) {
        $this->error('Set the Discord application ID, bot token and server ID first (Site Settings, Community).');

        return 1;
    }
    $this->info(\App\Social\Discord::registerCommands() . ' slash command(s) set up on the server.');
})->purpose('Set up the Discord slash commands');

// News e-mails (App\Mailing\Newsletter): makes the mailings that are due and sends the next batch.
Artisan::command('newsletter:run', function () {
    $done = \App\Mailing\Newsletter::run();
    $this->info($done ? implode(' | ', $done) : 'Nothing to send.');
})->purpose('Send news e-mails to the players who asked for them');

// Anti-cheat (App\Support\AntiCheat): play patterns of the last day, timed bans that ran out.
Artisan::command('anticheat:scan', function () {
    $done = \App\Support\AntiCheat::scan();
    // impossible states (App\Support\CheatAudit) once a day, as staff flags
    if (now()->hour === 4) {
        $done[] = \App\Support\CheatAudit::flag() . ' audit finding(s) flagged';
    }
    $this->info(count($done) . ' change(s).' . ($done ? ' ' . implode(' | ', $done) : ''));
})->purpose('Flag bot-like play and end timed bans that ran out');

// Every impossible state of every account (App\Support\CheatAudit), strongest first.
Artisan::command('anticheat:audit {--days=7 : how far back battles and missions are read} {--json}', function () {
    $rows = \App\Support\CheatAudit::run((int) $this->option('days'));
    if ($this->option('json')) {
        $this->line(json_encode($rows, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE));

        return;
    }
    if (!$rows) {
        $this->info('Nothing impossible found.');

        return;
    }
    $this->table(['Weight', 'Ninja', 'Account', 'Kind', 'Detail'], array_map(fn ($r) => [$r['weight'], $r['name'] . ' #' . $r['character'], $r['user'], $r['kind'], $r['detail']], $rows));
})->purpose('List impossible states (gear, levels, attributes, repeats, battle checks, token and gold gaps)');

// Payment providers: card gateways' providers and minimums, NOWPayments' status, coins and logos.
// The checkout and Payments → Payment health read what this keeps.
Artisan::command('payments:health', function () {
    foreach (\App\Payments\PaymentUpkeep::health() as $line) {
        $this->info($line);
    }
})->purpose('Check the payment providers and refresh their lists');

// Crew war: the castles after Phase 1, the season's rewards when its results begin (both once).
Artisan::command('crew:tick', function () {
    $phase = \App\Game\Crew\CrewSeason::phase();
    $castles = $phase >= 2 && \App\Game\Crew\Castles::assign();
    $paid = \App\Game\Crew\SeasonEnd::finalize();
    $this->info(($castles ? 'Castles given out. ' : '') . ($paid ? 'Season rewards sent. ' : '') . 'Phase ' . $phase . '.');
})->purpose('Give out crew castles and pay crew seasons');

// Market items nobody bought in time go back to their sellers by mail.
Artisan::command('market:expire', function () {
    $this->info(\App\Game\Ui\Panels\Market::expire(500) . ' unsold Market item(s) sent back.');
})->purpose('Send unsold Market items back to their sellers');

// Late crypto notifications, unpaid card orders, old health rows.
Artisan::command('payments:sweep', function () {
    $r = \App\Payments\PaymentUpkeep::sweep();
    $this->info("{$r['synced']} crypto order(s) updated, {$r['expired']} card order(s) expired, {$r['pruned']} old check(s) removed.");
})->purpose('Tidy payment orders and health records');

// ---- Automation: every job above runs through App\Automation\Automation (logged, retried three
// times, then a dead letter; one run at a time; paused by the kill switch). The watchdog runs every
// minute: it is the scheduler's heartbeat, reruns late jobs and asks the game services if they are up.
// Admin panel: System status.
Artisan::command('auto:run {module} {--manual}', function (string $module) {
    $this->info(\App\Automation\Automation::run($module, (bool) $this->option('manual')));
})->purpose('Run one automation job now (as the scheduler does)');

Artisan::command('auto:watchdog', function () {
    foreach (\App\Automation\Watchdog::run() as $line) {
        $this->info($line);
    }
})->purpose('Check the automation jobs and the game services');

foreach (\App\Automation\Modules::list() as $m) {
    Schedule::command('auto:run ' . $m['key'])->cron($m['cron'])->runInBackground();
}
