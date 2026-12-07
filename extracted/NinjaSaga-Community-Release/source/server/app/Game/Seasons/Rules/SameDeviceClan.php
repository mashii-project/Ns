<?php

namespace App\Game\Seasons\Rules;

use App\Game\Seasons\Devices;
use App\Game\Support\GameDb;
use App\Models\SeasonAudit;
use Illuminate\Support\Collection;

/**
 * Clan wars: reputation from a won battle in which a defender was another character of the
 * attacker's account, or of an account used on the same device, does not count for the clan.
 */
final class SameDeviceClan extends Rule
{
    public const KEY = 'same_device_clan';

    public static function title(): string
    {
        return 'Reputation from battles against an account on the same device';
    }

    public static function scan(SeasonAudit $audit, Collection $entries): array
    {
        $clans = $entries->where('subject_type', 'clan')->keyBy('subject_id');
        if ($clans->isEmpty()) {
            return [];
        }
        $battles = GameDb::table('clan_battles')->where('season', (int) $audit->ref)->where('result', 1)->where('reputation', '>', 0)
            ->whereIn('clan_id', $clans->keys())->orderBy('id')->get(['id', 'character_id', 'clan_id', 'defenders', 'reputation', 'finished_at'])
            ->map(fn ($b) => [$b, array_values(array_filter(array_map('intval', explode(',', (string) $b->defenders))))]);
        $devices = new Devices($battles->flatMap(fn ($m) => [(int) $m[0]->character_id, ...$m[1]])->all());

        $found = [];
        foreach ($battles as [$b, $defenders]) {
            $alt = collect($defenders)->first(fn ($d) => $devices->shared((int) $b->character_id, $d));
            if ($alt === null) {
                continue;
            }
            $id = $clans[$b->clan_id]->id;
            $found[$id]['points'] = ($found[$id]['points'] ?? 0) + (int) $b->reputation;
            $found[$id]['items'][] = ['battle' => (int) $b->id, 'at' => (string) $b->finished_at, 'member' => $devices->name((int) $b->character_id),
                'opponent' => $devices->name($alt), 'points' => (int) $b->reputation];
        }

        return self::collect($found);
    }
}
