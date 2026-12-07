<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Arena League seasons (App\Game\Support\ArenaLeague): the standings frozen when a season ends,
 * paid after the check window (each season once).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('pvp_seasons', function (Blueprint $table) {
            $table->unsignedInteger('season')->primary();
            $table->timestamp('frozen_at')->nullable();
            $table->timestamp('paid_at')->nullable();
        });
        Schema::connection($this->connection)->create('pvp_season_results', function (Blueprint $table) {
            $table->unsignedInteger('season');
            $table->unsignedBigInteger('character_id');
            $table->unsignedInteger('rank');
            $table->unsignedInteger('points');
            $table->unsignedInteger('wins');
            $table->unsignedInteger('loses');
            $table->string('league', 20);
            $table->json('rewards');
            $table->primary(['season', 'character_id']);
            $table->index(['season', 'rank']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('pvp_season_results');
        Schema::connection($this->connection)->dropIfExists('pvp_seasons');
    }
};
