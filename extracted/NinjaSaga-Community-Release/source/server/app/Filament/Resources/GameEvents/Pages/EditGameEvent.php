<?php

namespace App\Filament\Resources\GameEvents\Pages;

use App\Filament\Resources\GameEvents\GameEventResource;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;

class EditGameEvent extends EditRecord
{
    protected static string $resource = GameEventResource::class;

    protected function getHeaderActions(): array
    {
        return [DeleteAction::make()];
    }

    /** Gameplay settings the form does not show (multipliers, slots...) are kept as they are. */
    protected function mutateFormDataBeforeSave(array $data): array
    {
        $data['params'] = array_replace((array) $this->record->params, (array) ($data['params'] ?? []));

        return $data;
    }
}
