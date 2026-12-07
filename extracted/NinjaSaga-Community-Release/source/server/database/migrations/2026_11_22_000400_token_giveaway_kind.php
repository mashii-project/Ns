<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * What a Discord giveaway gives: "tokens" (prize = Tokens) or "emblem" (prize = days of Ninja Emblem;
 * the weekly Ninja Emblem giveaway next to the Token ones).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('token_giveaways', function (Blueprint $table) {
            $table->string('kind', 10)->default('tokens')->after('title');
        });
    }

    public function down(): void
    {
        Schema::table('token_giveaways', function (Blueprint $table) {
            $table->dropColumn('kind');
        });
    }
};
