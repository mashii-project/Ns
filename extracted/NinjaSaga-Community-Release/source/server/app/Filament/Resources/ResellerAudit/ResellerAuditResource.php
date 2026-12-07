<?php

namespace App\Filament\Resources\ResellerAudit;

use App\Filament\Concerns\StaffResource;
use App\Models\ResellerAudit;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/** The reseller audit log, read-only: codes, deliveries, redemptions, warnings, bans. */
class ResellerAuditResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ResellerAudit::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentList;

    protected static string|\UnitEnum|null $navigationGroup = 'Resellers';

    protected static ?string $navigationLabel = 'Audit log';

    protected static ?string $modelLabel = 'log entry';

    protected static ?int $navigationSort = 4;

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
        return $table
            ->defaultSort('id', 'desc')
            ->columns([
                Tables\Columns\TextColumn::make('created_at')->label('Time')->dateTime('d M Y H:i:s'),
                Tables\Columns\TextColumn::make('event')->badge()
                    ->color(fn (string $state) => str_contains($state, 'refused') || str_contains($state, 'near') || str_contains($state, 'offsite') || str_contains($state, 'ban') ? 'danger' : 'gray'),
                Tables\Columns\TextColumn::make('reseller_id')->label('Reseller'),
                Tables\Columns\TextColumn::make('request_id')->label('Request'),
                Tables\Columns\TextColumn::make('code_id')->label('Code'),
                Tables\Columns\TextColumn::make('actor_id')->label('By'),
                Tables\Columns\TextColumn::make('ip')->label('IP')->toggleable(),
                Tables\Columns\TextColumn::make('device')->label('Device')->limit(12)->toggleable(isToggledHiddenByDefault: true),
                Tables\Columns\TextColumn::make('data')->label('Details')->formatStateUsing(fn ($state) => json_encode($state))->limit(80)->wrap(),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('event')->options(fn () => ResellerAudit::query()->distinct()->orderBy('event')->pluck('event', 'event')->all()),
                Tables\Filters\Filter::make('reseller')
                    ->form([\Filament\Forms\Components\TextInput::make('reseller_id')->label('Reseller id')->numeric()])
                    ->query(fn ($query, array $data) => filled($data['reseller_id'] ?? null) ? $query->where('reseller_id', (int) $data['reseller_id']) : $query),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListResellerAudit::route('/')];
    }
}
