<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Arena Preset (App\Game\Ui\Panels\ArenaPreset, Ninja Sage's ArenaPreset): up to four saved sets of
 * gear and jutsu a ninja switches between (data: client ids, as CharacterDAO.equipCharacter takes them).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('character_presets', function (Blueprint $t) {
            $t->unsignedBigInteger('character_id');
            $t->unsignedTinyInteger('slot');
            $t->string('name', 20);
            $t->json('data');
            $t->timestamp('updated_at')->nullable();
            $t->primary(['character_id', 'slot']);
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('character_presets');
    }
};
