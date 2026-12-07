<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The Wall of Fame (Ninja Sage WallOfFame) names each season's winning clan with its master: the
 * master of the clan when the season was archived (App\Game\Support\ClanSeason).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->table('clan_season_results', function (Blueprint $table) {
            $table->unsignedBigInteger('master_id')->nullable()->after('name');
            $table->string('master', 40)->nullable()->after('master_id');
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->table('clan_season_results', fn (Blueprint $table) => $table->dropColumn(['master_id', 'master']));
    }
};
