<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * A player approved (or applying) to sell Store packages in their countries. Contact details
 * are encrypted and only staff see them. See App\Resellers for the rules.
 */
class Reseller extends Model
{
    use UsesWebsiteDatabase;

    public const PENDING = 'pending';
    public const APPROVED = 'approved';
    public const REJECTED = 'rejected';
    public const BANNED = 'banned';

    protected $fillable = ['user_id', 'status', 'display_name', 'about', 'payment_info', 'public_contact', 'countries', 'contact', 'plan', 'score', 'score_notes'];

    protected $hidden = ['contact'];

    protected function casts(): array
    {
        return [
            'countries' => 'array',
            'listed' => 'boolean',
            'contact' => 'encrypted',
            'score_notes' => 'array',
            'rating' => 'float',
            'reviewed_at' => 'datetime',
            'approved_at' => 'datetime',
            'banned_at' => 'datetime',
        ];
    }

    public function scopeApproved(Builder $query): Builder
    {
        return $query->where('status', self::APPROVED);
    }

    /** Shown to buyers in the Store: approved and not hidden by staff (test accounts). */
    public function scopeListed(Builder $query): Builder
    {
        return $query->where('status', self::APPROVED)->where('listed', true);
    }

    public function isApproved(): bool
    {
        return $this->status === self::APPROVED;
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function reviewer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reviewed_by');
    }

    public function codes(): HasMany
    {
        return $this->hasMany(ResellerCode::class);
    }

    public function prices(): HasMany
    {
        return $this->hasMany(ResellerPrice::class);
    }

    public function requests(): HasMany
    {
        return $this->hasMany(ResellerRequest::class);
    }

    public function reviews(): HasMany
    {
        return $this->hasMany(ResellerReview::class);
    }

    public function statusLabel(): string
    {
        return match ($this->status) {
            self::PENDING => 'Waiting for review',
            self::APPROVED => 'Approved',
            self::REJECTED => 'Not approved',
            self::BANNED => 'Banned',
            default => ucfirst((string) $this->status),
        };
    }
}
