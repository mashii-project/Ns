<?php

namespace App\Http\Controllers\Site;

use App\Game\Amf\GameError;
use App\Game\Support\GameRequests;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Models\CharacterFriend;
use App\Models\GameSession;
use App\Support\GameServers;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Cookie;
use Illuminate\View\View;
use Symfony\Component\HttpFoundation\Response;

class PlayController extends Controller
{
    /** Play: choose a game server first (what each one is, how many play it now). */
    public function play(Request $request): View|RedirectResponse
    {
        // With one open server there is nothing to choose: straight into the game.
        $open = GameServers::enabled();
        if (count($open) === 1) {
            return redirect()->route('site.play.server', ['server' => array_key_first($open)] + $request->query());
        }
        $servers = [];
        foreach ((array) config('genjutsu.servers') as $key => $info) {
            $servers[$key] = ['key' => $key, 'enabled' => !empty($info['enabled']), 'online' => self::online($key)] + $info;
        }

        return view('site.play-select', ['servers' => $servers, 'last' => GameServers::resolve($request)]);
    }

    /** The web client of one server: the game is played in the browser on every device. */
    public function server(Request $request, string $server): View|RedirectResponse
    {
        if (!GameServers::get($server)) {
            return redirect()->route('site.play')->withErrors(['play' => 'This server is not open yet.']);
        }
        Cookie::queue(GameServers::COOKIE, $server, 60 * 24 * 365);
        if (\App\Support\GameMaintenance::blocks($request->user()?->id)) {
            return view('site.play', ['client' => null, 'server' => GameServers::get($server), 'maintenance' => \App\Support\GameMaintenance::message()]);
        }

        return view('site.play', ['client' => $server === 'classic' ? \App\Support\WebClient::config() : null, 'server' => GameServers::get($server)]);
    }

    /** Players seen in the game in the last ten minutes. */
    private static function online(string $server): int
    {
        return $server !== 'classic' ? 0 : (int) Cache::remember('online:classic', 60, fn () => GameSession::where('last_seen_at', '>=', now()->subMinutes(10))
            ->whereNotNull('character_id')->distinct()->count('user_id'));
    }

    /** The game alone, filling the window (fullscreen play, desktop client). */
    public function standalone(Request $request): View|RedirectResponse
    {
        if (\App\Support\GameMaintenance::blocks($request->user()?->id)) {
            return redirect()->route('site.play');
        }

        return view('site.play-standalone', ['client' => \App\Support\WebClient::config()]);
    }

    /**
     * Friend picker of the game page ("ask friends", "send gift"): the friends of the
     * character this account is playing right now (its newest live game session).
     */
    public function friends(Request $request): JsonResponse
    {
        $c = $this->playing($request);
        $friends = $c ? Character::whereIn('id', CharacterFriend::where('character_id', $c->id)->pluck('friend_id'))
            ->notBanned()->orderByDesc('level')->limit(GameRequests::MAX_FRIENDS)->get(['id', 'name', 'level']) : collect();

        return response()->json(['friends' => $friends->map(fn ($f) => ['id' => $f->id, 'name' => $f->name, 'level' => $f->level])->values()])
            ->header('Cache-Control', 'no-store');
    }

    /** The friend picker sends a request (SNS.sendRequestNotify type + data) to the chosen friends. */
    public function sendRequests(Request $request): JsonResponse
    {
        $data = $request->validate([
            'type' => ['required', 'string', 'regex:/^[a-z0-9_]{1,30}$/'],
            'data' => ['nullable', 'string', 'max:40'],
            'friends' => ['required', 'array', 'min:1', 'max:' . GameRequests::MAX_FRIENDS],
            'friends.*' => ['integer'],
        ]);
        $c = $this->playing($request) ?? abort(409, 'Start the game first.');
        try {
            $sent = GameRequests::send($c, $data['type'], (string) ($data['data'] ?? ''), $data['friends']);
        } catch (GameError $e) {
            return response()->json(['message' => $e->getMessage()], 422);
        }

        return response()->json(['sent' => $sent]);
    }

    private function playing(Request $request): ?Character
    {
        $session = GameSession::where('user_id', $request->user()->id)->whereNotNull('character_id')
            ->where('expires_at', '>', now())->orderByDesc('last_seen_at')->first();

        return $session ? Character::whereKey($session->character_id)->where('user_id', $request->user()->id)->first() : null;
    }

    /** One-time token the browser game uses to sign in as this player (see GameLoginToken). */
    public function token(Request $request): Response
    {
        if (\App\Support\GameMaintenance::blocks($request->user()?->id)) {
            return response()->json(['message' => \App\Support\GameMaintenance::message()], 503)->header('Cache-Control', 'no-store');
        }
        $token = \App\Support\GameLoginToken::issue($request->user());
        // A protected build's libraries open with this (App\Support\ClientSeal); null otherwise.
        $key = \App\Support\ClientSeal::forToken($token);

        return self::withPass(response()->json(['token' => $token] + ($key === null ? [] : ['key' => $key]))
            ->header('Cache-Control', 'no-store'));
    }

    /**
     * The client build that is live now: an open game page compares it with the one it runs and,
     * after an update, asks the player to refresh (site.js watchUpdates).
     */
    public function version(): Response
    {
        $cfg = \App\Support\WebClient::config();

        return response()->json(['swf' => $cfg['swf'] ?? null])->header('Cache-Control', 'no-store');
    }

    /** The Play pages renew the pass for the game's files while the game is open (CdnPass). */
    public function pass(): Response
    {
        return self::withPass(response()->noContent()->header('Cache-Control', 'no-store'));
    }

    private static function withPass(Response $response): Response
    {
        $pass = \App\Support\CdnPass::cookie();
        if ($pass) {
            $response->headers->setCookie($pass);
        }

        return $response;
    }
}
