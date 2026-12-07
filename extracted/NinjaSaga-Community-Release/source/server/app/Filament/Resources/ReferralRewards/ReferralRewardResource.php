<?php

namespace App\Filament\Resources\ReferralRewards;

use App\Filament\Concerns\StaffResource;
use App\Models\ReferralReward;
use App\Models\User;
use App\Support\Referrals;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Invite rewards (App\Support\Referrals): one row per invited player whose ninja reached the invite
 * level, with what the fair-play check found. Rows waiting for review are approved here (both
 * accounts paid, as the check pays) or rejected; nothing else changes a row.
 */
class ReferralRewardResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ReferralReward::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserPlus;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Invite rewards';

    protected static ?string $modelLabel = 'invite reward';

    protected static ?int $navigationSort = 6;

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function canDelete(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function getNavigationBadge(): ?string
    {
        $n = ReferralReward::where('state', ReferralReward::REVIEW)->count();

        return $n ? (string) $n : null;
    }

    public static function getNavigationBadgeTooltip(): ?string
    {
        return 'Waiting for review';
    }

    public static function table(Table $table): Table
    {
        $tz = config('genjutsu.game_timezone');
        $decides = fn (ReferralReward $r) => $r->state === ReferralReward::REVIEW && self::staffCan(self::editRole());

        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->with(['invitee:id,username', 'inviter:id,username', 'decider:id,username']))
            ->columns([
                Tables\Columns\TextColumn::make('reached_at')->label('Reached')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('invitee.username')->label('Invited player')->weight('bold')->searchable(),
                Tables\Columns\TextColumn::make('inviter.username')->label('Inviter')->placeholder('account removed')->searchable(),
                Tables\Columns\TextColumn::make('state')->badge()
                    ->formatStateUsing(fn (string $state) => ReferralReward::STATES[$state] ?? $state)
                    ->color(fn (string $state) => match ($state) {
                        ReferralReward::PAID => 'success', ReferralReward::REVIEW => 'warning', ReferralReward::REJECTED => 'danger', default => 'gray',
                    }),
                Tables\Columns\TextColumn::make('found')->label('Check found')->state(fn (ReferralReward $r) => $r->reasonText())
                    ->placeholder('nothing')->wrap(),
                Tables\Columns\TextColumn::make('due_at')->label('Check at')->dateTime('d M Y H:i', $tz)->toggleable(),
                Tables\Columns\TextColumn::make('paid_at')->label('Paid')->dateTime('d M Y H:i', $tz)->placeholder('-'),
                Tables\Columns\TextColumn::make('decider.username')->label('Decided by')->placeholder('the check')->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('state')->options(ReferralReward::STATES),
            ])
            ->recordActions([
                Action::make('approve')->label('Approve')->icon(Heroicon::OutlinedCheckCircle)->color('success')
                    ->visible($decides)
                    ->requiresConfirmation()
                    ->modalDescription(fn () => 'Both accounts get ' . number_format(Referrals::rewardTokens()) . ' Tokens now'
                        . (Referrals::kunai() > 0 ? ' and the inviter a Friendship Kunai' : '') . ', with a game mail, as when the check passes.')
                    ->action(function (ReferralReward $record): void {
                        /** @var User $staff */
                        $staff = auth()->user();
                        $note = match (Referrals::approve($record, $staff)) {
                            'paid' => Notification::make()->title('Paid to both accounts')->success(),
                            'gone' => Notification::make()->title('Not paid: an account was removed')->danger(),
                            'banned' => Notification::make()->title('Not paid: an account is banned')->danger(),
                            default => Notification::make()->title('This reward was decided already')->warning(),
                        };
                        $note->send();
                    }),

                Action::make('reject')->label('Reject')->icon(Heroicon::OutlinedXCircle)->color('danger')
                    ->visible($decides)
                    ->modalDescription('Nothing is paid. The players only see that the invite did not pass the fair-play check.')
                    ->form([Forms\Components\TextInput::make('note')->label('Note (staff only)')->maxLength(200)])
                    ->action(function (ReferralReward $record, array $data): void {
                        /** @var User $staff */
                        $staff = auth()->user();
                        Referrals::reject($record, $staff, (string) ($data['note'] ?? ''))
                            ? Notification::make()->title('Invite reward rejected')->success()->send()
                            : Notification::make()->title('This reward was decided already')->warning()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListReferralRewards::route('/')];
    }
}
