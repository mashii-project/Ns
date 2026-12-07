<?php

namespace App\Filament\Resources\SeasonAppeals;

use App\Filament\Concerns\StaffResource;
use App\Game\Seasons\Audit;
use App\Models\SeasonAppeal;
use App\Models\User;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Players' appeals against their season report. Accepting overturns the report's findings (while the
 * check runs the ranking is made again; after it the player gets the rewards of the right rank).
 * The reply is shown on the player's Season Check page.
 */
class SeasonAppealResource extends Resource
{
    use StaffResource;

    protected static ?string $model = SeasonAppeal::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedScale;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Season appeals';

    protected static ?string $modelLabel = 'appeal';

    protected static ?int $navigationSort = 5;

    public static function getNavigationBadge(): ?string
    {
        $n = SeasonAppeal::where('status', 'open')->count();

        return $n ? (string) $n : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'warning';
    }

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
        $decide = fn (bool $accept) => Action::make($accept ? 'accept' : 'reject')
            ->label($accept ? 'Accept' : 'Reject')->color($accept ? 'success' : 'danger')
            ->icon($accept ? Heroicon::OutlinedCheck : Heroicon::OutlinedXMark)
            ->visible(fn (SeasonAppeal $record) => $record->status === 'open')
            ->form([Forms\Components\Textarea::make('reply')->label('Answer to the player')->required()->maxLength(1000)->rows(3)])
            ->action(function (SeasonAppeal $record, array $data) use ($accept): void {
                Audit::decide($record, $accept, (string) $data['reply'], auth()->id());
                Notification::make()->title($accept ? 'Accepted: the findings are overturned' : 'Rejected')->success()->send();
            });

        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->with(['audit', 'entry']))
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('Sent')->dateTime('d M Y H:i', $tz),
                Tables\Columns\TextColumn::make('audit.name')->label('Season'),
                Tables\Columns\TextColumn::make('entry.name')->label('Report')->weight('bold')
                    ->description(fn (SeasonAppeal $r) => '−' . number_format((int) $r->entry?->deducted) . ', rank ' . ($r->entry?->final_rank ?? 'left out')),
                Tables\Columns\TextColumn::make('user_id')->label('Player')->formatStateUsing(fn ($state) => User::find($state)?->username ?? '#' . $state),
                Tables\Columns\TextColumn::make('message')->wrap()->limit(160),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => match ($state) { 'open' => 'warning', 'accepted' => 'success', default => 'danger' }),
                Tables\Columns\TextColumn::make('reply')->wrap()->limit(120)->placeholder('-')->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options(['open' => 'Open', 'accepted' => 'Accepted', 'rejected' => 'Rejected']),
            ])
            ->recordActions([$decide(true), $decide(false)]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListSeasonAppeals::route('/')];
    }
}
