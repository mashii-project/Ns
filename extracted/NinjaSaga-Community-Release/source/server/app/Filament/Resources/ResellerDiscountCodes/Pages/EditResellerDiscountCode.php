<?php

namespace App\Filament\Resources\ResellerDiscountCodes\Pages;

use App\Filament\Resources\ResellerDiscountCodes\ResellerDiscountCodeResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditResellerDiscountCode extends EditRecord
{
    protected static string $resource = ResellerDiscountCodeResource::class;

    protected function getHeaderActions(): array
    {
        return [DeleteAction::make()];
    }
}
