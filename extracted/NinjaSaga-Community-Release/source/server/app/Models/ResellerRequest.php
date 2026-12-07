<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\Relations\HasOne;

/**
 * A buyer asks a reseller for one package. They agree on the payment in the request's chat;
 * the reseller presses Deliver once paid and the buyer gets a code only they can redeem.
 */
class ResellerRequest extends Model
{
    use UsesWebsiteDatabase;

    public const OPEN = 'open';
    public const HOLD = 'hold';            // a staff check comes first (shared network...)
    public const DISPUTED = 'disputed';
    public const DELIVERED = 'delivered';
    public const CANCELLED = 'cancelled';

    public const ACTIVE = [self::OPEN, self::HOLD, self::DISPUTED];

    protected $fillable = ['public_id', 'reseller_id', 'buyer_id', 'token_package_id', 'package_name', 'country', 'currency', 'amount', 'status', 'hold_reason', 'buyer_ip', 'buyer_device'];

    protected $hidden = ['buyer_ip', 'buyer_device'];

    protected function casts(): array
    {
        return [
            'amount' => 'decimal:2',
            'staff_joined_at' => 'datetime',
            'delivered_at' => 'datetime',
            'cancelled_at' => 'datetime',
        ];
    }

    public static function newPublicId(): string
    {
        $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
        do {
            $id = 'RQ-';
            for ($i = 0; $i < 8; $i++) {
                $id .= $alphabet[random_int(0, strlen($alphabet) - 1)];
            }
        } while (static::where('public_id', $id)->exists());

        return $id;
    }

    public function scopeActive(Builder $query): Builder
    {
        return $query->whereIn('status', self::ACTIVE);
    }

    public function isActive(): bool
    {
        return in_array($this->status, self::ACTIVE, true);
    }

    public function reseller(): BelongsTo
    {
        return $this->belongsTo(Reseller::class);
    }

    public function buyer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'buyer_id');
    }

    public function package(): BelongsTo
    {
        return $this->belongsTo(TokenPackage::class, 'token_package_id');
    }

    public function messages(): HasMany
    {
        return $this->hasMany(ResellerMessage::class, 'request_id');
    }

    public function review(): HasOne
    {
        return $this->hasOne(ResellerReview::class, 'request_id');
    }

    public function code(): HasOne
    {
        return $this->hasOne(ResellerCode::class, 'request_id');
    }

    public function statusLabel(): string
    {
        return match ($this->status) {
            self::OPEN => 'Open',
            self::HOLD => 'Waiting for a staff check',
            self::DISPUTED => 'Under review',
            self::DELIVERED => 'Delivered',
            self::CANCELLED => 'Cancelled',
            default => ucfirst((string) $this->status),
        };
    }

    public function price(): string
    {
        return number_format((float) $this->amount, 2) . ' ' . $this->currency;
    }
}
