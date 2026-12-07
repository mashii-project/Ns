<?php

namespace App\Filament\Resources\CheatSignals;

use App\Filament\Concerns\StaffResource;
use App\Models\CheatSignal;
use App\Models\User;
use App\Support\AntiCheat;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * What the server caught (App\Support\AntiCheat): signals with a weight count toward an automatic
 * ban; flags (weight 0) are for staff to look at. Staff can ban from here by the graded steps.
 */
class CheatSignalResource extends Resource
{
    use StaffResource;

    protected static ?string $model = CheatSignal::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedExclamationTriangle;

    protected static string|\UnitEnum|null $navigationGroup = 'Security';

    protected static ?string $navigationLabel = 'Cheat signals';

    protected static ?string $modelLabel = 'signal';

    protected static ?int $navigationSort = 1;

    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        return false;
    }

    public static function table(Table $table): Table
    {
        $tz = config('genjutsu.game_timezone');

        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->with('user'))
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('When')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('user.username')->label('Account')->weight('bold')->searchable()
                    ->description(fn (CheatSignal $r) => $r->character_id ? 'character #' . $r->character_id : null),
                Tables\Columns\TextColumn::make('kind')->formatStateUsing(fn (string $state) => AntiCheat::KINDS[$state] ?? $state)->wrap(),
                Tables\Columns\TextColumn::make('weight')->badge()->color(fn (int $state) => $state === 0 ? 'gray' : ($state >= 3 ? 'danger' : 'warning'))
                    ->formatStateUsing(fn (int $state) => $state === 0 ? 'flag' : (string) $state),
                Tables\Columns\TextColumn::make('detail')->formatStateUsing(fn ($state, CheatSignal $r) => collect((array) $r->detail)
                    ->map(fn ($v, $k) => $k . ': ' . (is_scalar($v) ? $v : json_encode($v)))->implode(', '))->limit(80)->wrap(),
                Tables\Columns\TextColumn::make('score')->label('24 h score')
                    ->state(fn (CheatSignal $r) => AntiCheat::score((int) $r->user_id) . ' / ' . (int) config('genjutsu.anticheat.ban_score', 9)),
                Tables\Columns\TextColumn::make('ban_id')->label('Banned')->formatStateUsing(fn ($state) => $state ? 'ban #' . $state : '')->placeholder('-'),
                Tables\Columns\TextColumn::make('ip')->label('IP')->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('kind')->options(AntiCheat::KINDS),
                Tables\Filters\TernaryFilter::make('flag')->label('Weight')->trueLabel('Flags only')->falseLabel('Counting signals')
                    ->queries(true: fn ($query) => $query->where('weight', 0), false: fn ($query) => $query->where('weight', '>', 0)),
            ])
            ->recordActions([
                Action::make('ban')->label('Ban')->icon(Heroicon::OutlinedNoSymbol)->color('danger')
                    ->visible(fn (CheatSignal $r) => $r->user !== null && !$r->user->isBanned() && !$r->user->isStaff())
                    ->requiresConfirmation()
                    ->modalDescription(fn (CheatSignal $r) => 'Next step for this account: ' . match (AntiCheat::nextLevel($r->user)) { 1 => '24 hours', 2 => '7 days', default => 'permanent' } . '.')
                    ->form([Forms\Components\Textarea::make('reason')->label('Reason (shown to the player)')->required()->maxLength(255)->rows(2)])
                    ->action(function (CheatSignal $record, array $data): void {
                        $ban = AntiCheat::ban($record->user, null, (string) $data['reason'], false,
                            ['signal' => $record->id, 'kind' => $record->kind], auth()->id());
                        Notification::make()->title($record->user->username . ' is banned: ' . $ban->length())->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListCheatSignals::route('/')];
    }
}
