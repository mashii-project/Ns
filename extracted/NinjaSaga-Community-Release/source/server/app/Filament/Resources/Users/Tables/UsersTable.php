<?php

namespace App\Filament\Resources\Users\Tables;

use App\Filament\Resources\Users\UserResource;
use App\Models\User;
use App\Support\AntiCheat;
use App\Support\FreeTokens;
use Filament\Actions\Action;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;

class UsersTable
{
    /** Staff may only ban accounts below their own role, and never themselves. */
    private static function canModerate(User $record): bool
    {
        $me = auth()->user();

        return $me !== null
            && $me->hasRoleAtLeast(User::ROLE_MODERATOR)
            && !$me->is($record)
            && $record->roleLevel() < $me->roleLevel();
    }

    private static function stepName(int $level): string
    {
        return match ($level) { 1 => '24 hours', 2 => '7 days', default => 'permanent' };
    }

    /** Tells the chat server about every character of the account (mute, unmute, ban). */
    private static function refreshChat(User $user): void
    {
        foreach (\App\Models\Character::where('user_id', $user->id)->pluck('id') as $id) {
            \App\Game\Chat\Chat::notifyServer('refresh', ['characterId' => (int) $id]);
        }
    }

    public static function configure(Table $table): Table
    {
        return $table
            // other accounts created from the same IP (alt / spam account clusters)
            ->modifyQueryUsing(fn (Builder $query) => $query->select('users.*')->addSelect(['same_network' => DB::table('users as same')->selectRaw('count(*)')
                ->whereColumn('same.registration_ip', 'users.registration_ip')->whereColumn('same.id', '!=', 'users.id')]))
            ->columns([
                TextColumn::make('username')
                    ->searchable()
                    ->description(fn (User $r): ?string => $r->isBanned() ? 'Banned' . (filled($r->ban_reason) ? ': ' . $r->ban_reason : '')
                        : ($r->isChatMuted() ? 'Chat muted until ' . $r->chat_muted_until->format('Y-m-d H:i') : null)),
                TextColumn::make('name')
                    ->searchable()
                    ->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('email')
                    ->label('Email address')
                    ->searchable(),
                TextColumn::make('role')
                    ->badge()
                    ->color(fn (string $state): string => match ($state) {
                        User::ROLE_SUPERADMIN => 'danger',
                        User::ROLE_ADMIN => 'warning',
                        User::ROLE_MODERATOR, User::ROLE_SUPPORT => 'info',
                        default => 'gray',
                    })
                    ->sortable(),
                // account_type 1 is a free account, 2 the Emblem (User::TYPE_*), which can also have ended
                TextColumn::make('account_type')
                    ->label('Membership')
                    ->formatStateUsing(fn ($state, \App\Models\User $record): string => $record->onEmblemTrial()
                        ? 'Free trial' : ($record->isPremium() ? 'Ninja Emblem' : 'Free'))
                    ->badge()
                    ->color(fn ($state, \App\Models\User $record): string => $record->onEmblemTrial()
                        ? 'warning' : ($record->isPremium() ? 'success' : 'gray'))
                    ->sortable(),
                TextColumn::make('tokens')
                    ->numeric()
                    ->sortable(),
                TextColumn::make('banned_at')
                    ->label('Banned')
                    ->dateTime('d M Y H:i')
                    ->placeholder('-')
                    ->color('danger')
                    ->sortable(),
                TextColumn::make('email_verified_at')
                    ->label('Verified')
                    ->dateTime()
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('same_network')
                    ->label('Same network')
                    ->tooltip('Other accounts created from the same IP. Search the sign-up IP to see them.')
                    ->badge()
                    ->color(fn ($state): string => (int) $state >= 2 ? 'danger' : ((int) $state === 1 ? 'warning' : 'gray'))
                    ->formatStateUsing(fn ($state): string => (int) $state > 0 ? '+' . (int) $state : '-')
                    ->sortable(),
                TextColumn::make('registration_ip')
                    ->label('Sign-up IP')
                    ->searchable()
                    ->copyable()
                    ->placeholder('-')
                    ->toggleable(isToggledHiddenByDefault: true),
                TextColumn::make('created_at')
                    ->label('Registered')
                    ->dateTime()
                    ->sortable()
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->defaultSort('created_at', 'desc')
            ->filters([
                TernaryFilter::make('banned')
                    ->label('Banned')
                    ->queries(
                        true: fn (Builder $query) => $query->whereNotNull('banned_at'),
                        false: fn (Builder $query) => $query->whereNull('banned_at'),
                    ),
                TernaryFilter::make('verified')
                    ->label('E-mail verified')
                    ->queries(
                        true: fn (Builder $query) => $query->whereNotNull('email_verified_at'),
                        false: fn (Builder $query) => $query->whereNull('email_verified_at'),
                    ),
                SelectFilter::make('role')
                    ->options(array_combine(User::ROLES, array_map('ucfirst', User::ROLES))),
                TernaryFilter::make('shared_network')
                    ->label('Shares sign-up IP')
                    ->queries(
                        true: fn (Builder $query) => $query->whereNotNull('users.registration_ip')->whereExists(fn ($q) => $q->from('users as same')
                            ->whereColumn('same.registration_ip', 'users.registration_ip')->whereColumn('same.id', '!=', 'users.id')),
                        false: fn (Builder $query) => $query->whereNotExists(fn ($q) => $q->from('users as same')
                            ->whereColumn('same.registration_ip', 'users.registration_ip')->whereColumn('same.id', '!=', 'users.id')),
                    ),
            ])
            ->recordActions([
                Action::make('ban')
                    ->label('Ban')
                    ->icon(Heroicon::OutlinedNoSymbol)
                    ->color('danger')
                    ->requiresConfirmation()
                    ->modalHeading(fn (User $r): string => 'Ban ' . $r->username . '?')
                    ->modalDescription('The account is signed out of the game and the website. The player sees the reason and the end, and can appeal.')
                    ->form([
                        Select::make('length')->label('Length')->required()->default('step')
                            ->options(fn (User $record) => ['step' => 'Next step (' . self::stepName(AntiCheat::nextLevel($record)) . ')',
                                '1' => '24 hours', '2' => '7 days', '3' => 'Permanent']),
                        Textarea::make('reason')->label('Reason (shown to the player)')->maxLength(255)->rows(2),
                    ])
                    ->visible(fn (User $r): bool => !$r->isBanned() && self::canModerate($r))
                    ->action(function (User $record, array $data): void {
                        $level = $data['length'] === 'step' ? null : (int) $data['length'];
                        $ban = AntiCheat::ban($record, $level, (string) ($data['reason'] ?? ''), false, [], auth()->id());
                        self::refreshChat($record);
                        Notification::make()->title($record->username . ' is banned: ' . $ban->length())->success()->send();
                    }),
                Action::make('unban')
                    ->label('Unban')
                    ->icon(Heroicon::OutlinedCheckBadge)
                    ->color('success')
                    ->requiresConfirmation()
                    ->visible(fn (User $r): bool => $r->isBanned() && self::canModerate($r))
                    ->action(function (User $record): void {
                        $ban = AntiCheat::currentBan($record);
                        $ban ? AntiCheat::lift($ban, auth()->id(), 'Unbanned by staff') : $record->unban();
                        Notification::make()->title($record->username . ' is unbanned')->success()->send();
                    }),
                // Free Tokens with any lifetime; the same staff who may change the account's tokens.
                Action::make('giveTokens')
                    ->label('Give Tokens')
                    ->icon(Heroicon::OutlinedGift)
                    ->color('success')
                    ->modalHeading(fn (User $r): string => 'Give Tokens to ' . $r->username)
                    ->modalDescription(fn (User $r): string => $r->username . ' has ' . number_format((int) $r->tokens) . ' Tokens. Given Tokens are normal Tokens: they never end and work everywhere in the game.')
                    ->form([
                        TextInput::make('amount')->label('Amount')->required()->numeric()->integer()->minValue(1)->maxValue(1000000),
                        TextInput::make('reason')->label('Reason (shown to the player in the mail)')->maxLength(120)
                            ->placeholder('e.g. Bug report reward'),
                        Textarea::make('note')->label('Note (staff only)')->maxLength(200)->rows(2),
                        Toggle::make('mail')->label('Tell the player by game mail')->default(true),
                    ])
                    ->visible(fn (User $r): bool => UserResource::canEdit($r))
                    ->action(function (User $record, array $data): void {
                        $amount = (int) $data['amount'];
                        $reason = trim((string) ($data['reason'] ?? ''));
                        $note = trim((string) ($data['note'] ?? ''));
                        \App\Game\Support\Wallet::addTokens((int) $record->id, $amount,
                            mb_substr('admin.gift:' . auth()->id() . ($reason !== '' ? ' ' . $reason : '') . ($note !== '' ? ' | ' . $note : ''), 0, 255));
                        $mailed = !empty($data['mail']) && FreeTokens::mail((int) $record->id, 'You got ' . number_format($amount) . ' Tokens',
                            number_format($amount) . ' Tokens are on your account' . ($reason !== '' ? ': ' . $reason : '') . '. They never expire. Have fun, ninja!');
                        Notification::make()->title(number_format($amount) . ' Tokens given to ' . $record->username)
                            ->body(!empty($data['mail']) && !$mailed ? 'No mail: the account has no ninja yet.' : null)
                            ->success()->send();
                    }),
                // Accounts seen on the same browser or IP (user_traces): possible second accounts.
                Action::make('linked')
                    ->label('Linked accounts')
                    ->icon(Heroicon::OutlinedLink)
                    ->color('gray')
                    ->modalHeading(fn (User $r): string => 'Accounts linked to ' . $r->username)
                    ->modalContent(fn (User $record) => view('filament.linked-accounts', [
                        'links' => AntiCheat::linkedAccounts($record->id),
                        'users' => User::whereIn('id', array_keys(AntiCheat::linkedAccounts($record->id)))->get()->keyBy('id'),
                    ]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
                // In-game chat: muted players can read but not write (applies at once in pvp-server).
                Action::make('chatMute')
                    ->label('Mute chat')
                    ->icon(Heroicon::OutlinedSpeakerXMark)
                    ->color('warning')
                    ->form([
                        Select::make('hours')->label('For')->required()->default(24)->options([
                            1 => '1 hour', 6 => '6 hours', 24 => '1 day', 72 => '3 days', 168 => '7 days', 720 => '30 days', 87600 => 'Permanently',
                        ]),
                        Textarea::make('reason')->label('Reason')->maxLength(255)->rows(2),
                    ])
                    ->visible(fn (User $r): bool => !$r->isChatMuted() && self::canModerate($r))
                    ->action(function (User $record, array $data): void {
                        $record->forceFill(['chat_muted_until' => now()->addHours((int) $data['hours']), 'chat_mute_reason' => $data['reason'] ?? null])->save();
                        self::refreshChat($record);
                        Notification::make()->title($record->username . ' is muted in the chat')->success()->send();
                    }),
                Action::make('chatUnmute')
                    ->label('Unmute chat')
                    ->icon(Heroicon::OutlinedSpeakerWave)
                    ->color('success')
                    ->visible(fn (User $r): bool => $r->isChatMuted() && self::canModerate($r))
                    ->action(function (User $record): void {
                        $record->forceFill(['chat_muted_until' => null, 'chat_mute_reason' => null])->save();
                        self::refreshChat($record);
                        Notification::make()->title($record->username . ' can chat again')->success()->send();
                    }),
                EditAction::make(),
            ])
            ->toolbarActions([
                BulkActionGroup::make([
                    DeleteBulkAction::make(),
                ]),
            ]);
    }
}
