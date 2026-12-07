<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * One run of a calendar event or season and its state (App\Game\Events\EventRuns):
 * scheduled > active > closing > ended > rewarded, or cancelled.
 */
class EventRun extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $fillable = ['key', 'name', 'kind', 'ref', 'starts_at', 'ends_at', 'closing_at', 'state', 'rewarded_at', 'summary'];

    protected function casts(): array
    {
        return [
            'starts_at' => 'immutable_datetime',
            'ends_at' => 'immutable_datetime',
            'closing_at' => 'immutable_datetime',
            'rewarded_at' => 'immutable_datetime',
            'summary' => 'array',
        ];
    }

    public function transitions(): HasMany
    {
        return $this->hasMany(EventTransition::class)->orderBy('id');
    }
}
