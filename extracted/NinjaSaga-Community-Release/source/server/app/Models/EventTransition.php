<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A state change of an event run: `at` is when it happened by the calendar, created_at when it was written down. */
class EventTransition extends Model
{
    protected $connection = 'classic';

    public const UPDATED_AT = null;

    protected $fillable = ['event_run_id', 'from', 'to', 'at', 'note'];

    protected function casts(): array
    {
        return ['at' => 'immutable_datetime'];
    }
}
