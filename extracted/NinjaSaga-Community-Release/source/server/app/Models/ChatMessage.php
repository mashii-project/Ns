<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A message of the in-game chat (Global, Clan or a private one), kept for moderation. */
class ChatMessage extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    public $timestamps = false;

    protected $guarded = ['id'];

    protected function casts(): array
    {
        return ['created_at' => 'datetime', 'deleted_at' => 'datetime'];
    }

    public function sender(): BelongsTo
    {
        return $this->belongsTo(Character::class, 'from_character_id');
    }

    public function recipient(): BelongsTo
    {
        return $this->belongsTo(Character::class, 'to_character_id');
    }
}
