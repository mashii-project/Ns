<?php

namespace App\Models;

use App\Game\Events\Calendar;
use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Something the Store sells: tokens, the Ninja Emblem, and optional bonus items. A package with an
 * event (a game_events key) is on sale only while that event runs; one with a code is also shown
 * by the game (App\Support\StorePackages).
 */
class TokenPackage extends Model
{
    use UsesWebsiteDatabase;

    protected $fillable = [
        'server', 'code', 'event', 'name', 'description', 'tokens', 'grants_emblem', 'bonus_rewards',
        'price_cents', 'compare_cents', 'badge', 'is_active', 'sort',
    ];

    protected function casts(): array
    {
        return [
            'grants_emblem' => 'boolean',
            'bonus_rewards' => 'array',
            'is_active' => 'boolean',
        ];
    }

    public function scopeForSale(Builder $query): Builder
    {
        return $query->where('is_active', true)->where('price_cents', '>', 0)
            ->where(fn (Builder $q) => $q->whereNull('event')->orWhere('event', '')->orWhereIn('event', array_keys(Calendar::running())))
            ->orderByDesc('grants_emblem')->orderBy('sort')->orderByDesc('price_cents');
    }

    /** Can it be bought right now (active, priced, its event running)? */
    public function onSale(): bool
    {
        return $this->is_active && (int) $this->price_cents > 0
            && ((string) $this->event === '' || isset(Calendar::running()[(string) $this->event]));
    }

    /** Packages sold for one game server: its own and those for every server. */
    public function scopeForServer(Builder $query, string $server): Builder
    {
        return $query->whereIn('server', ['all', $server]);
    }

    public function hasBonusItems(): bool
    {
        return !empty($this->bonus_rewards);
    }

    /** "12.50" */
    public static function money(int $cents): string
    {
        return number_format($cents / 100, 2, '.', '');
    }

    public function price(): string
    {
        return self::money((int) $this->price_cents);
    }

    public function discountPercent(): ?int
    {
        if (!$this->compare_cents || $this->compare_cents <= $this->price_cents) {
            return null;
        }

        return (int) round(100 - ($this->price_cents / $this->compare_cents) * 100);
    }
}
