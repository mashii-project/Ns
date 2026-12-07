<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Support\Str;

/**
 * The key the game client sends with every AMF call, bound to one account and,
 * after the character select screen, to one character of that account.
 */
class GameSession extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    /** Idle sessions expire after this many minutes. */
    public const LIFETIME_MINUTES = 720;

    protected $fillable = ['user_id', 'character_id', 'ip', 'last_seen_at', 'expires_at'];

    protected $casts = [
        'last_seen_at' => 'datetime',
        'expires_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function character(): BelongsTo
    {
        return $this->belongsTo(Character::class);
    }

    /**
     * New key for an account. The client reads the second character as a hex
     * digit (ClientLibrary.generateHash), so the key is lowercase hex.
     */
    public static function open(User $user, ?string $ip): self
    {
        // One live game session per account: signing in elsewhere ends the old one.
        static::where('user_id', $user->id)->delete();

        $session = new static([
            'user_id' => $user->id,
            'ip' => $ip,
            'last_seen_at' => now(),
            'expires_at' => now()->addMinutes(self::LIFETIME_MINUTES),
        ]);
        $session->session_key = bin2hex(random_bytes(16));
        $session->save();

        return $session;
    }

    public static function findValid(string $key): ?self
    {
        if (!preg_match('/^[0-9a-f]{32}$/', $key)) {
            return null;
        }

        return static::where('session_key', $key)->where('expires_at', '>', now())->first();
    }

    public function touchActivity(): void
    {
        // Avoid a write on every call: refresh at most once a minute.
        if ($this->last_seen_at === null || $this->last_seen_at->lt(now()->subMinute())) {
            $this->forceFill([
                'last_seen_at' => now(),
                'expires_at' => now()->addMinutes(self::LIFETIME_MINUTES),
            ])->save();
            if ($this->user !== null) {
                \App\Support\AccountSecurity::touch($this->user);   // playing keeps the account (inactive accounts are removed)
            }
        }
    }
}
