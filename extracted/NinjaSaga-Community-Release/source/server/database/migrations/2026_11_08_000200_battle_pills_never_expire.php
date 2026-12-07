<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * The shop read the battle pills' expiry_day (their effect length in turns) as days, so Fire Gan
 * and the other pills (item64 to item72) bought with tokens got an end date. They never expire.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        DB::connection($this->connection)->table('character_items')
            ->where('category', 'item')->whereBetween('item_id', [64, 72])->whereNotNull('expires_at')
            ->update(['expires_at' => null]);
    }

    public function down(): void
    {
        // nothing to restore: the end dates were wrong
    }
};
