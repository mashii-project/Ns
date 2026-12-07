<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** The check of one ended season (App\Game\Seasons\Audit): checking, then paid. */
class SeasonAudit extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $fillable = ['kind', 'ref', 'name', 'status', 'ended_at', 'review_until', 'paid_at', 'summary'];

    protected function casts(): array
    {
        return [
            'ended_at' => 'immutable_datetime',
            'review_until' => 'immutable_datetime',
            'paid_at' => 'immutable_datetime',
            'summary' => 'array',
        ];
    }

    public function entries(): HasMany
    {
        return $this->hasMany(SeasonEntry::class, 'audit_id');
    }

    public function findings(): HasMany
    {
        return $this->hasMany(SeasonFinding::class, 'audit_id');
    }

    /** Appeals are taken while the check runs and for appeal_days after it. */
    public function appealsOpen(): bool
    {
        return now()->lt(($this->paid_at ?? $this->review_until)->addDays((int) config('game.season_audit.appeal_days', 3)));
    }
}
