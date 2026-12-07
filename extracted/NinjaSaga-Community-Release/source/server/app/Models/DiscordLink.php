<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A game account linked to a Discord account (App\Social\DiscordLinks). */
class DiscordLink extends Model
{
    use UsesWebsiteDatabase;

    protected $fillable = ['user_id', 'discord_id', 'discord_name', 'emblem_role', 'linked_at'];

    protected function casts(): array
    {
        return ['emblem_role' => 'boolean', 'linked_at' => 'datetime'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
