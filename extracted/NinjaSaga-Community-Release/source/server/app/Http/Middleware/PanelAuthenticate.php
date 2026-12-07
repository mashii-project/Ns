<?php

namespace App\Http\Middleware;

use Filament\Http\Middleware\Authenticate;

/**
 * The admin panel has no login page of its own: staff sign in on the website
 * and open the panel from the "Admin Panel" menu button. Visitors who are not
 * signed in are sent to the website login.
 */
class PanelAuthenticate extends Authenticate
{
    protected function redirectTo($request): ?string
    {
        return route('site.login');
    }
}
