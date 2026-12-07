<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Outgoing mail (App\Mailing): each provider's state (mail_providers: failures in a row, skipped
 * until, last good send, last error) and what it sent per day (mail_provider_days: daily limits,
 * admin Mail page). News e-mails (App\Mailing\Newsletter): who wants them (users.newsletter, since
 * newsletter_at), addresses that bounced or complained (users.mail_bounced_at), each mailing
 * (news_mailings, sent in user id order from last_user_id), and how each post goes out
 * (news_posts.mail: digest, now or none; mailed_at once it is in a mailing).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('mail_providers', function (Blueprint $table) {
            $table->string('name', 20)->primary();
            $table->unsignedSmallInteger('fails')->default(0);
            $table->timestamp('down_until')->nullable();
            $table->timestamp('last_ok_at')->nullable();
            $table->timestamp('last_error_at')->nullable();
            $table->string('last_error', 255)->nullable();
        });
        Schema::create('mail_provider_days', function (Blueprint $table) {
            $table->string('provider', 20);
            $table->date('day');
            $table->unsignedInteger('sent')->default(0);
            $table->unsignedInteger('failed')->default(0);
            $table->primary(['provider', 'day']);
        });
        Schema::create('news_mailings', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 10);                    // digest (daily), post (right away), manual
            $table->date('day')->nullable();               // the day of a daily mailing (one per day)
            $table->string('subject', 190);
            $table->json('post_ids');
            $table->string('status', 12)->default('sending');   // sending, paused, sent, cancelled
            $table->unsignedInteger('recipients')->default(0);
            $table->unsignedInteger('sent')->default(0);
            $table->unsignedInteger('failed')->default(0);
            $table->unsignedBigInteger('last_user_id')->default(0);
            $table->unsignedTinyInteger('retries')->default(0);
            $table->string('last_error', 255)->nullable();
            $table->unsignedBigInteger('created_by')->nullable();
            $table->timestamp('finished_at')->nullable();
            $table->timestamps();
            $table->unique(['kind', 'day']);
            $table->index('status');
        });
        Schema::table('users', function (Blueprint $table) {
            $table->boolean('newsletter')->default(false)->index();
            $table->timestamp('newsletter_at')->nullable();
            $table->timestamp('mail_bounced_at')->nullable();
        });
        Schema::table('news_posts', function (Blueprint $table) {
            $table->string('mail', 8)->default('digest');   // digest, now, none
            $table->timestamp('mailed_at')->nullable()->index();
        });
        DB::table('news_posts')->update(['mailed_at' => now()]);   // posts from before are never mailed
    }

    public function down(): void
    {
        Schema::table('news_posts', fn (Blueprint $table) => $table->dropColumn(['mail', 'mailed_at']));
        Schema::table('users', fn (Blueprint $table) => $table->dropColumn(['newsletter', 'newsletter_at', 'mail_bounced_at']));
        Schema::dropIfExists('news_mailings');
        Schema::dropIfExists('mail_provider_days');
        Schema::dropIfExists('mail_providers');
    }
};
