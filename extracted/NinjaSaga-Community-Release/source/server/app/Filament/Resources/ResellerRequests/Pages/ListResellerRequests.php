<?php

namespace App\Filament\Resources\ResellerRequests\Pages;

use App\Filament\Resources\ResellerRequests\ResellerRequestResource;
use App\Models\ResellerRequest;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Illuminate\Database\Eloquent\Builder;

class ListResellerRequests extends ListRecords
{
    protected static string $resource = ResellerRequestResource::class;

    public function getTabs(): array
    {
        return [
            'staff' => Tab::make('Waiting for staff')
                ->badge(ResellerRequest::whereIn('status', [ResellerRequest::HOLD, ResellerRequest::DISPUTED])->count() ?: null)->badgeColor('danger')
                ->modifyQueryUsing(fn (Builder $query) => $query->whereIn('status', [ResellerRequest::HOLD, ResellerRequest::DISPUTED])),
            'open' => Tab::make('Open')->modifyQueryUsing(fn (Builder $query) => $query->where('status', ResellerRequest::OPEN)),
            'all' => Tab::make('All'),
        ];
    }

    public function getDefaultActiveTab(): string|int|null
    {
        return ResellerRequest::whereIn('status', [ResellerRequest::HOLD, ResellerRequest::DISPUTED])->exists() ? 'staff' : 'all';
    }
}
