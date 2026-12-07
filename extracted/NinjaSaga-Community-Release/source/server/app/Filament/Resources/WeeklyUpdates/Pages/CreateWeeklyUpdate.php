<?php

namespace App\Filament\Resources\WeeklyUpdates\Pages;

use App\Filament\Resources\WeeklyUpdates\WeeklyUpdateResource;
use App\Models\WeeklyUpdate;
use App\Support\WeeklyUpdates;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateWeeklyUpdate extends CreateRecord
{
    protected static string $resource = WeeklyUpdateResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        $ids = (array) ($data['bounty_ids'] ?? []);
        unset($data['bounty_ids']);
        $u = new WeeklyUpdate($data);
        $u->created_by = auth()->id();   // not fillable: always the signed-in staff member
        $u->save();
        WeeklyUpdates::attach($u, $ids);

        return $u;
    }

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('edit', ['record' => $this->getRecord()]);
    }
}
