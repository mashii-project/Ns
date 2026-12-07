<?php

namespace App\Http\Middleware;

use App\Support\AccountSecurity;
use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/** A signed-in visit keeps the account in use (once an hour; inactive accounts are removed). */
class TouchLastSeen
{
    public function handle(Request $request, Closure $next): Response
    {
        if ($user = $request->user()) {
            AccountSecurity::touch($user);
        }

        return $next($request);
    }
}
