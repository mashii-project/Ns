<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Free Tokens (App\Support\FreeTokens): tokens given for free that end on a date. Every gift is a
 * grant with its own end (free_token_grants); spending takes from the grant that ends first.
 * free_token_ledger keeps every change. users.free_tokens_welcome_at: the account's one welcome
 * gift was decided (given, or held back by the one per device rule).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::create('free_token_grants', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id');
            $table->unsignedInteger('amount');
            $table->unsignedInteger('remaining');
            $table->string('source', 20);                  // welcome, admin, giveaway
            $table->string('ref', 64)->nullable();         // what it was for; one grant per account, source and ref
            $table->string('note', 255)->nullable();
            $table->unsignedBigInteger('granted_by')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamp('warned_at')->nullable();    // "ends soon" mail sent
            $table->timestamp('closed_at')->nullable();    // ended or taken back; what was left is in closed_left
            $table->string('closed_as', 10)->nullable();   // expired, revoked
            $table->unsignedInteger('closed_left')->default(0);
            $table->timestamp('created_at')->nullable();
            $table->index(['user_id', 'closed_at', 'expires_at']);
            $table->index(['closed_at', 'expires_at']);
            $table->unique(['user_id', 'source', 'ref']);
        });
        Schema::create('free_token_ledger', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->integer('delta');
            $table->unsignedInteger('balance_after');
            $table->string('reason', 40);
            $table->string('note', 255)->nullable();       // the grants touched: "12:300,15:200"
            $table->timestamp('created_at')->nullable();
        });
        Schema::table('users', function (Blueprint $table) {
            $table->timestamp('free_tokens_welcome_at')->nullable()->after('emblem_trial_ended_at');
        });
    }

    public function down(): void
    {
        Schema::table('users', fn (Blueprint $table) => $table->dropColumn('free_tokens_welcome_at'));
        Schema::dropIfExists('free_token_ledger');
        Schema::dropIfExists('free_token_grants');
    }
};
