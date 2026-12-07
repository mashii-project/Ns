<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A crew of the crew war (App\Game\Crew\Crews; docs/ninja-sage-port/CREW.md). */
class Crew extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $table = 'gj_crews';

    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'golds' => 'integer',
            'tokens' => 'integer',
            'max_members' => 'integer',
            'renamed_at' => 'immutable_datetime',
        ];
    }
}
