<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Free Token giveaways run by the Discord bot (App\Giveaways\TokenGiveaways): the giveaway with its
 * Discord message (token_giveaways), who joined (token_giveaway_entries: once per game account and
 * per Discord account) and who won (token_giveaway_winners: once per account, with the grant that
 * delivered the prize). series is unique, so the weekly automatic giveaway exists once per week.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('token_giveaways', function (Blueprint $table) {
            $table->id();
            $table->string('title', 100);
            $table->unsignedInteger('prize');                 // Free Tokens per winner
            $table->unsignedSmallInteger('prize_days');       // how long the prize lasts once given
            $table->unsignedSmallInteger('winners');
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();
            $table->string('status', 10)->default('scheduled');   // scheduled, open, ended, cancelled
            $table->string('series', 40)->nullable()->unique();   // weekly:2026-47 for the automatic ones
            $table->string('channel_id', 25)->nullable();
            $table->string('message_id', 25)->nullable();
            $table->unsignedInteger('entries')->default(0);
            $table->unsignedInteger('shown_entries')->default(0);  // the count on the Discord message
            $table->timestamp('edited_at')->nullable();            // the Discord message was last edited
            $table->timestamp('drawn_at')->nullable();
            $table->timestamp('announced_at')->nullable();         // the winners message reached Discord
            $table->string('error', 255)->nullable();              // why Discord did not take the last step
            $table->unsignedBigInteger('news_post_id')->nullable();
            $table->unsignedBigInteger('created_by')->nullable();
            $table->timestamps();
            $table->index(['status', 'starts_at']);
            $table->index(['status', 'ends_at']);
        });
        Schema::create('token_giveaway_entries', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('giveaway_id');
            $table->unsignedBigInteger('user_id');
            $table->string('discord_id', 25);
            $table->boolean('won')->default(false);
            $table->string('skipped', 16)->nullable();    // staff only: why the draw left it out
            $table->timestamp('created_at')->nullable();
            $table->unique(['giveaway_id', 'user_id']);
            $table->unique(['giveaway_id', 'discord_id']);
            $table->index('user_id');
        });
        Schema::create('token_giveaway_winners', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('giveaway_id');
            $table->unsignedBigInteger('user_id');
            $table->string('discord_id', 25);
            $table->unsignedBigInteger('grant_id')->nullable();
            $table->timestamp('delivered_at')->nullable();
            $table->timestamp('created_at')->nullable();
            $table->unique(['giveaway_id', 'user_id']);
            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('token_giveaway_winners');
        Schema::dropIfExists('token_giveaway_entries');
        Schema::dropIfExists('token_giveaways');
    }
};
