<?php

namespace App\Game\Events;

/**
 * Extra drops of running events in the regular game modes (Hunting House, S-grade
 * missions, Eudemon Garden, PvE). An event lists them in config events.play.<key>.drops:
 *   'hunting' => [['item1145'], [3, 6]]   one of these items, min..max of it per win.
 */
final class EventDrops
{
    /** @return string[] item ids, one entry per piece ("item1145", "item1145", ...) */
    public static function roll(string $source): array
    {
        $out = [];
        foreach (Calendar::running() as $key => $occ) {
            $drop = EventSeeder::play($key)['drops'][$source] ?? null;
            if (!$drop || empty($drop[0])) {
                continue;
            }
            $items = array_values((array) $drop[0]);
            [$min, $max] = array_pad(array_map('intval', (array) ($drop[1] ?? [1, 1])), 2, 1);
            $item = $items[random_int(0, count($items) - 1)];
            for ($i = 0, $n = random_int(max(0, $min), max($min, $max)); $i < $n; $i++) {
                $out[] = $item;
            }
        }

        return $out;
    }
}
