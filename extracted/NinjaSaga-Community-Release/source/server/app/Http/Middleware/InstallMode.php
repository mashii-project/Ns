<?php

namespace App\Http\Middleware;

use App\Install\InstallState;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * A copy of the server that is not installed yet answers only through the installer wizard:
 * pages lead to /install, everything else (game calls, callbacks) gets 503. Installed copies
 * pass straight through (two file checks).
 */
class InstallMode
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!InstallState::active()) {
            return $next($request);
        }
        if (InstallState::fresh() && !InstallState::pending()) {
            InstallState::begin($request);

            // this request booted without the new .env: the next one starts the wizard
            return redirect('/install');
        }
        if ($request->is('install', 'install/*')) {
            return $next($request);
        }
        if ($request->isMethod('GET') && $request->acceptsHtml()) {
            return redirect('/install');
        }

        return response('Genjutsu is being installed.', 503, ['Retry-After' => '600', 'Content-Type' => 'text/plain']);
    }
}
