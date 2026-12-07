<?php

namespace App\Support;

use Illuminate\Support\Facades\DB;

/**
 * Atomic balance changes for tokens (users.tokens) and gold (characters.gold).
 *
 * A debit is a single conditional UPDATE: it only applies when the balance
 * covers the amount, so two concurrent requests can never spend the same
 * balance twice and a balance can never go negative.
 */
final class Wallet
{
    public static function debitTokens(int $userId, int $amount): bool
    {
        if ($amount < 1) {
            return false;
        }

        return DB::table('users')
            ->where('id', $userId)
            ->where('tokens', '>=', $amount)
            ->decrement('tokens', $amount) === 1;
    }

    public static function debitGold(int $characterId, int $amount): bool
    {
        if ($amount < 1) {
            return false;
        }

        return DB::table('characters')
            ->where('id', $characterId)
            ->where('gold', '>=', $amount)
            ->decrement('gold', $amount) === 1;
    }
}
