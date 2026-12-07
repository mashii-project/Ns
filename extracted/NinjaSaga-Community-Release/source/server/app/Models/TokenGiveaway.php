<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

/** A Token giveaway on Discord (App\Giveaways\TokenGiveaways). */
class TokenGiveaway extends Model
{
    use UsesWebsiteDatabase;

    public const STATUSES = ['scheduled' => 'Scheduled', 'open' => 'Open', 'ended' => 'Ended', 'cancelled' => 'Cancelled'];

    protected $fillable = ['title', 'prize', 'prize_min', 'prize_days', 'winners', 'starts_at', 'ends_at'];

    protected function casts(): array
    {
        return [
            'prize' => 'integer', 'prize_min' => 'integer', 'prize_days' => 'integer', 'winners' => 'integer', 'entries' => 'integer', 'shown_entries' => 'integer',
            'starts_at' => 'immutable_datetime', 'ends_at' => 'immutable_datetime', 'edited_at' => 'immutable_datetime',
            'drawn_at' => 'immutable_datetime', 'announced_at' => 'immutable_datetime',
        ];
    }

    public function entryRows(): HasMany
    {
        return $this->hasMany(TokenGiveawayEntry::class, 'giveaway_id');
    }

    public function winnerRows(): HasMany
    {
        return $this->hasMany(TokenGiveawayWinner::class, 'giveaway_id');
    }

    public function isOpen(): bool
    {
        return $this->status === 'open' && $this->ends_at !== null && $this->ends_at->isFuture();
    }

    /** A Ninja Emblem giveaway: prize = days of Emblem for each winner. */
    public function isEmblem(): bool
    {
        return (string) $this->kind === 'emblem';
    }

    /** "7-day Ninja Emblem" */
    public function emblemLine(): string
    {
        return (int) $this->prize . '-day Ninja Emblem';
    }

    /** "5 winners, 1,000 Tokens each" (with a ladder: "5 winners, 50 to 250 Tokens each"; Emblem: "1 winner, 7-day Ninja Emblem") */
    public function prizeLine(): string
    {
        if ($this->isEmblem()) {
            return $this->winners . ' ' . ($this->winners === 1 ? 'winner' : 'winners') . ', ' . $this->emblemLine() . ($this->winners === 1 ? '' : ' each');
        }
        $amount = $this->prize_min !== null && $this->winners > 1 && $this->prize_min < $this->prize
            ? number_format($this->prize_min) . ' to ' . number_format($this->prize)
            : number_format($this->prize);

        return $this->winners . ' ' . ($this->winners === 1 ? 'winner' : 'winners') . ', ' . $amount . ' Tokens'
            . ($this->winners === 1 ? '' : ' each');
    }
}
