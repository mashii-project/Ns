<?php

namespace App\Filament\Resources\TokenGiveaways\Pages;

use App\Filament\Resources\TokenGiveaways\TokenGiveawayResource;
use App\Giveaways\TokenGiveaways;
use Filament\Actions\CreateAction;
use Filament\Resources\Pages\ListRecords;

class ListTokenGiveaways extends ListRecords
{
    protected static string $resource = TokenGiveawayResource::class;

    public function getSubheading(): ?string
    {
        return TokenGiveaways::notReady() ?? 'Giveaways open on Discord by themselves at their start and draw at their end.';
    }

    protected function getHeaderActions(): array
    {
        return [CreateAction::make()];
    }
}
