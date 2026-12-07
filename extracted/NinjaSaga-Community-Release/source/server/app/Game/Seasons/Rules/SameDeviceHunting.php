<?php

namespace App\Game\Seasons\Rules;

use App\Game\Seasons\Devices;
use App\Game\Support\GameDb;
use App\Models\SeasonAudit;
use Illuminate\Support\Collection;

/**
 * Cooperative Hunting: a party whose levels are far apart gets a score bonus (game.pve.gap_bonus).
 * When that party had another character of the same account, or of an account used on the same
 * device, the bonus part of the score does not count (pve_battles).
 */
final class SameDeviceHunting extends Rule
{
    public const KEY = 'same_device_pve';

    public static function title(): string
    {
        return 'Party bonus with an account on the same device';
    }

    public static function scan(SeasonAudit $audit, Collection $entries): array
    {
        $byCharacter = $entries->where('subject_type', 'character')->keyBy('subject_id');
        $battles = GameDb::table('pve_battles')->where('season', $audit->ref)->where('bonus', '>', 1)->orderBy('id')
            ->get(['id', 'members', 'scores', 'bonus', 'created_at'])
            ->map(fn ($b) => [$b, array_map('intval', (array) json_decode((string) $b->members, true)), (array) json_decode((string) $b->scores, true)]);
        $devices = new Devices($battles->flatMap(fn ($m) => $m[1])->all());

        $found = [];
        foreach ($battles as [$b, $members, $scores]) {
            foreach ($members as $m) {
                $entry = $byCharacter[$m] ?? null;
                $score = (int) ($scores[$m] ?? 0);
                if ($entry === null || $score <= 0) {
                    continue;
                }
                $alt = collect($members)->first(fn ($o) => $devices->shared($m, (int) $o));
                if ($alt === null) {
                    continue;
                }
                $extra = $score - (int) round($score / (float) $b->bonus);
                if ($extra <= 0) {
                    continue;
                }
                $found[$entry->id]['points'] = ($found[$entry->id]['points'] ?? 0) + $extra;
                $found[$entry->id]['items'][] = ['battle' => (int) $b->id, 'at' => (string) $b->created_at, 'opponent' => $devices->name((int) $alt), 'points' => $extra];
            }
        }

        return self::collect($found);
    }
}
