<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityClaim extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    public const UPDATED_AT = null;

    protected $fillable = ['activity_post_id', 'user_id', 'character_id'];
}
