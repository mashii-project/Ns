<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Resellers become a gift card shop (2026-11-22): they buy gift codes with a cart, see them and
 * sell them their own way; buyers find them in the Store with their contact and payment methods.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('resellers', function (Blueprint $table) {
            $table->boolean('listed')->default(true)->after('status');              // shown to buyers (staff can hide test accounts)
            $table->string('public_contact', 500)->nullable()->after('payment_info'); // how buyers reach them (shown in the Store)
        });
        Schema::table('reseller_purchases', function (Blueprint $table) {
            $table->json('lines')->nullable()->after('rewards');   // cart: [{package, name, quantity, unit_cents, rewards}]
        });
    }

    public function down(): void
    {
        Schema::table('resellers', fn (Blueprint $t) => $t->dropColumn(['listed', 'public_contact']));
        Schema::table('reseller_purchases', fn (Blueprint $t) => $t->dropColumn('lines'));
    }
};
