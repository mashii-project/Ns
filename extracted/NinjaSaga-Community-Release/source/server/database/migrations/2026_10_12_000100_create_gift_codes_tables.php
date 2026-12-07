<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Gift codes (in-game "Claim Code": an 8 + 16 character code, Anni4th.claimStickerGift):
 * rewards for giveaways and community events, each account claims a code once.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('gift_codes', function (Blueprint $table) {
            $table->id();
            $table->string('name', 100);                    // note / batch name
            $table->string('code1', 8);
            $table->string('code2', 16);
            $table->json('rewards');                        // reward ids (Rewards::grant)
            $table->unsignedInteger('max_uses')->nullable(); // null = any number of accounts
            $table->unsignedInteger('uses')->default(0);
            $table->unsignedSmallInteger('min_level')->default(1);
            $table->boolean('enabled')->default(true);
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
            $table->unique(['code1', 'code2']);
            $table->index('name');
        });
        Schema::connection($this->connection)->create('gift_code_claims', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('gift_code_id');
            $table->unsignedBigInteger('user_id');
            $table->unsignedBigInteger('character_id');
            $table->timestamp('created_at')->nullable();
            $table->unique(['gift_code_id', 'user_id']);
            $table->index('user_id');
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('gift_code_claims');
        Schema::connection($this->connection)->dropIfExists('gift_codes');
    }
};
