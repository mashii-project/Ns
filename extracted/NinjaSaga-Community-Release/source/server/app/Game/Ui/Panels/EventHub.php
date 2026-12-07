<?php

namespace App\Game\Ui\Panels;

use App\Game\Events\Calendar;
use App\Game\Events\SideButtons;
use App\Game\Support\Deals;
use App\Game\Ui\Panel;
use App\Game\Ui\Panels;

/**
 * The Events window (bottom menu "Events", like Ninja Sage's EventMenu): every system running
 * now in one place — the server-drawn windows (Welcome Login, Daily Gacha, Giveaways, ...) and
 * the calendar events with a side-bar button. Cards open them ('@open' / '@side' / '@deals'
 * are handled by the client itself).
 */
class EventHub extends Panel
{
    public function title(): string
    {
        return 'Events';
    }

    public function view(string $tab): array
    {
        $cards = [];
        foreach (Panels::all($this->c, $this->user) as $key => $panel) {
            if ($key !== 'hub' && ($card = $panel->hubCard()) !== null) {
                $cards[] = $card;
            }
        }
        $icons = (array) config('gjui.hub_icons');
        $side = SideButtons::forCharacter($this->c, $this->user);
        foreach (Calendar::running() as $key => $event) {
            $button = (string) ($event['params']['button'] ?? '');
            if ($button === '' || !isset($side[$button]) || (int) ($side[$button]['level'] ?? 1) > (int) $this->c->level) {
                continue;
            }
            $end = Calendar::run($key)['end'] ?? null;
            $ends = $end ? 'Ends in ' . self::span(self::left($end)) : '';
            if ($key === Deals::KEY) {
                // Special Deals first, with this week's first deal as its picture
                $run = Deals::current();
                $deal = ($run['deals'] ?? [])[0] ?? null;
                array_unshift($cards, $this->card([(string) ($deal['items'][0] ?? 'token100')], (string) ($event['params']['tip'] ?? $event['name']),
                    $run ? 'New deals in ' . self::span(self::left($run['end'])) : '', $this->button('Open', '@deals', '', '', 'gold')));
            } else {
                $cards[] = $this->card([(string) ($icons[$key] ?? 'token100')], (string) ($event['params']['tip'] ?? $event['name']),
                    $ends, $this->button('Open', '@side', $button));
            }
            unset($side[$button]);
        }
        if (isset($side['PackageBtn'])) {
            $cards[] = $this->card([(string) ($icons['monthly_package'] ?? 'item503')], (string) $side['PackageBtn']['tip'],
                'Free with a Ninja Emblem or ' . number_format((int) config('game.monthly_package.min_tokens')) . '+ tokens. Choose yours in the Store',
                $this->button('Open', '@side', 'PackageBtn'), !empty($side['PackageBtn']['isNew']) ? 'new' : '');
        }

        return [
            'info' => 'Everything running in the village right now.',
            'stats' => '',
            'ends' => 0,
            'cols' => 4,
            'cards' => $cards,
        ];
    }

    /** Does something wait in the Events window (a gift, a free spin, a raffle to join)? */
    public static function alert(\App\Models\Character $c, \App\Models\User $user): bool
    {
        foreach (Panels::all($c, $user) as $key => $panel) {
            if ($key !== 'hub' && ($panel->hubCard()['badge'] ?? '') === 'new') {
                return true;
            }
        }

        return false;
    }

    private static function span(int $s): string
    {
        return $s >= 86400 ? intdiv($s, 86400) . 'd ' . intdiv($s % 86400, 3600) . 'h' : intdiv($s, 3600) . 'h ' . intdiv($s % 3600, 60) . 'm';
    }
}
