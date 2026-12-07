<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Automation (App\Automation): every run of every scheduled job, and the dead letters staff must
 * look at (a job that failed three times, a service that went down).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('automation_runs', function (Blueprint $table) {
            $table->id();
            $table->string('module', 40);
            $table->string('status', 12);                      // running | ok | failed | skipped
            $table->unsignedTinyInteger('attempts')->default(0);
            $table->boolean('manual')->default(false);
            $table->string('output', 500)->nullable();
            $table->string('error', 1000)->nullable();
            $table->unsignedInteger('duration_ms')->nullable();
            $table->timestamp('started_at')->useCurrent();
            $table->timestamp('finished_at')->nullable();
            $table->index(['module', 'started_at']);
            $table->index(['status', 'started_at']);
        });

        Schema::create('automation_dead_letters', function (Blueprint $table) {
            $table->id();
            $table->string('module', 40)->index();             // a job key, or "service:<name>"
            $table->text('error');
            $table->unsignedTinyInteger('attempts')->default(0);
            $table->string('resolution', 20)->nullable();      // retried | dismissed | recovered
            $table->foreignId('resolved_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('resolved_at')->nullable();
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('automation_dead_letters');
        Schema::dropIfExists('automation_runs');
    }
};
