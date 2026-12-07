<?php

namespace App\Http\Controllers\Site;

use App\Giveaways\TokenGiveaways;
use App\Http\Controllers\Controller;
use App\Models\TokenGiveaway;
use App\Models\TokenGiveawayEntry;
use App\Models\TokenGiveawayWinner;
use App\Support\GameClock;
use Illuminate\View\View;

/**
 * Free Token giveaways on Discord (App\Giveaways\TokenGiveaways): the running one with how to join,
 * the next one, past winners, and each giveaway's participants. Players are shown by their strongest
 * ninja's name only.
 */
class GiveawayController extends Controller
{
    public function index(): View
    {
        abort_unless(TokenGiveaways::enabled(), 404);
        // a Token and a Ninja Emblem giveaway may run at the same time
        $opens = TokenGiveaway::where('status', 'open')->orderBy('ends_at')->get();
        $open = $opens->first();
        $next = TokenGiveaway::where('status', 'scheduled')->where('starts_at', '>', now())->orderBy('starts_at')->first();
        $past = TokenGiveaway::where('status', 'ended')->orderByDesc('ends_at')->orderByDesc('id')->paginate(10)->withQueryString();

        $winners = TokenGiveawayWinner::whereIn('giveaway_id', $past->getCollection()->pluck('id'))->orderBy('id')->get(['giveaway_id', 'user_id']);
        $names = TokenGiveaways::ninjaNames($winners->pluck('user_id')->map(fn ($id) => (int) $id)->all());

        return view('site.giveaways.index', [
            'open' => $open,
            'opens' => $opens,
            'next' => $next,
            'past' => $past,
            'winners' => $winners->groupBy('giveaway_id')->map(fn ($rows) => $rows->map(fn ($w) => $names[(int) $w->user_id] ?? 'A ninja')->all()),
            'discord' => $open ? (TokenGiveaways::messageUrl($open) ?? config('genjutsu.social.discord')) : config('genjutsu.social.discord'),
            'clock' => GameClock::forView(),
        ]);
    }

    public function show(int $giveaway): View
    {
        abort_unless(TokenGiveaways::enabled(), 404);
        $g = TokenGiveaway::findOrFail($giveaway);
        $entries = TokenGiveawayEntry::where('giveaway_id', $g->id)->orderBy('id')->paginate(50, ['id', 'user_id', 'won', 'created_at']);
        $names = TokenGiveaways::ninjaNames($entries->getCollection()->pluck('user_id')->map(fn ($id) => (int) $id)->all());

        return view('site.giveaways.show', [
            'g' => $g,
            'entries' => $entries,
            'names' => $names,
            'prizes' => $g->status === 'ended' ? TokenGiveawayWinner::where('giveaway_id', $g->id)->pluck('prize', 'user_id')->all() : [],
            'drawn' => $g->status === 'ended',
            'discord' => TokenGiveaways::messageUrl($g) ?? config('genjutsu.social.discord'),
            'clock' => GameClock::forView(),
        ]);
    }
}
