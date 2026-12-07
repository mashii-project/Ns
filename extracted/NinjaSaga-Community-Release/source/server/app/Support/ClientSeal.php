<?php

namespace App\Support;

/**
 * The sealed core of a protected client build (tools/client-build/protect.mjs): the game's
 * libraries open only with the build's key. The key is in no served file; a signed-in game
 * session gets it wrapped with its one-time sign-in token (the shell's Central.gjArm unwraps it).
 * The arithmetic here repeats protect.mjs `wrap` word for word.
 */
class ClientSeal
{
    private const WRAP = [0x47454E4A, 0x55545355, 0x4B455931, 0x00000001];

    private const M = 0xFFFFFFFF;

    /** The key of the build that is live, or null when that build is not sealed. */
    public static function key(): ?string
    {
        $build = WebClient::build();
        $file = (string) config('genjutsu.client.seal_file', base_path('../client/build/seal.json'));
        if (!$build || empty($build['sealed']) || !is_file($file)) {
            return null;
        }
        $seal = json_decode((string) file_get_contents($file), true);
        $key = is_array($seal) ? (string) ($seal['key'] ?? '') : '';
        // a key left over from another build opens nothing
        if (($seal['build'] ?? null) !== ($build['generated'] ?? '') || !preg_match('/^[0-9a-f]{32}$/', $key)) {
            return null;
        }

        return $key;
    }

    /** The live build's key for the game session that signs in with this token. */
    public static function forToken(string $token): ?string
    {
        $key = self::key();

        return $key === null ? null : self::wrap($key, $token);
    }

    public static function wrap(string $keyHex, string $token): string
    {
        $s = self::mix(self::WRAP, $token);
        $out = '';
        foreach (str_split($keyHex, 8) as $word) {
            $out .= sprintf('%08x', (hexdec($word) ^ self::next($s)) & self::M);
        }

        return $out;
    }

    private static function rotl(int $x, int $k): int
    {
        return (($x << $k) | ($x >> (32 - $k))) & self::M;
    }

    /** xoshiro128**: the next word; moves the state on. */
    private static function next(array &$s): int
    {
        $r = (self::rotl(($s[1] * 5) & self::M, 7) * 9) & self::M;
        $t = ($s[1] << 9) & self::M;
        $s[2] ^= $s[0];
        $s[3] ^= $s[1];
        $s[1] ^= $s[2];
        $s[0] ^= $s[3];
        $s[2] ^= $t;
        $s[3] = self::rotl($s[3], 11);

        return $r;
    }

    private static function mix(array $words, string $text): array
    {
        $s = [$words[0] ^ 0x9E3779B9, $words[1] ^ 0x85EBCA6B, $words[2] ^ 0xC2B2AE35, $words[3] ^ 0x27D4EB2F];
        for ($i = 0, $n = strlen($text); $i < $n; $i++) {
            $j = $i & 3;
            $x = self::rotl($s[$j] ^ ord($text[$i]), 5);
            $s[$j] = ($x * 9 + 0x7F4A7C15 + $s[($j + 1) & 3]) & self::M;
        }
        if (!($s[0] | $s[1] | $s[2] | $s[3])) {
            $s[0] = 1;
        }
        for ($i = 0; $i < 12; $i++) {
            self::next($s);
        }

        return $s;
    }
}
