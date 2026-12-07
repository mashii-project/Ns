<?php

namespace App\Game\Ui;

use App\Game\Events\Calendar;
use App\Game\Events\SideButtons;
use App\Models\Character;
use App\Models\User;
use App\Support\NewsArt;
use Carbon\CarbonInterface;

/**
 * Ninja Sage's Event Menu (id.ninjasage.features.EventMenu, ported to the client with its own
 * art): Seasonal Events (a page each: name, text, dates, Start), Main Events and Main Features
 * (eight icons a page). Every entry says what Start / its icon opens ("open"):
 *   gjui:<key>   a window of App\Game\Ui (Daily Gacha, Giveaway Center, a season event...)
 *   side         a game panel the calendar runs ("side": {panel, popup, cls, pay, ends})
 * "icon" is a frame of Ninja Sage's icon clip; an entry without one shows "item" (a reward icon).
 */
final class NsEventMenu
{
    /** Ninja Sage icon frames (EventMenu.swf, the icon clip of an entry). */
    private const ICONS = [
        'giveaway' => 'giveaway', 'gacha' => 'dailygacha', 'exotic' => 'exotic', 'league' => 'leaderboard',
        'dragon_hunt' => 'dragonhunt', 'dragon_gacha' => 'dragongacha', 'justice' => 'justicebadge',
        'monster' => 'monsterhunter', 'divine' => 'divinetree',
    ];

    /** Pictures for windows Ninja Sage opens from elsewhere (no Event Menu icon of its own). */
    private const IMAGES = [
        'spin' => 'gj/icons/ns_spin.png', // the SPIN button of its S-Mission map
        'fame' => 'gj/icons/ns_wall_of_fame.png', // the Fame button of its clan village
        'encyclopedia' => 'gj/icons/ns_encyclopedia.png', // the Encyclopedia building of its village
        'redeem' => 'gj/icons/ns_redeem_ticket.png', // the Redeem Ticket button of its Recharge screen
        'arenastat' => 'gj/icons/ns_arena_profile.png', // the Profile button of its Arena village
        'arenapreset' => 'gj/icons/ns_arena_preset.png', // the Preset button of its Arena village
        'pass' => 'gj/icons/ns_pass.png', // the Seasonal Pass (tools/ninjasage/pass_icon.py)
    ];

    /** Game panels that are features in Ninja Sage, with its icon for them (3.3's Wishing Tree is a
     * seasonal event: "divinetree" is Ninja Sage's own Divine Tree). */
    private const PANEL_FEATURES = [
        'popup_tail_pet' => 'tailedbeast',
    ];

    /** Windows that are event modes (Main Events); the rest are Main Features. */
    private const MAIN_EVENTS = ['spin', 'league', 'dragon_hunt', 'monster', 'spending', 'pass'];

    /** On the side bar of their own (Ninja Sage HUD buttons), not in the menu. */
    private const ON_SIDE_BAR = ['hub', 'welcome', 'market'];

    public static function data(Character $c, User $user): array
    {
        $seasonal = [];
        $events = [];
        $features = [];
        foreach (Panels::all($c, $user) as $key => $panel) {
            if (in_array($key, self::ON_SIDE_BAR, true) || !$panel->available() || ($card = $panel->hubCard()) === null) {
                continue;
            }
            if (str_starts_with($key, 'ev_') || str_starts_with($key, 'gacha_')) {
                $run = Calendar::run('gj.' . $key);
                $seasonal[] = ['name' => $panel->title(), 'desc' => (string) ($card['text'] ?? ''),
                    'date' => self::dates($run['start'] ?? null, $run['end'] ?? null), 'open' => 'gjui:' . $key,
                    'img' => NewsArt::banner('gj.' . $key)];
                continue;
            }
            $entry = ['name' => $panel->title(), 'open' => 'gjui:' . $key, 'icon' => self::ICONS[$key] ?? '', 'img' => self::IMAGES[$key] ?? '',
                'item' => (string) ($card['items'][0]['code'] ?? ''), 'new' => ($card['badge'] ?? '') === 'new'];
            if (in_array($key, self::MAIN_EVENTS, true)) {
                $events[] = $entry;
            } else {
                $features[] = $entry;
            }
        }
        foreach (SideButtons::calendarPanels() as $event => $side) {
            if ((int) $side['level'] > (int) $c->level) {
                continue;
            }
            $open = array_intersect_key($side, array_flip(['panel', 'popup', 'cls', 'pay', 'ends']));
            if (isset(self::PANEL_FEATURES[$side['panel']])) {
                $features[] = ['name' => $side['name'], 'open' => 'side', 'side' => $open, 'icon' => self::PANEL_FEATURES[$side['panel']], 'item' => ''];
            } else {
                $seasonal[] = ['name' => $side['name'], 'desc' => $side['desc'] ?? 'An event of the season: join before it ends!',
                    'date' => self::dates($side['start'] ?? null, $side['end'] ?? null), 'open' => 'side', 'side' => $open,
                    'img' => NewsArt::banner($event)];
            }
        }

        return ['seasonal' => $seasonal, 'event:permanent' => $events, 'features' => $features];
    }

    /** Ninja Sage's date line: "25/12 - 25/03, 2026". */
    private static function dates(?CarbonInterface $start, ?CarbonInterface $end): string
    {
        if (!$start) {
            return '';
        }
        if (!$end) {
            return 'From ' . $start->format('d/m, Y');
        }
        $last = $end->subSecond();

        return $start->format('d/m') . ' - ' . $last->format('d/m, Y');
    }
}
