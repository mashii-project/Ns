<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class FriendRequest extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    public $timestamps = false;

    protected $fillable = ['from_character_id', 'to_character_id'];
}
