<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * News shared on Discord and the Facebook Page (App\Social\Social): whether a post is shared
 * (news_posts.share) and each share per platform (social_shares: tried up to 3 times, then a dead letter).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('news_posts', function (Blueprint $table) {
            $table->boolean('share')->default(true);
        });
        Schema::create('social_shares', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('news_post_id');
            $table->string('platform', 12);                    // discord, facebook
            $table->string('status', 10)->default('pending');  // pending, sent, failed
            $table->string('remote_id', 80)->nullable();
            $table->unsignedTinyInteger('tries')->default(0);
            $table->string('error', 255)->nullable();
            $table->timestamp('next_try_at')->nullable();
            $table->timestamp('sent_at')->nullable();
            $table->timestamps();
            $table->unique(['news_post_id', 'platform']);
            $table->index(['status', 'next_try_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('social_shares');
        Schema::table('news_posts', fn (Blueprint $table) => $table->dropColumn('share'));
    }
};
