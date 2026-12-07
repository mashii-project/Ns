<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/**
 * Creates the first super-admin account if none exists.
 *
 * Credentials come from ADMIN_EMAIL / ADMIN_USERNAME / ADMIN_PASSWORD when set;
 * otherwise a random password is generated and printed once. An existing
 * super-admin is never modified, so re-seeding cannot reset a live password.
 * Two-factor authentication is set up on the first admin-panel login.
 */
class AdminUserSeeder extends Seeder
{
    public function run(): void
    {
        if (User::where('role', User::ROLE_SUPERADMIN)->exists()) {
            $this->command?->info('Super-admin already exists; leaving it unchanged.');
            return;
        }

        $email = (string) env('ADMIN_EMAIL', 'admin@genjutsu.test');
        $username = (string) env('ADMIN_USERNAME', 'admin');
        $password = (string) env('ADMIN_PASSWORD', '');
        $generated = false;

        if (strlen($password) < 12) {
            $password = Str::password(20, symbols: false);
            $generated = true;
        }

        $user = User::firstOrNew(['email' => $email]);
        $user->fill([
            'name'         => 'Admin',
            'username'     => $username,
            'password'     => $password,
            'account_type' => User::TYPE_EMBLEM,
        ]);
        $user->forceFill([
            'role'              => User::ROLE_SUPERADMIN,
            'email_verified_at' => now(),
        ])->save();

        $this->command?->warn('Super-admin created: ' . $email . ' (username: ' . $username . ')');
        if ($generated) {
            $this->command?->warn('Generated password (shown once, store it safely): ' . $password);
        }
    }
}
