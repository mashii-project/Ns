<?php

namespace App\Filament\Resources\AccountBans;

use App\Filament\Concerns\StaffResource;
use App\Models\AccountBan;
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
 * Every ban (automatic or by staff) with its step, length and evidence, and the player's appeal.
 * Staff lift bans and answer appeals here; an accepted appeal lifts the ban and does not count
 * as a step. The answer is shown to the player on the login screen and the appeal page.
 */
class AccountBanResource extends Resource
{
    use StaffResource;

    protected static ?string $model = AccountBan::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedNoSymbol;

    protected static string|\UnitEnum|null $navigationGroup = 'Security';

    protected static ?string $navigationLabel = 'Bans';

    protected static ?string $modelLabel = 'ban';

    protected static ?int $navigationSort = 2;

    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    public static function getNavigationBadge(): ?string
    {
        $n = AccountBan::where('appeal_status', 'open')->count();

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

    public static function table(Table $table): Table
    {
        $tz = config('genjutsu.game_timezone');
        $answer = fn (bool $accept) => Action::make($accept ? 'acceptAppeal' : 'rejectAppeal')
            ->label($accept ? 'Accept appeal' : 'Reject appeal')->color($accept ? 'success' : 'danger')
            ->icon($accept ? Heroicon::OutlinedCheck : Heroicon::OutlinedXMark)
            ->visible(fn (AccountBan $record) => $record->appeal_status === 'open')
            ->form([Forms\Components\Textarea::make('reply')->label('Answer to the player')->required()->maxLength(1000)->rows(3)])
            ->action(function (AccountBan $record, array $data) use ($accept): void {
                AntiCheat::decideAppeal($record, $accept, (string) $data['reply'], auth()->id());
                Notification::make()->title($accept ? 'Appeal accepted: the ban is lifted' : 'Appeal rejected')->success()->send();
            });

        return $table
            ->defaultSort('id', 'desc')
            ->modifyQueryUsing(fn ($query) => $query->with('user'))
            ->columns([
                Tables\Columns\TextColumn::make('user.username')->label('Account')->weight('bold')->searchable(),
                Tables\Columns\TextColumn::make('level')->label('Step')->formatStateUsing(fn (AccountBan $r) => $r->length())
                    ->description(fn (AccountBan $r) => $r->automatic ? 'automatic' : 'by staff'),
                Tables\Columns\TextColumn::make('starts_at')->label('From')->dateTime('d M Y H:i', $tz),
                Tables\Columns\TextColumn::make('ends_at')->label('Until')->dateTime('d M Y H:i', $tz)->placeholder('never'),
                Tables\Columns\TextColumn::make('status')->badge()
                    ->state(fn (AccountBan $r) => $r->lifted_at ? 'lifted' : ($r->active() ? 'active' : 'over'))
                    ->color(fn (string $state) => match ($state) { 'active' => 'danger', 'lifted' => 'success', default => 'gray' }),
                Tables\Columns\TextColumn::make('reason')->wrap()->limit(80),
                Tables\Columns\TextColumn::make('evidence')->formatStateUsing(fn ($state, AccountBan $r) => collect((array) ($r->evidence['signals'] ?? []))
                    ->map(fn ($n, $k) => (AntiCheat::KINDS[$k] ?? $k) . ' x' . $n)->implode(', '))->wrap()->placeholder('-'),
                Tables\Columns\TextColumn::make('appeal_status')->label('Appeal')->badge()->placeholder('-')
                    ->color(fn (?string $state) => match ($state) { 'open' => 'warning', 'accepted' => 'success', default => 'danger' })
                    ->description(fn (AccountBan $r) => $r->appeal ? mb_strimwidth($r->appeal, 0, 120, '…') : null),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('appeal_status')->label('Appeal')->options(['open' => 'Open', 'accepted' => 'Accepted', 'rejected' => 'Rejected']),
                Tables\Filters\TernaryFilter::make('automatic'),
            ])
            ->recordActions([
                $answer(true),
                $answer(false),
                Action::make('lift')->label('Lift')->icon(Heroicon::OutlinedLockOpen)->color('gray')
                    ->visible(fn (AccountBan $record) => $record->active())
                    ->form([Forms\Components\TextInput::make('note')->label('Why')->required()->maxLength(255)])
                    ->action(function (AccountBan $record, array $data): void {
                        AntiCheat::lift($record, auth()->id(), (string) $data['note']);
                        Notification::make()->title('Ban lifted')->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListAccountBans::route('/')];
    }
}
