<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** What a season rule found for an entry: the points it removes, its weight and the evidence. */
class SeasonFinding extends Model
{
    protected $connection = 'classic';

    protected $fillable = ['audit_id', 'entry_id', 'rule', 'weight', 'points', 'evidence', 'status', 'note', 'decided_by', 'decided_at'];

    protected function casts(): array
    {
        return [
            'evidence' => 'array',
            'decided_at' => 'immutable_datetime',
        ];
    }

    public function entry(): BelongsTo
    {
        return $this->belongsTo(SeasonEntry::class, 'entry_id');
    }

    public function audit(): BelongsTo
    {
        return $this->belongsTo(SeasonAudit::class, 'audit_id');
    }
}
