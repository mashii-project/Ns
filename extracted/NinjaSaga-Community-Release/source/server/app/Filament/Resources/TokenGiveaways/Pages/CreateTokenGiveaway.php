<?php

namespace App\Filament\Resources\TokenGiveaways\Pages;

use App\Filament\Resources\TokenGiveaways\TokenGiveawayResource;
use App\Models\TokenGiveaway;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateTokenGiveaway extends CreateRecord
{
    protected static string $resource = TokenGiveawayResource::class;

    protected function handleRecordCreation(array $data): Model
    {
        $g = new TokenGiveaway($data);
        $g->created_by = auth()->id();
        $g->save();

        return $g;
    }

    protected function getRedirectUrl(): string
    {
        return $this->getResource()::getUrl('view', ['record' => $this->getRecord()]);
    }
}
