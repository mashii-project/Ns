<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Gacha history as Ninja Sage shows it: paid with tokens or free spins, and how many draws at once. */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('gj_feed', function (Blueprint $table) {
            $table->string('currency', 8)->nullable()->after('reward');
            $table->unsignedSmallInteger('draws')->nullable()->after('currency');
            $table->index(['kind', 'character_id', 'id']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('gj_feed', function (Blueprint $table) {
            $table->dropIndex(['kind', 'character_id', 'id']);
            $table->dropColumn(['currency', 'draws']);
        });
    }
};
