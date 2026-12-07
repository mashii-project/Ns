<?php

namespace App\Game\Events;

use App\Models\Character;
use App\Models\User;

/**
 * Odin's Trial (Father's Day 2015): battle drops of a win. Settings: config events.play.fathersday2015.
 */
final class FathersDay2015
{
    public const EVENT = 'fathersday2015';

    public static function cfg(): array
    {
        return EventSeeder::play(self::EVENT);
    }

    /** Gungnir Fragments always, Holy Thunder by chance ("item879_3", "item880_1"). */
    public static function battleDrops(Character $c, User $user, array $cfg): array
    {
        [$fragment, [$fMin, $fMax]] = $cfg['fragment'];
        [$thunder, [$tMin, $tMax], $chance] = $cfg['thunder'];
        $items = [$fragment . '_' . random_int((int) $fMin, (int) $fMax)];
        if (random_int(1, 100) <= (int) $chance) {
            $items[] = $thunder . '_' . random_int((int) $tMin, (int) $tMax);
        }

        return $items;
    }
}
