<?php

namespace App\Filament\Resources\PaymentOrders\Pages;

use App\Filament\Resources\PaymentOrders\PaymentOrderResource;
use App\Models\PaymentOrder;
use Filament\Resources\Pages\ListRecords;
use Filament\Schemas\Components\Tabs\Tab;
use Illuminate\Database\Eloquent\Builder;

class ListPaymentOrders extends ListRecords
{
    protected static string $resource = PaymentOrderResource::class;

    public function getTabs(): array
    {
        return [
            'all' => Tab::make('All orders'),
            'delivered' => Tab::make('Delivered')
                ->modifyQueryUsing(fn (Builder $query) => $query->where('status', PaymentOrder::STATUS_COMPLETED)),
            'problems' => Tab::make('Needs attention')
                ->badge(PaymentOrderResource::needsAttention(PaymentOrder::query())->count() ?: null)
                ->badgeColor('warning')
                ->modifyQueryUsing(fn (Builder $query) => PaymentOrderResource::needsAttention($query)),
        ];
    }

    public function getDefaultActiveTab(): string|int|null
    {
        return PaymentOrderResource::needsAttention(PaymentOrder::query())->exists() ? 'problems' : 'all';
    }
}
