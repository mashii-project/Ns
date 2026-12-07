<?php

use App\Support\Settings;
use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * The Facebook Page is no longer posted to through our own Meta app (Meta shows the posts of an app
 * that is not Live only to the app's own people, and Live asks for a verified company): Zapier posts
 * the news RSS feed there instead. This removes what the old way left: its shares, its stored keys
 * (the Page token and app secret among them) and its open dead letters.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('social_shares')->where('platform', 'facebook')->delete();
        DB::table('site_settings')->whereIn('key', ['facebook.page_id', 'facebook.page_token', 'facebook.app_id', 'facebook.app_secret'])->delete();
        DB::table('automation_dead_letters')->whereNull('resolved_at')->whereIn('module', ['social:facebook', 'social:facebook-token'])
            ->update(['resolution' => 'dismissed', 'resolved_at' => now(), 'updated_at' => now()]);
        Cache::forget('social:facebook-token');
        Settings::flush();
    }

    public function down(): void
    {
        // nothing to bring back: the keys were secrets of a way that is gone
    }
};
