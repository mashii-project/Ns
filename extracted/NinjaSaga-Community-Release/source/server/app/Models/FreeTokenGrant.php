<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One Free Token gift (App\Support\FreeTokens). Read only here: every change goes through
 * FreeTokens so the Free Token ledger stays right.
 */
class FreeTokenGrant extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $table = 'free_token_grants';

    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'amount' => 'integer',
            'remaining' => 'integer',
            'closed_left' => 'integer',
            'expires_at' => 'datetime',
            'warned_at' => 'datetime',
            'closed_at' => 'datetime',
            'created_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function giver(): BelongsTo
    {
        return $this->belongsTo(User::class, 'granted_by');
    }

    public const STATES = ['active' => 'Active', 'used' => 'Used up', 'ended' => 'Ended', 'revoked' => 'Taken back'];

    /** active, used (spent to 0), ended (its time was over with some left) or revoked (taken back). */
    public function state(): string
    {
        if ($this->closed_as === 'revoked') {
            return 'revoked';
        }
        if ($this->closed_at !== null) {
            return $this->closed_left > 0 ? 'ended' : 'used';   // the job closes used grants too
        }
        if ($this->remaining < 1) {
            return 'used';
        }

        return $this->expires_at !== null && $this->expires_at->isPast() ? 'ended' : 'active';
    }

    /** The same states as SQL, for the admin filter. */
    public static function whereState($query, string $state)
    {
        return match ($state) {
            'revoked' => $query->where('closed_as', 'revoked'),
            'used' => $query->where(fn ($q) => $q->where(fn ($q) => $q->whereNull('closed_at')->where('remaining', '<', 1))
                ->orWhere(fn ($q) => $q->where('closed_as', 'expired')->where('closed_left', '<', 1))),
            'ended' => $query->where(fn ($q) => $q->where(fn ($q) => $q->where('closed_as', 'expired')->where('closed_left', '>', 0))
                ->orWhere(fn ($q) => $q->whereNull('closed_at')->where('remaining', '>', 0)->where('expires_at', '<=', now()))),
            default => $query->whereNull('closed_at')->where('remaining', '>', 0)->where('expires_at', '>', now()),
        };
    }

    /** What could still be spent: an open grant within its time. */
    public function isLive(): bool
    {
        return $this->state() === 'active';
    }
}
