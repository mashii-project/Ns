<?php

namespace App\Http\Controllers\Internal;

use App\Game\Support\PvpRecords;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\GameSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Calls from the PvP socket server (pvp-server) only: same machine and the shared
 * secret PVP_INTERNAL_SECRET. No session, cookies or CSRF.
 */
class PvpController extends Controller
{
    /** POST /internal/pvp/auth {sessionKey} -> the character signed in with that game session */
    public function auth(Request $request): JsonResponse
    {
        $this->guard($request);
        $session = GameSession::findValid((string) $request->input('sessionKey', ''));
        $character = $session?->character_id ? Character::find($session->character_id) : null;
        $user = $session?->user;
        if (!$session || !$character || !$user || (int) $character->user_id !== (int) $user->id || $user->isBanned()) {
            return response()->json(['ok' => false]);
        }

        return response()->json(['ok' => true, 'character' => [
            'id' => (int) $character->id,
            'name' => (string) $character->name,
            'level' => (int) $character->level,
            'rank' => (int) $character->rank,
            'gender' => (int) $character->gender,
            'userId' => (int) $user->id,
            'premium' => $user->isPremium(),
            'skills' => (string) $character->equipped_skills,
            'tickets' => PvpRecords::tickets((int) $character->id),
        ]]);
    }

    /** POST /internal/pvp/characters {ids: [...]} -> raw battle data of each character (+ equipped pet) */
    public function characters(Request $request): JsonResponse
    {
        $this->guard($request);
        $ids = array_slice(array_values(array_unique(array_map('intval', (array) $request->input('ids', [])))), 0, 6);
        $out = [];
        foreach (Character::whereIn('id', $ids)->get() as $c) {
            $pet = \App\Models\CharacterPet::where('character_id', $c->id)->where('equipped', true)->first();
            $out[(string) $c->id] = [
                'raw' => \App\Game\Support\CharacterPresenter::raw($c, str_repeat('0', 32), false),
                'pet' => $pet ? \App\Game\Support\CharacterPresenter::pet($pet) : null,
                'senjutsu' => \App\Game\Support\Senjutsu::all($c),
            ];
        }

        return response()->json(['ok' => true, 'characters' => $out]);
    }

    /** POST /internal/pvp/result {matchKey, type, mode, teams:{a,b}, winners, left, seconds} */
    public function result(Request $request): JsonResponse
    {
        $this->guard($request);

        return response()->json(['ok' => true, 'recorded' => \App\Game\Support\PvpRecords::record($request->all())]);
    }

    private function guard(Request $request): void
    {
        self::guardRequest($request);
    }

    /** Localhost + the shared secret, or 404. */
    public static function guardRequest(Request $request): void
    {
        $secret = (string) config('game.pvp.internal_secret');
        $local = in_array($request->ip(), ['127.0.0.1', '::1'], true);
        if (!$local || $secret === '' || !hash_equals($secret, (string) $request->header('X-Internal-Secret'))) {
            abort(404);
        }
    }
}
