<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Season check (App\Game\Seasons\Audit). When a clan, Arena or Cooperative Hunting season ends, its
 * standings are frozen (season_audits, season_entries; clan members in season_entry_users) and the
 * rules look for points that were not won fairly (season_findings, each with its evidence). For
 * 24 hours every player sees their own report and can appeal (season_appeals); then the final
 * ranking gets its rewards by mail. pve_battles and pvp_battles.points keep what the rules read.
 */
return new class extends Migration
{
    /** Game server 1 (classic) has its own database. */
    protected $connection = 'classic';

    public function up(): void
    {
        $s = Schema::connection($this->connection);
        $s->create('season_audits', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 10);                       // clan, pvp, pve
            $table->string('ref', 20);                        // season number (PvE: Y-m)
            $table->string('name', 80);
            $table->string('status', 10)->default('checking');   // checking, paid
            $table->timestamp('ended_at')->nullable();
            $table->timestamp('review_until')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->json('summary')->nullable();
            $table->timestamps();
            $table->unique(['kind', 'ref']);
        });
        $s->create('season_entries', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('audit_id')->index();
            $table->string('subject_type', 10);               // character, clan
            $table->unsignedBigInteger('subject_id');
            $table->unsignedBigInteger('user_id')->nullable()->index();
            $table->string('name', 60);
            $table->bigInteger('points');
            $table->bigInteger('deducted')->default(0);
            $table->unsignedInteger('frozen_rank');
            $table->unsignedInteger('final_rank')->nullable();   // null: left out (banned, disqualified)
            $table->boolean('excluded')->default(false);
            $table->json('data')->nullable();
            $table->json('rewards')->nullable();
            $table->timestamp('rewarded_at')->nullable();
            $table->unique(['audit_id', 'subject_type', 'subject_id']);
            $table->index(['audit_id', 'final_rank']);
        });
        $s->create('season_entry_users', function (Blueprint $table) {   // the members of a clan entry
            $table->unsignedBigInteger('entry_id');
            $table->unsignedBigInteger('character_id');
            $table->unsignedBigInteger('user_id')->index();
            $table->primary(['entry_id', 'character_id']);
        });
        $s->create('season_findings', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('audit_id')->index();
            $table->unsignedBigInteger('entry_id')->index();
            $table->string('rule', 40);
            $table->unsignedTinyInteger('weight')->default(1);
            $table->bigInteger('points')->default(0);
            $table->json('evidence')->nullable();
            $table->string('status', 12)->default('active');   // active, overturned
            $table->string('note', 255)->nullable();
            $table->unsignedBigInteger('decided_by')->nullable();
            $table->timestamp('decided_at')->nullable();
            $table->timestamps();
        });
        $s->create('season_appeals', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('audit_id')->index();
            $table->unsignedBigInteger('entry_id');
            $table->unsignedBigInteger('user_id');
            $table->text('message');
            $table->string('status', 10)->default('open');       // open, accepted, rejected
            $table->text('reply')->nullable();
            $table->unsignedBigInteger('decided_by')->nullable();
            $table->timestamp('decided_at')->nullable();
            $table->timestamps();
            $table->unique(['entry_id', 'user_id']);
            $table->index('status');
        });
        // Cooperative Hunting battles: the party and each member's score (the rules check party bonuses).
        $s->create('pve_battles', function (Blueprint $table) {
            $table->id();
            $table->string('season', 7)->index();
            $table->string('match_key', 60)->unique();
            $table->unsignedSmallInteger('quest');
            $table->json('members');
            $table->json('scores');
            $table->decimal('bonus', 4, 2)->default(1);
            $table->timestamp('created_at')->nullable();
        });
        // The rating each player got from an Arena match (season rules remove what alt accounts gave).
        $s->table('pvp_battles', fn (Blueprint $table) => $table->json('points')->nullable()->after('season'));
    }

    public function down(): void
    {
        $s = Schema::connection($this->connection);
        $s->table('pvp_battles', fn (Blueprint $table) => $table->dropColumn('points'));
        foreach (['pve_battles', 'season_appeals', 'season_findings', 'season_entry_users', 'season_entries', 'season_audits'] as $t) {
            $s->dropIfExists($t);
        }
    }
};
