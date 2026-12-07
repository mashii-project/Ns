<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Core tables of the classic Ninja Saga 3.3 game server.
 *
 * Item ids are stored as numbers without their prefix ("wpn12" -> 12) because the
 * client sends and expects them that way in most calls.
 */
return new class extends Migration
{
    /** Game server 1 (classic) has its own database. */
    protected $connection = 'classic';

    public function up(): void
    {
        // AMF session: the 32-char key the client sends with every call, bound to
        // the character the player picked on the character select screen.
        Schema::connection($this->connection)->create('game_sessions', function (Blueprint $table) {
            $table->id();
            $table->char('session_key', 32)->unique();
            $table->unsignedBigInteger('user_id')->index();   // users.id in the website database
            $table->unsignedBigInteger('character_id')->nullable()->index();
            $table->string('ip', 45)->nullable();
            $table->unsignedInteger('amf_seq')->default(0);  // client call sequence (updateSequence)
            $table->timestamp('last_seen_at')->nullable();
            $table->timestamp('expires_at')->index();
            $table->timestamps();
        });

        Schema::connection($this->connection)->create('characters', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();   // users.id in the website database
            $table->string('name', 20)->unique();
            $table->unsignedTinyInteger('gender');
            $table->unsignedSmallInteger('level')->default(1);
            $table->unsignedBigInteger('xp')->default(0);
            $table->unsignedTinyInteger('rank')->default(1);            // RankData: 1 Genin ... 9 Senior Tutor
            $table->unsignedBigInteger('gold')->default(0);
            // Appearance (indexes into the client's colour tables, style numbers)
            $table->unsignedTinyInteger('hair_color')->default(0);
            $table->unsignedTinyInteger('skin_color')->default(0);
            $table->string('face', 10)->default('01');
            $table->string('hair', 10)->default('01');
            // Attribute points
            $table->unsignedSmallInteger('fire')->default(0);
            $table->unsignedSmallInteger('water')->default(0);
            $table->unsignedSmallInteger('wind')->default(0);
            $table->unsignedSmallInteger('earth')->default(0);
            $table->unsignedSmallInteger('lightning')->default(0);
            $table->unsignedSmallInteger('taijutsu')->default(0);
            $table->unsignedSmallInteger('genjutsu')->default(0);
            $table->unsignedSmallInteger('summon')->default(0);
            $table->unsignedSmallInteger('control')->default(0);         // special class id
            $table->unsignedSmallInteger('bloodline')->default(0);
            $table->unsignedInteger('senjutsu_spirit')->default(0);
            // Equipment
            $table->string('equipped_skills', 255)->default('');           // "12,57,3001" (skill numbers)
            $table->unsignedInteger('equipped_weapon')->default(1);
            $table->unsignedInteger('equipped_back_item')->default(0);
            $table->unsignedInteger('equipped_accessory')->default(0);
            $table->unsignedInteger('equipped_body_set')->default(0);
            $table->string('active_npc', 50)->default('');
            $table->json('inv_slots')->nullable();                        // inventory upgrades bought per tab
            $table->json('daily_task')->nullable();
            $table->unsignedBigInteger('pvp_point')->default(0);
            $table->timestamp('last_login_at')->nullable();
            $table->timestamps();
            $table->softDeletes();                                         // recoverCharacter
            $table->index(['user_id', 'deleted_at']);
            $table->index(['level', 'xp']);
        });

        // Everything a character owns that the client lists by id, with a count.
        // category: weapon | back | accessory | set | hair | item | essence | material
        //           | currency | magatama | skill
        Schema::connection($this->connection)->create('character_items', function (Blueprint $table) {
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->string('category', 10);
            $table->unsignedInteger('item_id');
            $table->unsignedInteger('quantity')->default(1);
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
            $table->primary(['character_id', 'category', 'item_id']);
        });

        Schema::connection($this->connection)->create('character_missions', function (Blueprint $table) {
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('mission_id');
            $table->unsignedInteger('success')->default(0);
            $table->unsignedInteger('fail')->default(0);
            $table->unsignedInteger('last_time')->default(0);            // unix time of the last finish
            $table->primary(['character_id', 'mission_id']);
        });

        Schema::connection($this->connection)->create('character_pets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->unsignedInteger('pet_id');                              // PET data key number (pet12 -> 12)
            $table->string('name', 30);
            $table->unsignedSmallInteger('level')->default(1);
            $table->unsignedBigInteger('xp')->default(0);
            $table->string('skills', 100)->default('0');                    // learned pet skill ids, e.g. "0,1,2"
            $table->unsignedTinyInteger('maturity')->default(0);
            $table->unsignedInteger('ep')->default(0);
            $table->boolean('equipped')->default(false);
            $table->json('train_status')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
            $table->index(['character_id', 'equipped']);
        });

        // Small per-character state for features and events (daily claims, counters,
        // event progress). Keys are namespaced, e.g. "daily.roulette", "event.halloween".
        Schema::connection($this->connection)->create('character_states', function (Blueprint $table) {
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->string('key', 64);
            $table->json('value')->nullable();
            $table->timestamp('updated_at')->nullable();
            $table->primary(['character_id', 'key']);
        });

        Schema::connection($this->connection)->create('user_states', function (Blueprint $table) {
            $table->unsignedBigInteger('user_id')->index();   // users.id in the website database
            $table->string('key', 64);
            $table->json('value')->nullable();
            $table->timestamp('updated_at')->nullable();
            $table->primary(['user_id', 'key']);
        });

        // In-game mail box: rewards, system notices, clan/crew invites.
        Schema::connection($this->connection)->create('character_mails', function (Blueprint $table) {
            $table->id();
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('type')->default(1);
            $table->string('title', 100);
            $table->text('body')->nullable();
            $table->string('sender', 40)->default('Genjutsu');
            $table->json('rewards')->nullable();                            // ["wpn12", "gold_5000", "tokens_100", ...]
            $table->json('meta')->nullable();
            $table->timestamp('read_at')->nullable();
            $table->timestamp('claimed_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->timestamps();
            $table->index(['character_id', 'claimed_at']);
        });

        Schema::connection($this->connection)->create('character_friends', function (Blueprint $table) {
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->foreignId('friend_id')->constrained('characters')->cascadeOnDelete();
            $table->timestamp('created_at')->useCurrent();
            $table->primary(['character_id', 'friend_id']);
        });

        Schema::connection($this->connection)->create('friend_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('from_character_id')->constrained('characters')->cascadeOnDelete();
            $table->foreignId('to_character_id')->constrained('characters')->cascadeOnDelete();
            $table->timestamp('created_at')->useCurrent();
            $table->unique(['from_character_id', 'to_character_id']);
        });

        // Website activity feed (level ups, wins...) with small claimable rewards.
        Schema::connection($this->connection)->create('activity_posts', function (Blueprint $table) {
            $table->id();
            $table->foreignId('character_id')->constrained()->cascadeOnDelete();
            $table->string('type', 20)->index();
            $table->string('message', 255);
            $table->string('reward', 80)->nullable();
            $table->unsignedSmallInteger('max_claims')->default(10);
            $table->unsignedSmallInteger('claims')->default(0);
            $table->timestamp('expires_at')->nullable()->index();
            $table->timestamp('created_at')->useCurrent()->index();
        });

        Schema::connection($this->connection)->create('activity_claims', function (Blueprint $table) {
            $table->id();
            $table->foreignId('activity_post_id')->constrained()->cascadeOnDelete();
            $table->unsignedBigInteger('user_id')->index();   // users.id in the website database
            $table->unsignedBigInteger('character_id');
            $table->timestamp('created_at')->useCurrent();
            $table->unique(['activity_post_id', 'user_id']);
            $table->index(['user_id', 'created_at']);
        });

        // Audit trail of every currency/item change made by the server.
        Schema::connection($this->connection)->create('game_ledger', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('user_id')->index();
            $table->unsignedBigInteger('character_id')->nullable()->index();
            $table->string('action', 60);
            $table->bigInteger('gold')->default(0);
            $table->bigInteger('tokens')->default(0);
            $table->json('items')->nullable();
            $table->timestamp('created_at')->useCurrent()->index();
        });
    }

    public function down(): void
    {
        foreach (['game_ledger', 'activity_claims', 'activity_posts', 'friend_requests', 'character_friends', 'character_mails',
                  'user_states', 'character_states', 'character_pets', 'character_missions', 'character_items',
                  'characters', 'game_sessions'] as $t) {
            Schema::connection($this->connection)->dropIfExists($t);
        }
    }
};
