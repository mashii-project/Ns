<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * The event calendar. Everything time-limited (double xp, weekend clan bonus,
 * seasonal events, limited packages, seasons) is a row here and switches itself
 * on and off; nobody has to start or stop events by hand.
 *
 * recurrence:
 *   once    starts_at .. ends_at
 *   weekly  every week on `days` (0 = Sunday .. 6 = Saturday), all day
 *   yearly  every year from `from` (MM-DD) to `to` (MM-DD), may wrap the new year
 *   easter  every year, `before`/`after` days around Easter Sunday
 * Times are in the game time zone (config genjutsu.game_timezone).
 */
return new class extends Migration
{
    /** Game server 1 (classic) has its own database. */
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('game_events', function (Blueprint $table) {
            $table->id();
            $table->string('key', 60)->index();          // what it switches on: double_xp, clan_double_rep, event.halloween ...
            $table->string('name', 100);
            $table->string('recurrence', 10)->default('once');
            $table->json('rule')->nullable();             // days / from / to / before / after
            $table->timestamp('starts_at')->nullable();
            $table->timestamp('ends_at')->nullable();
            $table->json('params')->nullable();           // feature settings (rewards, rates, panel ...)
            $table->boolean('enabled')->default(true);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('game_events');
    }
};
