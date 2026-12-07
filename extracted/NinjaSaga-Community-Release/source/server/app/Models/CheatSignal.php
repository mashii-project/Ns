<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** Something the server caught (App\Support\AntiCheat): its weight counts toward an automatic ban; 0 is a flag for staff. */
class CheatSignal extends Model
{
    public const UPDATED_AT = null;

    protected $fillable = ['user_id', 'character_id', 'kind', 'weight', 'detail', 'ip', 'ban_id'];

    protected function casts(): array
    {
        return ['detail' => 'array'];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
