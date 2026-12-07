<?php

namespace App\Filament\Resources\WeeklyUpdates\Pages;

use App\Filament\Resources\WeeklyUpdates\WeeklyUpdateResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListWeeklyUpdates extends ListRecords
{
    protected static string $resource = WeeklyUpdateResource::class;

    public function getSubheading(): ?string
    {
        return 'The weekly news of fixes and new content with the bug hunters, and a Token gift for every active player.';
    }

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
