<?php

namespace App\Filament\Resources\GiftCodes;

use App\Filament\Concerns\StaffResource;
use App\Game\Support\Rewards;
use App\Models\GiftCode;
use BackedEnum;
use Filament\Actions\BulkActionGroup;
use Filament\Actions\DeleteAction;
use Filament\Actions\DeleteBulkAction;
use Filament\Actions\EditAction;
use Filament\Forms;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * Gift codes players type into the in-game "Claim Code" box (monthly package popup → Details →
 * Claim Code): an 8 + 16 character code with rewards, each account claims it once.
 */
class GiftCodeResource extends Resource
{
    use StaffResource;

    protected static ?string $model = GiftCode::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedGift;

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $navigationLabel = 'Gift codes';

    protected static ?string $modelLabel = 'gift code';

    protected static ?int $navigationSort = 3;

    public const REWARDS_HELP = 'One per line: gold_100000, token_50, xp_5000, emblem_7 (days), skill868, wpn1587, back431, hair786, pet145, item877_5 (5 of an item); clothing as boy|girl: set1286|set1287.';

    /** The rewards field, shared with the batch generator. */
    public static function rewardsField(): Forms\Components\TagsInput
    {
        return Forms\Components\TagsInput::make('rewards')->label('Rewards')->required()->splitKeys(['Tab', ','])
            ->helperText(self::REWARDS_HELP)
            ->rule(fn () => function (string $attribute, $value, \Closure $fail) {
                foreach ((array) $value as $r) {
                    foreach (explode('|', (string) $r) as $part) {
                        if (!Rewards::isValid(trim($part))) {
                            $fail("Unknown reward: $part");
                        }
                    }
                }
            });
    }

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(2)->components([
            Section::make('Code')->columnSpan(1)->schema([
                Forms\Components\TextInput::make('name')->required()->maxLength(100)->helperText('A note for staff, e.g. "Discord giveaway October".'),
                Forms\Components\TextInput::make('code1')->label('Code, first box (8)')->required()->length(8)
                    ->regex('/^[A-Za-z0-9]{8}$/')->default(fn () => GiftCode::randomPart(8))
                    ->dehydrateStateUsing(fn ($state) => GiftCode::normalize((string) $state)),
                Forms\Components\TextInput::make('code2')->label('Code, second box (16)')->required()->length(16)
                    ->regex('/^[A-Za-z0-9]{16}$/')->default(fn () => GiftCode::randomPart(16))
                    ->dehydrateStateUsing(fn ($state) => GiftCode::normalize((string) $state))
                    ->helperText('Capital letters and digits. Leave the generated values for a random code.'),
                Forms\Components\Toggle::make('enabled')->default(true),
            ]),
            Section::make('Rewards and limits')->columnSpan(1)->schema([
                self::rewardsField(),
                Forms\Components\TextInput::make('max_uses')->label('Accounts that can use it')->numeric()->minValue(1)
                    ->helperText('Empty = any number of accounts (each account once).'),
                Forms\Components\TextInput::make('min_level')->label('From level')->numeric()->minValue(1)->maxValue(100)->default(1)->required(),
                Forms\Components\DateTimePicker::make('starts_at')->label('Usable from')->seconds(false),
                Forms\Components\DateTimePicker::make('expires_at')->label('Expires')->seconds(false)->after('starts_at'),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('name')->searchable()->weight('bold'),
                Tables\Columns\TextColumn::make('code')->label('Code')->state(fn (GiftCode $r): string => $r->fullCode())
                    ->fontFamily('mono')->copyable()->copyMessage('Code copied')
                    ->searchable(query: fn ($query, string $search) => $query->where('code1', 'like', '%' . GiftCode::normalize($search) . '%')
                        ->orWhere('code2', 'like', '%' . GiftCode::normalize($search) . '%')),
                Tables\Columns\TextColumn::make('rewards')->badge()->separator(','),
                Tables\Columns\TextColumn::make('uses')->label('Used')
                    ->state(fn (GiftCode $r): string => $r->uses . ' / ' . ($r->max_uses ?? '∞')),
                Tables\Columns\TextColumn::make('expires_at')->label('Expires')->dateTime('d M Y H:i')->placeholder('never')->sortable(),
                Tables\Columns\ToggleColumn::make('enabled'),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('name')->label('Batch')
                    ->options(fn () => GiftCode::query()->distinct()->orderBy('name')->pluck('name', 'name')->all()),
            ])
            ->recordActions([EditAction::make(), DeleteAction::make()])
            ->toolbarActions([BulkActionGroup::make([DeleteBulkAction::make()])]);
    }

    public static function getPages(): array
    {
        return [
            'index' => Pages\ListGiftCodes::route('/'),
            'create' => Pages\CreateGiftCode::route('/create'),
            'edit' => Pages\EditGiftCode::route('/{record}/edit'),
        ];
    }
}
