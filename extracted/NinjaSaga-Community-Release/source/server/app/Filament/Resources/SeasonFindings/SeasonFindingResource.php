<?php

namespace App\Filament\Resources\SeasonFindings;

use App\Filament\Concerns\StaffResource;
use App\Game\Seasons\Audit;
use App\Models\SeasonAudit;
use App\Models\SeasonFinding;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/** What the season rules found, with the evidence; staff can overturn a finding (its points count again). */
class SeasonFindingResource extends Resource
{
    use StaffResource;

    protected static ?string $model = SeasonFinding::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedMagnifyingGlass;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Season findings';

    protected static ?string $modelLabel = 'finding';

    protected static ?int $navigationSort = 4;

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
            ->modifyQueryUsing(fn ($query) => $query->with(['audit', 'entry']))
            ->columns([
                Tables\Columns\TextColumn::make('audit.name')->label('Season'),
                Tables\Columns\TextColumn::make('entry.name')->label('Who')->weight('bold'),
                Tables\Columns\TextColumn::make('rule')->formatStateUsing(fn (string $state) => Audit::ruleTitle($state))->wrap(),
                Tables\Columns\TextColumn::make('points')->label('Removed')->numeric(),
                Tables\Columns\TextColumn::make('weight'),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => $state === 'active' ? 'danger' : 'success'),
                Tables\Columns\TextColumn::make('evidence')->label('Evidence')->formatStateUsing(fn ($state, SeasonFinding $r) => (int) ($r->evidence['count'] ?? 0) . ' records'),
                Tables\Columns\TextColumn::make('note')->placeholder('-')->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options(['active' => 'Active', 'overturned' => 'Overturned']),
                Tables\Filters\SelectFilter::make('audit_id')->label('Season')->options(fn () => SeasonAudit::orderByDesc('id')->limit(50)->pluck('name', 'id')->all()),
            ])
            ->recordActions([
                Action::make('evidence')->label('Evidence')->icon(Heroicon::OutlinedListBullet)->color('gray')
                    ->modalHeading(fn (SeasonFinding $record) => $record->entry?->name . ': ' . Audit::ruleTitle($record->rule))
                    ->modalContent(fn (SeasonFinding $record) => view('filament.season-evidence', ['finding' => $record, 'tz' => $tz]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
                Action::make('overturn')->label('Overturn')->icon(Heroicon::OutlinedArrowUturnLeft)->color('warning')
                    ->visible(fn (SeasonFinding $record) => $record->status === 'active')
                    ->form([Forms\Components\TextInput::make('note')->label('Why')->required()->maxLength(255)])
                    ->action(function (SeasonFinding $record, array $data): void {
                        Audit::overturn($record, (string) $data['note'], auth()->id());
                        Notification::make()->title('Overturned: the points count again')->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListSeasonFindings::route('/')];
    }
}
