<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Game accounts linked to Discord (App\Social\DiscordLinks): one Discord account per game account
 * (discord_links), and the rewards given for it (discord_rewards: the link reward once, the daily one
 * per day), unique per game account and per Discord account, so unlinking and linking again, or
 * linking another account, never gives a reward twice.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('discord_links', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->unique();
            $table->string('discord_id', 25)->unique();
            $table->string('discord_name', 64);
            $table->boolean('emblem_role')->default(false);   // the emblem role was given on Discord
            $table->timestamp('linked_at')->nullable();
            $table->timestamps();
        });
        Schema::create('discord_rewards', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 8);           // link, daily
            $table->string('period', 10);        // once, or the day (server time)
            $table->unsignedBigInteger('user_id');
            $table->string('discord_id', 25);
            $table->unsignedBigInteger('character_id')->nullable();
            $table->timestamp('created_at')->nullable();
            $table->unique(['kind', 'period', 'user_id']);
            $table->unique(['kind', 'period', 'discord_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('discord_rewards');
        Schema::dropIfExists('discord_links');
    }
};
