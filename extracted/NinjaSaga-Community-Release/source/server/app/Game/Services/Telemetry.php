<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use Illuminate\Support\Facades\Log;

/**
 * Tracking and client error reports. Tracking calls are accepted and dropped;
 * error reports are kept (short) in the game log to help find client problems.
 */
class Telemetry
{
    public function ok(Context $ctx): array
    {
        return ['status' => 1];
    }

    public function report(Context $ctx): array
    {
        $parts = [];
        foreach (array_slice($ctx->args, 1, 6) as $a) {
            if (is_scalar($a)) {
                $parts[] = mb_substr((string) $a, 0, 600);
            }
        }
        // error reports (reportAmfError carries the call that failed) reach the live log, which keeps
        // warnings and up; the log dumps stay at info
        // (FileChecking.checkHackActivity is the routine file check of every login)
        $level = in_array($ctx->target, ['ReportService.reportLogDump', 'ReportService.submitData', 'ReportService.saveLog', 'FileChecking.checkHackActivity'], true) ? 'info' : 'warning';
        Log::channel('game')->log($level, 'client report', [
            'call' => $ctx->target,
            'user' => $ctx->user?->id,
            'char' => $ctx->character?->id,
            'data' => $parts,
        ]);

        return ['status' => 1];
    }
}
