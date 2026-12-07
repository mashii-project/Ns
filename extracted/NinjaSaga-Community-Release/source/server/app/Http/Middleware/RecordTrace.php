<?php

namespace App\Http\Middleware;

use App\Resellers\Traces;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Keeps the IP address and browser fingerprint of signed-in accounts (App\Resellers\Traces). */
class RecordTrace
{
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        if ($user = $request->user()) {
            Traces::record($request, $user);
        }

        return $response;
    }
}
