<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Every run of a calendar event or season with its state (App\Game\Events\EventRuns):
 * scheduled > active > closing > ended > rewarded, or cancelled when it was taken off the
 * calendar. event_transitions logs each change with the time it happened by the calendar.
 */
return new class extends Migration
{
    /** Game server 1 (classic) has its own database. */
    protected $connection = 'classic';

    public function up(): void
    {
        $s = Schema::connection($this->connection);
        $s->create('event_runs', function (Blueprint $table) {
            $table->id();
            $table->string('key', 60);                    // game_events key, or season.clan / season.pvp / season.pve
            $table->string('name', 120);
            $table->string('kind', 10);                   // event, weekly, sale, season
            $table->string('ref', 20)->nullable();        // season number (PvE: Y-m)
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();
            $table->timestamp('closing_at')->nullable();
            $table->string('state', 12)->default('scheduled');
            $table->timestamp('rewarded_at')->nullable();
            $table->json('summary')->nullable();          // seasons: the top 3 when the rewards went out
            $table->timestamps();
            $table->unique(['key', 'starts_at']);
            $table->index(['state', 'ends_at']);
        });
        $s->create('event_transitions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('event_run_id')->index();
            $table->string('from', 12)->nullable();
            $table->string('to', 12);
            $table->timestamp('at')->nullable();          // when it happened by the calendar
            $table->string('note', 255)->nullable();
            $table->timestamp('created_at')->nullable();  // when the job wrote it down
        });

        // Event names the calendar page and the game's Events sign show: no dash separators.
        $fix = fn (?string $text) => $text === null ? null : str_replace(['Limited Offer - ', 'Limited Skill Package - '], ['Limited Offer: ', 'Limited Skill Package: '], $text);
        foreach (DB::connection($this->connection)->table('game_events')->whereIn('key', ['offer.battle_soul', 'offer.iron_patriot', 'offer.rabbit_boxing'])->get(['id', 'name', 'params']) as $row) {
            DB::connection($this->connection)->table('game_events')->where('id', $row->id)->update(['name' => $fix($row->name), 'params' => $fix($row->params)]);
        }
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('event_transitions');
        Schema::connection($this->connection)->dropIfExists('event_runs');
    }
};
