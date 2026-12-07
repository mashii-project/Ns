<?php

namespace App\Filament\Resources\WeeklyUpdates\Pages;

use App\Filament\Resources\WeeklyUpdates\WeeklyUpdateResource;
use App\Models\WeeklyUpdate;
use App\Support\WeeklyUpdates;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;

/** Only drafts (WeeklyUpdateResource::canEdit): once published, the news says what it says. */
class EditWeeklyUpdate extends EditRecord
{
    protected static string $resource = WeeklyUpdateResource::class;

    protected function mutateFormDataBeforeFill(array $data): array
    {
        $data['bounty_ids'] = $this->record->bounties()->orderBy('id')->pluck('id')->map(fn ($id) => (int) $id)->all();

        return $data;
    }

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        $ids = (array) ($data['bounty_ids'] ?? []);
        unset($data['bounty_ids']);

        return DB::transaction(function () use ($record, $data, $ids) {
            $u = WeeklyUpdate::whereKey($record->getKey())->lockForUpdate()->first();
            if ($u === null || $u->isPublished()) {
                return $record->refresh();   // published meanwhile: nothing changes
            }
            $u->fill($data)->save();
            WeeklyUpdates::attach($u, $ids);

            return $u;
        });
    }

    protected function getHeaderActions(): array
    {
        return [...WeeklyUpdateResource::actions(), WeeklyUpdateResource::deleteAction()];
    }
}
