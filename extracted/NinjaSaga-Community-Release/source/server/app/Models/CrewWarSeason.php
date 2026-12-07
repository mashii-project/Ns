<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A crew war season's record: tokens spent (the pool's share), castles given out, rewards sent (App\Game\Crew). */
class CrewWarSeason extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $table = 'gj_crew_seasons';

    protected $primaryKey = 'season';

    public $incrementing = false;

    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'spent' => 'integer',
            'castles_at' => 'immutable_datetime',
            'rewarded_at' => 'immutable_datetime',
            'summary' => 'array',
        ];
    }
}
