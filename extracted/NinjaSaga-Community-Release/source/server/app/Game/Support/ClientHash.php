<?php

namespace App\Game\Support;

/**
 * The checksum the client puts on data it trusts (ninjasaga.linkage.ClientLibrary).
 *
 *   getHash(key, s) = substr(sha1(s + SALT + key), hex(key[1]), 12)
 *
 * The server signs what it sends (character data, account data) and verifies
 * what the client signs. The salt is public (it ships in the client), so these
 * hashes only catch accidental corruption and naive tampering, never cheating:
 * every value that matters is decided on the server.
 */
final class ClientHash
{
    public const SALT = 'Vmn34aAciYK00Hen26nT01';

    public static function make(string $sessionKey, string $data): string
    {
        $offset = hexdec($sessionKey[1] ?? '0');

        return substr(sha1($data . self::SALT . $sessionKey), $offset, 12);
    }

    public static function check(string $sessionKey, string $data, mixed $hash): bool
    {
        return is_string($hash) && hash_equals(self::make($sessionKey, $data), $hash);
    }

    /** AS3 String(value) for the scalar types the server sends. */
    public static function str(mixed $v): string
    {
        return match (true) {
            $v === null => 'null',
            $v === true => 'true',
            $v === false => 'false',
            is_float($v) && floor($v) == $v && abs($v) < 1e15 => (string) (int) $v,
            is_array($v) => implode(',', array_map([self::class, 'str'], $v)), // Array.toString()
            default => (string) $v,
        };
    }
}
