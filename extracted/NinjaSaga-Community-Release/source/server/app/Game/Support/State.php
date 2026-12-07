<?php

namespace App\Game\Support;

use Illuminate\Support\Facades\DB;

/**
 * Small JSON values per character (character_states) or per account (user_states):
 * counters, daily claims, event progress. Keys are namespaced ("stats.battle").
 */
final class State
{
    public static function get(int $characterId, string $key, mixed $default = null): mixed
    {
        $v = GameDb::table('character_states')->where(['character_id' => $characterId, 'key' => $key])->value('value');

        return $v === null ? $default : json_decode($v, true);
    }

    public static function put(int $characterId, string $key, mixed $value): void
    {
        GameDb::table('character_states')->upsert(
            [['character_id' => $characterId, 'key' => $key, 'value' => json_encode($value), 'updated_at' => now()]],
            ['character_id', 'key'],
            ['value', 'updated_at'],
        );
    }

    /** Read-modify-write under a row lock (call inside a transaction for atomicity). */
    public static function update(int $characterId, string $key, callable $fn, mixed $default = null): mixed
    {
        return GameDb::transaction(function () use ($characterId, $key, $fn, $default) {
            $row = GameDb::table('character_states')->where(['character_id' => $characterId, 'key' => $key])->lockForUpdate()->value('value');
            $new = $fn($row === null ? $default : json_decode($row, true));
            self::put($characterId, $key, $new);

            return $new;
        });
    }

    public static function forget(int $characterId, string $key): void
    {
        GameDb::table('character_states')->where(['character_id' => $characterId, 'key' => $key])->delete();
    }

    public static function userGet(int $userId, string $key, mixed $default = null): mixed
    {
        $v = GameDb::table('user_states')->where(['user_id' => $userId, 'key' => $key])->value('value');

        return $v === null ? $default : json_decode($v, true);
    }

    public static function userPut(int $userId, string $key, mixed $value): void
    {
        GameDb::table('user_states')->upsert(
            [['user_id' => $userId, 'key' => $key, 'value' => json_encode($value), 'updated_at' => now()]],
            ['user_id', 'key'],
            ['value', 'updated_at'],
        );
    }

    /** Read-modify-write of an account value under a row lock (see update). */
    public static function userUpdate(int $userId, string $key, callable $fn, mixed $default = null): mixed
    {
        return GameDb::transaction(function () use ($userId, $key, $fn, $default) {
            $row = GameDb::table('user_states')->where(['user_id' => $userId, 'key' => $key])->lockForUpdate()->value('value');
            $new = $fn($row === null ? $default : json_decode($row, true));
            self::userPut($userId, $key, $new);

            return $new;
        });
    }
}
