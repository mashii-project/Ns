<?php

namespace App\Game\Services;

use App\Game\Amf\Context;

/**
 * Server clock and news shown by the client (DataParser.parseSystemData).
 * Item/skill/enemy data is NOT sent: the client reads it from data_library_en.swf.
 */
class SystemData
{
    /** SystemData.get(key, testVersion) -> { status, result: {...} } */
    public function get(Context $ctx): array
    {
        return ['status' => 1, 'result' => self::payload()];
    }

    /** SystemData.getCreateCharacter(key, testVersion) — the client parses the reply itself (no "result"). */
    public function getCreateCharacter(Context $ctx): array
    {
        return ['status' => 1] + self::payload();
    }

    public static function payload(): array
    {
        $now = time();

        return [
            'server_time' => $now,
            // start of the game day: the mission board shows a daily mission again only when its
            // last run is older than this (MissionPanel_2: time < currentDate)
            'current_date' => now(config('genjutsu.game_timezone'))->startOfDay()->getTimestamp(),
            'news' => (string) config('game.news', ''),
            'pvp_server_status' => PvpService::serverList(),
            'ads_path' => [],
            'special_ads' => [],
        ];
    }
}
