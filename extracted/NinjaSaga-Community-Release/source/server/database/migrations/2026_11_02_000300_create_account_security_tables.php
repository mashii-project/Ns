<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Account security (App\Support\AccountSecurity): every sign-in attempt (login_events; staff too),
 * when an account was last used (users.last_seen_at: inactive accounts are removed), how a
 * password may be reset (users.reset_method), and the browser mark an account was created on
 * (users.registration_device: sign-up limits per device).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('login_events', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->nullable();
            $table->string('result', 16);                  // ok, wrong_password, bad_code, banned, unverified, two_factor
            $table->string('ip', 45)->nullable();
            $table->string('device', 64)->nullable();      // the browser mark gj_dev
            $table->string('agent', 160)->nullable();
            $table->boolean('staff')->default(false);
            $table->timestamp('created_at')->nullable()->index();
            $table->index(['user_id', 'created_at']);
        });
        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('last_seen_at')->nullable()->index();
            $table->timestamp('inactive_warned_at')->nullable();
            $table->string('reset_method', 10)->default('email');   // email, code, both
            $table->string('registration_device', 64)->nullable()->index();
        });
        DB::table('users')->update(['last_seen_at' => now()]);   // nobody counts as inactive from day one
    }

    public function down(): void
    {
        Schema::table('users', fn (Blueprint $table) => $table->dropColumn(['last_seen_at', 'inactive_warned_at', 'reset_method', 'registration_device']));
        Schema::dropIfExists('login_events');
    }
};
