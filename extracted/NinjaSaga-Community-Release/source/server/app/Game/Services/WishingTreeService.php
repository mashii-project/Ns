<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Events\EventSeeder;
use App\Game\Support\GameDb;
use App\Game\Support\Rewards;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\User;

/**
 * WishingTree.claimWishingTreeReward — the Wishing Tree (Panel_Sixth_Anniversary_2015_wishing_tree)
 * while the "wishing_tree" event runs, and all through the Anniversary Festival (Ninja Sage's
 * anniversary has its own tree: its prizes then, 'anniversary_prizes'): wishes a day per account
 * [free, emblem] (extraData.wishing_tree_time), each shakes one prize off the tree; gear the ninja
 * keeps once (back items, hair...) and has already is not drawn again.
 * Settings: config events.play.wishing_tree ('prizes' [reward, weight]; "L*n" = level x n).
 */
class WishingTreeService
{
    public const EVENT = 'wishing_tree';
    public const ANNIVERSARY = 'gj.ev_anniversary';
    private const KEY = 'wishing_tree';   // per account: {date, used}

    /** WishingTree.claimWishingTreeReward(key) -> update_inventory with the prize ("Get Reward") */
    public function claimWishingTreeReward(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        if (!self::out()) {
            throw new GameError('The Wishing Tree is not in bloom now. Watch the news for the next time!');
        }
        $cfg = EventSeeder::play(self::EVENT);
        $prizes = (array) (\App\Game\Events\Calendar::active(self::ANNIVERSARY) ? ($cfg['anniversary_prizes'] ?? $cfg['prizes']) : $cfg['prizes']);
        $wishes = self::wishes($user);
        $today = self::today();

        $granted = GameDb::transaction(function () use ($c, $user, $prizes, $wishes, $today) {
            State::userUpdate($user->id, self::KEY, function ($s) use ($wishes, $today) {
                $used = ($s['date'] ?? null) === $today ? (int) $s['used'] : 0;
                if ($used >= $wishes) {
                    throw new GameError($wishes > 1 ? 'No wishes left today. Come back tomorrow!' : 'No wishes left today. Ninja Emblem users can wish twice a day!');
                }

                return ['date' => $today, 'used' => $used + 1];
            });

            return Rewards::grant($c, [self::roll($c, $prizes)], 'wishing_tree');
        });

        return ['status' => 1, 'update_inventory' => Rewards::updateBlock($c, $granted)];
    }

    /** Is the tree out: its own run, or the Anniversary Festival's? */
    public static function out(): bool
    {
        return \App\Game\Events\Calendar::active(self::EVENT) || \App\Game\Events\Calendar::active(self::ANNIVERSARY);
    }

    /**
     * extraData.wishing_tree_rewards: the Reward List of the anniversary tree (its seven slots: four
     * other rewards, three secret ones; play.wishing_tree.anniversary_list); [] = the panel's own.
     */
    public static function shown(): array
    {
        return \App\Game\Events\Calendar::active(self::ANNIVERSARY)
            ? array_values((array) (EventSeeder::play(self::EVENT)['anniversary_list'] ?? []))
            : [];
    }

    /** extraData.wishing_tree_time: wishes left today (0 while the tree is not out). */
    public static function left(Character $c, User $user): int
    {
        if (!self::out()) {
            return 0;
        }
        $s = (array) State::userGet($user->id, self::KEY, []);
        $used = ($s['date'] ?? null) === self::today() ? (int) $s['used'] : 0;

        return max(0, self::wishes($user) - $used);
    }

    // ---------------------------------------------------------------------

    private static function wishes(User $user): int
    {
        return (int) ((array) (EventSeeder::play(self::EVENT)['wishes'] ?? [1, 2]))[$user->isPremium() ? 1 : 0];
    }

    private static function today(): string
    {
        return now(config('genjutsu.game_timezone'))->toDateString();
    }

    /** A weighted prize; "gold_L*400" = 400 gold per level; gear kept once and owned is left out. */
    private static function roll(Character $c, array $table): string
    {
        $table = array_values(array_filter($table, function ($row) use ($c) {
            $parsed = \App\Game\Support\Inventory::parse((string) $row[0]);

            return !($parsed && in_array($parsed[0], ['back', 'accessory', 'set', 'hair', 'skill'], true) && $c->inventory()->has($parsed[0], $parsed[1]));
        }));
        $pick = random_int(1, max(1, (int) array_sum(array_column($table, 1))));
        foreach ($table as [$reward, $weight]) {
            if (($pick -= (int) $weight) <= 0) {
                return preg_replace_callback('/L\*(\d+)/', fn ($m) => (string) ((int) $c->level * (int) $m[1]), (string) $reward);
            }
        }

        return 'gold_' . (int) $c->level * 100;
    }
}
