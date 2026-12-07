<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** In-game mail. Rewards are reward ids ("wpn12", "gold_5000", "tokens_100", ...). */
class CharacterMail extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $fillable = ['character_id', 'type', 'title', 'body', 'sender', 'rewards', 'meta', 'expires_at'];

    protected $casts = [
        'rewards' => 'array',
        'meta' => 'array',
        'read_at' => 'datetime',
        'claimed_at' => 'datetime',
        'expires_at' => 'datetime',
    ];

    /** Client mail types: a plain notice (no action), the rewards list, and the two invites with their Accept button. */
    public const TYPE_NOTICE = 0;
    public const TYPE_REWARDS = 9;
    public const TYPE_CLAN_INVITE = 1;
    public const TYPE_CREW_INVITE = 10;

    protected static function booted(): void
    {
        // A mail is a notice or a rewards list unless it was made as an invite. Without this the
        // column's old default (1) turned every plain notice into a clan invite with an Accept button.
        static::creating(function (self $mail) {
            $type = $mail->getAttributes()['type'] ?? null;
            $invite = is_numeric($type) && in_array((int) $type, [self::TYPE_CLAN_INVITE, self::TYPE_CREW_INVITE], true)
                && !empty($mail->meta);
            if (!$invite) {
                $mail->type = $mail->rewards ? self::TYPE_REWARDS : self::TYPE_NOTICE;
            }
        });
    }

    public function character(): BelongsTo
    {
        return $this->belongsTo(Character::class);
    }

    /** Send one mail; returns it. */
    public static function send(int $characterId, string $title, string $body = '', array $rewards = [], string $sender = 'Genjutsu', array $meta = []): self
    {
        return static::create([
            'character_id' => $characterId,
            'title' => mb_substr($title, 0, 100),
            'body' => $body,
            'sender' => mb_substr($sender, 0, 40),
            'rewards' => $rewards ?: null,
            'meta' => $meta ?: null,
        ]);
    }
}
