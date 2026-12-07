<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * A gift code can belong to one account (reseller codes: only the buyer can redeem it) and to
 * a batch (the reseller stock purchase it came from), for audits and revoking.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('gift_codes', function (Blueprint $table) {
            $table->unsignedBigInteger('locked_to_user_id')->nullable()->after('rewards')->index();
            $table->string('batch_id', 40)->nullable()->after('locked_to_user_id')->index();
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('gift_codes', function (Blueprint $table) {
            $table->dropIndex(['locked_to_user_id']);
            $table->dropIndex(['batch_id']);
            $table->dropColumn(['locked_to_user_id', 'batch_id']);
        });
    }
};
