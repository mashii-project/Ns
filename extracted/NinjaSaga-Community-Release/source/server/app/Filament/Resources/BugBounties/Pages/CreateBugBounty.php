<?php

namespace App\Filament\Resources\BugBounties\Pages;

use App\Filament\Resources\BugBounties\BugBountyResource;
use App\Models\BugBounty;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateBugBounty extends CreateRecord
{
    protected static string $resource = BugBountyResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        $b = new BugBounty($data);
        $b->created_by = auth()->id();   // not fillable: always the signed-in staff member
        $b->save();

        return $b;
    }

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('index');
    }
}
