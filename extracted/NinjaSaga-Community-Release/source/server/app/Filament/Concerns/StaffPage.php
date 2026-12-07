<?php

namespace App\Filament\Concerns;

use App\Models\User;

/**
 * Role-based access for admin panel pages. Game and server settings are for
 * admins; pages override accessRole() to open up (e.g. chat moderation).
 */
trait StaffPage
{
    protected static function accessRole(): string
    {
        return User::ROLE_ADMIN;
    }

    public static function canAccess(): bool
    {
        return auth()->user()?->hasRoleAtLeast(static::accessRole()) ?? false;
    }
}
