<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CharacterPet extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $guarded = ['id'];

    protected $casts = [
        'equipped' => 'boolean',
        'train_status' => 'array',
        'expires_at' => 'datetime',
    ];

    public function character(): BelongsTo
    {
        return $this->belongsTo(Character::class);
    }
}
