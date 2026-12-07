<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** One direction of a friendship; both directions are stored. */
class CharacterFriend extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    public $timestamps = false;
    public $incrementing = false;
    protected $primaryKey = null;

    protected $fillable = ['character_id', 'friend_id'];
}
