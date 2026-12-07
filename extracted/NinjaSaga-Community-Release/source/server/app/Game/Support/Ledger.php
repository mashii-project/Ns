<?php

namespace App\Game\Support;

use App\Models\Character;
use Illuminate\Support\Facades\DB;

/** Append-only audit trail of server-side currency and item changes (game_ledger). */
final class Ledger
{
    public static function record(Character $character, string $action, int $gold = 0, int $tokens = 0, array $items = []): void
    {
        GameDb::table('game_ledger')->insert([
            'user_id' => $character->user_id,
            'character_id' => $character->id,
            'action' => mb_substr($action, 0, 60),
            'gold' => $gold,
            'tokens' => $tokens,
            'items' => $items ? json_encode(array_values($items)) : null,
            'created_at' => now(),
        ]);
    }
}
