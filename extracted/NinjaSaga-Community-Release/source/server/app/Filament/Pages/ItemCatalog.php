<?php

namespace App\Filament\Pages;

use App\Game\Support\GameData;
use App\Models\User;
use BackedEnum;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Filament\Tables;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use Illuminate\Pagination\LengthAwarePaginator;

/**
 * Every game item (3.3 and the ones ported from Ninja Sage) with the id to type into
 * rewards: gift codes, package bonus items, events.
 */
class ItemCatalog extends Page implements HasTable
{
    use InteractsWithTable;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?string $navigationLabel = 'Item Catalog';

    protected static string|\UnitEnum|null $navigationGroup = 'Classic server (3.3)';

    protected static ?string $title = 'Item Catalog';

    protected string $view = 'filament.pages.item-catalog';

    public const KINDS = [
        'weapons' => 'Weapon', 'back_items' => 'Back item', 'accessories' => 'Accessory',
        'body_sets_boy' => 'Clothing (boy)', 'body_sets_girl' => 'Clothing (girl)', 'hairs' => 'Hair',
        'items' => 'Item', 'skills' => 'Jutsu', 'pets' => 'Pet',
    ];

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(User::ROLE_ADMIN) ?? false;
    }

    /** @return array<string, array<string, mixed>> id => row */
    public static function rows(): array
    {
        static $rows = null;
        if ($rows !== null) {
            return $rows;
        }
        $rows = [];
        foreach (self::KINDS as $set => $label) {
            $ported = is_file($f = GameData::dir() . "/ns/$set.json") ? json_decode(file_get_contents($f), true) ?: [] : [];
            foreach (GameData::get($set) as $id => $x) {
                $rows[$id] = [
                    'id' => (string) $id,
                    'name' => (string) ($x['name'] ?? $id),
                    'kind' => $set,
                    'level' => (int) ($x['level'] ?? 0),
                    'tokens' => (int) ($x['crystal'] ?? $x['token'] ?? 0),
                    'gold' => (int) ($x['gold'] ?? 0),
                    'source' => isset($ported[$id]) ? 'ns' : '33',
                    'shop' => !empty($x['vendor']),
                    'effects' => self::effects($x['effect'] ?? null),
                ];
            }
        }

        return $rows;
    }

    /** "bleeding, add_dodge_reduction" from an item's effect list (skills keep a single effect object). */
    private static function effects(mixed $effect): string
    {
        if (!is_array($effect)) {
            return '';
        }
        $list = array_is_list($effect) ? $effect : [$effect];

        return implode(', ', array_filter(array_map(
            fn ($e) => is_array($e) && is_scalar($e['type'] ?? null) ? trim((string) $e['type']) : '', $list)));
    }

    public function table(Table $table): Table
    {
        return $table
            ->records(function (?string $search, ?string $sortColumn, ?string $sortDirection, ?array $filters, int|string $page, int|string $recordsPerPage): LengthAwarePaginator {
                $rows = collect(self::rows());
                if (filled($kind = $filters['kind']['value'] ?? null)) {
                    $rows = $rows->where('kind', $kind);
                }
                if (filled($source = $filters['source']['value'] ?? null)) {
                    $rows = $rows->where('source', $source);
                }
                if (filled($search)) {
                    $needle = mb_strtolower(trim($search));
                    $rows = $rows->filter(fn ($r) => str_contains(mb_strtolower($r['name']), $needle) || str_contains($r['id'], $needle));
                }
                if ($sortColumn) {
                    $rows = $rows->sortBy($sortColumn, SORT_NATURAL | SORT_FLAG_CASE, $sortDirection === 'desc');
                }
                $per = $recordsPerPage === 'all' ? max(1, $rows->count()) : (int) $recordsPerPage;

                return new LengthAwarePaginator($rows->forPage((int) $page, $per)->values(), $rows->count(), $per, (int) $page);
            })
            ->columns([
                Tables\Columns\TextColumn::make('id')->label('Reward id')->copyable()->copyMessage('Copied')->fontFamily('mono')->sortable(),
                Tables\Columns\TextColumn::make('name')->searchable()->sortable()->wrap(),
                Tables\Columns\TextColumn::make('kind')->badge()->formatStateUsing(fn ($state) => self::KINDS[$state] ?? $state),
                Tables\Columns\TextColumn::make('level')->sortable(),
                Tables\Columns\TextColumn::make('tokens')->sortable()->placeholder('-')->formatStateUsing(fn ($state) => $state ?: '-'),
                Tables\Columns\TextColumn::make('gold')->sortable()->formatStateUsing(fn ($state) => $state ?: '-'),
                Tables\Columns\TextColumn::make('source')->badge()
                    ->formatStateUsing(fn ($state) => $state === 'ns' ? 'Ninja Sage' : '3.3')
                    ->color(fn ($state) => $state === 'ns' ? 'info' : 'gray'),
                Tables\Columns\IconColumn::make('shop')->boolean()->label('In shop'),
                Tables\Columns\TextColumn::make('effects')->limit(60)->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                Tables\Filters\SelectFilter::make('kind')->options(self::KINDS),
                Tables\Filters\SelectFilter::make('source')->options(['33' => '3.3', 'ns' => 'Ninja Sage']),
            ])
            ->defaultPaginationPageOption(25);
    }
}
