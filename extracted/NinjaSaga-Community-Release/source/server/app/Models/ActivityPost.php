<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** Something a player did in the game, shown on the website Activity page. */
class ActivityPost extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    public const UPDATED_AT = null;

    public const TYPES = [
        'level' => 'Level Up',
        'battle' => 'Battle',
        'skill' => 'Skill',
        'item' => 'Item',
        'social' => 'Social',
        'event' => 'Event',
    ];

    protected $fillable = ['character_id', 'type', 'message', 'reward', 'max_claims', 'claims', 'expires_at'];

    protected function casts(): array
    {
        return ['expires_at' => 'datetime', 'created_at' => 'datetime'];
    }

    public function character(): BelongsTo
    {
        return $this->belongsTo(Character::class);
    }

    public function claimsList(): HasMany
    {
        return $this->hasMany(ActivityClaim::class);
    }

    public function scopeLive(Builder $q): Builder
    {
        return $q->where(fn ($w) => $w->whereNull('expires_at')->orWhere('expires_at', '>', now()));
    }

    public function isClaimable(): bool
    {
        return $this->reward !== null && $this->claims < $this->max_claims && ($this->expires_at === null || $this->expires_at->isFuture());
    }

    public function typeLabel(): string
    {
        return self::TYPES[$this->type] ?? ucfirst($this->type);
    }
}
