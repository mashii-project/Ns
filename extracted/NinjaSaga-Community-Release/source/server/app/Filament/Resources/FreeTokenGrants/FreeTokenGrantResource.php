<?php

namespace App\Filament\Resources\FreeTokenGrants;

use App\Filament\Concerns\StaffResource;
use App\Filament\Resources\Users\UserResource;
use App\Models\FreeTokenGrant;
use App\Support\FreeTokens;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/** Every Free Token gift with what is left of it. Read only; staff can take back what is left. */
class FreeTokenGrantResource extends Resource
{
    use StaffResource;

    protected static ?string $model = FreeTokenGrant::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedGift;

    protected static string|\UnitEnum|null $navigationGroup = 'Payments';

    protected static ?string $navigationLabel = 'Free Tokens';

    protected static ?string $modelLabel = 'Free Token grant';

    protected static ?string $pluralModelLabel = 'Free Token grants';

    protected static ?int $navigationSort = 4;

    /** Free Tokens were retired on 2026-11-22 (converted to Tokens): the old grants stay for the record only. */
    protected static bool $shouldRegisterNavigation = false;

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function canDelete(Model $record): bool
    {
        return false;
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    /** Taking back follows the rule for giving: staff who may change that player's tokens. */
    public static function canTakeBack(FreeTokenGrant $grant): bool
    {
        return $grant->user !== null && UserResource::canEdit($grant->user);
    }

    public static function table(Table $table): Table
    {
        $states = ['active' => 'success', 'used' => 'gray', 'ended' => 'warning', 'revoked' => 'danger'];

        return $table
            ->defaultSort('created_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username,role', 'giver:id,username']))
            ->columns([
                Tables\Columns\TextColumn::make('user.username')->label('Player')->searchable(),
                Tables\Columns\TextColumn::make('amount')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('remaining')->label('Left')->numeric()
                    ->formatStateUsing(fn (FreeTokenGrant $record): string => number_format($record->state() === 'active' ? $record->remaining : 0)),
                Tables\Columns\TextColumn::make('source')->badge(),
                Tables\Columns\TextColumn::make('ref')->placeholder('-')->toggleable(),
                Tables\Columns\TextColumn::make('note')->limit(40)->placeholder('-')->wrap()->toggleable(),
                Tables\Columns\TextColumn::make('giver.username')->label('Given by')->placeholder('system'),
                Tables\Columns\TextColumn::make('created_at')->label('Given')->dateTime('d M Y H:i')->sortable(),
                Tables\Columns\TextColumn::make('expires_at')->label('Ends')->dateTime('d M Y H:i')->sortable(),
                Tables\Columns\TextColumn::make('state')->label('State')->badge()
                    ->state(fn (FreeTokenGrant $record): string => $record->state())
                    ->formatStateUsing(fn (string $state): string => FreeTokenGrant::STATES[$state] ?? $state)
                    ->color(fn (string $state): string => $states[$state] ?? 'gray'),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('source')
                    ->options(fn (): array => FreeTokenGrant::query()->distinct()->orderBy('source')->pluck('source', 'source')->all()),
                Tables\Filters\SelectFilter::make('state')
                    ->options(FreeTokenGrant::STATES)
                    ->query(fn (Builder $query, array $data) => filled($data['value'] ?? null) ? FreeTokenGrant::whereState($query, $data['value']) : $query),
            ])
            ->recordActions([
                Action::make('takeBack')
                    ->label('Take back')
                    ->icon(Heroicon::OutlinedArrowUturnLeft)
                    ->color('danger')
                    ->requiresConfirmation()
                    ->modalHeading(fn (FreeTokenGrant $r): string => 'Take back ' . number_format($r->remaining) . ' Free Tokens from ' . ($r->user?->username ?? 'this player') . '?')
                    ->modalDescription('What is left of this gift is gone at once. The player is not told.')
                    ->visible(fn (FreeTokenGrant $r): bool => $r->isLive() && self::canTakeBack($r))
                    ->action(function (FreeTokenGrant $record): void {
                        $left = FreeTokens::revoke((int) $record->id, auth()->id());
                        Notification::make()->title(number_format($left) . ' Free Tokens taken back')->success()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListFreeTokenGrants::route('/'),
        ];
    }
}
