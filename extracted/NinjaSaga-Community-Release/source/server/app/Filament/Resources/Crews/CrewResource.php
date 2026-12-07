<?php

namespace App\Filament\Resources\Crews;

use App\Filament\Concerns\StaffResource;
use App\Game\Amf\GameError;
use App\Game\Crew\Crews;
use App\Game\Crew\CrewSeason;
use App\Game\Support\GameDb;
use App\Models\Character;
use App\Models\Crew;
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
 * Crews of the crew war (App\Game\Crew\Crews): master, members, funds, buildings and this season's
 * damage, with the members and the crew's history. Staff can rename a crew (an offensive name, say)
 * and super-admins can close one; the members read why in the history or by mail.
 */
class CrewResource extends Resource
{
    use StaffResource;

    protected static ?string $model = Crew::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedUserGroup;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Crews';

    protected static ?string $modelLabel = 'crew';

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

    /** "Crew war season 2: Phase 1, 3d 4h left (ends 12 Nov 00:00)" */
    public static function seasonLine(): string
    {
        $s = CrewSeason::now();
        $left = (int) $s['left'];

        return "Crew war season {$s['number']}: " . CrewSeason::label($s['phase']) . ', '
            . ($left >= 86400 ? intdiv($left, 86400) . 'd ' . intdiv($left % 86400, 3600) . 'h' : intdiv($left, 3600) . 'h ' . intdiv($left % 3600, 60) . 'm')
            . ' left (ends ' . $s['phase_end']->format('d M H:i') . ' SGT)';
    }

    public static function table(Table $table): Table
    {
        $tz = config('genjutsu.game_timezone');
        $season = CrewSeason::number();

        return $table
            ->defaultSort('id', 'desc')
            ->heading(fn () => self::seasonLine())
            ->columns([
                Tables\Columns\TextColumn::make('name')->searchable()->weight('bold')
                    ->description(fn (Crew $r) => 'ID ' . $r->id),
                Tables\Columns\TextColumn::make('master_id')->label('Master')
                    ->formatStateUsing(fn ($state) => (string) (Character::withTrashed()->find((int) $state)->name ?? '?'))
                    ->description(fn (Crew $r) => 'character ' . $r->master_id),
                Tables\Columns\TextColumn::make('members')->label('Members')
                    ->state(fn (Crew $r) => Crews::count((int) $r->id) . ' / ' . $r->max_members),
                Tables\Columns\TextColumn::make('golds')->label('Crew gold')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('tokens')->label('Crew tokens')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('buildings')->label('Buildings')->toggleable()
                    ->state(fn (Crew $r) => "Kushi Dango {$r->kushi_dango}, Tea House {$r->tea_house}, Bath House {$r->bath_house}, Training {$r->training_centre}"),
                Tables\Columns\TextColumn::make('damage')->label('Season damage')->numeric()
                    ->state(fn (Crew $r) => (int) GameDb::table(Crews::MEMBERS)->where(['crew_id' => $r->id, 'season' => $season])->sum('damage')),
                Tables\Columns\TextColumn::make('created_at')->label('Created')->dateTime('d M Y', $tz)->sortable(),
            ])
            ->recordActions([
                Action::make('members')->label('Members')->icon(Heroicon::OutlinedUsers)->color('gray')
                    ->modalHeading(fn (Crew $record) => $record->name . ': members')
                    ->modalContent(fn (Crew $record) => view('filament.crew-members', ['members' => Crews::members((int) $record->id)]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
                Action::make('history')->label('History')->icon(Heroicon::OutlinedListBullet)->color('gray')
                    ->modalHeading(fn (Crew $record) => $record->name . ': history')
                    ->modalContent(fn (Crew $record) => view('filament.crew-history', ['html' => Crews::historyText((int) $record->id)]))
                    ->modalSubmitAction(false)->modalCancelActionLabel('Close'),
                Action::make('rename')->label('Rename')->icon(Heroicon::OutlinedPencilSquare)
                    ->modalHeading(fn (Crew $record) => 'Rename ' . $record->name)
                    ->modalDescription('No cost and no waiting time. The crew\'s history shows the new name and the reason.')
                    ->form([
                        Forms\Components\TextInput::make('name')->label('New name (3 to 16 letters or digits)')->required()->maxLength(16),
                        Forms\Components\TextInput::make('reason')->label('Reason')->maxLength(120),
                    ])
                    ->action(function (Crew $record, array $data): void {
                        try {
                            $name = Crews::staffRename((int) $record->id, (string) $data['name'], trim((string) ($data['reason'] ?? '')));
                            Notification::make()->title("Renamed to $name")->success()->send();
                        } catch (GameError $e) {
                            Notification::make()->title($e->getMessage())->danger()->send();
                        }
                    }),
                Action::make('close')->label('Close crew')->icon(Heroicon::OutlinedNoSymbol)->color('danger')
                    ->visible(fn () => self::staffCan(User::ROLE_SUPERADMIN))
                    ->modalHeading(fn (Crew $record) => 'Close ' . $record->name . '?')
                    ->modalDescription('Every member is sent away and gets a mail with the reason. The crew\'s gold, tokens, buildings and castles are gone. This cannot be undone.')
                    ->form([Forms\Components\TextInput::make('reason')->label('Reason (in the mail)')->required()->maxLength(160)])
                    ->action(function (Crew $record, array $data): void {
                        try {
                            $n = Crews::staffDisband((int) $record->id, trim((string) $data['reason']));
                            Notification::make()->title("Closed: $n member(s) got the mail")->success()->send();
                        } catch (GameError $e) {
                            Notification::make()->title($e->getMessage())->danger()->send();
                        }
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListCrews::route('/')];
    }
}
