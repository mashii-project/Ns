<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * In-game mail without rewards was stored with the column's default type 1, the client's "clan
 * invite": it showed an Accept button that could only fail. A plain mail is type 0 (a notice) now,
 * and the old ones are corrected. Real invites carry their clan in meta and stay as they are.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('character_mails', function (Blueprint $table) {
            $table->unsignedTinyInteger('type')->default(0)->change();
        });
        DB::connection($this->connection)->table('character_mails')
            ->whereIn('type', [1, 10])->whereNull('meta')->update(['type' => 0]);
        DB::connection($this->connection)->table('character_mails')
            ->where('type', '!=', 9)->whereNotNull('rewards')->update(['type' => 9]);
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('character_mails', function (Blueprint $table) {
            $table->unsignedTinyInteger('type')->default(1)->change();
        });
    }
};
