<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\ClientPerf;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\RateLimiter;

/**
 * POST /play/perf: the Play page's frame-rate report (site.js gjPerf; the game measures every 30 s).
 * One row per scene with the average fps and the longest frame, so the admin sees who plays slowly
 * and on which renderer and graphics card. Kept 14 days.
 */
class ClientPerfController extends Controller
{
    private const SCENES = ['village', 'battle', 'other'];

    public function store(Request $request): Response
    {
        $user = $request->user();
        $key = 'client-perf:' . $user->id;
        if (RateLimiter::tooManyAttempts($key, 3)) {
            return response()->noContent(429);
        }
        RateLimiter::hit($key, 300);

        $data = $request->validate([
            'rows' => ['required', 'array', 'max:30'],
            'rows.*.fps' => ['required', 'numeric', 'min:0', 'max:1000'],
            'rows.*.worst' => ['required', 'integer', 'min:0', 'max:600000'],
            'rows.*.scene' => ['required', 'in:' . implode(',', self::SCENES)],
            'renderer' => ['required', 'in:wgpu,webgl,webgpu,canvas'],
            'quality' => ['nullable', 'in:high,medium,low'],
            'gpu' => ['nullable', 'string', 'max:200'],
            'touch' => ['nullable', 'boolean'],
        ]);

        $now = now();
        foreach (collect($data['rows'])->groupBy('scene') as $scene => $rows) {
            ClientPerf::create([
                'user_id' => $user->id,
                'scene' => $scene,
                'fps' => round((float) $rows->avg('fps'), 1),
                'worst_ms' => (int) $rows->max('worst'),
                'renderer' => $data['renderer'],
                'quality' => $data['quality'] ?? null,
                'gpu' => isset($data['gpu']) ? mb_substr($data['gpu'], 0, 120) : null,
                'touch' => (bool) ($data['touch'] ?? false),
                'created_at' => $now,
            ]);
        }
        if (random_int(1, 50) === 1) {
            ClientPerf::where('created_at', '<', now()->subDays(14))->delete();
        }

        return response()->noContent();
    }
}
