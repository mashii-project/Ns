<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Seasonal Pass progress (App\Game\Pass\SeasonPass): one row per account and pass run (the calendar
 * occurrence of "pass.<season>"). Game database.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('season_pass', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id');
            $table->string('run', 40);                       // "pass.winter:2026-12-01"
            $table->unsignedInteger('xp')->default(0);
            $table->string('day', 10)->nullable();           // game day of day_xp (Y-m-d)
            $table->unsignedInteger('day_xp')->default(0);
            $table->boolean('plus')->default(false);         // Emblem+ bought for this run
            $table->json('claims')->nullable();              // ["free:2", "emblem:5", "plus:5"]
            $table->string('week', 10)->nullable();          // ISO week of week_counts ("2026-W49")
            $table->json('week_counts')->nullable();         // {missions: n, arena: n, boss: n}
            $table->json('week_done')->nullable();           // challenges paid this week
            $table->timestamps();
            $table->unique(['user_id', 'run']);
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('season_pass');
    }
};
