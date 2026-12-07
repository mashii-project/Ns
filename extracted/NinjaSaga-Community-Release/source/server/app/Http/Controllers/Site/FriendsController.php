<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Support\Friends;
use App\Support\Referrals;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\View\View;

class FriendsController extends Controller
{
    /** The character the player is managing (chosen with ?char=, remembered in the session). */
    private function current(Request $request): ?Character
    {
        $user = $request->user();
        $wanted = (int) ($request->input('char') ?? $request->session()->get('panel.char', 0));

        $char = $wanted ? Character::where('id', $wanted)->where('user_id', $user->id)->first() : null;
        $char ??= Character::where('user_id', $user->id)->orderByDesc('level')->first();

        if ($char) {
            $request->session()->put('panel.char', $char->id);
            $char->setRelation('user', $user);
        }

        return $char;
    }

    public function index(Request $request): View
    {
        $user = $request->user();
        $me = $this->current($request);
        $tab = in_array($request->query('tab'), ['friends', 'requests'], true) ? $request->query('tab') : 'players';
        $query = mb_substr(trim((string) $request->query('q', '')), 0, 30);

        $list = collect();
        $relations = [];
        $counts = ['friends' => 0, 'requests' => 0];

        if ($me) {
            $list = match ($tab) {
                'friends' => Friends::friends($me),
                'requests' => Friends::requests($me),
                default => $query !== '' ? Friends::search($me, $query) : Friends::recommendations($me),
            };
            $relations = Friends::relations($me, $list->pluck('id'));
            $counts = ['friends' => Friends::friends($me)->count(), 'requests' => Friends::requests($me)->count()];
        }

        return view('site.friends', [
            'me' => $me,
            'characters' => $user->characters()->orderByDesc('level')->get(['id', 'name', 'level']),
            'tab' => $tab,
            'query' => $query,
            'list' => $list,
            'relations' => $relations,
            'counts' => $counts,
            'limit' => Friends::limit($user),
            'inviteUrl' => route('site.register', ['ref' => $user->referralCode()]),
            'invites' => Referrals::stats($user),
            'invitees' => Referrals::invitees($user),
            'requiredLevel' => Referrals::requiredLevel(),
            'rewardTokens' => Referrals::rewardTokens(),
            'kunai' => Referrals::kunai(),
            'holdHours' => Referrals::holdHours(),
            'sharePercent' => Referrals::commissionPercent(),
        ]);
    }

    private function act(Request $request, callable $do): RedirectResponse
    {
        $data = $request->validate(['char' => ['required', 'integer'], 'target' => ['required', 'integer']]);
        $me = Character::where('id', $data['char'])->where('user_id', $request->user()->id)->firstOrFail();
        $me->setRelation('user', $request->user());

        $key = 'friends-web:' . $request->user()->id;
        if (RateLimiter::tooManyAttempts($key, 40)) {
            return back()->with('error', 'Slow down a little and try again in a minute.');
        }
        RateLimiter::hit($key, 60);

        [$ok, $message] = $do($me, (int) $data['target']);

        return back()->with($ok ? 'status' : 'error', $message);
    }

    public function add(Request $request): RedirectResponse
    {
        return $this->act($request, fn (Character $me, int $target) => Friends::request($me, $target));
    }

    public function accept(Request $request): RedirectResponse
    {
        return $this->act($request, fn (Character $me, int $target) => Friends::accept($me, $target));
    }

    public function decline(Request $request): RedirectResponse
    {
        return $this->act($request, function (Character $me, int $target) {
            Friends::decline($me, $target);
            return [true, 'Friend request declined.'];
        });
    }

    public function remove(Request $request): RedirectResponse
    {
        return $this->act($request, function (Character $me, int $target) {
            Friends::remove($me, $target);
            return [true, 'Friend removed.'];
        });
    }
}
