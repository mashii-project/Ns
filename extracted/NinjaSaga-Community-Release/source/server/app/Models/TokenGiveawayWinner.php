<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A winner of a Free Token giveaway; delivered_at once the prize is on the account. */
class TokenGiveawayWinner extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $fillable = ['giveaway_id', 'user_id', 'discord_id', 'prize'];

    protected function casts(): array
    {
        return ['prize' => 'integer', 'delivered_at' => 'immutable_datetime', 'created_at' => 'immutable_datetime'];
    }

    public function giveaway(): BelongsTo
    {
        return $this->belongsTo(TokenGiveaway::class, 'giveaway_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
