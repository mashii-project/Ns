<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Stock a reseller buys: one package, many codes, paid with crypto or card (a PaymentOrder of kind "reseller"). */
class ResellerPurchase extends Model
{
    use UsesWebsiteDatabase;

    public const PENDING = 'pending';
    public const STOCKED = 'stocked';

    protected $fillable = ['reseller_id', 'token_package_id', 'package_name', 'quantity', 'unit_cents', 'discount_percent', 'discount_code_id', 'code_percent', 'total_cents', 'rewards', 'lines', 'tokens', 'grants_emblem', 'status'];

    protected function casts(): array
    {
        return ['rewards' => 'array', 'lines' => 'array', 'grants_emblem' => 'boolean', 'stocked_at' => 'datetime'];
    }

    public function reseller(): BelongsTo
    {
        return $this->belongsTo(Reseller::class);
    }

    public function package(): BelongsTo
    {
        return $this->belongsTo(TokenPackage::class, 'token_package_id');
    }
}
