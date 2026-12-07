<?php

namespace App\Filament\Pages;

use App\Automation\Automation;
use App\Automation\Modules;
use App\Automation\Watchdog;
use App\Models\AutomationDeadLetter;
use App\Models\AutomationRun;
use App\Models\PaymentHealth;
use App\Models\User;
use App\Payments\CardGateway;
use App\Payments\NowPayments;
use App\Support\Settings;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\DB;

/**
 * Every corner of the server at a glance, refreshed every 10 seconds: the jobs that run by
 * themselves (green, yellow, red; last and next run, errors, time), the services the game needs,
 * and the dead letters staff must look at. Staff can run a job now; super-admins can pause
 * all jobs (kill switch) or one.
 */
class SystemStatus extends Page
{
    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedCpuChip;

    protected static ?string $navigationLabel = 'System status';

    protected static string|\UnitEnum|null $navigationGroup = 'Settings';

    protected static ?int $navigationSort = -20;

    protected static ?string $title = 'System status';

    protected static ?string $slug = 'system-status';

    protected string $view = 'filament.pages.system-status';

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_ADMIN) ?? false;
    }

    public static function getNavigationBadge(): ?string
    {
        $bad = AutomationDeadLetter::open()->count();

        return $bad ? (string) $bad : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'danger';
    }

    private static function superadmin(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false;
    }

    protected function getHeaderActions(): array
    {
        $paused = (bool) config('automation.paused');

        return [
            Action::make('watchdog')->label('Check everything now')->icon(Heroicon::OutlinedArrowPath)->color('gray')
                ->action(function (): void {
                    Automation::run('watchdog', true);
                    Notification::make()->title('Checked')->success()->send();
                }),
            Action::make('killSwitch')
                ->label($paused ? 'Resume all jobs' : 'Pause all jobs')
                ->icon($paused ? Heroicon::OutlinedPlay : Heroicon::OutlinedPause)
                ->color($paused ? 'success' : 'danger')
                ->visible(fn () => self::superadmin())
                ->requiresConfirmation()
                ->modalDescription($paused
                    ? 'Every job runs again on its schedule.'
                    : 'No job runs until you resume: no event news, season rewards, giveaway draws or payment checks. The watchdog still reports.')
                ->action(function () use ($paused): void {
                    Settings::save(['automation.paused' => !$paused], auth()->id());
                    Settings::applyToConfig();
                    Notification::make()->title($paused ? 'All jobs resumed' : 'All jobs paused')->success()->send();
                }),
        ];
    }

    public function runJob(string $key): void
    {
        abort_unless(Modules::get($key) !== null, 404);
        $result = Automation::run($key, true);
        Notification::make()->title(Modules::get($key)['label'])->body($result)
            ->{str_starts_with($result, 'ok') ? 'success' : 'danger'}()->send();
    }

    public function togglePause(string $key): void
    {
        abort_unless(self::superadmin() && Modules::get($key) !== null && $key !== 'watchdog', 403);
        $list = (array) config('automation.paused_modules', []);
        $list = in_array($key, $list, true) ? array_values(array_diff($list, [$key])) : array_merge($list, [$key]);
        Settings::save(['automation.paused_modules' => $list], auth()->id());
        config(['automation.paused_modules' => $list]);   // an empty list removes the setting: set it here too
        Notification::make()->title(Modules::get($key)['label'] . (in_array($key, $list, true) ? ' paused' : ' resumed'))->success()->send();
    }

    public function retryLetter(int $id): void
    {
        $letter = AutomationDeadLetter::open()->findOrFail($id);
        if (str_starts_with($letter->module, 'social:')) {
            $platform = substr($letter->module, 7);
            $n = \App\Social\Social::retry(null, $platform);
            $letter->update(['resolution' => 'retried', 'resolved_by' => auth()->id(), 'resolved_at' => now()]);
            Notification::make()->title($n ? "$n share(s) will be tried again within a minute" : 'Nothing to share again: the next share tries again by itself')->success()->send();

            return;
        }
        if ($letter->module === 'service:mail') {
            $result = Watchdog::checkMail();
            Notification::make()->title($result)->{$result === 'mail up' ? 'success' : 'warning'}()->send();

            return;
        }
        if ($letter->module === 'service:backup') {   // made by the server's timer: here it can only be checked again
            $result = Watchdog::checkBackup();
            Notification::make()->title($result)->{$result === 'backup ok' ? 'success' : 'warning'}()->send();

            return;
        }
        if (str_starts_with($letter->module, 'service:')) {
            $key = substr($letter->module, 8);
            $url = (string) (config('automation.services.' . $key . '.url') ?? '');
            $result = $url !== '' ? Watchdog::checkService($key, $url) : 'unknown service';
            Notification::make()->title($result)->{str_contains($result, ' up') ? 'success' : 'warning'}()->send();

            return;
        }
        $result = Automation::run($letter->module, true);
        if (str_starts_with($result, 'ok')) {
            $letter->update(['resolution' => 'retried', 'resolved_by' => auth()->id(), 'resolved_at' => now()]);
        }
        Notification::make()->title($result)->{str_starts_with($result, 'ok') ? 'success' : 'danger'}()->send();
    }

    public function dismissLetter(int $id): void
    {
        AutomationDeadLetter::open()->findOrFail($id)->update(['resolution' => 'dismissed', 'resolved_by' => auth()->id(), 'resolved_at' => now()]);
        Notification::make()->title('Dismissed')->success()->send();
    }

    protected function getViewData(): array
    {
        $jobs = array_map(fn (array $m) => $m + ['s' => Automation::status($m['key']), 'paused' => Automation::paused($m['key'])], Modules::list());
        $beat = AutomationRun::where('module', 'watchdog')->where('status', 'ok')->latest('id')->value('started_at');

        $services = [];
        $services[] = ['name' => 'Scheduler', 'ok' => $beat !== null && $beat->gt(now()->subMinutes(3)),
            'text' => $beat ? 'Last heartbeat ' . $beat->diffForHumans() : 'No heartbeat yet: is "php artisan schedule:work" running?'];
        $db = Watchdog::database();
        $services[] = ['name' => 'Databases', 'ok' => $db['ok'], 'text' => $db['ok'] ? "Website and game answer ({$db['ms']} ms)" : (string) $db['error']];
        $backup = Watchdog::backup();
        $fresh = $backup !== null && $backup['ok'] && $backup['at']?->gt(now()->subHours(max(1, (int) config('automation.backup.max_hours', 8))));
        $services[] = ['name' => 'Backups', 'ok' => $backup === null ? null : $fresh,
            'text' => match (true) {
                $backup === null => 'Not set up on this server (deploy/genjutsu-backup)',
                !$backup['ok'] => 'Last backup failed: ' . $backup['error'],
                default => 'Last backup ' . ($backup['at']?->diffForHumans() ?? 'at an unknown time') . ' (' . round($backup['bytes'] / 1048576, 1)
                    . ' MB, ' . $backup['kept'] . ' kept on the server, every 6 hours)',
            }];
        $pending = (int) DB::table('jobs')->count();
        $failed = (int) DB::table('failed_jobs')->count();
        $services[] = ['name' => 'Queue', 'ok' => $failed === 0 && $pending < 500, 'text' => "$pending waiting, $failed failed"];
        $mail = (string) config('mail.default');
        $providers = \App\Mailing\Providers::configured();
        if ($providers !== []) {
            $ready = \App\Mailing\Providers::chain(false);
            $sent = (int) DB::table('mail_provider_days')->where('day', now()->toDateString())->sum('sent');
            $services[] = ['name' => 'E-mail', 'ok' => $ready !== [], 'text' => count($ready) . ' of ' . count($providers) . ' providers can send · ' . $sent . ' sent today'];
        } else {
            $services[] = ['name' => 'E-mail', 'ok' => in_array($mail, ['smtp', 'ses', 'postmark', 'resend', 'mailgun'], true) && filled(config('mail.mailers.smtp.host')),
                'text' => $mail === 'smtp' && filled(config('mail.mailers.smtp.host')) ? 'SMTP ' . config('mail.mailers.smtp.host') : 'Not set up: Site Settings, Email'];
        }
        foreach ((array) config('automation.services') as $key => $svc) {
            $s = Watchdog::service((string) $key);
            $info = $s['info'] ?? [];
            $extra = isset($info['online']) ? " · {$info['online']} online, " . ($info['matches'] ?? 0) . ' matches' . (isset($info['chat']) ? ", {$info['chat']} in chat" : '') : '';
            $services[] = ['name' => $svc['label'], 'ok' => $s === null ? null : (bool) $s['ok'],
                'text' => $s === null ? 'Not checked yet' : ($s['ok'] ? 'Up' . $extra : 'Down: ' . $s['error']) . ' · checked ' . now()->createFromTimestamp($s['at'])->diffForHumans()];
        }
        foreach (array_merge(CardGateway::NAMES, ['nowpayments']) as $p) {
            $ready = $p === 'nowpayments' ? NowPayments::enabled() : CardGateway::get($p)->isReady();
            $h = PaymentHealth::summary($p);
            $services[] = ['name' => $p === 'nowpayments' ? 'NOWPayments' : CardGateway::get($p)->label(),
                'ok' => !$ready ? null : ($h['state'] === 'ok' ? true : ($h['state'] === 'down' ? false : null)),
                'text' => !$ready ? 'Not set up' : match ($h['state']) { 'ok' => 'Working', 'problems' => 'Problems', 'down' => 'Down', default => 'No checks yet' }
                    . ($h['calls'] ? " · {$h['rate']}% of {$h['calls']} calls worked" : '')];
        }
        $services[] = ['name' => 'Discord bot', 'ok' => \App\Social\Discord::linkReady() ? true : null,
            'text' => \App\Social\Discord::linkReady() ? \App\Models\DiscordLink::count() . ' linked accounts' : 'Not set up: Site Settings, Community'];
        foreach (\App\Models\SocialShare::PLATFORMS as $p => $label) {
            $s = \App\Social\Social::summary($p);
            $services[] = ['name' => $label, 'ok' => $s['ok'], 'text' => $s['text']];
        }
        $free = @disk_free_space(base_path());
        $total = @disk_total_space(base_path());
        $services[] = ['name' => 'Disk', 'ok' => $free === false || $total === false ? null : $free / max(1, $total) > 0.1,
            'text' => $free === false ? 'Unknown' : round($free / 1073741824, 1) . ' GB free of ' . round($total / 1073741824, 1) . ' GB'];

        return [
            'paused' => (bool) config('automation.paused'),
            'jobs' => $jobs,
            'services' => $services,
            'letters' => AutomationDeadLetter::open()->latest('updated_at')->limit(50)->get(),
            'labels' => collect(Modules::list())->mapWithKeys(fn ($m) => [$m['key'] => $m['label']])
                ->merge(collect((array) config('automation.services'))->mapWithKeys(fn ($s, $k) => ['service:' . $k => $s['label']]))
                ->merge(['service:mail' => 'E-mail providers', 'service:backup' => 'Backups', 'social:discord' => 'Discord sharing']),
            'super' => self::superadmin(),
        ];
    }
}
