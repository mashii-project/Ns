<?php

namespace App\Filament\Resources\BugBounties\Pages;

use App\Filament\Resources\BugBounties\BugBountyResource;
use App\Models\BugBounty;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Arr;

/** Only while pending (BugBountyResource::canEdit): a paid bounty is the record of what was paid. */
class EditBugBounty extends EditRecord
{
    protected static string $resource = BugBountyResource::class;

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        // paid meanwhile: nothing changes
        BugBounty::whereKey($record->getKey())->where('state', 'pending')
            ->update(Arr::only($data, (new BugBounty())->getFillable()) + ['updated_at' => now()]);

        return $record->refresh();
    }

    protected function getHeaderActions(): array
    {
        return [BugBountyResource::payAction(), BugBountyResource::deleteAction()];
    }

    protected function getRedirectUrl(): ?string
    {
        return $this->getResource()::getUrl('index');
    }
}
