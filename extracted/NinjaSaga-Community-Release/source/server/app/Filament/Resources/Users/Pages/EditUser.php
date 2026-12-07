<?php

namespace App\Filament\Resources\Users\Pages;

use App\Filament\Resources\Users\UserResource;
use App\Models\TokenLedgerEntry;
use App\Models\User;
use Filament\Actions\DeleteAction;
use Filament\Resources\Pages\EditRecord;
use Illuminate\Database\Eloquent\Model;

class EditUser extends EditRecord
{
    protected static string $resource = UserResource::class;

    protected function getHeaderActions(): array
    {
        return [
            DeleteAction::make(),
        ];
    }

    protected function handleRecordUpdate(Model $record, array $data): Model
    {
        $role = $data['role'] ?? null;
        unset($data['role']);

        // Tokens, verification and emblem are not mass assignable: set explicitly.
        $tokensBefore = (int) $record->tokens;
        $explicit = array_intersect_key($data, array_flip(['tokens', 'email_verified_at', 'emblem_expires_at']));
        if (array_key_exists('tokens', $explicit)) {
            $explicit['tokens'] = max(0, (int) $explicit['tokens']);
        }
        if ((int) ($data['account_type'] ?? $record->account_type) !== User::TYPE_EMBLEM) {
            $explicit['emblem_expires_at'] = null;
        }
        unset($data['tokens'], $data['email_verified_at'], $data['emblem_expires_at']);
        $record->fill($data)->forceFill($explicit)->save();

        // Staff token changes are written to the token ledger.
        $delta = (int) $record->tokens - $tokensBefore;
        if ($delta !== 0) {
            TokenLedgerEntry::create([
                'user_id' => $record->id,
                'delta' => $delta,
                'balance_after' => (int) $record->tokens,
                'reason' => 'staff',
                'actor_id' => auth()->id(),
                'note' => 'Edited in the admin panel',
            ]);
        }

        // Roles are not mass assignable. Only a super-admin may change them,
        // and never on their own account (so the last super-admin stays one).
        $me = auth()->user();
        if ($role !== null && in_array($role, User::ROLES, true) && $me?->hasRoleAtLeast(User::ROLE_SUPERADMIN) && !$me->is($record)) {
            $record->forceFill(['role' => $role])->save();
        }

        return $record;
    }
}
