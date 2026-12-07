<?php

namespace App\Http\Middleware;

use App\Support\ClientReleases;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * An app shell below its platform's minimum version (User-Agent "GenjutsuShell/<platform>/<x.y.z>"
 * or cookie gj_shell) gets the update page instead of the game. Browsers pass straight through.
 */
class ShellUpdate
{
    public function handle(Request $request, Closure $next): Response
    {
        $release = ClientReleases::required($request);
        if ($release === null) {
            return $next($request);
        }
        if ($request->expectsJson()) {
            // the play page's token call: it shows the update link itself
            return response()->json(['error' => 'update', 'url' => route('site.download')], 426);
        }

        return response()->view('site.download-update', [
            'release' => $release,
            'name' => ClientReleases::PLATFORMS[$release['platform']],
            'mine' => ClientReleases::shell($request)['version'] ?? '',
        ], 426);
    }
}
