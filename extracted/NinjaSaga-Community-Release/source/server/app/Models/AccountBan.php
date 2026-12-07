<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One ban of an account: its step, length, reason and evidence, and the player's appeal. */
class AccountBan extends Model
{
    protected $fillable = ['user_id', 'level', 'reason', 'automatic', 'evidence', 'starts_at', 'ends_at', 'created_by',
        'lifted_at', 'lifted_by', 'lift_note', 'appeal', 'appeal_status', 'appeal_reply', 'appealed_at'];

    protected function casts(): array
    {
        return [
            'automatic' => 'boolean',
            'evidence' => 'array',
            'starts_at' => 'immutable_datetime',
            'ends_at' => 'immutable_datetime',
            'lifted_at' => 'immutable_datetime',
            'appealed_at' => 'immutable_datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /** Still keeping the player out. */
    public function active(): bool
    {
        return $this->lifted_at === null && ($this->ends_at === null || $this->ends_at->isFuture());
    }

    /** "24 hours", "7 days", "Permanent" */
    public function length(): string
    {
        if ($this->ends_at === null) {
            return 'Permanent';
        }
        $hours = (int) round($this->starts_at->diffInHours($this->ends_at));

        return $hours % 24 === 0 ? ($hours / 24) . ($hours === 24 ? ' day' : ' days') : $hours . ' hours';
    }
}
