<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // What the Store sells. Prices are in cents of payments.currency.
        Schema::create('token_packages', function (Blueprint $table) {
            $table->id();
            $table->string('name', 80);
            $table->string('description', 200)->nullable();
            $table->unsignedInteger('tokens')->default(0);
            $table->boolean('grants_emblem')->default(false);
            $table->json('bonus_rewards')->nullable();          // reward ids mailed in game, e.g. ["wpn_123", "gold_5000"]
            $table->unsignedInteger('price_cents');
            $table->unsignedInteger('compare_cents')->nullable(); // old price, shown struck through
            $table->string('badge', 30)->nullable();               // e.g. "Limited", "Best value"
            $table->boolean('is_active')->default(true);
            $table->unsignedInteger('sort')->default(0);
            $table->timestamps();
        });

        Schema::create('payment_orders', function (Blueprint $table) {
            $table->id();
            $table->string('public_id', 20)->unique();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->foreignId('token_package_id')->nullable()->constrained()->nullOnDelete();
            $table->unsignedBigInteger('character_id')->nullable();  // receives bonus items
            $table->string('method', 20);                            // nowpayments | rewarble
            $table->string('status', 20)->index();
            $table->string('package_name', 80);
            $table->unsignedInteger('price_cents');
            $table->string('currency', 10);
            $table->unsignedInteger('tokens')->default(0);
            $table->boolean('grants_emblem')->default(false);
            $table->json('bonus_rewards')->nullable();

            // NOWPayments
            $table->string('provider_invoice_id', 64)->nullable()->index();
            $table->string('provider_payment_id', 64)->nullable()->index();
            $table->string('invoice_url', 500)->nullable();
            $table->string('provider_status', 30)->nullable();
            $table->string('pay_currency', 20)->nullable();
            $table->string('actually_paid', 40)->nullable();
            $table->json('provider_payload')->nullable();

            // Rewarble gift card
            $table->text('gift_code')->nullable();                   // encrypted
            $table->string('gift_code_hash', 64)->nullable()->unique();

            $table->string('staff_note', 500)->nullable();
            $table->string('player_note', 500)->nullable();
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamp('credited_at')->nullable();
            $table->string('ip', 45)->nullable();
            $table->timestamps();

            $table->index(['user_id', 'created_at']);
        });

        // Every change to a balance made outside the game (purchases, refunds, staff).
        Schema::create('token_ledger', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->integer('delta');
            $table->bigInteger('balance_after');
            $table->string('reason', 30);                             // purchase | staff | refund
            $table->foreignId('payment_order_id')->nullable()->constrained()->nullOnDelete();
            $table->foreignId('actor_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('note', 255)->nullable();
            $table->timestamp('created_at')->useCurrent();
            $table->index(['user_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('token_ledger');
        Schema::dropIfExists('payment_orders');
        Schema::dropIfExists('token_packages');
    }
};
