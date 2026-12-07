<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Cooperative Hunting (PvE) season scores: one row per character and monthly season. */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('pve_scores', function (Blueprint $table) {
            $table->id();
            $table->string('season', 7);                 // Y-m
            $table->unsignedBigInteger('character_id');
            $table->unsignedInteger('score')->default(0);
            $table->unsignedInteger('battles')->default(0);
            $table->timestamps();
            $table->unique(['season', 'character_id']);
            $table->index(['season', 'score']);
        });
        // Seasons whose rewards were mailed (each once).
        Schema::connection($this->connection)->create('pve_seasons', function (Blueprint $table) {
            $table->string('season', 7)->primary();
            $table->timestamp('paid_at')->nullable();
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('pve_seasons');
        Schema::connection($this->connection)->dropIfExists('pve_scores');
    }
};
