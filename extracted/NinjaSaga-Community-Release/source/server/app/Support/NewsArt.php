<?php

namespace App\Support;

/**
 * Pictures made from the game's art by tools/news-art (covers.mjs): a cover for every
 * news topic (public/img/news/<key>.jpg) and the Event Menu's seasonal banners
 * (client gj/ns/banners/<key>.jpg). covers.mjs lists what it made in public/img/news/index.json.
 */
final class NewsArt
{
    /** Topic of a post that is not about an event, by the words of its title and summary. */
    private const WORDS = [
        'gj.ev_halloween' => '/hallowe|pumpkin|spooky/',
        'gj.ev_christmas' => '/christmas|xmas|santa|winter/',
        'gj.ev_valentine' => '/valentine|chocolate/',
        'gj.ev_newyear' => '/new year|lucky god/',
        'gj.ev_summer' => '/summer|beach/',
        'offer.rabbit_boxing' => '/easter|bunny|rabbit/',
        'soccer_fever' => '/soccer|football|world cup/',
        'pvp_season' => '/\bpvp\b|arena|league|season/',
        'topic.clan' => '/\bclans?\b/',
        'kage9th' => '/\bkage\b|anniversar/',
        'double_xp' => '/\bxp\b|experience/',
        'hunting_special' => '/hunting|boss/',
        'offer.deals' => '/token|store|sale|discount|deal|package|offer|bonus/',
        'topic.welcome' => '/welcome|launch|grand opening|open beta/',
        'topic.update' => '/update|patch|maintenance|fix|feature|change/',
    ];

    private static ?array $index = null;

    /** Website path of the cover for a news post. */
    public static function coverFor(?string $source, string $text): string
    {
        $key = self::eventKey($source);
        if ($key === null || !self::has('covers', $key)) {
            $key = 'topic.default';
            $text = mb_strtolower($text);
            foreach (self::WORDS as $topic => $re) {
                if (preg_match($re, $text) && self::has('covers', $topic)) {
                    $key = $topic;
                    break;
                }
            }
        }

        return 'img/news/' . $key . '.jpg' . self::version();
    }

    /** Client asset path of a calendar event's Event Menu picture, or '' when it has none. */
    public static function banner(string $key): string
    {
        return self::has('banners', $key) ? 'gj/ns/banners/' . $key . '.jpg' . self::version() : '';
    }

    private static function version(): string
    {
        self::has('covers', '');

        return isset(self::$index['v']) ? '?v=' . rawurlencode((string) self::$index['v']) : '';
    }

    /** Calendar key of an automatic post (EventAnnouncer source keys). */
    private static function eventKey(?string $source): ?string
    {
        if ($source === null) {
            return null;
        }
        if (preg_match('/^[a-z0-9]+:event:(.+?):(?:result:)?\d{4}-\d{2}-\d{2}$/', $source, $m)) {
            return $m[1];
        }

        return preg_match('/^[a-z0-9]+:(?:pvp:season|season:pvp):/', $source) ? 'pvp_season' : null;
    }

    private static function has(string $list, string $key): bool
    {
        if (self::$index === null) {
            $file = public_path('img/news/index.json');
            self::$index = is_file($file) ? (array) json_decode((string) file_get_contents($file), true) : [];
            foreach (['covers', 'banners'] as $l) {
                self::$index[$l] = array_flip((array) (self::$index[$l] ?? []));
            }
        }

        return isset(self::$index[$list][$key]);
    }
}
