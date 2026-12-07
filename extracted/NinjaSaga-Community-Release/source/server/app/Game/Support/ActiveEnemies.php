<?php

namespace App\Game\Support;

use App\Game\Events\Calendar;
use App\Game\Ui\Panels\SeasonEvent;

/**
 * extraData.activeEnemy: the event enemies a player can meet now.
 *
 * Gear, jutsu and items of the data library can carry an "extra effect" against named event
 * enemies (the Azure Dragon Blade burns the Azure Dragon; 246 entries, 220 of them back items).
 * The battle applies it whenever such an enemy is fought; the tooltip shows it only while one of
 * the enemies is in this list (TooltipData.getItemTooltip). The 3.3 client reads the list without
 * checking it is there: without it the tooltip threw, so no tooltip came up for these entries and
 * every screen that draws them through Item.getDisplayData (reward lists, the Encyclopedia) left
 * their cell empty.
 */
final class ActiveEnemies
{
    /** The sets whose entries can carry an extra effect. */
    private const SETS = ['weapons', 'back_items', 'accessories', 'skills', 'items'];

    /** @return list<string> the enemies some extra effect names that can be fought now */
    public static function ids(): array
    {
        $named = self::named();
        if ($named === []) {
            return [];
        }
        $met = [];
        // season events on Ninja Sage's bosses (gamedata ns/events.json), while they run
        foreach (array_keys(Calendar::running()) as $key) {
            if (str_starts_with($key, 'gj.ev_') && ($ns = SeasonEvent::ns(substr($key, 3)))) {
                $met[] = array_column((array) $ns['bosses'], 'enemies');
            }
        }
        // the Hunting House: its zones every day, its event bosses while that event runs
        $met[] = (array) config('game.hunting.zones');
        if ($special = Calendar::current('hunting_special')) {
            $met[] = (array) ($special['params']['bosses'] ?? []) ?: (array) config('game.hunting.special_bosses');
        }
        $ids = [];
        array_walk_recursive($met, function ($id) use (&$ids) {
            $ids[(string) $id] = true;
        });

        return array_values(array_filter($named, fn (string $id) => isset($ids[$id])));
    }

    /** @return list<string> every enemy an extra effect of the game data names */
    public static function named(): array
    {
        static $named = null;
        if ($named === null) {
            $ids = [];
            foreach (self::SETS as $set) {
                foreach (GameData::get($set) as $entry) {
                    foreach ((array) ($entry['extra_effect']['enemy'] ?? []) as $id) {
                        $ids[(string) $id] = true;
                    }
                }
            }
            $named = array_keys($ids);
            sort($named);
        }

        return $named;
    }
}
