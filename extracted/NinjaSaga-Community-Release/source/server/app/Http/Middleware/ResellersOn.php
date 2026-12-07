<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** Reseller pages exist only while resellers are switched on (Site Settings → Resellers). */
class ResellersOn
{
    public function handle(Request $request, Closure $next): Response
    {
        abort_unless((bool) config('resellers.enabled'), 404);

        return $next($request);
    }
}
