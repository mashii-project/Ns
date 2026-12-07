<?php

namespace App\Support;

use Illuminate\Support\Facades\Storage;

/**
 * Image addresses sent to the game client. The original data still points at
 * the old game's servers; the client must only ever load from our own site.
 */
class GameAssets
{
    /** Hosts of the original game. Anything there is served from our storage instead. */
    private const FOREIGN = ['ninjasage.id', 'ninjasage.test'];

    /**
     * Event banners and similar images: uploads live on the public disk under
     * events/. A file name on its own is looked up there too.
     */
    public static function eventImage(?string $url): ?string
    {
        $url = trim((string) $url);
        if ($url === '') {
            return null;
        }

        $host = strtolower((string) parse_url($url, PHP_URL_HOST));
        if ($host === '') {
            return Storage::disk('public')->url('events/' . basename(ltrim($url, '/')));
        }

        foreach (self::FOREIGN as $foreign) {
            if ($host === $foreign || str_ends_with($host, '.' . $foreign)) {
                return Storage::disk('public')->url('events/' . basename((string) parse_url($url, PHP_URL_PATH)));
            }
        }

        return $url;
    }
}
