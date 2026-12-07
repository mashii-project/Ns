<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Redeem Tickets (App\Game\Ui\Panels\RedeemTicket, Ninja Sage's RedeemTicket): an account's
 * tickets and the tokens bought toward the next one (App\Payments\Fulfillment).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->unsignedInteger('redeem_tickets')->default(0);
            $table->unsignedInteger('redeem_progress')->default(0);
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['redeem_tickets', 'redeem_progress']);
        });
    }
};
