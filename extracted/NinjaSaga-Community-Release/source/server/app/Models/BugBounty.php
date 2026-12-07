<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * A confirmed bug report and its Token reward (App\Support\BugBounties). Paid once: state goes from
 * pending to paid in the payment's own transaction. state, paid_at, paid_by, created_by and
 * weekly_update_id are only ever set by code, never from form data.
 */
class BugBounty extends Model
{
    use UsesWebsiteDatabase;

    public const STATES = ['pending' => 'Pending', 'paid' => 'Paid'];

    protected $fillable = ['user_id', 'character_id', 'discord_name', 'source', 'title', 'severity', 'tokens'];

    protected $attributes = ['state' => 'pending'];

    protected static function booted(): void
    {
        // a paid bounty is the record of what was paid: never removed
        static::deleting(fn (BugBounty $b) => $b->isPaid() || static::whereKey($b->id)->where('state', 'paid')->exists() ? false : null);
    }

    protected function casts(): array
    {
        return [
            'user_id' => 'integer',
            'character_id' => 'integer',
            'tokens' => 'integer',
            'paid_at' => 'datetime',
            'paid_by' => 'integer',
            'weekly_update_id' => 'integer',
            'created_by' => 'integer',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function payer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'paid_by');
    }

    public function weeklyUpdate(): BelongsTo
    {
        return $this->belongsTo(WeeklyUpdate::class);
    }

    public function isPaid(): bool
    {
        return $this->state === 'paid';
    }

    public function scopePaid(Builder $query): Builder
    {
        return $query->where('state', 'paid');
    }

    public function scopePending(Builder $query): Builder
    {
        return $query->where('state', 'pending');
    }
}
