<?php

namespace App\Filament\Resources\MarketListings\Pages;

use App\Filament\Resources\MarketListings\MarketListingResource;
use Filament\Resources\Pages\ListRecords;

class ListMarketListings extends ListRecords
{
    protected static string $resource = MarketListingResource::class;
}
