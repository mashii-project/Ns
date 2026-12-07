<?php

namespace App\Models;

use App\Game\Events\Calendar;
use Illuminate\Database\Eloquent\Model;

/**
 * A row of the classic server's event calendar (game_events, see App\Game\Events\Calendar).
 * Edited in the admin panel; every save clears the calendar cache.
 */
class GameEvent extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $table = 'game_events';

    protected $fillable = ['key', 'name', 'recurrence', 'rule', 'starts_at', 'ends_at', 'params', 'enabled'];

    protected function casts(): array
    {
        return [
            'rule' => 'array',
            'params' => 'array',
            'enabled' => 'boolean',
            'starts_at' => 'datetime',
            'ends_at' => 'datetime',
        ];
    }

    protected static function booted(): void
    {
        static::saved(fn () => Calendar::forget());
        static::deleted(fn () => Calendar::forget());
    }

    /** "Running until 7 Nov 23:59" / "Next: 17 Oct" / "Off" for the admin list. */
    public function statusText(): string
    {
        if (!$this->enabled) {
            return 'Off';
        }
        if ($cur = Calendar::current($this->key)) {
            return 'Running' . ($cur['end'] ? ' until ' . $cur['end']->subSecond()->format('d M H:i') : '');
        }
        $next = Calendar::next($this->key);

        return $next ? 'Next: ' . $next['start']->format('d M Y') : 'Not scheduled';
    }
}
