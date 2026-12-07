<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Secure codes were stored as one-way hashes, which the game can never check (the
 * client sends getHash(code)). They are now encrypted; old hashed codes are cleared
 * and players set them again in Settings.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('users')->where('secure_code', 'like', '$2y$%')->update(['secure_code' => null]);
    }

    public function down(): void
    {
    }
};
