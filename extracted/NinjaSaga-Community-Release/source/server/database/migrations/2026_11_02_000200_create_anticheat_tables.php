<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Anti-cheat (App\Support\AntiCheat): what the server catches (cheat_signals, each with a weight;
 * enough weight in a day bans automatically by graded steps), every ban with its length and the
 * player's appeal (account_bans), timed bans (users.banned_until), and each rewarded battle's
 * fight time for the play-pattern checks (battle_finishes, game database).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('cheat_signals', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->unsignedBigInteger('character_id')->nullable();
            $table->string('kind', 40);
            $table->unsignedTinyInteger('weight')->default(0);     // 0: a flag for staff only
            $table->json('detail')->nullable();
            $table->string('ip', 45)->nullable();
            $table->unsignedBigInteger('ban_id')->nullable();     // the ban it led to
            $table->timestamp('created_at')->nullable()->index();
            $table->index(['user_id', 'created_at']);
        });
        Schema::create('account_bans', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->unsignedTinyInteger('level')->default(0);      // 1: 24 h, 2: 7 days, 3: permanent, 0: set by staff
            $table->string('reason', 255)->nullable();
            $table->boolean('automatic')->default(false);
            $table->json('evidence')->nullable();
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();              // null: permanent
            $table->unsignedBigInteger('created_by')->nullable();
            $table->timestamp('lifted_at')->nullable();
            $table->unsignedBigInteger('lifted_by')->nullable();
            $table->string('lift_note', 255)->nullable();
            $table->text('appeal')->nullable();
            $table->string('appeal_status', 10)->nullable();      // open, accepted, rejected
            $table->text('appeal_reply')->nullable();
            $table->timestamp('appealed_at')->nullable();
            $table->timestamps();
        });
        Schema::table('users', fn (Blueprint $table) => $table->timestamp('banned_until')->nullable()->after('banned_at'));
        Schema::connection('classic')->create('battle_finishes', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('character_id');
            $table->string('kind', 16);
            $table->decimal('seconds', 8, 2);
            $table->timestamp('created_at')->nullable()->index();
            $table->index(['character_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('battle_finishes');
        Schema::table('users', fn (Blueprint $table) => $table->dropColumn('banned_until'));
        Schema::dropIfExists('account_bans');
        Schema::dropIfExists('cheat_signals');
    }
};
