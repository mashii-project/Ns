<?php

namespace App\Filament\Resources\Users\Pages;

use App\Filament\Resources\Users\UserResource;
use App\Models\TokenLedgerEntry;
use App\Models\User;
use Filament\Resources\Pages\CreateRecord;
use Illuminate\Database\Eloquent\Model;

class CreateUser extends CreateRecord
{
    protected static string $resource = UserResource::class;

    /** Tokens, verification and emblem are not mass assignable: set explicitly. */
    protected function handleRecordCreation(array $data): Model
    {
        $tokens = max(0, (int) ($data['tokens'] ?? 0));
        $extra = array_intersect_key($data, array_flip(['email_verified_at', 'emblem_expires_at']));
        unset($data['tokens'], $data['email_verified_at'], $data['emblem_expires_at'], $data['role']);

        $user = new User($data);
        $user->forceFill($extra + ['tokens' => $tokens])->save();
        if ($tokens > 0) {
            TokenLedgerEntry::create([
                'user_id' => $user->id, 'delta' => $tokens, 'balance_after' => $tokens,
                'reason' => 'staff', 'actor_id' => auth()->id(), 'note' => 'Account created in the admin panel',
            ]);
        }

        return $user;
    }
}
