<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;

/**
 * Mailtrap and SMTPfast are no longer mail providers (2026-11-22): their stored settings and API keys
 * go. The sending history (mail_provider_days) stays.
 */
return new class extends Migration
{
    public function up(): void
    {
        DB::table('site_settings')->where('key', 'like', 'mail.mailtrap.%')->orWhere('key', 'like', 'mail.smtpfast.%')->delete();
        Cache::forget('site-settings:v1');
    }

    public function down(): void
    {
        // the keys are not restored
    }
};
