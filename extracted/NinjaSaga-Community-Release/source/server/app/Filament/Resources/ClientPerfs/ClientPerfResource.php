<?php

namespace App\Filament\Resources\ClientPerfs;

use App\Filament\Concerns\StaffResource;
use App\Models\ClientPerf;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Table;

/**
 * The game's frame rate in players' browsers (ClientPerfController): who plays slowly, on which
 * renderer and graphics card. Read-only; rows older than 14 days go by themselves.
 */
class ClientPerfResource extends Resource
{
    use StaffResource;

    protected static ?string $model = ClientPerf::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedBolt;

    protected static string|\UnitEnum|null $navigationGroup = 'Settings';

    protected static ?string $navigationLabel = 'Client performance';

    protected static ?string $modelLabel = 'performance report';

    protected static ?int $navigationSort = 40;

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
                Tables\Columns\TextColumn::make('created_at')->label('When')->dateTime('d M Y H:i', $tz),
                Tables\Columns\TextColumn::make('user.username')->label('Account')->weight('bold')->searchable(),
                Tables\Columns\TextColumn::make('scene')->badge(),
                Tables\Columns\TextColumn::make('fps')->label('FPS')->numeric(1)
                    ->color(fn ($state) => (float) $state < 18 ? 'danger' : ((float) $state < 22 ? 'warning' : 'success')),
                Tables\Columns\TextColumn::make('worst_ms')->label('Longest frame')->suffix(' ms'),
                Tables\Columns\TextColumn::make('renderer')->badge(),
                Tables\Columns\TextColumn::make('quality'),
                Tables\Columns\IconColumn::make('touch')->label('Phone')->boolean(),
                Tables\Columns\TextColumn::make('gpu')->label('Graphics')->limit(40)->tooltip(fn (ClientPerf $r) => $r->gpu),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('scene')->options(['village' => 'Village', 'battle' => 'Battle', 'other' => 'Other']),
                Tables\Filters\SelectFilter::make('renderer')->options(['wgpu' => 'WGPU', 'webgl' => 'WebGL', 'webgpu' => 'WebGPU', 'canvas' => 'Canvas']),
                Tables\Filters\Filter::make('slow')->label('Below 18 FPS')->query(fn ($query) => $query->where('fps', '<', 18)),
            ]);
    }

    public static function getPages(): array
    {
        return ['index' => Pages\ListClientPerfs::route('/')];
    }
}
