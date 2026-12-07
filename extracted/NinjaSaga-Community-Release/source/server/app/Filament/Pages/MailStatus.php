<?php

namespace App\Filament\Pages;

use App\Mail\AccountActionMail;
use App\Mailing\MessageRejected;
use App\Mailing\Newsletter;
use App\Mailing\Providers;
use App\Models\AutomationDeadLetter;
use App\Models\NewsMailing;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Symfony\Component\Mime\Address;
use Symfony\Component\Mime\Email;

/**
 * Outgoing mail at a glance: each provider (state, today's numbers, last error; check its keys, send
 * a test through it alone, wake one that rests), the webhook addresses for bounce reports, and the
 * news e-mails (who gets them, what waits for the daily e-mail, each mailing with pause and resume).
 */
class MailStatus extends Page
{
    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedEnvelope;

    protected static ?string $navigationLabel = 'Mail';

    protected static string|\UnitEnum|null $navigationGroup = 'Settings';

    protected static ?int $navigationSort = -15;

    protected static ?string $title = 'Mail';

    protected static ?string $slug = 'mail';

    protected string $view = 'filament.pages.mail-status';

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_ADMIN) ?? false;
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('sendWaiting')
                ->label('Send waiting posts now')
                ->icon(Heroicon::OutlinedPaperAirplane)
                ->requiresConfirmation()
                ->modalDescription(fn () => Newsletter::waiting()->count() . ' post(s) wait for the daily e-mail. They go out now to ' . Newsletter::subscribers()->count() . ' player(s) instead.')
                ->action(function (): void {
                    $posts = Newsletter::waiting()->get();
                    if ($posts->isEmpty()) {
                        Notification::make()->title('No post is waiting')->warning()->send();

                        return;
                    }
                    $m = Newsletter::create('manual', $posts->all(), null, auth()->id());
                    Notification::make()->title('Mailing started')->body("{$m->recipients} player(s); it goes out within the next minutes.")->success()->send();
                }),
        ];
    }

    public function checkProvider(string $name): void
    {
        abort_unless(isset(Providers::NAMES[$name]), 404);
        if (!Providers::ready($name)) {
            Notification::make()->title(Providers::NAMES[$name] . ' is not set up')->body('Site Settings, Email.')->warning()->send();

            return;
        }
        try {
            $said = Providers::make($name)->check();
            Notification::make()->title(Providers::NAMES[$name] . ' answered')->body($said)->success()->send();
        } catch (\Throwable $e) {
            Notification::make()->title(Providers::NAMES[$name] . ' check failed')->body(mb_substr($e->getMessage(), 0, 300))->danger()->persistent()->send();
        }
    }

    /** A test e-mail to the staff member through this provider only. */
    public function testProvider(string $name): void
    {
        abort_unless(isset(Providers::NAMES[$name]), 404);
        $user = auth()->user();
        if (!Providers::ready($name)) {
            Notification::make()->title(Providers::NAMES[$name] . ' is not set up')->body('Site Settings, Email.')->warning()->send();

            return;
        }
        $mail = new AccountActionMail('Genjutsu test e-mail: ' . Providers::NAMES[$name], $user->username,
            'This test went out through ' . Providers::NAMES[$name] . '. If you can read it, this provider works.',
            'Open the website', url('/'), 'Sent ' . now()->format('j M Y, H:i') . ' (server time).');
        $email = (new Email())
            ->from(new Address((string) config('mail.from.address'), (string) config('mail.from.name')))
            ->to($user->email)
            ->subject($mail->subjectLine)
            ->html($mail->render())
            ->text($mail->intro);
        try {
            Providers::make($name)->send($email);
            Providers::sent($name);
            Notification::make()->title('Test sent to ' . $user->email)->body('Through ' . Providers::NAMES[$name] . '.')->success()->send();
        } catch (MessageRejected $e) {
            Providers::rejected($name, $e->getMessage());
            Notification::make()->title('Refused')->body(mb_substr($e->getMessage(), 0, 300))->danger()->persistent()->send();
        } catch (\Throwable $e) {
            Providers::failed($name, $e->getMessage());
            Notification::make()->title('Sending failed')->body(mb_substr($e->getMessage(), 0, 300))->danger()->persistent()->send();
        }
    }

    public function wakeProvider(string $name): void
    {
        abort_unless(isset(Providers::NAMES[$name]), 404);
        Providers::wake($name);
        Notification::make()->title(Providers::NAMES[$name] . ' will be tried again')->success()->send();
    }

    public function setMailing(int $id, string $status): void
    {
        $m = NewsMailing::findOrFail($id);
        $allowed = ['paused' => ['sending'], 'sending' => ['paused'], 'cancelled' => ['sending', 'paused']];
        abort_unless(in_array($m->status, $allowed[$status] ?? [], true), 403);
        $m->update(['status' => $status, 'retries' => 0] + ($status === 'cancelled' ? ['finished_at' => now()] : []));
        if ($status !== 'paused') {
            AutomationDeadLetter::open()->where('module', 'newsletter')->update(['resolution' => 'retried', 'resolved_by' => auth()->id(), 'resolved_at' => now()]);
        }
        Notification::make()->title(['paused' => 'Paused', 'sending' => 'Sending again', 'cancelled' => 'Cancelled'][$status])->success()->send();
    }

    protected function getViewData(): array
    {
        return [
            'providers' => array_map(fn (string $n) => Providers::summary($n), array_keys(Providers::NAMES)),
            'default' => (string) config('mail.default'),
            'webhooks' => array_map(fn (string $p) => ['label' => Providers::NAMES[$p], 'url' => Providers::webhookUrl($p)], Providers::WEBHOOKS),
            'on' => (bool) config('mailing.newsletter.enabled', true),
            'subscribers' => Newsletter::subscribers()->count(),
            'bounced' => User::whereNotNull('mail_bounced_at')->count(),
            'waiting' => Newsletter::waiting()->count(),
            'hour' => sprintf('%02d:00', (int) config('mailing.newsletter.hour', 18)),
            'mailings' => NewsMailing::latest('id')->limit(15)->get(),
        ];
    }
}
