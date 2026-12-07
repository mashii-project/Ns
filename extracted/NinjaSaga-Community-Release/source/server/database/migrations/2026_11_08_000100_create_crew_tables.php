<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Crew (App\Game\Crew, Ninja Sage's crew screens on 3.3's Crew building): crews and their members,
 * each ninja's crew war state (stamina, merit), join requests and invitations, the crew's history,
 * the castles of a season with the damage crews did on them, every battle, and the seasons' totals.
 * Member stats (damage, boss kills, merit, donations) belong to one season (column season).
 */
return new class extends Migration
{
    public function up(): void
    {
        $db = Schema::connection('classic');
        $db->create('gj_crews', function (Blueprint $t) {
            $t->id();
            $t->string('name', 20)->unique();
            $t->unsignedBigInteger('master_id');
            $t->unsignedBigInteger('elder_id')->nullable();
            $t->unsignedTinyInteger('max_members')->default(20);
            $t->unsignedBigInteger('golds')->default(0);
            $t->unsignedInteger('tokens')->default(0);
            $t->unsignedTinyInteger('kushi_dango')->default(0);
            $t->unsignedTinyInteger('tea_house')->default(0);
            $t->unsignedTinyInteger('bath_house')->default(0);
            $t->unsignedTinyInteger('training_centre')->default(0);
            $t->string('announcement', 300)->nullable();
            $t->timestamp('renamed_at')->nullable();
            $t->timestamps();
        });
        $db->create('gj_crew_members', function (Blueprint $t) {
            $t->id();
            $t->unsignedBigInteger('crew_id')->index();
            $t->unsignedBigInteger('character_id')->unique();
            $t->unsignedBigInteger('user_id')->index();
            $t->unsignedTinyInteger('role')->default(2);           // Phase 2: 1 defender, 2 attacker (Ninja Sage's frames)
            $t->unsignedInteger('season')->default(0);              // the season of the stats below
            $t->unsignedBigInteger('damage')->default(0);
            $t->unsignedInteger('boss_kill')->default(0);
            $t->unsignedInteger('merit_earned')->default(0);
            $t->unsignedBigInteger('gold_donated')->default(0);
            $t->unsignedInteger('token_donated')->default(0);
            $t->unsignedInteger('defender_hp')->default(0);         // a defender's life in Phase 2
            $t->unsignedInteger('defender_max')->default(0);
            $t->timestamp('joined_at')->nullable();
            $t->timestamps();
        });
        $db->create('gj_crew_chars', function (Blueprint $t) {
            $t->unsignedBigInteger('character_id')->primary();
            $t->unsignedSmallInteger('stamina')->default(100);
            $t->unsignedSmallInteger('max_stamina')->default(100);
            $t->timestamp('stamina_at')->nullable();                // last regeneration tick
            $t->unsignedInteger('merit')->default(0);               // Crew Shop currency
            $t->timestamp('role_limit_at')->nullable();             // next role switch
            $t->timestamp('left_at')->nullable();                   // left or was kicked: joining waits
            $t->timestamp('recover_at')->nullable();                // next free wall recovery
            $t->date('mg_day')->nullable();                         // mini game day, plays, bought plays
            $t->unsignedTinyInteger('mg_used')->default(0);
            $t->unsignedTinyInteger('mg_bought')->default(0);
            $t->timestamps();
        });
        $db->create('gj_crew_requests', function (Blueprint $t) {
            $t->id();
            $t->unsignedBigInteger('crew_id');
            $t->unsignedBigInteger('character_id')->index();
            $t->string('kind', 8)->default('request');              // request (to join) or invite (by the crew)
            $t->timestamp('created_at')->nullable();
            $t->unique(['crew_id', 'character_id']);
        });
        $db->create('gj_crew_history', function (Blueprint $t) {
            $t->id();
            $t->unsignedBigInteger('crew_id');
            $t->string('text', 255);
            $t->timestamp('created_at')->nullable();
            $t->index(['crew_id', 'id']);
        });
        $db->create('gj_crew_castles', function (Blueprint $t) {
            $t->id();
            $t->unsignedInteger('season');
            $t->unsignedTinyInteger('slot');
            $t->string('name', 40);
            $t->unsignedBigInteger('owner_crew_id')->nullable();
            $t->unsignedInteger('wall')->default(0);
            $t->unsignedInteger('wall_max')->default(0);
            $t->unsignedInteger('round')->default(1);               // Phase 2 siege: damage counts per round
            $t->timestamp('captured_at')->nullable();
            $t->timestamps();
            $t->unique(['season', 'slot']);
        });
        $db->create('gj_crew_damage', function (Blueprint $t) {
            $t->id();
            $t->unsignedInteger('season');
            $t->unsignedTinyInteger('slot');
            $t->unsignedBigInteger('crew_id');
            $t->unsignedTinyInteger('phase');
            $t->unsignedInteger('round')->default(0);
            $t->unsignedBigInteger('damage')->default(0);
            $t->unique(['season', 'slot', 'crew_id', 'phase', 'round'], 'gj_crew_damage_key');
        });
        $db->create('gj_crew_battles', function (Blueprint $t) {
            $t->id();
            $t->unsignedInteger('season');
            $t->unsignedTinyInteger('phase');
            $t->unsignedTinyInteger('slot');
            $t->unsignedBigInteger('crew_id');
            $t->unsignedBigInteger('character_id')->index();
            $t->unsignedBigInteger('target_crew_id')->nullable();
            $t->unsignedInteger('damage')->default(0);
            $t->unsignedInteger('merit')->default(0);
            $t->boolean('won')->default(false);
            $t->string('note', 60)->nullable();
            $t->timestamp('created_at')->nullable();
            $t->index(['season', 'crew_id']);
        });
        $db->create('gj_crew_seasons', function (Blueprint $t) {
            $t->unsignedInteger('season')->primary();
            $t->unsignedBigInteger('spent')->default(0);           // tokens spent on the crew war (the pool's share)
            $t->timestamp('castles_at')->nullable();                // Phase 1 result: castles given out
            $t->timestamp('rewarded_at')->nullable();
            $t->json('summary')->nullable();
            $t->timestamps();
        });
    }

    public function down(): void
    {
        foreach (['gj_crew_seasons', 'gj_crew_battles', 'gj_crew_damage', 'gj_crew_castles', 'gj_crew_history', 'gj_crew_requests', 'gj_crew_chars', 'gj_crew_members', 'gj_crews'] as $table) {
            Schema::connection('classic')->dropIfExists($table);
        }
    }
};
