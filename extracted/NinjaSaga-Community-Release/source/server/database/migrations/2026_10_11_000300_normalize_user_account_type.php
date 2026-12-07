<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** account_type is 1 (free) or 2 (Ninja Emblem); an older admin form could save 0. */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('users')->whereNotIn('account_type', [1, 2])->update(['account_type' => 1]);
    }

    public function down(): void
    {
    }
};
