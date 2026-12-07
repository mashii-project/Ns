<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Clans of the classic 3.3 server (clan_panel / clan_shop). Reputation is per clan
 * season; a member's stamina refills every half hour; prestige is the member's own
 * clan currency (clan shop), kept on the character.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        $s = Schema::connection($this->connection);

        $s->create('clans', function (Blueprint $table) {
            $table->id();
            $table->string('name', 20)->unique();
            $table->unsignedBigInteger('master_id');
            $table->unsignedInteger('season')->default(0);
            $table->unsignedBigInteger('reputation')->default(0);
            $table->unsignedBigInteger('gold')->default(0);
            $table->unsignedBigInteger('tokens')->default(0);
            $table->unsignedSmallInteger('member_slots')->default(20);
            $table->json('buildings')->nullable();              // {"1": level, ...}
            $table->text('announcement')->nullable();
            $table->unsignedInteger('tournament')->default(0);  // season it registered for
            $table->date('today')->nullable();                  // daily reputation board
            $table->unsignedBigInteger('today_reputation')->default(0);
            $table->boolean('today_bonus')->default(false);
            $table->timestamps();
            $table->index(['season', 'reputation']);
        });

        $s->create('clan_members', function (Blueprint $table) {
            $table->unsignedBigInteger('character_id')->primary();
            $table->unsignedBigInteger('clan_id')->index();
            $table->unsignedSmallInteger('stamina')->default(100);
            $table->unsignedSmallInteger('max_stamina')->default(100);
            $table->unsignedInteger('stamina_at')->default(0);   // unix time of the stored stamina
            $table->unsignedInteger('season')->default(0);
            $table->unsignedBigInteger('reputation_gain')->default(0);   // this season
            $table->unsignedBigInteger('donated_gold')->default(0);
            $table->unsignedBigInteger('donated_tokens')->default(0);
            $table->timestamp('joined_at')->nullable();
        });

        $s->create('clan_requests', function (Blueprint $table) {
            $table->unsignedBigInteger('clan_id');
            $table->unsignedBigInteger('character_id');
            $table->timestamp('created_at')->nullable();
            $table->primary(['clan_id', 'character_id']);
        });

        $s->create('clan_history', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('clan_id')->index();
            $table->unsignedTinyInteger('type');
            $table->string('type_data', 200);
            $table->timestamp('created_at')->nullable();
        });

        $s->create('clan_battles', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('character_id')->index();
            $table->unsignedBigInteger('clan_id');
            $table->unsignedBigInteger('target_clan_id');
            $table->string('defenders', 60)->default('');
            $table->string('recruits', 40)->default('');
            $table->boolean('quick')->default(false);
            $table->tinyInteger('result')->default(-1);         // -1 running, 0 lost, 1 won
            $table->unsignedInteger('reputation')->default(0);
            $table->unsignedInteger('prestige')->default(0);
            $table->unsignedInteger('season')->default(0);
            $table->timestamp('created_at')->nullable();
            $table->timestamp('finished_at')->nullable();
        });

        $s->create('clan_season_results', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('season');
            $table->unsignedSmallInteger('rank');
            $table->unsignedBigInteger('clan_id');
            $table->string('name', 20);
            $table->unsignedBigInteger('reputation');
            $table->unsignedSmallInteger('members');
            $table->timestamp('created_at')->nullable();
            $table->unique(['season', 'rank']);
        });

        $s->table('characters', function (Blueprint $table) {
            $table->unsignedBigInteger('prestige')->default(0);
        });
    }

    public function down(): void
    {
        $s = Schema::connection($this->connection);
        $s->table('characters', fn (Blueprint $t) => $t->dropColumn('prestige'));
        foreach (['clan_season_results', 'clan_battles', 'clan_history', 'clan_requests', 'clan_members', 'clans'] as $t) {
            $s->dropIfExists($t);
        }
    }
};
