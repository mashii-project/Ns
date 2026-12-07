<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Discount codes staff give resellers: an extra percent off a bulk stock order, on top of the
 * quantity discount (never above resellers.max_total_discount). For one reseller or for all.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('reseller_discount_codes', function (Blueprint $table) {
            $table->id();
            $table->string('code', 32)->unique();
            $table->unsignedTinyInteger('percent');
            $table->foreignId('reseller_id')->nullable()->constrained()->cascadeOnDelete(); // null = any reseller
            $table->unsignedInteger('max_uses')->nullable();      // paid orders; null = no limit
            $table->unsignedInteger('uses')->default(0);
            $table->timestamp('expires_at')->nullable();
            $table->boolean('enabled')->default(true);
            $table->string('note', 200)->nullable();
            $table->timestamps();
        });

        Schema::table('reseller_purchases', function (Blueprint $table) {
            $table->foreignId('discount_code_id')->nullable()->after('discount_percent')->constrained('reseller_discount_codes')->nullOnDelete();
            $table->unsignedTinyInteger('code_percent')->default(0)->after('discount_code_id');
        });
    }

    public function down(): void
    {
        Schema::table('reseller_purchases', function (Blueprint $table) {
            $table->dropConstrainedForeignId('discount_code_id');
            $table->dropColumn('code_percent');
        });
        Schema::dropIfExists('reseller_discount_codes');
    }
};
