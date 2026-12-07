<?php

namespace App\Filament\Resources\TokenLedger;

use App\Filament\Concerns\StaffResource;
use App\Models\TokenLedgerEntry;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/** Read-only history of token changes made outside the game. */
class TokenLedgerResource extends Resource
{
    use StaffResource;

    protected static ?string $model = TokenLedgerEntry::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBookOpen;

    protected static string|\UnitEnum|null $navigationGroup = 'Payments';

    protected static ?string $navigationLabel = 'Token ledger';

    protected static ?string $modelLabel = 'ledger entry';

    protected static ?string $pluralModelLabel = 'token ledger';

    protected static ?int $navigationSort = 3;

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

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->modifyQueryUsing(fn (Builder $query) => $query->with(['user:id,username', 'actor:id,username', 'order:id,public_id']))
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('When')->dateTime('d M Y H:i')->sortable(),
                Tables\Columns\TextColumn::make('user.username')->label('Player')->searchable(),
                Tables\Columns\TextColumn::make('delta')->label('Change')->numeric()
                    ->color(fn (int $state) => $state >= 0 ? 'success' : 'danger')
                    ->formatStateUsing(fn (int $state) => ($state > 0 ? '+' : '') . number_format($state)),
                Tables\Columns\TextColumn::make('balance_after')->label('Balance')->numeric(),
                Tables\Columns\TextColumn::make('reason')->badge(),
                Tables\Columns\TextColumn::make('order.public_id')->label('Order')->placeholder('-'),
                Tables\Columns\TextColumn::make('actor.username')->label('By')->placeholder('system'),
                Tables\Columns\TextColumn::make('note')->limit(50)->placeholder('-')->wrap(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('reason')->options(['purchase' => 'Purchase', 'staff' => 'Staff change', 'refund' => 'Refund', 'referral' => 'Invite share']),
            ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListTokenLedger::route('/'),
        ];
    }
}
