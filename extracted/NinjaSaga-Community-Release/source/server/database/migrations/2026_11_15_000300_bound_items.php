<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * character_items.bound: how many of a piece were bought with Free Tokens. They stay with the
 * account: the Market never lists them (App\Game\Support\Inventory::add, Market::sell).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('character_items', function (Blueprint $table) {
            $table->unsignedInteger('bound')->default(0);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('character_items', function (Blueprint $table) {
            $table->dropColumn('bound');
        });
    }
};
