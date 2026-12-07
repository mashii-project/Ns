<?php

namespace App\Game\Support;

use Illuminate\Database\Connection;
use Illuminate\Database\Query\Builder;
use Illuminate\Support\Facades\DB;

/**
 * The database of this game server (config database.connections.classic).
 * Website data (accounts, payments) stays on the default connection.
 */
final class GameDb
{
    public const CONNECTION = 'classic';

    public static function conn(): Connection
    {
        return DB::connection(self::CONNECTION);
    }

    public static function table(string $table): Builder
    {
        return self::conn()->table($table);
    }

    public static function transaction(callable $fn): mixed
    {
        return self::conn()->transaction($fn);
    }

    public static function statement(string $sql, array $bindings = []): bool
    {
        return self::conn()->statement($sql, $bindings);
    }
}
