<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // One row per player account. The same account signs in to the website and the game.
        Schema::create('users', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('username', 30)->unique();
            $table->string('email')->unique();
            // Game membership as the client understands it: 1 = free, 2 = Ninja Emblem (premium).
            $table->unsignedTinyInteger('account_type')->default(1);
            $table->timestamp('emblem_expires_at')->nullable();      // null with account_type 2 = permanent
            $table->unsignedBigInteger('tokens')->default(0);         // premium currency, shared by all characters
            $table->string('role', 20)->default('player')->index();   // player | support | moderator | admin | superadmin
            $table->timestamp('banned_at')->nullable()->index();
            $table->string('ban_reason', 255)->nullable();
            $table->timestamp('email_verified_at')->nullable();
            $table->string('password');
            $table->string('secure_code')->nullable();                // hashed; needed to delete characters/pets
            $table->text('app_authentication_secret')->nullable();
            $table->text('app_authentication_recovery_codes')->nullable();
            $table->string('referral_code', 12)->nullable()->unique();
            $table->foreignId('referred_by')->nullable()->constrained('users')->nullOnDelete();
            $table->string('registration_ip', 45)->nullable();
            $table->timestamp('referral_rewarded_at')->nullable();
            $table->rememberToken();
            $table->timestamps();
        });

        Schema::create('password_reset_tokens', function (Blueprint $table) {
            $table->string('email')->primary();
            $table->string('token');
            $table->timestamp('created_at')->nullable();
        });

        Schema::create('sessions', function (Blueprint $table) {
            $table->string('id')->primary();
            $table->foreignId('user_id')->nullable()->index();
            $table->string('ip_address', 45)->nullable();
            $table->text('user_agent')->nullable();
            $table->longText('payload');
            $table->integer('last_activity')->index();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('sessions');
        Schema::dropIfExists('password_reset_tokens');
        Schema::dropIfExists('users');
    }
};
