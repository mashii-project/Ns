<?php

namespace App\Filament\Resources\EventRuns\Pages;

use App\Filament\Resources\EventRuns\EventRunResource;
use Filament\Resources\Pages\ListRecords;

class ListEventRuns extends ListRecords
{
    protected static string $resource = EventRunResource::class;
}
