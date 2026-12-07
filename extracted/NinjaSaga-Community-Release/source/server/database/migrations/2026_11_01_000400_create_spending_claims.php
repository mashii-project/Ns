<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Token Spending rewards (Ninja Sage's IndependenceSpending): which milestone an account took in
 * which run of an event. Per account, like the tokens it counts.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('spending_claims', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('run', 60);                       // "ev_independence@2026-07-01"
            $table->unsignedInteger('requirement');           // tokens spent for this reward
            $table->unsignedBigInteger('character_id');       // who received it
            $table->timestamp('created_at')->useCurrent();
            $table->unique(['user_id', 'run', 'requirement']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('spending_claims');
    }
};
