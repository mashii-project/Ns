<?php

namespace App\Resellers;

use App\Models\GiftCode;
use Illuminate\Encryption\Encrypter;

/**
 * Reseller codes at rest: AES-256-GCM with a key of their own (derived from APP_KEY), opened
 * only when a code is delivered. The hash (keyed) finds a code without opening any.
 */
final class CodeVault
{
    private static function key(): string
    {
        return hash_hmac('sha256', 'genjutsu-reseller-codes', (string) config('app.key'), true);
    }

    public static function seal(string $code): string
    {
        return (new Encrypter(self::key(), 'aes-256-gcm'))->encryptString(GiftCode::normalize($code));
    }

    public static function open(string $sealed): string
    {
        return (new Encrypter(self::key(), 'aes-256-gcm'))->decryptString($sealed);
    }

    public static function hash(string $code): string
    {
        return hash_hmac('sha256', GiftCode::normalize($code), self::key());
    }
}
