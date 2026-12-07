<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Every won PvE battle's flow log checked by the server (App\Game\Support\BattleAudit): what the
 * client said happened (gear, each hit, rounds), the strongest hit against what the ninja can
 * deal, and the verdict. Game database, next to battle_finishes. Kept 60 days.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('battle_audits', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->unsignedBigInteger('character_id')->index();
            $table->string('kind', 16);
            $table->string('ref', 60)->nullable();
            $table->unsignedSmallInteger('level');
            $table->boolean('ok')->index();
            $table->string('reason', 40)->nullable();      // first problem found, null when clean
            $table->json('problems')->nullable();           // every problem with its detail
            $table->unsignedSmallInteger('rounds')->default(0);
            $table->unsignedSmallInteger('hits')->default(0);
            $table->unsignedInteger('max_hit')->default(0);
            $table->string('max_action', 30)->nullable();
            $table->unsignedSmallInteger('max_ratio')->default(0);   // strongest hit as % of what that action can deal
            $table->decimal('seconds', 8, 2)->default(0);
            $table->string('gear', 80)->nullable();          // the client's start_log
            $table->timestamp('created_at')->nullable()->index();
            $table->index(['character_id', 'created_at']);
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('battle_audits');
    }
};
