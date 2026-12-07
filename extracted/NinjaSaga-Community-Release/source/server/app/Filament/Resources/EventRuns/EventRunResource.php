<?php

namespace App\Filament\Resources\EventRuns;

use App\Filament\Concerns\StaffResource;
use App\Models\EventRun;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Every run of an event or season and its state (App\Game\Events\EventRuns), read-only: staff see
 * when each one started, closed, ended and got its rewards, with the full log of changes.
 */
class EventRunResource extends Resource
{
    use StaffResource;

    protected static ?string $model = EventRun::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClock;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Event history';

    protected static ?string $modelLabel = 'event run';

    protected static ?int $navigationSort = 2;

    public const COLORS = ['scheduled' => 'gray', 'active' => 'success', 'closing' => 'warning', 'ended' => 'info', 'rewarded' => 'primary', 'cancelled' => 'danger'];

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
            ->defaultSort('starts_at', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('name')->searchable()->weight('bold')
                    ->description(fn (EventRun $r) => $r->key),
                Tables\Columns\TextColumn::make('kind')->badge()->color('gray'),
                Tables\Columns\TextColumn::make('state')->badge()->color(fn (string $state) => self::COLORS[$state] ?? 'gray'),
                Tables\Columns\TextColumn::make('starts_at')->label('Starts')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('ends_at')->label('Ends')->dateTime('d M Y H:i', $tz)->sortable()->placeholder('open'),
                Tables\Columns\TextColumn::make('rewarded_at')->label('Rewards sent')->dateTime('d M Y H:i', $tz)->placeholder('-')->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('state')->options(array_combine(array_keys(self::COLORS), array_map('ucfirst', array_keys(self::COLORS)))),
                Tables\Filters\SelectFilter::make('kind')->options(['event' => 'Event', 'weekly' => 'Weekly', 'sale' => 'Sale', 'season' => 'Season']),
            ])
            ->recordActions([
                Action::make('log')->label('Log')->icon(Heroicon::OutlinedListBullet)->color('gray')
                    ->modalHeading(fn (EventRun $record) => $record->name)
                    ->modalContent(fn (EventRun $record) => view('filament.event-run-log', ['run' => $record, 'tz' => $tz]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListEventRuns::route('/')];
    }
}
