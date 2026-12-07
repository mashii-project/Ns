<?php

namespace App\Http\Controllers\Site;

use App\Game\Amf\GameError;
use App\Http\Controllers\Controller;
use App\Models\Character;
use App\Support\GiftCodes;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;
use Illuminate\View\View;

/** Redeem Code: a gift code's rewards go to the chosen ninja's in-game mailbox. */
class RedeemController extends Controller
{
    public function show(Request $request): View
    {
        $characters = $request->user()->characters()->orderByDesc('level')->get(['id', 'name', 'level']);
        $current = (int) $request->session()->get('panel.char', 0);

        return view('site.redeem', [
            'characters' => $characters,
            'receiver' => $characters->firstWhere('id', $current) ?? $characters->first(),
        ]);
    }

    public function redeem(Request $request): RedirectResponse
    {
        $data = $request->validate([
            'code' => ['required', 'string', 'max:40'],
            'char' => ['required', 'integer'],
        ], [], ['char' => 'ninja']);
        $receiver = Character::where('id', $data['char'])->where('user_id', $request->user()->id)->first();
        if (!$receiver) {
            return back()->withInput()->with('error', 'Create your ninja in the game first to redeem codes.');
        }
        $request->session()->put('panel.char', $receiver->id);
        [$code1, $code2] = GiftCodes::split($data['code']);
        if (strlen($code1) !== 8 || strlen($code2) !== 16) {
            return back()->withInput()->withErrors(['code' => 'A gift code has 24 letters and digits, like ABCD2345-EFGH6789JKMN2345.']);
        }
        try {
            GiftCodes::redeem($request->user(), $receiver, $code1, $code2, true);
        } catch (GameError $e) {
            return back()->withInput()->withErrors(['code' => $e->getMessage()]);
        }

        // a gift card of a package that comes with a free monthly package: the player chooses it now
        if (\App\Game\Support\MonthlyPackage::unassigned($request->user()) > 0) {
            return redirect()->route('site.store.package')->with('status', "Code accepted! The reward is waiting in {$receiver->name}'s mailbox in the game. Your gift card also comes with a free package: choose it below.");
        }

        return redirect()->route('site.redeem')->with('status', "Code accepted! The reward is waiting in {$receiver->name}'s mailbox in the game.");
    }
}
