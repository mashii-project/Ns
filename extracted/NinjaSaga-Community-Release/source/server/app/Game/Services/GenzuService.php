<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Events\EventBattles;

/**
 * GenzusEvent.getStoryStatus — Genzu's Chronicles (genzu_chronicles): four story chapters that
 * open one after another over the run of the "genzu_chronicles" event (not on the default
 * calendar); its buttons lead to the Hunting House and the Material House.
 */
class GenzuService
{
    public const EVENT = 'genzu_chronicles';

    /** -> story_status (chapters open, 1-4), reward_status */
    public function getStoryStatus(Context $ctx): array
    {
        $ctx->character();
        $run = EventBattles::occurrence(self::EVENT);
        $start = $run['start']->getTimestamp();
        $end = ($run['end'] ?? $run['start']->addDays(56))->getTimestamp();
        $part = (time() - $start) / max(1, $end - $start);

        return ['status' => 1, 'story_status' => min(4, 1 + (int) floor($part * 4)), 'reward_status' => 0];
    }
}
