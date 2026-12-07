<?php

namespace App\Filament\Resources\TokenGiveaways;

use App\Filament\Concerns\StaffResource;
use App\Giveaways\TokenGiveaways;
use App\Models\TokenGiveaway;
use App\Models\User;
use App\Support\FreeTokens;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Actions\ViewAction;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

/**
 * Token giveaways on Discord (App\Giveaways\TokenGiveaways): the weekly ones come by themselves;
 * staff can add more, change them while scheduled, cancel, end one now, or post it again when
 * Discord did not take it. The view shows every entry with why the draw left it out (staff only).
 */
class TokenGiveawayResource extends Resource
{
    use StaffResource;

    protected static ?string $model = TokenGiveaway::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedGift;

    protected static string|\UnitEnum|null $navigationGroup = 'Website';

    protected static ?string $navigationLabel = 'Giveaways';

    protected static ?string $modelLabel = 'giveaway';

    public const COLORS = ['scheduled' => 'gray', 'open' => 'success', 'ended' => 'info', 'cancelled' => 'danger'];

    public static function canEdit(Model $record): bool
    {
        return $record->status === 'scheduled' && static::staffCan(static::editRole());
    }

    public static function canDelete(Model $record): bool
    {
        return false;
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    public static function form(Schema $schema): Schema
    {
        $tz = (string) config('genjutsu.game_timezone');

        return $schema->columns(2)->components([
            Section::make('Giveaway')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('title')->required()->maxLength(100)->default('Token Giveaway'),
                Forms\Components\TextInput::make('prize')->label('Tokens per winner')->numeric()->integer()->required()
                    ->minValue(1)->maxValue(1000000)->default(1000),
                Forms\Components\TextInput::make('prize_min')->label('Lowest prize')->numeric()->integer()
                    ->minValue(1)->maxValue(1000000)->lte('prize')
                    ->helperText('Leave empty to give every winner the same. The first winner drawn gets the prize, the last one this amount.'),
                // Tokens never end (Free Tokens were retired on 2026-11-22)
                Forms\Components\Hidden::make('prize_days')->default(1),
                Forms\Components\TextInput::make('winners')->numeric()->integer()->required()
                    ->minValue(1)->maxValue(TokenGiveaways::MAX_WINNERS)->default(5),
            ]),
            Section::make('When (game time)')->columnSpan(1)->schema([
                Forms\Components\DateTimePicker::make('starts_at')->label('Starts')->seconds(false)->timezone($tz)->required()
                    ->default(fn () => now()->addHour()->startOfHour())
                    ->helperText('The bot posts it on Discord at this time.'),
                Forms\Components\DateTimePicker::make('ends_at')->label('Ends and draws')->seconds(false)->timezone($tz)->required()
                    ->after('starts_at')->default(fn () => now()->addHour()->startOfHour()->addDays(2)),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        $tz = (string) config('genjutsu.game_timezone');

        return $table
            ->defaultSort('starts_at', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->withCount('winnerRows'))
            ->columns([
                Tables\Columns\TextColumn::make('title')->searchable()->weight('bold')
                    ->description(fn (TokenGiveaway $r) => $r->series ?? 'by staff'),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => self::COLORS[$state] ?? 'gray')
                    ->formatStateUsing(fn (string $state) => TokenGiveaway::STATUSES[$state] ?? $state)
                    ->description(fn (TokenGiveaway $r) => $r->error ? mb_substr($r->error, 0, 80) : null),
                Tables\Columns\TextColumn::make('starts_at')->label('Starts')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('ends_at')->label('Ends')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('prize')->label('Prize')->state(fn (TokenGiveaway $r) => $r->prizeLine()),
                Tables\Columns\TextColumn::make('entries')->label('Entries')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('winner_rows_count')->label('Winners')->numeric(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options(TokenGiveaway::STATUSES),
            ])
            ->recordActions([ViewAction::make(), EditAction::make(), ...self::actions()]);
    }

    /** Cancel, End now and draw, Post again (table rows and the view page). @return list<Action> */
    public static function actions(): array
    {
        return [
            Action::make('postAgain')->label('Post again')->icon(Heroicon::OutlinedArrowPath)->color('warning')
                ->visible(fn (TokenGiveaway $record) => $record->status === 'scheduled' && $record->starts_at?->isPast() && $record->ends_at?->isFuture())
                ->action(function (TokenGiveaway $record): void {
                    $note = TokenGiveaways::open($record);
                    $record->refresh();
                    Notification::make()->title($record->status === 'open' ? 'Posted on Discord' : 'Not posted')
                        ->body($record->status === 'open' ? null : ($record->error ?? $note))
                        ->{$record->status === 'open' ? 'success' : 'danger'}()->send();
                }),
            Action::make('endNow')->label('End now and draw')->icon(Heroicon::OutlinedTrophy)->color('success')
                ->visible(fn (TokenGiveaway $record) => $record->status === 'open' && (auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN) ?? false))
                ->requiresConfirmation()->modalDescription('Joining closes now, the winners are drawn and get their Tokens.')
                ->action(function (TokenGiveaway $record): void {
                    abort_unless(auth()->user()?->hasRoleAtLeast(User::ROLE_SUPERADMIN), 403);
                    Notification::make()->title('Giveaway ended')->body(TokenGiveaways::endNow($record))->success()->persistent()->send();
                }),
            Action::make('cancel')->label('Cancel')->icon(Heroicon::OutlinedXCircle)->color('danger')
                ->visible(fn (TokenGiveaway $record) => in_array($record->status, ['scheduled', 'open'], true))
                ->requiresConfirmation()->modalDescription('Nobody wins this giveaway. Its Discord message says it was cancelled.')
                ->action(function (TokenGiveaway $record): void {
                    Notification::make()->title('Giveaway cancelled')->body(TokenGiveaways::cancel($record))->success()->send();
                }),
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListTokenGiveaways::route('/'),
            'create' => Pages\CreateTokenGiveaway::route('/create'),
            'view' => Pages\ViewTokenGiveaway::route('/{record}'),
            'edit' => Pages\EditTokenGiveaway::route('/{record}/edit'),
        ];
    }
}
