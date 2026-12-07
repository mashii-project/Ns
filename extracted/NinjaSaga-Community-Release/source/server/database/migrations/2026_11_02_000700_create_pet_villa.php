<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Pet Villa (App\Game\Ui\Panels\PetVilla, Ninja Sage's PetVilla): a character's four training rooms.
 * Rooms 0 and 1 are open; 2 and 3 are bought (unlocked) or open while an emblem runs. A room holds a
 * pet in training until ends_at; the pet levels up when it is checked out.
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::connection('classic')->create('gj_pet_villa', function (Blueprint $table) {
            $table->unsignedBigInteger('character_id');
            $table->unsignedTinyInteger('slot');
            $table->boolean('unlocked')->default(false);
            $table->unsignedBigInteger('pet_id')->nullable();   // character_pets.id
            $table->timestamp('ends_at')->nullable();
            $table->unsignedInteger('gold_spent')->default(0);
            $table->timestamps();
            $table->primary(['character_id', 'slot']);
            $table->index('pet_id');
        });
    }

    public function down(): void
    {
        Schema::connection('classic')->dropIfExists('gj_pet_villa');
    }
};
