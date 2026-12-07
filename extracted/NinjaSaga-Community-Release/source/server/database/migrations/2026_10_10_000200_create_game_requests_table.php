<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Friend requests of the Request Inbox: "ask" (a friend needs an item) and
 * "confirm" (an item a friend sent you, to collect).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    public function up(): void
    {
        Schema::connection($this->connection)->create('game_requests', function (Blueprint $table) {
            $table->id();
            $table->unsignedBigInteger('sender_id');
            $table->unsignedBigInteger('receiver_id');
            $table->string('type', 30);
            $table->string('data', 40)->default('');
            $table->string('controller', 10);         // ask | confirm
            $table->string('day', 10);                // game day it was sent (one per friend, type and day)
            $table->timestamp('created_at')->nullable();
            $table->timestamp('expires_at')->nullable();
            $table->unique(['sender_id', 'receiver_id', 'type', 'controller', 'day'], 'game_requests_once_a_day');
            $table->index(['receiver_id', 'expires_at']);
        });
    }

    public function down(): void
    {
        Schema::connection($this->connection)->dropIfExists('game_requests');
    }
};
