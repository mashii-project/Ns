<?php

namespace App\Filament\Resources\LoginEvents;

use App\Filament\Concerns\StaffResource;
use App\Models\LoginEvent;
use App\Models\User;
use App\Support\AccountSecurity;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/** Every sign-in attempt on the website (App\Support\AccountSecurity), staff ones marked; read-only. */
class LoginEventResource extends Resource
{
    use StaffResource;

    protected static ?string $model = LoginEvent::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedArrowRightEndOnRectangle;

    protected static string|\UnitEnum|null $navigationGroup = 'Security';

    protected static ?string $navigationLabel = 'Sign-ins';

    protected static ?string $modelLabel = 'sign-in';

    protected static ?int $navigationSort = 3;

    public const RESULTS = ['ok' => 'Signed in', 'wrong_password' => 'Wrong password', 'bad_code' => 'Wrong code', 'banned' => 'Banned', 'unverified' => 'E-mail not verified'];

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
            ->modifyQueryUsing(fn ($query) => $query->with('user'))
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('When')->dateTime('d M Y H:i:s', $tz),
                Tables\Columns\TextColumn::make('user.username')->label('Account')->weight('bold')->placeholder('unknown account')->searchable()
                    ->description(fn (LoginEvent $r) => $r->staff ? 'staff' : null),
                Tables\Columns\TextColumn::make('result')->badge()->formatStateUsing(fn (string $state) => self::RESULTS[$state] ?? $state)
                    ->color(fn (string $state) => $state === 'ok' ? 'success' : ($state === 'banned' ? 'danger' : 'warning')),
                Tables\Columns\TextColumn::make('ip')->label('IP')->searchable(),
                Tables\Columns\TextColumn::make('agent')->label('Browser')->formatStateUsing(fn ($state) => AccountSecurity::browser((string) $state)),
                Tables\Columns\TextColumn::make('device')->label('Browser mark')->limit(12)->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Tables\Filters\TernaryFilter::make('staff')->label('Staff sign-ins'),
                Tables\Filters\SelectFilter::make('result')->options(self::RESULTS),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListLoginEvents::route('/')];
    }
}
