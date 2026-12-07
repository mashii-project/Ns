<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\BugBounty;
use App\Support\BugBounties;
use Illuminate\View\View;

/**
 * The Bug Bounty page (App\Support\BugBounties): how to report, the rewards by severity, and the Bug
 * Hunters (paid bounties, newest first). Players are named by their ninja only.
 */
class BugBountyController extends Controller
{
    public function index(): View
    {
        $hunters = BugBounty::paid()->orderByDesc('paid_at')->orderByDesc('id')
            ->paginate(25, ['id', 'user_id', 'character_id', 'title', 'tokens', 'state', 'paid_at'])->withQueryString();

        return view('site.bounty', [
            'levels' => BugBounties::LEVELS,
            'rewards' => BugBounties::rewards(),
            'hunters' => $hunters,
            'names' => BugBounties::names($hunters->getCollection()),
            'discord' => config('genjutsu.social.discord'),
            'tz' => (string) config('genjutsu.game_timezone'),
        ]);
    }
}
