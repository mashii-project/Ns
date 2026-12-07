<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Invite rewards (App\Support\Referrals): one row per invited player whose ninja reached the invite
 * level. It waits (pending) until due_at, then the fair-play check pays both accounts (paid), sends it
 * to staff (review) or gives nothing (rejected). reasons keeps what the check found.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('referral_rewards', function (Blueprint $table) {
            $table->id();
            $table->foreignId('invitee_id')->unique()->constrained('users')->cascadeOnDelete();
            $table->foreignId('inviter_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('state', 10)->default('pending');   // pending, review, paid, rejected
            $table->json('reasons')->nullable();
            $table->timestamp('reached_at')->nullable();
            $table->timestamp('due_at')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->unsignedBigInteger('decided_by')->nullable();   // staff who approved or rejected it
            $table->timestamps();
            $table->index(['state', 'due_at']);
            $table->index(['inviter_id', 'state', 'paid_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('referral_rewards');
    }
};
