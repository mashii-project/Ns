<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class SupportTicket extends Model
{
    use UsesWebsiteDatabase;

    public const STATUS_OPEN = 'open';         // waiting for staff
    public const STATUS_ANSWERED = 'answered'; // waiting for the player
    public const STATUS_CLOSED = 'closed';

    public const CATEGORIES = [
        'account' => 'Account & login',
        'payment' => 'Payment & store',
        'bug' => 'Bug report',
        'report' => 'Report a player',
        'suggestion' => 'Suggestion',
        'other' => 'Other',
    ];

    protected $fillable = ['user_id', 'category', 'subject', 'status'];

    protected function casts(): array
    {
        return [
            'last_reply_at' => 'datetime',
            'closed_at' => 'datetime',
        ];
    }

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function assignee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'assigned_to');
    }

    public function messages(): HasMany
    {
        return $this->hasMany(SupportMessage::class)->orderBy('id');
    }

    public function isClosed(): bool
    {
        return $this->status === self::STATUS_CLOSED;
    }

    public function categoryLabel(): string
    {
        return self::CATEGORIES[$this->category] ?? ucfirst($this->category);
    }

    public function statusLabel(): string
    {
        return match ($this->status) {
            self::STATUS_OPEN => 'Open',
            self::STATUS_ANSWERED => 'Answered',
            self::STATUS_CLOSED => 'Closed',
            default => ucfirst($this->status),
        };
    }
}
