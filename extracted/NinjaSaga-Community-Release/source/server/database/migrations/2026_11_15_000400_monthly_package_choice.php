<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The buyer chooses the free monthly package and how it arrives at the Store checkout:
 * the order keeps the choice (package key, "game" = claim it in the game, "mail" = sent by
 * in-game mail to the order's character) until it is paid.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->string('monthly_package', 20)->nullable()->after('bonus_rewards');
            $table->string('monthly_delivery', 10)->nullable()->after('monthly_package');
        });
    }

    public function down(): void
    {
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropColumn(['monthly_package', 'monthly_delivery']);
        });
    }
};
