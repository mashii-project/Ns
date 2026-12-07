<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;

/**
 * Market Coins (3.3's MCoin, the HUD's M bar): an account balance on this game server, earned by
 * selling in the Market and bought with tokens in its Bank (App\Game\Ui\Panels\Market). Every change
 * reads and writes the balance under a row lock.
 */
final class MarketCoins
{
    public const KEY = 'market.coins';

    public static function balance(int $userId): int
    {
        return (int) State::userGet($userId, self::KEY, 0);
    }

    /**
     * Locks these accounts' balances, always in the same order (lowest account first), so two
     * transactions that touch the same two balances wait for each other instead of deadlocking.
     */
    public static function lock(array $userIds): void
    {
        $ids = array_values(array_unique(array_map('intval', $userIds)));
        sort($ids);
        GameDb::transaction(function () use ($ids) {
            foreach ($ids as $id) {
                self::lockRow($id);
            }
        });
    }

    /** Adds, or with a negative amount takes, under a row lock; never below zero. Returns the new balance. */
    public static function change(int $userId, int $delta, string $reason, ?\App\Models\Character $c = null): int
    {
        return GameDb::transaction(function () use ($userId, $delta, $reason, $c) {
            $have = self::lockRow($userId);
            if ($have + $delta < 0) {
                throw new GameError('Not enough Market Coin.');
            }
            State::userPut($userId, self::KEY, $have + $delta);
            if ($c !== null) {
                Ledger::record($c, $reason, 0, 0, ['mcoin' . ($delta >= 0 ? '+' : '') . $delta]);
            }

            return $have + $delta;
        });
    }

    /** The balance, read under a row lock (the row is made on the account's first coin). */
    private static function lockRow(int $userId): int
    {
        $read = fn () => GameDb::table('user_states')->where(['user_id' => $userId, 'key' => self::KEY])->lockForUpdate()->value('value');
        $value = $read();
        if ($value === null) {
            GameDb::table('user_states')->insertOrIgnore(['user_id' => $userId, 'key' => self::KEY, 'value' => '0', 'updated_at' => now()]);
            $value = $read();
        }

        return max(0, (int) json_decode((string) $value, true));
    }

    /** The client's fields (update_inventory, extraData): what the M bar shows. */
    public static function fields(int $userId): array
    {
        $n = self::balance($userId);

        return ['MCoin' => $n, 'totalMCoin' => $n];
    }
}
