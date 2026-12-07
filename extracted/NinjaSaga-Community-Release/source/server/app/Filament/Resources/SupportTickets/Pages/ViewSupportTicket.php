<?php

namespace App\Filament\Resources\SupportTickets\Pages;

use App\Filament\Resources\SupportTickets\SupportTicketResource;
use App\Models\SupportTicket;
use App\Support\SupportDesk;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ViewRecord;
use Filament\Support\Icons\Heroicon;

/** One ticket: the conversation, player details and the reply box. */
class ViewSupportTicket extends ViewRecord
{
    protected static string $resource = SupportTicketResource::class;

    protected string $view = 'filament.support-ticket';

    public function getTitle(): string
    {
        return '#' . $this->record->id . ' · ' . $this->record->subject;
    }

    /** @return array<string, mixed> */
    protected function getViewData(): array
    {
        /** @var SupportTicket $t */
        $t = $this->record->load(['messages.author:id,username,role', 'user']);
        $user = $t->user;

        return [
            'ticket' => $t,
            'player' => $user,
            'characters' => $user ? $user->characters()->orderBy('id')->get(['id', 'name', 'level']) : collect(),
            'orders' => $user ? \App\Models\PaymentOrder::where('user_id', $user->id)->latest()->limit(5)->get() : collect(),
        ];
    }

    protected function getHeaderActions(): array
    {
        return [
            Action::make('reply')
                ->label('Reply')
                ->icon(Heroicon::OutlinedPaperAirplane)
                ->visible(fn () => !$this->record->isClosed())
                ->form([
                    Forms\Components\Textarea::make('body')->label('Your answer (the player gets an e-mail)')->required()->rows(7)->maxLength(5000),
                    Forms\Components\Toggle::make('close')->label('Close the ticket after this reply'),
                ])
                ->action(function (array $data): void {
                    SupportDesk::staffReply($this->record, auth()->user(), trim($data['body']), (bool) $data['close']);
                    Notification::make()->title('Reply sent')->success()->send();
                    $this->record->refresh();
                }),
            Action::make('close')
                ->label('Close')
                ->icon(Heroicon::OutlinedCheckCircle)
                ->color('gray')
                ->requiresConfirmation()
                ->visible(fn () => !$this->record->isClosed())
                ->action(function (): void {
                    SupportDesk::close($this->record);
                    Notification::make()->title('Ticket closed')->success()->send();
                }),
            Action::make('reopen')
                ->label('Reopen')
                ->icon(Heroicon::OutlinedArrowPath)
                ->color('warning')
                ->visible(fn () => $this->record->isClosed())
                ->action(function (): void {
                    SupportDesk::reopen($this->record);
                    Notification::make()->title('Ticket reopened')->success()->send();
                }),
        ];
    }
}
