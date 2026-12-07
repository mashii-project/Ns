<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Payments as decided on 2026-10-31: crypto through NOWPayments on our own page, cards and wallets
 * (PayPal, Apple Pay...) through PayGate.to with Card2Crypto as the fallback. Rewarble gift cards
 * are gone. Every gateway check is kept for the admin's health screen.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropUnique(['gift_code_hash']);
        });
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropColumn(['gift_code', 'gift_code_hash']);
            $table->string('provider', 20)->nullable()->after('method');            // nowpayments | paygate | card2crypto
            $table->string('pay_method', 30)->nullable()->after('provider');        // card methods: card, paypal, applepay...
            $table->string('provider_ref', 191)->nullable()->after('provider_payment_id')->index();   // card: the order's own receiving address
            $table->string('provider_txid', 100)->nullable()->after('provider_ref')->unique();      // card: the payment's transaction, never credited twice
            $table->string('pay_address', 191)->nullable()->after('pay_currency');  // crypto: where to send
            $table->string('pay_amount', 40)->nullable()->after('pay_address');
            $table->string('pay_network', 30)->nullable()->after('pay_amount');
            $table->string('pay_extra_id', 100)->nullable()->after('pay_network');  // memo / tag some coins need
            $table->timestamp('expires_at')->nullable()->after('pay_extra_id');
            $table->string('country', 2)->nullable()->after('ip');
        });

        Schema::create('payment_health', function (Blueprint $table) {
            $table->id();
            $table->string('provider', 20);
            $table->boolean('ok');
            $table->unsignedInteger('latency_ms')->nullable();
            $table->string('message', 255)->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['provider', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('payment_health');
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropIndex(['provider_ref']);
            $table->dropUnique(['provider_txid']);
        });
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropColumn(['provider', 'pay_method', 'provider_ref', 'provider_txid', 'pay_address', 'pay_amount', 'pay_network', 'pay_extra_id', 'expires_at', 'country']);
            $table->text('gift_code')->nullable();
            $table->string('gift_code_hash', 64)->nullable()->unique();
        });
    }
};
