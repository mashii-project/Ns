<?php

namespace App\Filament\Resources\SeasonAudits;

use App\Filament\Concerns\StaffResource;
use App\Game\Seasons\Audit;
use App\Models\SeasonAudit;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Season checks (App\Game\Seasons\Audit): each ended clan, Arena and Cooperative Hunting season,
 * its check window and payout. Staff can run the rules again; a super-admin can send the rewards
 * before the window ends.
 */
class SeasonAuditResource extends Resource
{
    use StaffResource;

    protected static ?string $model = SeasonAudit::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShieldCheck;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Season checks';

    protected static ?string $modelLabel = 'season check';

    protected static ?int $navigationSort = 3;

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

    public static function table(Table $table): Table
    {
        $tz = config('genjutsu.game_timezone');

        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('name')->weight('bold')->searchable(),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => $state === 'paid' ? 'success' : 'warning')
                    ->formatStateUsing(fn (string $state) => $state === 'paid' ? 'Rewards sent' : 'Checking'),
                Tables\Columns\TextColumn::make('ended_at')->label('Ended')->dateTime('d M Y H:i', $tz),
                Tables\Columns\TextColumn::make('review_until')->label('Rewards at')->dateTime('d M Y H:i', $tz),
                Tables\Columns\TextColumn::make('paid_at')->label('Sent')->dateTime('d M Y H:i', $tz)->placeholder('-'),
                Tables\Columns\TextColumn::make('summary')->label('Checked')
                    ->formatStateUsing(fn ($state, SeasonAudit $r) => self::counts((array) $r->summary)),
            ])
            ->recordActions([
                Action::make('recheck')->label('Check again')->icon(Heroicon::OutlinedArrowPath)->color('gray')
                    ->visible(fn (SeasonAudit $r) => $r->status === 'checking')
                    ->action(function (SeasonAudit $record): void {
                        Audit::check($record);
                        Notification::make()->title('Checked again')->body(self::counts((array) $record->fresh()->summary))->success()->send();
                    }),
                Action::make('payNow')->label('Send rewards now')->icon(Heroicon::OutlinedPaperAirplane)->color('danger')
                    ->visible(fn (SeasonAudit $r) => $r->status === 'checking' && (auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false))
                    ->requiresConfirmation()
                    ->modalDescription('The rules run once more, then every reward of the final ranking goes out by mail. This cannot be undone.')
                    ->action(function (SeasonAudit $record): void {
                        Audit::finalize($record);
                        Notification::make()->title('Rewards sent')->success()->send();
                    }),
            ]);
    }

    private static function counts(array $s): string
    {
        return number_format((int) ($s['entries'] ?? 0)) . ' entries · ' . (int) ($s['cases'] ?? 0) . ' cases · '
            . number_format((int) ($s['removed'] ?? 0)) . ' removed · ' . (int) ($s['appeals'] ?? 0) . ' appeals';
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListSeasonAudits::route('/')];
    }
}
