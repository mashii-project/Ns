<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One balance change made outside the game. Rows are never edited. */
class TokenLedgerEntry extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $table = 'token_ledger';

    protected $fillable = ['user_id', 'delta', 'balance_after', 'reason', 'payment_order_id', 'actor_id', 'note'];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function actor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_id');
    }

    public function order(): BelongsTo
    {
        return $this->belongsTo(PaymentOrder::class, 'payment_order_id');
    }
}
