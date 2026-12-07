<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Bug Bounty and the Weekly Update (App\Support\BugBounties, WeeklyUpdates, WeeklyGifts):
 *  - bug_bounties: a confirmed bug report and its Token reward, paid once (pending -> paid);
 *  - weekly_updates: the weekly news post (its change lines, the bug hunters it names) and the
 *    thank-you gift that the job "weekly_gift" gives in batches after it (gift_cursor = the last
 *    account id it looked at, so a run that stops goes on where it was);
 *  - weekly_update_gifts: who got the gift of an update. Unique per update and account, so the
 *    gift can never be given twice, whatever runs again.
 * No foreign key to users: the records stay when an inactive account is removed (the Bug Hunters
 * list on the website and the history of who got what).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('weekly_updates', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('number')->unique();
            $table->string('title', 120);
            $table->json('lines')->nullable();                     // the player-facing change lines
            $table->unsignedInteger('gift_tokens');
            $table->unsignedBigInteger('news_post_id')->nullable();
            $table->timestamp('published_at')->nullable();
            $table->unsignedBigInteger('published_by')->nullable();
            $table->string('gift_state', 10)->default('none');     // none, running, done
            $table->unsignedBigInteger('gift_cursor')->default(0);
            $table->timestamp('gift_done_at')->nullable();
            $table->unsignedBigInteger('created_by')->nullable();
            $table->timestamps();
            $table->index('gift_state');
        });

        Schema::create('bug_bounties', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->unsignedBigInteger('character_id')->nullable();     // the ninja that reported (game database)
            $table->string('discord_name', 64)->nullable();
            $table->string('source', 255)->nullable();                   // ticket number or Discord message link
            $table->string('title', 150);
            $table->string('severity', 10);                              // minor, medium, major, critical
            $table->unsignedInteger('tokens');
            $table->string('state', 10)->default('pending');             // pending, paid
            $table->timestamp('paid_at')->nullable();
            $table->unsignedBigInteger('paid_by')->nullable();
            $table->unsignedBigInteger('weekly_update_id')->nullable()->index();
            $table->unsignedBigInteger('created_by')->nullable();
            $table->timestamps();
            $table->index(['state', 'paid_at']);
        });

        Schema::create('weekly_update_gifts', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('weekly_update_id');
            $table->unsignedBigInteger('user_id');
            $table->unsignedBigInteger('character_id')->nullable();     // the ninja that got the notice mail
            $table->unsignedInteger('tokens');
            $table->timestamp('created_at')->nullable();
            $table->unique(['weekly_update_id', 'user_id']);
            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('weekly_update_gifts');
        Schema::dropIfExists('bug_bounties');
        Schema::dropIfExists('weekly_updates');
    }
};
