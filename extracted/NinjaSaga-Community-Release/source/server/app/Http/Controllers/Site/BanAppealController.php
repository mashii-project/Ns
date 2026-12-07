<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Models\AccountBan;
use App\Support\AntiCheat;
use App\Support\EventTimes;
use App\Support\GameClock;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

/**
 * A banned player's appeal. The page is reached only through the signed link the login screen
 * shows after the right password (AntiCheat::notice); staff answer in the admin panel (Bans).
 */
class BanAppealController extends Controller
{
    public function show(AccountBan $ban): View
    {
        $until = $ban->ends_at ? EventTimes::both($ban->ends_at) : null;

        return view('site.ban-appeal', ['ban' => $ban, 'until' => $until, 'clock' => GameClock::forView()]);
    }

    public function store(Request $request, AccountBan $ban): RedirectResponse
    {
        $data = $request->validate(['message' => ['required', 'string', 'min:20', 'max:1000']]);
        AntiCheat::appeal($ban, $data['message']);

        return redirect()->to($request->fullUrl())->with('ok', 'Your appeal was sent. Staff answer it on this page and on the login screen.');
    }
}
