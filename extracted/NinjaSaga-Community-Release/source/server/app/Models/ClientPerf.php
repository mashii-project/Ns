<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A frame-rate report of the game in a player's browser (App\Http\Controllers\Site\ClientPerfController). */
class ClientPerf extends Model
{
    protected $table = 'client_perf';

    public $timestamps = false;

    protected $fillable = ['user_id', 'scene', 'fps', 'worst_ms', 'renderer', 'quality', 'gpu', 'touch', 'created_at'];

    protected $casts = ['fps' => 'float', 'worst_ms' => 'integer', 'touch' => 'boolean', 'created_at' => 'datetime'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
