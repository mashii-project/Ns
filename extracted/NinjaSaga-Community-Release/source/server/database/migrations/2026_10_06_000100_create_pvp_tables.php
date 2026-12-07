<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Arena records. character_pvp holds lifetime counts and the current season's
 * rating; pvp_battles is one row per finished match (also stops a match being
 * recorded twice).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('character_pvp', function (Blueprint $table) {
            $table->unsignedBigInteger('character_id')->primary();
            $table->unsignedInteger('play')->default(0);
            $table->unsignedInteger('win')->default(0);
            $table->unsignedInteger('lose')->default(0);
            $table->unsignedInteger('disconnect')->default(0);
            $table->bigInteger('level_diff_sum')->default(0);
            $table->unsignedInteger('tickets')->default(0);
            $table->unsignedInteger('season')->default(0);
            $table->unsignedInteger('season_points')->default(0);
            $table->unsignedInteger('season_win')->default(0);
            $table->unsignedInteger('season_lose')->default(0);
            $table->timestamp('updated_at')->nullable();
            $table->index(['season', 'season_points']);
        });

        Schema::connection($this->connection)->create('pvp_battles', function (Blueprint $table) {
            $table->id();
            $table->string('match_key', 40)->unique();
            $table->string('type', 12);
            $table->unsignedTinyInteger('mode');
            $table->json('team_a');
            $table->json('team_b');
            $table->json('winners');
            $table->json('left')->nullable();
            $table->unsignedInteger('seconds')->default(0);
            $table->boolean('rated')->default(true);
            $table->unsignedInteger('season')->default(0);
            $table->timestamp('created_at')->nullable();
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('pvp_battles');
        Schema::connection($this->connection)->dropIfExists('character_pvp');
    }
};
