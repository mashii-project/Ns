<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Resellers (e-pin sellers, decided 2026-10-31): applications, stock bought in bulk with crypto,
 * codes kept encrypted until a buyer gets one, local prices, buyer requests with their chat,
 * reviews, reports and an append-only audit log. Plus every account's network and device traces
 * (anti-fraud) and profile photos.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('resellers', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->unique()->constrained()->cascadeOnDelete();
            $table->string('status', 20)->index();             // pending | approved | rejected | banned
            $table->string('display_name', 40);
            $table->string('about', 500)->nullable();          // public profile text
            $table->string('payment_info', 1000)->nullable();  // how buyers pay; shown to their buyers only
            $table->json('countries');                          // ISO codes the reseller sells in
            $table->text('contact');                            // encrypted, staff only
            $table->string('plan', 1000)->nullable();          // how they will sell (application)
            $table->unsignedTinyInteger('score')->default(0);  // automatic pre-check, 0-100
            $table->json('score_notes')->nullable();
            $table->unsignedInteger('stock_limit')->default(0); // staff override; 0 = automatic by sales
            $table->unsignedInteger('sales_count')->default(0);
            $table->decimal('rating', 3, 2)->nullable();
            $table->unsignedInteger('rating_count')->default(0);
            $table->string('staff_note', 500)->nullable();
            $table->foreignId('reviewed_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamp('approved_at')->nullable();
            $table->timestamp('banned_at')->nullable();
            $table->timestamps();
        });

        Schema::create('reseller_purchases', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('token_package_id')->nullable()->constrained()->nullOnDelete();
            $table->string('package_name', 80);
            $table->unsignedInteger('quantity');
            $table->unsignedInteger('unit_cents');             // store price of one package then
            $table->unsignedTinyInteger('discount_percent');
            $table->unsignedInteger('total_cents');
            $table->json('rewards');                           // what one code gives (gift code rewards)
            $table->unsignedInteger('tokens')->default(0);
            $table->boolean('grants_emblem')->default(false);
            $table->string('status', 20)->default('pending'); // pending | stocked | cancelled
            $table->timestamp('stocked_at')->nullable();
            $table->timestamps();
        });

        Schema::table('payment_orders', function (Blueprint $table) {
            $table->string('kind', 20)->default('store')->after('server');   // store | reseller (stock)
            $table->foreignId('reseller_purchase_id')->nullable()->after('kind')->constrained()->nullOnDelete();
        });

        Schema::create('reseller_codes', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('reseller_purchase_id')->constrained()->cascadeOnDelete();
            $table->foreignId('token_package_id')->nullable()->constrained()->nullOnDelete();
            $table->text('code_enc');                           // AES-256-GCM, opened only at delivery
            $table->char('code_hash', 64)->unique();
            $table->string('status', 20)->default('stock');    // stock | sold | revoked
            $table->unsignedBigInteger('request_id')->nullable()->index();
            $table->foreignId('buyer_id')->nullable()->constrained('users')->nullOnDelete();
            $table->unsignedBigInteger('gift_code_id')->nullable();   // game database
            $table->timestamp('sold_at')->nullable();
            $table->timestamp('redeemed_at')->nullable();
            $table->timestamp('revoked_at')->nullable();
            $table->timestamps();
            $table->index(['reseller_id', 'token_package_id', 'status']);
        });

        Schema::create('reseller_prices', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('token_package_id')->constrained()->cascadeOnDelete();
            $table->string('country', 2);
            $table->string('currency', 3);
            $table->decimal('amount', 14, 2);
            $table->timestamps();
            $table->unique(['reseller_id', 'token_package_id', 'country']);
        });

        Schema::create('reseller_requests', function (Blueprint $table) {
            $table->id();
            $table->string('public_id', 20)->unique();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('buyer_id')->constrained('users')->cascadeOnDelete();
            $table->foreignId('token_package_id')->nullable()->constrained()->nullOnDelete();
            $table->string('package_name', 80);
            $table->string('country', 2);
            $table->string('currency', 3);
            $table->decimal('amount', 14, 2);
            $table->string('status', 20)->index();             // open | hold | disputed | delivered | cancelled
            $table->string('hold_reason', 255)->nullable();
            $table->string('cancelled_by', 20)->nullable();    // buyer | reseller | staff
            $table->string('buyer_ip', 45)->nullable();
            $table->string('buyer_device', 64)->nullable();
            $table->foreignId('staff_id')->nullable()->constrained('users')->nullOnDelete();   // staff who joined the chat
            $table->timestamp('staff_joined_at')->nullable();
            $table->timestamp('delivered_at')->nullable();
            $table->timestamp('cancelled_at')->nullable();
            $table->timestamps();
            $table->index(['buyer_id', 'status']);
            $table->index(['reseller_id', 'status']);
        });

        Schema::create('reseller_messages', function (Blueprint $table) {
            $table->id();
            $table->foreignId('request_id')->constrained('reseller_requests')->cascadeOnDelete();
            $table->foreignId('sender_id')->nullable()->constrained('users')->nullOnDelete();
            $table->string('role', 10);                         // buyer | reseller | staff | system
            $table->string('body', 1000);
            $table->timestamp('created_at')->useCurrent();
            $table->index(['request_id', 'id']);
        });

        Schema::create('reseller_reviews', function (Blueprint $table) {
            $table->id();
            $table->foreignId('request_id')->unique()->constrained('reseller_requests')->cascadeOnDelete();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('buyer_id')->constrained('users')->cascadeOnDelete();
            $table->unsignedTinyInteger('rating');
            $table->string('body', 500)->nullable();
            $table->boolean('hidden')->default(false);
            $table->timestamps();
        });

        Schema::create('reseller_reports', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reseller_id')->constrained()->cascadeOnDelete();
            $table->foreignId('request_id')->nullable()->constrained('reseller_requests')->nullOnDelete();
            $table->foreignId('reporter_id')->constrained('users')->cascadeOnDelete();
            $table->string('reason', 40);
            $table->string('body', 2000);
            $table->string('evidence', 500)->nullable();
            $table->string('status', 20)->default('open');    // open | resolved | dismissed
            $table->string('staff_note', 500)->nullable();
            $table->foreignId('handled_by')->nullable()->constrained('users')->nullOnDelete();
            $table->timestamp('handled_at')->nullable();
            $table->timestamps();
        });

        // Append-only: rows are never changed or removed (App\Models\ResellerAudit).
        Schema::create('reseller_audit', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('reseller_id')->nullable()->index();
            $table->unsignedBigInteger('request_id')->nullable()->index();
            $table->unsignedBigInteger('code_id')->nullable()->index();
            $table->unsignedBigInteger('actor_id')->nullable();
            $table->string('event', 40)->index();
            $table->string('ip', 45)->nullable();
            $table->string('device', 64)->nullable();
            $table->json('data')->nullable();
            $table->timestamp('created_at')->useCurrent();
        });

        // Where each account signs in from: IP address and browser fingerprint.
        Schema::create('user_traces', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('ip', 45);
            $table->string('device', 64)->default('');
            $table->unsignedInteger('hits')->default(1);
            $table->timestamp('first_seen_at')->useCurrent();
            $table->timestamp('last_seen_at')->useCurrent();
            $table->unique(['user_id', 'ip', 'device']);
            $table->index('ip');
            $table->index('device');
        });

        Schema::table('users', function (Blueprint $table) {
            $table->string('avatar', 60)->nullable();
            $table->char('avatar_hash', 64)->nullable()->index();
        });
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropIndex(['avatar_hash']);
            $table->dropColumn(['avatar', 'avatar_hash']);
        });
        Schema::dropIfExists('user_traces');
        Schema::dropIfExists('reseller_audit');
        Schema::dropIfExists('reseller_reports');
        Schema::dropIfExists('reseller_reviews');
        Schema::dropIfExists('reseller_messages');
        Schema::dropIfExists('reseller_requests');
        Schema::dropIfExists('reseller_prices');
        Schema::dropIfExists('reseller_codes');
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->dropConstrainedForeignId('reseller_purchase_id');
            $table->dropColumn('kind');
        });
        Schema::dropIfExists('reseller_purchases');
        Schema::dropIfExists('resellers');
    }
};
