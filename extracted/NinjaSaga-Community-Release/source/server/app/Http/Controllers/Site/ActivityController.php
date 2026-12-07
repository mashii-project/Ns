<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\ActivityClaim;
use App\Models\ActivityPost;
use App\Models\Character;
use App\Support\ActivityFeed;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

class ActivityController extends Controller
{
    private const PER_PAGE = 15;

    public function index(Request $request): View
    {
        $user = $request->user();
        $type = array_key_exists((string) $request->query('type'), ActivityPost::TYPES) ? $request->query('type') : null;

        $posts = ActivityPost::query()
            ->when($type, fn ($q) => $q->where('type', $type))
            ->whereHas('character', fn ($q) => $q->notBanned())
            ->with('character:id,name,level,rank,user_id')
            ->orderByDesc('id')
            ->simplePaginate(self::PER_PAGE)
            ->withQueryString();

        $claimed = ActivityClaim::where('user_id', $user->id)->whereIn('activity_post_id', $posts->pluck('id'))->pluck('activity_post_id')->flip();
        $characters = $user->characters()->orderByDesc('level')->get(['id', 'name', 'level']);
        $current = (int) $request->session()->get('panel.char', 0);

        return view('site.activity', [
            'posts' => $posts,
            'type' => $type,
            'claimed' => $claimed,
            'characters' => $characters,
            'receiver' => $characters->firstWhere('id', $current) ?? $characters->first(),
            'claimsLeft' => ActivityFeed::claimsLeftToday($user),
            'enabled' => ActivityFeed::enabled(),
            'userId' => $user->id,
        ]);
    }

    public function claim(Request $request, int $post): RedirectResponse
    {
        $data = $request->validate(['char' => ['required', 'integer']]);
        $receiver = Character::where('id', $data['char'])->where('user_id', $request->user()->id)->first();
        if (!$receiver) {
            return back()->with('error', 'Create your ninja in the game first to claim rewards.');
        }

        $request->session()->put('panel.char', $receiver->id);
        [$ok, $message] = ActivityFeed::claim($request->user(), $post, $receiver);

        return redirect()->to(url()->previous() . '#post-' . $post)->with($ok ? 'status' : 'error', $message);
    }
}
