<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Symfony\Component\HttpFoundation\Response;

/**
 * Signs a banned account out of the website and shows the ban (reason, end, appeal
 * link: App\Support\AntiCheat::notice) on the login page.
 */
class EnsureNotBanned
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if ($user !== null && $user->isBanned()) {
            Auth::guard('web')->logout();
            $request->session()->invalidate();
            $request->session()->regenerateToken();

            return redirect()->route('site.login')->with('ban', \App\Support\AntiCheat::notice($user));
        }

        return $next($request);
    }
}
