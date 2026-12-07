<?php

namespace App\Filament\Resources\MarketListings;

use App\Filament\Concerns\StaffResource;
use App\Game\Ui\Panels\Market;
use App\Models\MarketListing;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * The Market (App\Game\Ui\Panels\Market): every item players put on sale, who bought it, for how much
 * and the fee kept. Staff can take an item off the market; it goes back to the seller by mail.
 */
class MarketListingResource extends Resource
{
    use StaffResource;

    protected static ?string $model = MarketListing::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingCart;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Market';

    protected static ?string $modelLabel = 'market item';

    protected static ?int $navigationSort = 3;

    public const COLORS = ['active' => 'success', 'sold' => 'primary', 'cancelled' => 'gray', 'expired' => 'warning', 'removed' => 'danger'];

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
            ->columns([
                Tables\Columns\TextColumn::make('item')->label('Item')->weight('bold')
                    ->formatStateUsing(fn (string $state) => Market::name($state))->description(fn (MarketListing $r) => $r->item),
                Tables\Columns\TextColumn::make('seller_name')->label('Seller')->searchable()
                    ->description(fn (MarketListing $r) => 'account ' . $r->seller_user_id),
                Tables\Columns\TextColumn::make('price')->label('Price')->numeric()->sortable(),
                Tables\Columns\TextColumn::make('fee')->label('Fee kept')->numeric()->placeholder('-'),
                Tables\Columns\TextColumn::make('status')->badge()->color(fn (string $state) => self::COLORS[$state] ?? 'gray'),
                Tables\Columns\TextColumn::make('buyer_name')->label('Buyer')->searchable()->placeholder('-'),
                Tables\Columns\TextColumn::make('created_at')->label('Listed')->dateTime('d M Y H:i', $tz)->sortable(),
                Tables\Columns\TextColumn::make('closed_at')->label('Closed')->dateTime('d M Y H:i', $tz)->placeholder('-')->toggleable(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('status')->options(array_combine(array_keys(self::COLORS), array_map('ucfirst', array_keys(self::COLORS)))),
            ])
            ->recordActions([
                Action::make('takeOff')->label('Take off')->icon(Heroicon::OutlinedArchiveBoxXMark)->color('danger')
                    ->visible(fn (MarketListing $record) => $record->status === 'active')
                    ->modalHeading(fn (MarketListing $record) => 'Take ' . Market::name($record->item) . ' off the market?')
                    ->modalDescription('The item goes back to the seller by in-game mail.')
                    ->form([Forms\Components\TextInput::make('reason')->label('Reason (in the mail)')->maxLength(160)])
                    ->action(function (MarketListing $record, array $data): void {
                        $done = Market::takeOff((int) $record->id, trim((string) ($data['reason'] ?? '')));
                        $done
                            ? Notification::make()->title('Taken off: the item is in the seller\'s mail')->success()->send()
                            : Notification::make()->title('It is no longer on sale')->warning()->send();
                    }),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListMarketListings::route('/')];
    }
}
