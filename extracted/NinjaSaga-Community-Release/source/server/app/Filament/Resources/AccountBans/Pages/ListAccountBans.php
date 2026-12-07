<?php

namespace App\Filament\Resources\AccountBans\Pages;

use App\Filament\Resources\AccountBans\AccountBanResource;
use Filament\Resources\Pages\ListRecords;

class ListAccountBans extends ListRecords
{
    protected static string $resource = AccountBanResource::class;
}
