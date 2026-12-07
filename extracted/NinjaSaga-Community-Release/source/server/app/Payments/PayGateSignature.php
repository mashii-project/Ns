<?php

namespace App\Payments;

/**
 * Checks the signature of a card gateway callback: X-PayGate-Signature is RSA-SHA256 (base64)
 * over our registered callback URL without its query, "?", then the query string exactly as
 * it arrived. The public key (resources/payments/paygate_callback_public_<id>.pem) is the
 * one published in the gateway's docs and SDK.
 */
final class PayGateSignature
{
    /** true: valid; false: wrong; null: signed with a key we do not have (then check another way). */
    public static function verify(string $registeredCallback, string $rawQuery, string $signature, string $keyId = 'v1'): ?bool
    {
        $pem = self::key($keyId === '' ? 'v1' : $keyId);
        if ($pem === null) {
            return null;
        }

        $raw = base64_decode(trim($signature), true);
        $base = substr($registeredCallback, 0, strcspn($registeredCallback, '?#'));
        $key = openssl_pkey_get_public($pem);
        if ($raw === false || $raw === '' || !preg_match('#^https?://[^/\s]+#i', $base) || $key === false) {
            return false;
        }

        $rawQuery = ltrim($rawQuery, '?');

        return openssl_verify($rawQuery === '' ? $base : "$base?$rawQuery", $raw, $key, OPENSSL_ALGO_SHA256) === 1;
    }

    private static function key(string $id): ?string
    {
        if (!preg_match('/^[A-Za-z0-9_-]{1,32}$/', $id)) {
            return null;
        }
        $path = config("payments.paygate_keys.$id") ?: resource_path("payments/paygate_callback_public_$id.pem");
        $pem = is_file($path) ? file_get_contents($path) : false;

        return is_string($pem) && str_contains($pem, 'BEGIN PUBLIC KEY') ? $pem : null;
    }
}
