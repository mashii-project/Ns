<?php

namespace App\Filament\Resources\ResellerDiscountCodes;

use App\Filament\Concerns\StaffResource;
use App\Models\Reseller;
use App\Models\ResellerDiscountCode;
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

/** Extra discount codes for resellers' bulk stock orders, on top of the quantity discount. */
class ResellerDiscountCodeResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ResellerDiscountCode::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedTicket;

    protected static string|\UnitEnum|null $navigationGroup = 'Resellers';

    protected static ?string $navigationLabel = 'Discount codes';

    protected static ?string $modelLabel = 'reseller discount code';

    protected static ?int $navigationSort = 2;

    public static function form(Schema $schema): Schema
    {
        $cap = (int) config('resellers.max_total_discount', 40);

        return $schema->columns(2)->components([
            Section::make('Code')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('code')->required()->minLength(4)->maxLength(32)
                    ->default(fn () => ResellerDiscountCode::random())
                    ->dehydrateStateUsing(fn ($state) => ResellerDiscountCode::normalize((string) $state))
                    ->unique(ignoreRecord: true)->helperText('Letters and digits. The reseller types it when buying stock.'),
                Forms\Components\TextInput::make('percent')->label('Extra discount %')->numeric()->required()->minValue(1)->maxValue($cap)
                    ->helperText("Added to the quantity discount. The total never goes above $cap%."),
                Forms\Components\Select::make('reseller_id')->label('Reseller')->placeholder('Any approved reseller')
                    ->options(fn () => Reseller::where('status', 'approved')->orderBy('display_name')->pluck('display_name', 'id')->all())
                    ->searchable(),
                Forms\Components\TextInput::make('note')->maxLength(200)->helperText('For staff only.'),
            ]),
            Section::make('Limits')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('max_uses')->label('Paid orders it can be used for')->numeric()->minValue(1)
                    ->helperText('Empty = no limit.'),
                Forms\Components\DateTimePicker::make('expires_at')->label('Expires')->seconds(false),
                Forms\Components\Toggle::make('enabled')->default(true),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('code')->fontFamily('mono')->copyable()->searchable()->weight('bold'),
                Tables\Columns\TextColumn::make('percent')->label('Extra')->suffix('%'),
                Tables\Columns\TextColumn::make('reseller.display_name')->label('Reseller')->placeholder('Any'),
                Tables\Columns\TextColumn::make('uses')->label('Used')
                    ->state(fn (ResellerDiscountCode $r): string => $r->uses . ' / ' . ($r->max_uses ?? '∞')),
                Tables\Columns\TextColumn::make('expires_at')->label('Expires')->dateTime('d M Y H:i')->placeholder('never')->sortable(),
                Tables\Columns\TextColumn::make('note')->limit(40)->toggleable(),
                Tables\Columns\ToggleColumn::make('enabled'),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListResellerDiscountCodes::route('/'),
            'create' => Pages\CreateResellerDiscountCode::route('/create'),
            'edit' => Pages\EditResellerDiscountCode::route('/{record}/edit'),
        ];
    }
}
