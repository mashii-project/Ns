<?php

namespace App\Http\Controllers\Site;

use App\Http\Controllers\Controller;
use App\Support\Avatars;
use Illuminate\Http\RedirectResponse;
use Illuminate\Http\Request;

/** Settings → Profile Photo (App\Support\Avatars). */
class AvatarController extends Controller
{
    public function update(Request $request): RedirectResponse
    {
        $request->validate(['photo' => ['required', 'file', 'max:2048']], [
            'photo.max' => 'The picture must be 2 MB or smaller.',
        ]);

        try {
            Avatars::store($request->user(), $request->file('photo'));
        } catch (\RuntimeException $e) {
            return redirect()->to(route('site.settings') . '#avatar')->withErrors(['photo' => $e->getMessage()]);
        }

        return redirect()->to(route('site.settings') . '#avatar')->with('avatar_status', 'Profile photo saved.');
    }

    public function destroy(Request $request): RedirectResponse
    {
        Avatars::remove($request->user());

        return redirect()->to(route('site.settings') . '#avatar')->with('avatar_status', 'Profile photo removed.');
    }
}
