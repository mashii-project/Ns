<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The free Ninja Emblem trial (App\Support\EmblemTrial): when the account took it (once per account)
 * and when its end was told to the player.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('emblem_trial_at')->nullable()->after('emblem_expires_at');
            $table->timestamp('emblem_trial_ended_at')->nullable()->after('emblem_trial_at');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['emblem_trial_at', 'emblem_trial_ended_at']);
        });
    }
};
