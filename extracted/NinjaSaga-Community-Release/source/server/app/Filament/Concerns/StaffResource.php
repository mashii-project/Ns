<?php

namespace App\Filament\Concerns;

use App\Models\User;
use Illuminate\Auth\Access\Response;
use Illuminate\Database\Eloquent\Model;

/**
 * Role-based access for admin panel resources. By default only admins may
 * open a resource and only super-admins may delete records; resources
 * override viewRole() / editRole() / deleteRole() to open up or lock down.
 *
 * Filament 4 authorizes the Delete, Force delete, Restore, Replicate and Reorder actions (and their
 * bulk forms) through the get*AuthorizationResponse() methods below, which by default ask only a
 * model policy and never call can*(); there are no policies here, so without these methods anyone
 * who could open a page could also delete its records. Each one answers with the resource's own
 * can*() method, so a resource's overrides keep counting.
 */
trait StaffResource
{
    protected static function viewRole(): string
    {
        return User::ROLE_ADMIN;
    }

    protected static function editRole(): string
    {
        return User::ROLE_ADMIN;
    }

    protected static function deleteRole(): string
    {
        return User::ROLE_SUPERADMIN;
    }

    protected static function staffCan(string $role): bool
    {
        return auth()->user()?->hasRoleAtLeast($role) ?? false;
    }

    public static function canViewAny(): bool
    {
        return static::staffCan(static::viewRole());
    }

    public static function canView(Model $record): bool
    {
        return static::staffCan(static::viewRole());
    }

    public static function canCreate(): bool
    {
        return static::staffCan(static::editRole());
    }

    public static function canEdit(Model $record): bool
    {
        return static::staffCan(static::editRole());
    }

    public static function canDelete(Model $record): bool
    {
        return static::staffCan(static::deleteRole());
    }

    public static function canDeleteAny(): bool
    {
        return static::staffCan(static::deleteRole());
    }

    public static function canForceDelete(Model $record): bool
    {
        return static::staffCan(static::deleteRole());
    }

    public static function canForceDeleteAny(): bool
    {
        return static::staffCan(static::deleteRole());
    }

    public static function canRestore(Model $record): bool
    {
        return static::staffCan(static::editRole());
    }

    public static function canRestoreAny(): bool
    {
        return static::staffCan(static::editRole());
    }

    public static function canReplicate(Model $record): bool
    {
        return static::staffCan(static::editRole());
    }

    public static function canReorder(): bool
    {
        return static::staffCan(static::editRole());
    }

    private static function staffResponse(bool $allowed): Response
    {
        return $allowed ? Response::allow() : Response::deny();
    }

    public static function getDeleteAuthorizationResponse(Model $record): Response
    {
        return static::staffResponse(static::canDelete($record));
    }

    public static function getDeleteAnyAuthorizationResponse(): Response
    {
        return static::staffResponse(static::canDeleteAny());
    }

    public static function getForceDeleteAuthorizationResponse(Model $record): Response
    {
        return static::staffResponse(static::canForceDelete($record));
    }

    public static function getForceDeleteAnyAuthorizationResponse(): Response
    {
        return static::staffResponse(static::canForceDeleteAny());
    }

    public static function getRestoreAuthorizationResponse(Model $record): Response
    {
        return static::staffResponse(static::canRestore($record));
    }

    public static function getRestoreAnyAuthorizationResponse(): Response
    {
        return static::staffResponse(static::canRestoreAny());
    }

    public static function getReplicateAuthorizationResponse(Model $record): Response
    {
        return static::staffResponse(static::canReplicate($record));
    }

    public static function getReorderAuthorizationResponse(): Response
    {
        return static::staffResponse(static::canReorder());
    }
}
