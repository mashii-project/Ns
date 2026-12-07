<?php

namespace App\Filament\Resources\ResellerDiscountCodes\Pages;

use App\Filament\Resources\ResellerDiscountCodes\ResellerDiscountCodeResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListResellerDiscountCodes extends ListRecords
{
    protected static string $resource = ResellerDiscountCodeResource::class;

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
