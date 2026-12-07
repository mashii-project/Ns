<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

/**
 * Sends visitors to the one official address in APP_URL (localhost → 127.0.0.1
 * locally, www.genjutsu.cc → genjutsu.cc in production). The game client is
 * built for that address, and the browser blocks it from talking to another one.
 */
class CanonicalHost
{
    public function handle(Request $request, Closure $next): Response
    {
        if (!in_array($request->getMethod(), ['GET', 'HEAD'], true)) {
            return $next($request);
        }

        $app = parse_url((string) config('app.url'));
        $host = strtolower((string) ($app['host'] ?? ''));
        if ($host === '') {
            return $next($request);
        }
        $port = (int) ($app['port'] ?? (($app['scheme'] ?? 'http') === 'https' ? 443 : 80));

        if (strtolower($request->getHost()) !== $host || (int) $request->getPort() !== $port) {
            return redirect()->to(rtrim((string) config('app.url'), '/') . $request->getRequestUri(), 301);
        }

        return $next($request);
    }
}
