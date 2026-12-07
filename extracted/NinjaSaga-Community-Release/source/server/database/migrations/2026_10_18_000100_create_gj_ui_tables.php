<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** Server-drawn client windows (App\Game\Ui): prize feed, giveaway entries and draws. */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        // Big wins shown to everyone (Daily Gacha history, giveaway winners).
        Schema::connection($this->connection)->create('gj_feed', function (Blueprint $table) {
            $table->id();
            $table->string('kind', 20);
            $table->unsignedBigInteger('character_id');
            $table->string('character_name', 40);
            $table->string('reward', 40);
            $table->timestamp('created_at')->nullable();
            $table->index(['kind', 'id']);
        });
        // One entry per account and raffle (period = week number, slot = raffle of the week).
        Schema::connection($this->connection)->create('gj_giveaway_entries', function (Blueprint $table) {
            $table->id();
            $table->unsignedInteger('period');
            $table->unsignedTinyInteger('slot');
            $table->unsignedBigInteger('user_id');
            $table->unsignedBigInteger('character_id');
            $table->unsignedTinyInteger('tickets')->default(1);
            $table->timestamp('created_at')->nullable();
            $table->unique(['period', 'slot', 'user_id']);
        });
        // Raffles already drawn (each once) and their winners.
        Schema::connection($this->connection)->create('gj_giveaway_draws', function (Blueprint $table) {
            $table->unsignedInteger('period');
            $table->unsignedTinyInteger('slot');
            $table->json('prize');
            $table->json('winners');
            $table->timestamp('drawn_at')->nullable();
            $table->primary(['period', 'slot']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('gj_giveaway_draws');
        Schema::connection($this->connection)->dropIfExists('gj_giveaway_entries');
        Schema::connection($this->connection)->dropIfExists('gj_feed');
    }
};
