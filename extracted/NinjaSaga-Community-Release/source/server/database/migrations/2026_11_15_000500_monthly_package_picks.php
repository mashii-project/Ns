<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * monthly_package_picks: one row per bought claim whose package the buyer chose (at the Store
 * checkout, or later on the Store page for claims without a choice). claim_id is set once the
 * package was given: mailed (mailed_to = the character) or claimed in the game. A pick does not
 * end with its period.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('monthly_package_picks', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id');
            $table->string('period', 20);                        // start of the package period, Y-m-d
            $table->string('package', 20);
            $table->string('delivery', 10);                      // game | mail
            $table->unsignedBigInteger('payment_order_id')->nullable()->unique();
            $table->unsignedBigInteger('claim_id')->nullable();
            $table->unsignedBigInteger('mailed_to')->nullable();
            $table->timestamp('created_at')->nullable();
            $table->index(['user_id', 'period']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('monthly_package_picks');
    }
};
