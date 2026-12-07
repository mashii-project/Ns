<?php

namespace App\Filament\Resources\ActivityPosts\Pages;

use App\Filament\Resources\ActivityPosts\ActivityPostResource;
use Filament\Resources\Pages\ListRecords;

class ListActivityPosts extends ListRecords
{
    protected static string $resource = ActivityPostResource::class;
}
