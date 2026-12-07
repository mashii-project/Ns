<?php

namespace App\Support;

use Illuminate\Http\Request;

/** Rough device class from the User-Agent, used to send phones to the APK downloads. */
final class Device
{
    public static function isMobile(Request $request): bool
    {
        $ua = (string) $request->userAgent();

        return (bool) preg_match('/Android|iPhone|iPad|iPod|Mobile|Silk|Kindle|Opera Mini|IEMobile|BlackBerry|webOS/i', $ua);
    }

    public static function isAndroid(Request $request): bool
    {
        return stripos((string) $request->userAgent(), 'Android') !== false;
    }

    public static function isApple(Request $request): bool
    {
        return (bool) preg_match('/iPhone|iPad|iPod/i', (string) $request->userAgent());
    }
}
