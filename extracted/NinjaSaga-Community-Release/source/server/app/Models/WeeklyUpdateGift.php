<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One account's Weekly Update gift (unique per update and account: App\Support\WeeklyGifts). */
class WeeklyUpdateGift extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $fillable = ['weekly_update_id', 'user_id', 'character_id', 'tokens'];

    protected function casts(): array
    {
        return [
            'weekly_update_id' => 'integer',
            'user_id' => 'integer',
            'character_id' => 'integer',
            'tokens' => 'integer',
            'created_at' => 'datetime',
        ];
    }

    public function weeklyUpdate(): BelongsTo
    {
        return $this->belongsTo(WeeklyUpdate::class, 'weekly_update_id');
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
