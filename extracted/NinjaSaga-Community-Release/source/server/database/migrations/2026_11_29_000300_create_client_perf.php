<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The game's frame rate as players see it (Panel.gjPerf every 30 s, sent by the Play page every
 * few minutes): one row per scene and report, kept 14 days, for the admin's "Client performance".
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('client_perf', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('scene', 10);                 // village | battle | other
            $table->decimal('fps', 5, 1);                // average frames per second
            $table->unsignedInteger('worst_ms');         // longest frame
            $table->string('renderer', 12);              // wgpu | webgl | webgpu | canvas
            $table->string('quality', 8)->nullable();
            $table->string('gpu', 120)->nullable();
            $table->boolean('touch')->default(false);
            $table->timestamp('created_at')->nullable()->index();
            $table->index(['user_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('client_perf');
    }
};
