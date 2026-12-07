<?php

namespace App\Http\Controllers\Internal;

use App\Game\Chat\Chat;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\GameSession;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * In-game chat calls from pvp-server only (same guard as Internal\PvpController).
 */
class ChatController extends Controller
{
    /** POST /internal/chat/auth {sessionKey} -> {ok, profile} of the character playing with that session */
    public function auth(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $session = GameSession::findValid((string) $request->input('sessionKey', ''));
        $c = $session?->character_id ? Character::with('user')->find($session->character_id) : null;
        if (!$session || !$c || !$session->user || (int) $c->user_id !== (int) $session->user->id || $session->user->isBanned()) {
            return response()->json(['ok' => false]);
        }

        return response()->json(['ok' => true, 'profile' => Chat::profile($c)]);
    }

    /** POST /internal/chat/profile {characterId} -> {ok, profile} (refresh: clan, friends, mute) */
    public function profile(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $c = Character::with('user')->find((int) $request->input('characterId'));
        if (!$c || !$c->user || $c->user->isBanned()) {
            return response()->json(['ok' => false]);
        }

        return response()->json(['ok' => true, 'profile' => Chat::profile($c)]);
    }

    /** POST /internal/chat/friends {characterId} -> {ok, friends: [{id, name, level}]} */
    public function friends(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);

        return response()->json(['ok' => true, 'friends' => Chat::friends((int) $request->input('characterId'))]);
    }

    /** POST /internal/chat/log {messages: [{channel, from, to, clanId, text}]} -> {ok, ids} */
    public function log(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);

        return response()->json(['ok' => true, 'ids' => Chat::log((array) $request->input('messages', []))]);
    }

    /** POST /internal/chat/history {channel, a, b} -> {ok, messages} */
    public function history(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $channel = (string) $request->input('channel');
        if (!in_array($channel, Chat::CHANNELS, true)) {
            return response()->json(['ok' => false]);
        }

        return response()->json(['ok' => true, 'messages' => Chat::history($channel, (int) $request->input('a'), (int) $request->input('b'),
            (int) (Chat::cfg()['history'] ?? 30))]);
    }

    /** POST /internal/chat/friend-request {from, to} -> {ok, message, accepted} */
    public function friendRequest(Request $request): JsonResponse
    {
        PvpController::guardRequest($request);
        $from = (int) $request->input('from');
        $to = (int) $request->input('to');
        $accepting = Chat::hasRequestFrom($from, $to);
        [$ok, $message] = Chat::friendRequest($from, $to);

        return response()->json(['ok' => $ok, 'message' => $message, 'accepted' => $ok && $accepting,
            'fromName' => (string) Character::whereKey($from)->value('name')]);
    }
}
