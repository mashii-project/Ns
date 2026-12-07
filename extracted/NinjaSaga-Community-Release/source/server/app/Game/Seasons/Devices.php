<?php

namespace App\Game\Seasons;

use App\Game\Support\GameDb;
use Illuminate\Support\Facades\DB;

/**
 * Who plays on the same device, for the season rules: the browser marks each account has used
 * (user_traces, written by the website's RecordTrace middleware) and the owner of each character.
 */
final class Devices
{
    /** @var array<int, array<string, true>> user id => device marks */
    private array $marks = [];

    /** @var array<int, int> character id => user id */
    private array $owners = [];

    /** @var array<int, string> character id => name */
    private array $names = [];

    /** @param int[] $characterIds */
    public function __construct(array $characterIds)
    {
        $ids = array_values(array_unique(array_filter(array_map('intval', $characterIds))));
        foreach (array_chunk($ids, 500) as $chunk) {
            foreach (GameDb::table('characters')->whereIn('id', $chunk)->get(['id', 'user_id', 'name']) as $c) {
                $this->owners[(int) $c->id] = (int) $c->user_id;
                $this->names[(int) $c->id] = (string) $c->name;
            }
        }
        foreach (array_chunk(array_values(array_unique($this->owners)), 500) as $chunk) {
            foreach (DB::table('user_traces')->whereIn('user_id', $chunk)->where('device', '!=', '')->get(['user_id', 'device']) as $t) {
                $this->marks[(int) $t->user_id][(string) $t->device] = true;
            }
        }
    }

    public function owner(int $characterId): ?int
    {
        return $this->owners[$characterId] ?? null;
    }

    public function name(int $characterId): string
    {
        return $this->names[$characterId] ?? '#' . $characterId;
    }

    /** Two characters of one account, or of two accounts used on the same device. */
    public function shared(int $a, int $b): bool
    {
        $ua = $this->owners[$a] ?? null;
        $ub = $this->owners[$b] ?? null;
        if ($ua === null || $ub === null || $a === $b) {
            return false;
        }

        return $ua === $ub || (bool) array_intersect_key($this->marks[$ua] ?? [], $this->marks[$ub] ?? []);
    }
}
