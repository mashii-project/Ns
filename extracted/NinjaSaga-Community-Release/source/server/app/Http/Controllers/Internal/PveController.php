<?php

namespace App\Http\Controllers\Internal;

use App\Game\Amf\GameError;
use App\Game\Pve\Pve;
use App\Http\Controllers\Controller;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Cooperative Hunting calls from pvp-server only (same guard as Internal\PvpController):
 * a room starting its battle (energy) and the battle result (rewards, score).
 */
class PveController extends Controller
{
    /** POST /internal/pve/quests -> {ok, quests: {quest: {enemy, level, energy: [create, join]}}, minLevel} */
    public function quests(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $out = [];
        foreach (Pve::questList() as $boss) {
            foreach ($boss['quest_obj'] as $q) {
                $full = Pve::quest((int) $q['quest']);
                $out[(string) $q['quest']] = ['enemy' => $full['enemy'], 'level' => (int) $full['level'], 'energy' => $q['energy']];
            }
        }

        return response()->json(['ok' => true, 'quests' => $out, 'minLevel' => (int) Pve::cfg()['min_level'], 'enabled' => !empty(Pve::cfg()['enabled'])]);
    }

    /** POST /internal/pve/start {quest, members: [host, ...]} -> {ok, enemy, level} | {ok: false, error} */
    public function start(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $members = array_slice(array_values(array_unique(array_map('intval', (array) $request->input('members', [])))), 0, 3);
        try {
            return response()->json(['ok' => true] + Pve::start((int) $request->input('quest'), $members));
        } catch (GameError $e) {
            return response()->json(['ok' => false, 'error' => $e->getMessage()]);
        }
    }

    /** POST /internal/pve/finish {matchKey, quest, members, stayed, won} -> {ok, reward: {id: [...]}, score: {id: n}} */
    public function finish(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $ids = fn ($key) => array_slice(array_values(array_map('intval', (array) $request->input($key, []))), 0, 3);
        try {
            $out = Pve::finish((string) $request->input('matchKey'), (int) $request->input('quest'), $ids('members'), $ids('stayed'), (bool) $request->input('won'));
        } catch (GameError $e) {
            return response()->json(['ok' => false, 'error' => $e->getMessage()]);
        }

        return response()->json(['ok' => true] + $out);
    }
}
