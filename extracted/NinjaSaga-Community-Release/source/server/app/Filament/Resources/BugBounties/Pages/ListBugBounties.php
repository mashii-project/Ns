<?php

namespace App\Filament\Resources\BugBounties\Pages;

use App\Filament\Resources\BugBounties\BugBountyResource;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListBugBounties extends ListRecords
{
    protected static string $resource = BugBountyResource::class;

    public function getSubheading(): ?string
    {
        return 'Confirmed bug reports and their Tokens. Paid ones are on the website\'s Bug Hunters list and in the next Weekly Update.';
    }

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
