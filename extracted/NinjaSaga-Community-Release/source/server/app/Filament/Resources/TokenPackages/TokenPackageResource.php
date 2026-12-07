<?php

namespace App\Filament\Resources\TokenPackages;

use App\Filament\Concerns\StaffResource;
use App\Models\TokenPackage;
use BackedEnum;
use Filament\Actions\DeleteAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

class TokenPackageResource extends Resource
{
    use StaffResource;

    protected static ?string $model = TokenPackage::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedShoppingBag;

    protected static string|\UnitEnum|null $navigationGroup = 'Payments';

    protected static ?string $navigationLabel = 'Store packages';

    protected static ?string $modelLabel = 'store package';

    protected static ?int $navigationSort = 2;

    /** Money fields are edited in dollars and stored in cents. */
    private static function money(string $field, string $label): Forms\Components\TextInput
    {
        return Forms\Components\TextInput::make($field)
            ->label($label)
            ->numeric()
            ->minValue(0)
            ->maxValue(10000)
            ->step(0.01)
            ->prefix(strtoupper((string) config('payments.currency', 'usd')))
            ->formatStateUsing(fn ($state) => $state === null ? null : number_format($state / 100, 2, '.', ''))
            ->dehydrateStateUsing(fn ($state) => ($state === null || $state === '') ? null : (int) round(((float) $state) * 100));
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Section::make('Package')->columns(2)->columnSpanFull()->schema([
                Forms\Components\TextInput::make('name')->required()->maxLength(80)->placeholder('7,800 Tokens'),
                Forms\Components\TextInput::make('badge')->maxLength(30)->placeholder('Limited, Best value, ...'),
                Forms\Components\TextInput::make('description')->maxLength(200)->columnSpanFull()
                    ->placeholder('Enjoy premium features and get daily free tokens!'),
            ]),
            Section::make('Player receives')->columns(2)->schema([
                Forms\Components\TextInput::make('tokens')->numeric()->integer()->minValue(0)->maxValue(10000000)->default(0)->required(),
                Forms\Components\Toggle::make('grants_emblem')->label('Ninja Emblem (premium membership)')->inline(false),
                Forms\Components\TagsInput::make('bonus_rewards')
                    ->label('Bonus items (+Package)')
                    ->placeholder('wpn_123, set_45_0, pet_12, gold_50000, tp_100 ...')
                    ->nestedRecursiveRules(['string', 'max:60', 'regex:/^[A-Za-z0-9_%]+(:\d{1,5})?$/'])
                    ->helperText('Game reward ids, sent to the player\'s in-game mail. Add ":5" for a quantity.')
                    ->columnSpanFull(),
            ]),
            Section::make('Price')->columns(2)->schema([
                self::money('price_cents', 'Price')->required()->minValue(0.5),
                self::money('compare_cents', 'Old price (optional)')->helperText('Shown struck through with a discount badge.'),
                Forms\Components\Toggle::make('is_active')->label('On sale')->default(true)->inline(false),
                Forms\Components\TextInput::make('sort')->numeric()->integer()->default(0)->helperText('Lower numbers are shown first.'),
                Forms\Components\TextInput::make('event')->label('Only during event')->maxLength(80)->placeholder('gj.ns_packages')
                    ->helperText('Event calendar key: sold only while that event runs. Empty = always.'),
                Forms\Components\TextInput::make('code')->label('Game code')->disabled()->dehydrated(false)
                    ->helperText('Set when a game screen shows this package.')
                    ->visible(fn (?TokenPackage $record): bool => (string) $record?->code !== ''),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort')
            ->reorderable('sort')
            ->columns([
                Tables\Columns\TextColumn::make('name')->weight('bold')->searchable()
                    ->description(fn (TokenPackage $r): ?string => $r->badge),
                Tables\Columns\TextColumn::make('tokens')->numeric()->sortable(),
                Tables\Columns\IconColumn::make('grants_emblem')->label('Emblem')->boolean(),
                Tables\Columns\TextColumn::make('bonus_rewards')->label('Bonus items')->badge()->limitList(3)->placeholder('-'),
                Tables\Columns\TextColumn::make('price_cents')->label('Price')->sortable()
                    ->formatStateUsing(fn ($state) => TokenPackage::money((int) $state))
                    ->description(fn (TokenPackage $r): ?string => $r->compare_cents ? 'was ' . TokenPackage::money((int) $r->compare_cents) : null),
                Tables\Columns\ToggleColumn::make('is_active')->label('On sale'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListTokenPackages::route('/'),
            'create' => Pages\CreateTokenPackage::route('/create'),
            'edit' => Pages\EditTokenPackage::route('/{record}/edit'),
        ];
    }
}
