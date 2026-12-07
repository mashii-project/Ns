<?php

namespace App\Filament\Resources\TokenGiveaways\Pages;

use App\Filament\Resources\TokenGiveaways\TokenGiveawayResource;
use App\Models\TokenGiveaway;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;

/** Only while scheduled (TokenGiveawayResource::canEdit): once open, players joined on what it said. */
class EditTokenGiveaway extends EditRecord
{
    protected static string $resource = TokenGiveawayResource::class;

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        // opened meanwhile: nothing changes
        TokenGiveaway::whereKey($record->getKey())->where('status', 'scheduled')->update($data + ['updated_at' => now()]);

        return $record->refresh();
    }
}
