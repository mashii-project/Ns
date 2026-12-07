<?php

namespace App\Filament\Resources\TokenGiveaways\Pages;

use App\Filament\Resources\TokenGiveaways\TokenGiveawayResource;
use App\Giveaways\TokenGiveaways;
use App\Models\TokenGiveaway;
use App\Models\TokenGiveawayEntry;
use App\Models\TokenGiveawayWinner;
use App\Models\User;
use Filament\Actions\EditAction;
use Filament\Resources\Pages\ViewRecord;

/** One giveaway: its state on Discord, the winners with delivery, every entry with why the draw left it out. */
class ViewTokenGiveaway extends ViewRecord
{
    protected static string $resource = TokenGiveawayResource::class;

    protected string $view = 'filament.token-giveaway';

    public function getTitle(): string
    {
        return '#' . $this->record->id . ' · ' . $this->record->title;
    }

    /** @return array<string, mixed> */
    protected function getViewData(): array
    {
        /** @var TokenGiveaway $g */
        $g = $this->record;
        $entries = TokenGiveawayEntry::where('giveaway_id', $g->id)->orderByDesc('won')->orderBy('id')->limit(1000)->get();
        $winners = TokenGiveawayWinner::where('giveaway_id', $g->id)->orderBy('id')->get();
        $ids = $entries->pluck('user_id')->merge($winners->pluck('user_id'))->map(fn ($id) => (int) $id)->unique()->values()->all();

        return [
            'g' => $g,
            'tz' => (string) config('genjutsu.game_timezone'),
            'entries' => $entries,
            'total' => TokenGiveawayEntry::where('giveaway_id', $g->id)->count(),
            'winners' => $winners,
            'users' => User::whereIn('id', $ids)->pluck('username', 'id')->all(),
            'names' => TokenGiveaways::ninjaNames($ids),
            'notReady' => in_array($g->status, ['scheduled', 'open'], true) ? TokenGiveaways::notReady() : null,
            'discord' => TokenGiveaways::messageUrl($g),
        ];
    }

    protected function getHeaderActions(): array
    {
        return [EditAction::make(), ...TokenGiveawayResource::actions()];
    }
}
