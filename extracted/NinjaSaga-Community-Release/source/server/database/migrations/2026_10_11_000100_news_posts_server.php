<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * News belongs to one game server or to all of them; automatic posts (event start,
 * sales) remember what made them so a re-run never posts twice.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('news_posts', function (Blueprint $table) {
            $table->string('server', 20)->default('all')->after('slug')->index();
            $table->string('source_key', 120)->nullable()->unique()->after('author_id');
        });
    }

    public function down(): void
    {
        Schema::table('news_posts', function (Blueprint $table) {
            $table->dropColumn(['server', 'source_key']);
        });
    }
};
