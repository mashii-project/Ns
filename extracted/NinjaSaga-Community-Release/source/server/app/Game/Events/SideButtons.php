<?php

namespace App\Game\Events;

use App\Game\Support\Deals;
use App\Game\Support\MonthlyPackage;
use App\Game\Ui\Panels;
use App\Models\Character;
use App\Models\User;

/**
 * The buttons on the map side bar (extraData.gj_side, read by the patched
 * Main.updateMapSideBtn): Ninja Sage's HUD column. Events (its Event Menu, where the game
 * panels the calendar runs are listed, calendarPanels()), Special Deals, Welcome Event,
 * Limited Store, Discord and the monthly package, each with Ninja Sage's own picture. Only buttons
 * listed here are shown, so a button whose panel or service is missing never appears.
 *
 * Running game_events rows with a game panel put it in the Event Menu through params:
 *   {"panel": "Halloween_2016", "tip": "Halloween", "level": 10}
 *   popup panels add "popup": true and "cls": "ninjasaga.linkage.Class".
 * "ends" (the run's last day) replaces the outdated "Ends in:" line some offer panels carry.
 */
final class SideButtons
{
    /** Buttons the client knows (Main.GJ_SIDE_BTNS). */
    public const BUTTONS = [
        'sakura2020Btn', 'maskBtn', 'MysteriousMerchant_icon', 'kageskillBtn', 'Skill901_icon', 'Easter2020Btn',
        'Easter2018Btn', 'PackageBtn', 'event2017_icon', 'GodSnapBtn', 'TrialEmblemBtn', 'limitOfferBtn',
        'limitOffer20200826Btn', 'limitOffer20200805Btn', 'dailyRewardClaimMaintenanceBtn', 'dailyRewardClaimToken201802Btn',
        'untiyBtn', 'newYearPackage2016Btn',
    ];

    public static function forCharacter(Character $c, User $user): array
    {
        $out = [];
        // Ninja Sage's "Events" sign: its Event Menu (the client's port of it)
        $out['event2017_icon'] = ['nsmenu' => true, 'tip' => 'Events', 'level' => 1, 'isNew' => true, 'icon' => 'gj/icons/ns_events.png'];

        $deals = Calendar::running()[Deals::KEY] ?? null;
        if ($deals) {
            $p = $deals['params'];
            $out['limitOfferBtn'] = ['deals' => true, 'tip' => (string) ($p['tip'] ?? $deals['name']), 'level' => (int) ($p['level'] ?? 1),
                'isNew' => true, 'icon' => 'gj/icons/ns_special_deals.png'];
        }

        $panels = Panels::all($c, $user);
        foreach ([['welcome', 'dailyRewardClaimToken201802Btn', 'Welcome Event', 'ns_welcome_event'], ['market', 'MysteriousMerchant_icon', 'Limited Store', 'ns_limited_store']] as [$key, $button, $tip, $icon]) {
            $panel = $panels[$key] ?? null;
            if ($panel && $panel->available() && ($card = $panel->hubCard()) !== null) {
                $out[$button] = ['gjui' => $key, 'tip' => $tip, 'level' => 1, 'isNew' => ($card['badge'] ?? '') === 'new', 'icon' => "gj/icons/$icon.png"];
            }
        }
        // the Seasonal Pass while one runs (its own screen: the client opens it for "pass")
        if (($panels['pass'] ?? null)?->available()) {
            $out['limitOffer20200805Btn'] = ['gjui' => 'pass', 'tip' => $panels['pass']->title(), 'level' => 1, 'isNew' => true, 'icon' => 'gj/icons/ns_pass.png'];
        }
        // Ninja Sage HUD buttons shown while their screen is available: Design Contest, Chunin
        // Packages (a Genin at the level cap) and the package sale (while it runs)
        foreach ([['contest', 'Skill901_icon', 'Design Contest', 'ns_contest_shop', false], ['chunin', 'kageskillBtn', 'Chunin Packages', 'ns_chunin_packages', true],
            ['packages', 'GodSnapBtn', 'Package', 'ns_elemental_package', true]] as [$key, $button, $tip, $icon, $new]) {
            $panel = $panels[$key] ?? null;
            if ($panel && $panel->available()) {
                $out[$button] = ['gjui' => $key, 'tip' => $tip, 'level' => 1, 'isNew' => $new, 'icon' => "gj/icons/$icon.png"];
            }
        }

        // Discord (App\Social\Discord), once players can link their account: linking and the daily
        // reward on the website; "New!" until linked, then while the daily reward waits
        if (($discord = \App\Social\Discord::gameButton($user)) !== null) {
            $out['untiyBtn'] = ['discord' => true, 'tip' => 'Discord rewards', 'level' => 1, 'isNew' => !$discord['linked'] || $discord['daily'],
                'icon' => 'gj/icons/ns_discord.png'];
        }

        // the monthly package: the button opens the game's own popup of the package the buyer chose
        // at the Store checkout (the oldest one this ninja lacks), else of the month's package
        $package = MonthlyPackage::PACKAGES[MonthlyPackage::openFor($c, $user)];
        $out['PackageBtn'] = [
            'popup' => true, 'panel' => $package[1], 'cls' => MonthlyPackage::POPUP_CLASS,
            'tip' => $package[2], 'level' => 1, 'isNew' => MonthlyPackage::waiting($c, $user),
        ];

        return $out;
    }

    /**
     * The game panels the calendar runs now (Halloween 2016, Tailed Beasts, Wishing Tree...),
     * for the Event Menu: key => {name, desc, panel, popup, cls, pay, level, start, end, ends}.
     */
    public static function calendarPanels(): array
    {
        $out = [];
        foreach (Calendar::running() as $key => $event) {
            $p = $event['params'];
            if ($key === Deals::KEY || empty($p['panel'])) {
                continue;
            }
            $run = Calendar::run($key);
            $out[$key] = array_filter([
                'name' => (string) ($p['tip'] ?? $event['name']),
                'desc' => isset($p['news']['summary']) ? (string) $p['news']['summary'] : null,
                'panel' => (string) $p['panel'],
                'popup' => !empty($p['popup']),
                'cls' => isset($p['cls']) ? (string) $p['cls'] : null,
                'pay' => !empty($p['pay']),
                'level' => (int) ($p['level'] ?? 1),
                'start' => $run['start'] ?? null,
                'end' => $run['end'] ?? null,
                // Last day of the run, for the "Ends in:" line of offer panels.
                'ends' => ($end = $run['end'] ?? null) ? $end->subSecond()->format('F j, Y') : null,
            ], fn ($v) => $v !== null);
        }

        return $out;
    }
}
