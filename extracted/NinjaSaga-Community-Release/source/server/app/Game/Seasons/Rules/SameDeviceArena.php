<?php

namespace App\Game\Seasons\Rules;

use App\Game\Seasons\Devices;
use App\Game\Support\GameDb;
use App\Models\SeasonAudit;
use Illuminate\Support\Collection;

/**
 * Arena: rated wins against another character of the same account, or of an account used on the
 * same device, give no season points (the rating each one gave, pvp_battles.points; older matches
 * by the rating table).
 */
final class SameDeviceArena extends Rule
{
    public const KEY = 'same_device_pvp';

    public static function title(): string
    {
        return 'Wins against an account on the same device';
    }

    public static function scan(SeasonAudit $audit, Collection $entries): array
    {
        $byCharacter = $entries->where('subject_type', 'character')->keyBy('subject_id');
        $battles = GameDb::table('pvp_battles')->where('season', (int) $audit->ref)->where('rated', true)->orderBy('id')
            ->get(['id', 'type', 'team_a', 'team_b', 'winners', 'points', 'created_at'])
            ->map(fn ($b) => [$b, array_map('intval', (array) json_decode((string) $b->team_a, true)),
                array_map('intval', (array) json_decode((string) $b->team_b, true)), array_map('intval', (array) json_decode((string) $b->winners, true))]);
        $devices = new Devices($battles->flatMap(fn ($m) => [...$m[1], ...$m[2]])->all());
        $cfg = config('game.pvp');

        $found = [];
        foreach ($battles as [$b, $a, $other, $winners]) {
            $points = (array) json_decode((string) ($b->points ?? ''), true);
            foreach ($winners as $w) {
                $entry = $byCharacter[$w] ?? null;
                if ($entry === null) {
                    continue;
                }
                $opponents = in_array($w, $a, true) ? $other : $a;
                $alt = collect($opponents)->first(fn ($o) => $devices->shared($w, (int) $o));
                if ($alt === null) {
                    continue;
                }
                $gain = isset($points[$w]) ? (int) $points[$w]
                    : (int) $cfg['rating']['win'] * ($b->type === 'tournament' ? (int) $cfg['tournament']['rating_multiplier'] : 1);
                $found[$entry->id]['points'] = ($found[$entry->id]['points'] ?? 0) + max(0, $gain);
                $found[$entry->id]['items'][] = ['battle' => (int) $b->id, 'at' => (string) $b->created_at, 'opponent' => $devices->name((int) $alt), 'points' => max(0, $gain)];
            }
        }

        return self::collect($found);
    }
}
