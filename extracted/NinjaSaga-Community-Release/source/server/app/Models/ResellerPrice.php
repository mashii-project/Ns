<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A reseller's local price of one package in one country (never below App\Resellers\Pricing::floor). */
class ResellerPrice extends Model
{
    use UsesWebsiteDatabase;

    protected $fillable = ['reseller_id', 'token_package_id', 'country', 'currency', 'amount'];

    protected function casts(): array
    {
        return ['amount' => 'decimal:2'];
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
