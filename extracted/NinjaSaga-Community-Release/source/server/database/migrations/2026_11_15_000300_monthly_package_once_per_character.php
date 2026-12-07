<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Buyers choose their monthly package now: a claim of the period is used on any offered package,
 * and a character gets each package once, ever (not once per period). Later duplicates of a
 * character's package are dropped (the first claim stays), then the keys follow the new rule.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        $db = DB::connection($this->connection);
        $keep = $db->table('monthly_package_claims')->selectRaw('MIN(id) as id')->groupBy('character_id', 'package')->pluck('id')->all();
        $db->table('monthly_package_claims')->whereNotIn('id', $keep ?: [0])->delete();

        Schema::connection($this->connection)->table('monthly_package_claims', function (Blueprint $table) {
            $table->index(['user_id', 'period']);
            $table->unique(['character_id', 'package']);
        });
        Schema::connection($this->connection)->table('monthly_package_claims', function (Blueprint $table) {
            $table->dropUnique(['character_id', 'package', 'period']);
            $table->dropIndex(['user_id', 'package', 'period']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('monthly_package_claims', function (Blueprint $table) {
            $table->unique(['character_id', 'package', 'period']);
            $table->index(['user_id', 'package', 'period']);
        });
        Schema::connection($this->connection)->table('monthly_package_claims', function (Blueprint $table) {
            $table->dropUnique(['character_id', 'package']);
            $table->dropIndex(['user_id', 'period']);
        });
    }
};
