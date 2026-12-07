<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** A character (Arena, Cooperative Hunting) or a clan in a season check, with its points before and after. */
class SeasonEntry extends Model
{
    protected $connection = 'classic';

    public $timestamps = false;

    protected $fillable = ['audit_id', 'subject_type', 'subject_id', 'user_id', 'name', 'points', 'deducted', 'frozen_rank', 'final_rank', 'excluded', 'data', 'rewards', 'rewarded_at'];

    protected function casts(): array
    {
        return [
            'excluded' => 'boolean',
            'data' => 'array',
            'rewards' => 'array',
            'rewarded_at' => 'immutable_datetime',
        ];
    }

    public function audit(): BelongsTo
    {
        return $this->belongsTo(SeasonAudit::class, 'audit_id');
    }

    public function findings(): HasMany
    {
        return $this->hasMany(SeasonFinding::class, 'entry_id');
    }

    public function appeals(): HasMany
    {
        return $this->hasMany(SeasonAppeal::class, 'entry_id');
    }

    public function finalPoints(): int
    {
        return max(0, (int) $this->points - (int) $this->deducted);
    }
}
