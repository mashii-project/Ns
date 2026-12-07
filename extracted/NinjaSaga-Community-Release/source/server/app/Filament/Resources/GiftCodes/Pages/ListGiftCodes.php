<?php

namespace App\Filament\Resources\GiftCodes\Pages;

use App\Filament\Resources\GiftCodes\GiftCodeResource;
use App\Models\GiftCode;
use Filament\Actions\Action;
use Filament\Actions\CreateAction;
use Filament\Forms;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ListRecords;
use Filament\Support\Icons\Heroicon;

class ListGiftCodes extends ListRecords
{
    protected static string $resource = GiftCodeResource::class;

    protected function getHeaderActions(): array
    {
        return [
            CreateAction::make(),
            // Many single-use codes at once (giveaways): filter the table by the batch name to copy them.
            Action::make('batch')
                ->label('Generate batch')
                ->icon(Heroicon::OutlinedSquare3Stack3d)
                ->color('gray')
                ->schema([
                    Forms\Components\TextInput::make('name')->label('Batch name')->required()->maxLength(100),
                    Forms\Components\TextInput::make('count')->label('Number of codes')->numeric()->required()->minValue(1)->maxValue(500)->default(10),
                    GiftCodeResource::rewardsField(),
                    Forms\Components\TextInput::make('min_level')->label('From level')->numeric()->minValue(1)->maxValue(100)->default(1)->required(),
                    Forms\Components\DateTimePicker::make('expires_at')->label('Expires')->seconds(false),
                ])
                ->action(function (array $data): void {
                    $made = 0;
                    for ($i = 0; $i < (int) $data['count']; $i++) {
                        $code = new GiftCode([
                            'name' => $data['name'],
                            'code1' => GiftCode::randomPart(8),
                            'code2' => GiftCode::randomPart(16),
                            'rewards' => array_values($data['rewards']),
                            'max_uses' => 1,
                            'min_level' => (int) $data['min_level'],
                            'enabled' => true,
                            'expires_at' => $data['expires_at'] ?? null,
                        ]);
                        $code->save();
                        $made++;
                    }
                    Notification::make()->title("$made gift codes made")->body('Filter the list by the batch "' . $data['name'] . '" to copy them.')->success()->send();
                }),
        ];
    }
}
