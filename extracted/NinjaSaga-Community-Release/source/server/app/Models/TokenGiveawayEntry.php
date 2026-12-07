<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * One game account in a Free Token giveaway. skipped is for staff only (why the draw left it out:
 * App\Giveaways\TokenGiveaways::SKIPPED); players never see it.
 */
class TokenGiveawayEntry extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $fillable = ['giveaway_id', 'user_id', 'discord_id'];

    protected function casts(): array
    {
        return ['won' => 'boolean', 'created_at' => 'immutable_datetime'];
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
