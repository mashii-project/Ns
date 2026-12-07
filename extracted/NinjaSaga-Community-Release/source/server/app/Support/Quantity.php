<?php

namespace App\Support;

/**
 * Validation for amounts and quantities sent by the game client.
 *
 * Every purchase, donation or conversion multiplies a price by a client value.
 * A negative or zero value turns a cost into a gain, so such values must be
 * rejected before any arithmetic.
 */
final class Quantity
{
    public const DEFAULT_MAX = 1_000_000;

    /**
     * A whole number in 1..$max, or null. Accepts ints, integral floats (AMF
     * sends numbers as doubles) and digit-only strings; rejects everything else.
     */
    public static function positive(mixed $value, int $max = self::DEFAULT_MAX): ?int
    {
        if (is_int($value)) {
            $n = $value;
        } elseif (is_float($value) && is_finite($value) && floor($value) === $value) {
            $n = (int) $value;
        } elseif (is_string($value) && preg_match('/^\d{1,10}$/', trim($value))) {
            $n = (int) trim($value);
        } else {
            return null;
        }

        return ($n >= 1 && $n <= $max) ? $n : null;
    }
}
