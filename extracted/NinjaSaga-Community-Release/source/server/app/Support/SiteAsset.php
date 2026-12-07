<?php

namespace App\Support;

/**
 * URL of a built website asset (public/assets/manifest.json, written by
 * tools/site-build). Build with: npm --prefix tools/site-build run build
 */
final class SiteAsset
{
    /** @var array<string, string>|null */
    private static ?array $manifest = null;

    public static function url(string $name): string
    {
        if (self::$manifest === null) {
            $path = public_path('assets/manifest.json');
            self::$manifest = is_file($path) ? (array) json_decode((string) file_get_contents($path), true) : [];
        }

        return asset('assets/' . (self::$manifest[$name] ?? $name));
    }
}
