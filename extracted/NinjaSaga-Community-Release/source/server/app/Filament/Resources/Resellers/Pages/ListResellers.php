<?php

namespace App\Filament\Resources\Resellers\Pages;

use App\Filament\Resources\Resellers\ResellerResource;
use App\Models\Reseller;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Illuminate\Database\Eloquent\Builder;

class ListResellers extends ListRecords
{
    protected static string $resource = ResellerResource::class;

    public function getTabs(): array
    {
        return [
            'pending' => Tab::make('Waiting for review')
                ->badge(Reseller::where('status', Reseller::PENDING)->count() ?: null)->badgeColor('warning')
                ->modifyQueryUsing(fn (Builder $query) => $query->where('status', Reseller::PENDING)),
            'approved' => Tab::make('Approved')->modifyQueryUsing(fn (Builder $query) => $query->where('status', Reseller::APPROVED)),
            'all' => Tab::make('All'),
        ];
    }

    public function getDefaultActiveTab(): string|int|null
    {
        return Reseller::where('status', Reseller::PENDING)->exists() ? 'pending' : 'approved';
    }
}
