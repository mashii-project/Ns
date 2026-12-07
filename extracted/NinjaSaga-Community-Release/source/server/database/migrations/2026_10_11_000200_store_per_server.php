<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The store sells for one game server at a time: packages may be limited to a server,
 * every order says which server receives it and which promotion (sale, first top-up
 * bonus) changed its price or tokens.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('token_packages', function (Blueprint $table) {
            $table->string('server', 20)->default('all')->after('id')->index();
        });
        Schema::table('payment_orders', function (Blueprint $table) {
            $table->string('server', 20)->default('classic')->after('user_id')->index();
            $table->unsignedInteger('list_price_cents')->nullable()->after('price_cents');   // before a discount
            $table->unsignedInteger('bonus_tokens')->default(0)->after('tokens');           // included in tokens
            $table->string('promotion', 120)->nullable()->after('bonus_tokens');
        });
    }

    public function down(): void
    {
        Schema::table('token_packages', fn (Blueprint $table) => $table->dropColumn('server'));
        Schema::table('payment_orders', fn (Blueprint $table) => $table->dropColumn(['server', 'list_price_cents', 'bonus_tokens', 'promotion']));
    }
};
