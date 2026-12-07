<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A player's appeal against the findings of their season report: open, accepted or rejected. */
class SeasonAppeal extends Model
{
    protected $connection = 'classic';

    protected $fillable = ['audit_id', 'entry_id', 'user_id', 'message', 'status', 'reply', 'decided_by', 'decided_at'];

    protected function casts(): array
    {
        return ['decided_at' => 'immutable_datetime'];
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
