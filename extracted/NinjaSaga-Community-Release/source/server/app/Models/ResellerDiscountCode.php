<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/** An extra percent off a reseller's bulk stock order, given by staff (one reseller or all). */
class ResellerDiscountCode extends Model
{
    use UsesWebsiteDatabase;

    protected $fillable = ['code', 'percent', 'reseller_id', 'max_uses', 'expires_at', 'enabled', 'note'];

    protected function casts(): array
    {
        return ['expires_at' => 'datetime', 'enabled' => 'boolean'];
    }

    public function reseller(): BelongsTo
    {
        return $this->belongsTo(Reseller::class);
    }

    public static function normalize(string $code): string
    {
        return strtoupper((string) preg_replace('/[^A-Za-z0-9]/', '', $code));
    }

    public static function random(): string
    {
        return 'RS' . strtoupper(Str::random(8));
    }

    /** Unpaid stock orders that already use the code (counted against max_uses). */
    public function pendingUses(): int
    {
        $ids = ResellerPurchase::where('discount_code_id', $this->id)->where('status', ResellerPurchase::PENDING)->pluck('id');

        return $ids->isEmpty() ? 0 : PaymentOrder::where('kind', 'reseller')->whereIn('reseller_purchase_id', $ids)
            ->where('status', PaymentOrder::STATUS_PENDING)->count();
    }

    /** Why the reseller cannot use the code now, or null. */
    public function refusal(Reseller $reseller): ?string
    {
        if (!$this->enabled || ($this->reseller_id && (int) $this->reseller_id !== (int) $reseller->id)) {
            return 'This discount code is not valid.';
        }
        if ($this->expires_at && $this->expires_at->isPast()) {
            return 'This discount code has expired.';
        }
        if ($this->max_uses !== null && $this->uses + $this->pendingUses() >= $this->max_uses) {
            return 'This discount code has been used up.';
        }

        return null;
    }
}
