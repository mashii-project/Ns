<?php

namespace App\Game\Events;

/**
 * Material House recipes that exist only while an event runs (e.g. the Halloween
 * prizes for Gold/Silver Pumpkin Treats). The client data library has no recipe for
 * them, so the patched Panel writes these into the client data (extraData.gj_forge)
 * and ForgeService accepts them while the event is on.
 */
final class EventForge
{
    /** id => "material:count,..." for every running event. */
    public static function recipes(): array
    {
        $out = [];
        foreach (array_keys(Calendar::running()) as $key) {
            foreach ((array) (EventSeeder::play($key)['forge'] ?? []) as $id => $recipe) {
                $out[(string) $id] = (string) $recipe;
            }
        }

        return $out;
    }

    /**
     * The running events with recipes, for the Material House (extraData.gj_forge_events):
     * [{name, panel, materials: ["item1009", ...]}]; their prizes come first and a material's
     * "Get it in" opens the event (play 'forge_panel', else the event button's panel).
     */
    public static function events(): array
    {
        $out = [];
        foreach (Calendar::running() as $key => $occ) {
            $play = EventSeeder::play($key);
            if (empty($play['forge'])) {
                continue;
            }
            $materials = [];
            foreach ((array) $play['forge'] as $recipe) {
                foreach (explode(',', (string) $recipe) as $part) {
                    $materials['item' . (int) explode(':', $part)[0]] = true;
                }
            }
            $out[] = [
                'name' => (string) $occ['name'],
                'panel' => (string) ($play['forge_panel'] ?? $occ['params']['panel'] ?? 'hunting_house'),
                'materials' => array_keys($materials),
            ];
        }

        return $out;
    }

    public static function recipe(string $id): ?string
    {
        return self::recipes()[$id] ?? null;
    }
}
