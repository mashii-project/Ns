<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Prize ladder for Free Token giveaways: prize is what the first winner drawn gets, prize_min what the
 * last one gets (null = everyone gets prize). Each winner keeps the amount they were given (prize).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('token_giveaways', function (Blueprint $table) {
            $table->unsignedInteger('prize_min')->nullable()->after('prize');
        });
        Schema::table('token_giveaway_winners', function (Blueprint $table) {
            $table->unsignedInteger('prize')->nullable()->after('discord_id');
        });
    }

    public function down(): void
    {
        Schema::table('token_giveaway_winners', function (Blueprint $table) {
            $table->dropColumn('prize');
        });
        Schema::table('token_giveaways', function (Blueprint $table) {
            $table->dropColumn('prize_min');
        });
    }
};
