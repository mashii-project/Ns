<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * In-game chat (pvp-server): every message is kept for moderation and history
 * (game server database), and accounts can be muted (website database).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('chat_messages', function (Blueprint $table) {
            $table->id();
            $table->string('channel', 10);                       // global | clan | pm
            $table->unsignedBigInteger('clan_id')->nullable();
            $table->unsignedBigInteger('from_character_id');
            $table->unsignedBigInteger('to_character_id')->nullable();
            $table->string('text', 200);
            $table->timestamp('created_at')->useCurrent();
            $table->timestamp('deleted_at')->nullable();
            $table->unsignedBigInteger('deleted_by')->nullable();
            $table->index(['channel', 'id']);
            $table->index(['clan_id', 'id']);
            $table->index(['from_character_id', 'id']);
            $table->index(['to_character_id', 'id']);
        });

        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('chat_muted_until')->nullable()->after('ban_reason');
            $table->string('chat_mute_reason', 255)->nullable()->after('chat_muted_until');
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['chat_muted_until', 'chat_mute_reason']);
        });
        Schema::connection('classic')->dropIfExists('chat_messages');
    }
};
