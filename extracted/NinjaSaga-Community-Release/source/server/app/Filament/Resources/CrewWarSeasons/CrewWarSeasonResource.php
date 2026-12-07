<?php

namespace App\Filament\Resources\CrewWarSeasons;

use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Crews\CrewResource;
use App\Game\Crew\Pool;
use App\Models\CrewWarSeason;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Crew war seasons (App\Game\Crew: Pool, Castles::assign, SeasonEnd), read-only: the tokens spent on
 * the war (the pool's share), when the castles were given out after Phase 1 and when the rewards went
 * out, with the ranked crews and the castles' final owners. The automation "crew" does the work.
 */
class CrewWarSeasonResource extends Resource
{
    use StaffResource;

    protected static ?string $model = CrewWarSeason::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedFlag;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Crew seasons';

    protected static ?string $modelLabel = 'crew season';

    protected static ?int $navigationSort = 5;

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
            ->defaultSort('season', 'desc')
            ->heading(fn () => CrewResource::seasonLine())
            ->columns([
                Tables\Columns\TextColumn::make('season')->label('Season')->weight('bold')->sortable(),
                Tables\Columns\TextColumn::make('spent')->label('Tokens spent on the war')->numeric(),
                Tables\Columns\TextColumn::make('pool')->label('Token pool')->numeric()
                    ->state(fn (CrewWarSeason $r) => (int) ($r->summary['pool'] ?? Pool::total((int) $r->season))),
                Tables\Columns\TextColumn::make('castles_at')->label('Castles given out')->dateTime('d M Y H:i', $tz)->placeholder('-'),
                Tables\Columns\TextColumn::make('rewarded_at')->label('Rewards sent')->dateTime('d M Y H:i', $tz)->placeholder('-'),
            ])
            ->recordActions([
                Action::make('result')->label('Result')->icon(Heroicon::OutlinedTrophy)->color('gray')
                    ->visible(fn (CrewWarSeason $record) => $record->rewarded_at !== null)
                    ->modalHeading(fn (CrewWarSeason $record) => 'Crew war season ' . $record->season)
                    ->modalContent(fn (CrewWarSeason $record) => view('filament.crew-season', ['season' => $record]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListCrewWarSeasons::route('/')];
    }
}
