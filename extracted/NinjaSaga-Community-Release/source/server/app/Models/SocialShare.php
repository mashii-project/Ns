<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A news post shared on the Discord news channel (App\Social\Social). */
class SocialShare extends Model
{
    use UsesWebsiteDatabase;

    public const PLATFORMS = ['discord' => 'Discord'];

    protected $fillable = ['news_post_id', 'platform', 'status', 'remote_id', 'tries', 'error', 'next_try_at', 'sent_at'];

    protected function casts(): array
    {
        return ['next_try_at' => 'datetime', 'sent_at' => 'datetime'];
    }

    public function post(): BelongsTo
    {
        return $this->belongsTo(NewsPost::class, 'news_post_id');
    }
}
