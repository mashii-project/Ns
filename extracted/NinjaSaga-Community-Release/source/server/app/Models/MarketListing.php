<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** An item a player put on sale in the Market (App\Game\Ui\Panels\Market). */
class MarketListing extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $table = 'gj_market_listings';

    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'price' => 'integer',
            'fee' => 'integer',
            'expires_at' => 'immutable_datetime',
            'closed_at' => 'immutable_datetime',
        ];
    }
}
