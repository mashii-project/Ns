<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

/**
 * Local development only: a verified player account for testing the game.
 * The password is written to devenv/secrets/test-player.txt (never committed).
 */
class LocalPlayerSeeder extends Seeder
{
    public function run(): void
    {
        if (!app()->environment('local') || User::where('username', 'tester')->exists()) {
            return;
        }
        $password = Str::password(16, symbols: false);
        $user = new User(['name' => 'Tester', 'username' => 'tester', 'email' => 'tester@genjutsu.test', 'password' => $password]);
        $user->forceFill(['email_verified_at' => now(), 'tokens' => 5000, 'role' => User::ROLE_PLAYER])->save();

        $file = base_path('../devenv/secrets/test-player.txt');
        if (is_dir(dirname($file))) {
            file_put_contents($file, "username: tester\npassword: $password\n");
            $this->command?->info('Test player created (devenv/secrets/test-player.txt).');
        }
    }
}
