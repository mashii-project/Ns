<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** clan_history.type holds the panel's free-text type 1000 too. */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('clan_history', function (Blueprint $table) {
            $table->unsignedSmallInteger('type')->change();
        });
    }

    public function down(): void
    {
    }
};
