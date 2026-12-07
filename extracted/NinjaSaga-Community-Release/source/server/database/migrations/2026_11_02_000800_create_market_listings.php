<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Market (App\Game\Ui\Panels\Market, 3.3's Trade Item / Trading List / My Transaction): items players put
 * on sale for Market Coins. A listing holds the item until it is sold, cancelled or ends unsold.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('gj_market_listings', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('seller_user_id');
            $table->unsignedBigInteger('seller_character_id');
            $table->string('seller_name', 40);
            $table->string('item', 20);                         // client id as listed: wpn921, set1412, back364
            $table->unsignedInteger('price');                   // Market Coins
            $table->string('status', 12)->default('active');    // active, sold, cancelled, expired
            $table->unsignedBigInteger('buyer_character_id')->nullable();
            $table->string('buyer_name', 40)->nullable();
            $table->unsignedInteger('fee')->default(0);         // kept by the market on a sale
            $table->timestamp('expires_at');
            $table->timestamp('closed_at')->nullable();
            $table->timestamps();
            $table->index(['status', 'expires_at']);
            $table->index(['seller_character_id', 'status']);
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('gj_market_listings');
    }
};
