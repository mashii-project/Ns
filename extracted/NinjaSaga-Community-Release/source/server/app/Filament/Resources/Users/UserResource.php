<?php

namespace App\Filament\Resources\Users;

use App\Filament\Resources\Users\Pages\CreateUser;
use App\Filament\Resources\Users\Pages\EditUser;
use App\Filament\Resources\Users\Pages\ListUsers;
use App\Filament\Resources\Users\Schemas\UserForm;
use App\Filament\Resources\Users\Tables\UsersTable;
use App\Models\User;
use BackedEnum;
use Filament\Resources\Resource;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Table;

class UserResource extends Resource
{
    use \App\Filament\Concerns\StaffResource;

    /** Moderators can find accounts and ban them; changing an account needs an admin. */
    protected static function viewRole(): string
    {
        return User::ROLE_MODERATOR;
    }

    /** Admins edit accounts below their own role; super-admins edit any account. */
    public static function canEdit(\Illuminate\Database\Eloquent\Model $record): bool
    {
        $me = auth()->user();

        return $me !== null && $me->hasRoleAtLeast(User::ROLE_ADMIN)
            && ($me->is($record) || $me->hasRoleAtLeast(User::ROLE_SUPERADMIN) || $record->roleLevel() < $me->roleLevel());
    }

    public static function canDelete(\Illuminate\Database\Eloquent\Model $record): bool
    {
        $me = auth()->user();

        return $me !== null && $me->hasRoleAtLeast(User::ROLE_SUPERADMIN) && !$me->is($record);
    }

    protected static ?string $model = User::class;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedRectangleStack;

    public static function form(Schema $schema): Schema
    {
        return UserForm::configure($schema);
    }

    public static function table(Table $table): Table
    {
        return UsersTable::configure($table);
    }

    public static function getRelations(): array
    {
        return [
            //
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListUsers::route('/'),
            'create' => CreateUser::route('/create'),
            'edit' => EditUser::route('/{record}/edit'),
        ];
    }
}
