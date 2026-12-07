<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One gift card of a reseller (App\Resellers\Stock): a gift code (gift_code_id) sealed at rest
 * (App\Resellers\CodeVault) and shown only in its reseller's panel. stock = not redeemed yet,
 * sold = redeemed by a player (buyer_id), revoked = taken back by staff.
 */
class ResellerCode extends Model
{
    use UsesWebsiteDatabase;

    public const STOCK = 'stock';
    public const SOLD = 'sold';
    public const REVOKED = 'revoked';

    protected $fillable = ['reseller_id', 'reseller_purchase_id', 'token_package_id', 'code_enc', 'code_hash', 'status'];

    protected $hidden = ['code_enc', 'code_hash'];

    protected function casts(): array
    {
        return ['sold_at' => 'datetime', 'redeemed_at' => 'datetime', 'revoked_at' => 'datetime'];
    }

    public function reseller(): BelongsTo
    {
        return $this->belongsTo(Reseller::class);
    }

    public function purchase(): BelongsTo
    {
        return $this->belongsTo(ResellerPurchase::class, 'reseller_purchase_id');
    }

    /** The Store package the card is worth. */
    public function package(): BelongsTo
    {
        return $this->belongsTo(TokenPackage::class, 'token_package_id');
    }

    public function buyer(): BelongsTo
    {
        return $this->belongsTo(User::class, 'buyer_id');
    }
}
