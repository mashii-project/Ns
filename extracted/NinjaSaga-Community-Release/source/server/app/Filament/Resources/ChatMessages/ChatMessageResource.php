<?php

namespace App\Filament\Resources\ChatMessages;

use App\Filament\Concerns\StaffResource;
use App\Game\Chat\Chat;
use App\Models\Character;
use App\Models\ChatMessage;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

/**
 * The in-game chat log (Global, Clan, private messages): staff read it, remove messages
 * (taken off every open chat at once) and mute the sender's account.
 */
class ChatMessageResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ChatMessage::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedChatBubbleLeftRight;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Chat log';

    protected static ?string $modelLabel = 'chat message';

    protected static ?int $navigationSort = 4;

    // Moderators read and clean the chat; nobody creates or edits messages here.
    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    protected static function editRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->poll('15s')
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('Time (SGT)')->dateTime('d M H:i:s')->sortable(),
                Tables\Columns\TextColumn::make('channel')->badge()
                    ->color(fn (string $state): string => match ($state) { 'global' => 'info', 'clan' => 'success', default => 'warning' })
                    ->formatStateUsing(fn (string $state, ChatMessage $r): string => $state === 'pm' ? 'PM → ' . ($r->recipient?->name ?? '#' . $r->to_character_id)
                        : ($state === 'clan' ? 'Clan #' . $r->clan_id : 'Global')),
                Tables\Columns\TextColumn::make('sender.name')->label('From')
                    ->description(fn (ChatMessage $r): string => 'ID ' . $r->from_character_id . ' · Lv.' . ($r->sender?->level ?? '?'))
                    ->searchable(query: fn (Builder $q, string $s) => $q->whereIn('from_character_id', Character::where('name', 'like', "%$s%")->pluck('id'))),
                Tables\Columns\TextColumn::make('text')->wrap()->searchable()
                    ->color(fn (ChatMessage $r): ?string => $r->deleted_at ? 'gray' : null)
                    ->description(fn (ChatMessage $r): ?string => $r->deleted_at ? 'Removed ' . $r->deleted_at->format('d M H:i') : null),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('channel')->options(['global' => 'Global', 'clan' => 'Clan', 'pm' => 'Private']),
                Tables\Filters\TernaryFilter::make('removed')->label('Removed')
                    ->queries(true: fn (Builder $query) => $query->whereNotNull('deleted_at'), false: fn (Builder $query) => $query->whereNull('deleted_at')),
            ])
            ->recordActions([
                Action::make('remove')
                    ->label('Remove')
                    ->icon(Heroicon::OutlinedTrash)
                    ->color('danger')
                    ->requiresConfirmation()
                    ->visible(fn (ChatMessage $r): bool => $r->deleted_at === null)
                    ->action(function (ChatMessage $record): void {
                        Chat::delete((int) $record->id, auth()->id());
                        Chat::notifyServer('delete', ['id' => (int) $record->id]);
                        Notification::make()->title('Message removed')->success()->send();
                    }),
                Action::make('mute')
                    ->label('Mute sender')
                    ->icon(Heroicon::OutlinedSpeakerXMark)
                    ->color('warning')
                    ->visible(fn (ChatMessage $r): bool => self::mutable($r))
                    ->schema([
                        Forms\Components\Select::make('hours')->label('For')->required()->default(24)->options([
                            1 => '1 hour', 6 => '6 hours', 24 => '1 day', 72 => '3 days', 168 => '7 days', 720 => '30 days', 87600 => 'Permanently',
                        ]),
                        Forms\Components\Textarea::make('reason')->label('Reason')->maxLength(255)->rows(2),
                    ])
                    ->action(function (ChatMessage $record, array $data): void {
                        $user = $record->sender?->user;
                        if (!$user) {
                            return;
                        }
                        $user->forceFill(['chat_muted_until' => now()->addHours((int) $data['hours']), 'chat_mute_reason' => $data['reason'] ?? null])->save();
                        foreach (Character::where('user_id', $user->id)->pluck('id') as $id) {
                            Chat::notifyServer('refresh', ['characterId' => (int) $id]);
                        }
                        Notification::make()->title($record->sender->name . ' is muted in the chat')->success()->send();
                    }),
            ]);
    }

    /** Staff can mute players below their own role (not themselves). */
    private static function mutable(ChatMessage $r): bool
    {
        $me = auth()->user();
        $user = $r->sender?->user;

        return $me && $user && !$me->is($user) && !$user->isChatMuted() && $user->roleLevel() < $me->roleLevel();
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListChatMessages::route('/'),
        ];
    }
}
