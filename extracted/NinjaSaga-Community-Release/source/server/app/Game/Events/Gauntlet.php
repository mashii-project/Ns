<?php

namespace App\Game\Events;

use App\Game\Support\State;
use App\Models\Character;

/**
 * The Six-Element Gauntlet (wpn1596): six stone slots kept as the weapon's state
 * (client StateInventory, "stateInv": {"wpn_1596": "0,1,0,0,0,0"}; a 1 is an implanted
 * stone, the count of 1s is the Gauntlet level), and the daily cooldowns of God's Snap
 * and Unstoppable Rage in battle. Settings: config events.play.gauntlet.
 */
final class Gauntlet
{
    public const EVENT = 'gauntlet';
    private const GEMS = 'gauntlet.gems';          // [0|1 x6]
    private const USED = 'gauntlet.cooldowns';     // {snap: ts, rage: ts}

    public static function cfg(): array
    {
        return EventSeeder::play(self::EVENT);
    }

    /** @return int[] six 0/1 slots */
    public static function gems(Character $c): array
    {
        $g = array_map(fn ($v) => (int) $v ? 1 : 0, array_values((array) State::get($c->id, self::GEMS, [])));

        return array_slice(array_pad($g, 6, 0), 0, 6);
    }

    public static function setGem(Character $c, int $slot): array
    {
        $g = self::gems($c);
        $g[$slot - 1] = 1;
        State::put($c->id, self::GEMS, $g);

        return $g;
    }

    /** raw character "stateInv" (only when the Gauntlet is owned). */
    public static function stateInv(Character $c): ?array
    {
        $weapon = (string) (self::cfg()['weapon'] ?? 'wpn1596');
        if (!$c->inventory()->hasClientId($weapon)) {
            return null;
        }

        return [preg_replace('/^([a-z]+)(\d+)$/', '$1_$2', $weapon) => implode(',', self::gems($c))];
    }

    /** Seconds until God's Snap / Unstoppable Rage can be used again (extraData and updateGodSnap). */
    public static function cooldowns(Character $c): array
    {
        $used = (array) State::get($c->id, self::USED, []);
        $cd = (int) (self::cfg()['cooldown'] ?? 86400);
        $left = fn (string $k) => max(0, (int) ($used[$k] ?? 0) + $cd - time());

        return ['GodSnapCountDown' => $left('snap'), 'UnstoppableRageCountDown' => $left('rage')];
    }

    /** A use in battle starts the cooldown (only when it is not running already). */
    public static function use(Character $c, string $which): array
    {
        State::update($c->id, self::USED, function ($used) use ($c, $which) {
            $used = (array) $used;
            if (self::cooldowns($c)[$which === 'snap' ? 'GodSnapCountDown' : 'UnstoppableRageCountDown'] === 0) {
                $used[$which] = time();
            }

            return $used;
        }, []);

        return self::cooldowns($c);
    }
}
