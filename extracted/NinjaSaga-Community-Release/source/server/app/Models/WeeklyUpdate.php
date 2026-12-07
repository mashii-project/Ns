<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/**
 * The weekly news post with its change lines and bug hunters, and the thank-you gift for active
 * players that follows it (App\Support\WeeklyUpdates publishes, App\Support\WeeklyGifts gives).
 * Published once; after that only the gift job changes it (gift_state, gift_cursor).
 */
class WeeklyUpdate extends Model
{
    use UsesWebsiteDatabase;

    public const GIFT_STATES = ['none' => 'Not started', 'running' => 'Giving', 'done' => 'Done'];

    protected $fillable = ['number', 'title', 'lines', 'gift_tokens'];

    protected $attributes = ['gift_state' => 'none', 'gift_cursor' => 0];

    protected static function booted(): void
    {
        // only a draft is removed (a published one is the record of its news and gift), and it lets
        // go of its bounties so the next update can name them
        static::deleting(function (WeeklyUpdate $u) {
            if ($u->published_at !== null || static::whereKey($u->id)->whereNotNull('published_at')->exists()) {
                return false;
            }
            BugBounty::where('weekly_update_id', $u->id)->update(['weekly_update_id' => null, 'updated_at' => now()]);
        });
    }

    protected function casts(): array
    {
        return [
            'number' => 'integer',
            'lines' => 'array',
            'gift_tokens' => 'integer',
            'news_post_id' => 'integer',
            'published_at' => 'datetime',
            'published_by' => 'integer',
            'gift_cursor' => 'integer',
            'gift_done_at' => 'datetime',
            'created_by' => 'integer',
        ];
    }

    public function bounties(): HasMany
    {
        return $this->hasMany(BugBounty::class);
    }

    public function gifts(): HasMany
    {
        return $this->hasMany(WeeklyUpdateGift::class);
    }

    public function newsPost(): BelongsTo
    {
        return $this->belongsTo(NewsPost::class);
    }

    public function isPublished(): bool
    {
        return $this->published_at !== null;
    }

    /** The change lines without empty ones or list marks staff typed in front. @return list<string> */
    public function cleanLines(): array
    {
        $out = [];
        foreach ((array) ($this->lines ?? []) as $line) {
            $line = is_array($line) ? (string) reset($line) : (string) $line;
            $line = trim((string) preg_replace('/^\s*(?:[-*•]\s+)+/u', '', $line));
            if ($line !== '') {
                $out[] = $line;
            }
        }

        return $out;
    }
}
