<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Monthly packages claimed: one per character and package period, each using one purchase. */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('monthly_package_claims', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id');
            $table->unsignedBigInteger('character_id');
            $table->string('package', 20);
            $table->string('period', 20);          // start of the package period, Y-m-d
            $table->timestamp('created_at')->nullable();
            $table->unique(['character_id', 'package', 'period']);
            $table->index(['user_id', 'package', 'period']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('monthly_package_claims');
    }
};
