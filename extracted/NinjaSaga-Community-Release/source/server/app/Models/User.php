<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Filament\Auth\MultiFactor\App\Concerns\InteractsWithAppAuthentication;
use Filament\Auth\MultiFactor\App\Concerns\InteractsWithAppAuthenticationRecovery;
use Filament\Auth\MultiFactor\App\Contracts\HasAppAuthentication;
use Filament\Auth\MultiFactor\App\Contracts\HasAppAuthenticationRecovery;
use Filament\Models\Contracts\FilamentUser;
use Filament\Panel;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable implements FilamentUser, HasAppAuthentication, HasAppAuthenticationRecovery
{
    use UsesWebsiteDatabase;

    /** @use HasFactory<\Database\Factories\UserFactory> */
    use HasFactory, Notifiable;
    use InteractsWithAppAuthentication, InteractsWithAppAuthenticationRecovery;

    /**
     * The attributes that are mass assignable.
     *
     * `role` and `tokens` are deliberately absent: they are only ever set
     * explicitly (forceFill), never from request data.
     *
     * @var list<string>
     */
    protected $fillable = [
        'name',
        'username',
        'email',
        'account_type',
        'password',
    ];

    /**
     * The attributes that should be hidden for serialization.
     *
     * @var list<string>
     */
    protected $hidden = [
        'password',
        'remember_token',
        'secure_code',
        'registration_ip',
    ];

    /** In-game membership (users.account_type) as the game client understands it (ninjasaga.Account). */
    public const TYPE_FREE = 1;
    public const TYPE_EMBLEM = 2;

    /** Staff roles (users.role), lowest to highest. */
    public const ROLE_PLAYER = 'player';
    public const ROLE_SUPPORT = 'support';
    public const ROLE_MODERATOR = 'moderator';
    public const ROLE_ADMIN = 'admin';
    public const ROLE_SUPERADMIN = 'superadmin';

    public const ROLES = [
        self::ROLE_PLAYER,
        self::ROLE_SUPPORT,
        self::ROLE_MODERATOR,
        self::ROLE_ADMIN,
        self::ROLE_SUPERADMIN,
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'emblem_expires_at' => 'datetime',
            'emblem_trial_at' => 'datetime',
            'emblem_trial_ended_at' => 'datetime',
            'banned_at' => 'datetime',
            'banned_until' => 'datetime',
            'last_seen_at' => 'datetime',
            'inactive_warned_at' => 'datetime',
            'newsletter' => 'boolean',
            'newsletter_at' => 'datetime',
            'mail_bounced_at' => 'datetime',
            'chat_muted_until' => 'datetime',
            'referral_rewarded_at' => 'datetime',
            // Encrypted, not hashed: the game client proves it with getHash(code), which
            // needs the code itself (secureCodeMatches).
            'secure_code' => 'encrypted',
            'password' => 'hashed',
        ];
    }

    public function roleLevel(): int
    {
        $level = array_search($this->role ?? self::ROLE_PLAYER, self::ROLES, true);

        return $level === false ? 0 : $level;
    }

    public function hasRoleAtLeast(string $role): bool
    {
        $required = array_search($role, self::ROLES, true);

        return $required !== false && $this->roleLevel() >= $required;
    }

    public function characters(): \Illuminate\Database\Eloquent\Relations\HasMany
    {
        return $this->hasMany(Character::class);
    }

    public function referrer(): \Illuminate\Database\Eloquent\Relations\BelongsTo
    {
        return $this->belongsTo(User::class, 'referred_by');
    }

    /** The player's invite code, created the first time it is needed. */
    public function referralCode(): string
    {
        if (!$this->referral_code) {
            do {
                $code = \Illuminate\Support\Str::lower(\Illuminate\Support\Str::random(8));
            } while (static::where('referral_code', $code)->exists());
            $this->forceFill(['referral_code' => $code])->save();
        }

        return $this->referral_code;
    }

    /** Ninja Emblem membership that has not expired. */
    public function isPremium(): bool
    {
        return (int) $this->account_type === self::TYPE_EMBLEM
            && ($this->emblem_expires_at === null || $this->emblem_expires_at->isFuture());
    }

    /** A bought Ninja Emblem, for good (no end date): the Store does not sell it again. */
    public function hasLastingEmblem(): bool
    {
        return (int) $this->account_type === self::TYPE_EMBLEM && $this->emblem_expires_at === null;
    }

    /** The account's Emblem is the free trial and still runs (App\Support\EmblemTrial). */
    public function onEmblemTrial(): bool
    {
        return \App\Support\EmblemTrial::running($this);
    }

    /** Account type sent to the game client (1 free, 2 emblem). */
    public function gameAccountType(): int
    {
        return $this->isPremium() ? self::TYPE_EMBLEM : self::TYPE_FREE;
    }

    public function hasSecureCode(): bool
    {
        return filled($this->secure_code);
    }

    /** The game client sends getHash(secure code) for its session (ConfirmationDoc password popup). */
    public function secureCodeMatches(string $sessionKey, mixed $proof): bool
    {
        $code = (string) $this->secure_code;
        if ($code === '' || !is_string($proof) || $proof === '') {
            return false;
        }

        return hash_equals(\App\Game\Support\ClientHash::make($sessionKey, $code), $proof);
    }

    /** Banned now: no end (permanent), or an end still to come (App\Support\AntiCheat timed bans). */
    public function isBanned(): bool
    {
        return $this->banned_at !== null && ($this->banned_until === null || $this->banned_until->isFuture());
    }

    /** The profile photo (App\Support\Avatars), or the default picture. */
    public function avatarUrl(): string
    {
        return \App\Support\Avatars::url($this->avatar);
    }

    /**
     * Ban the account (until $until, or for good) and sign it out everywhere (game, website,
     * remember-me). App\Support\AntiCheat::ban keeps the ban's record and steps.
     */
    public function ban(?string $reason = null, ?\DateTimeInterface $until = null): void
    {
        $this->forceFill([
            'banned_at' => now(),
            'banned_until' => $until,
            'ban_reason' => $reason !== null ? mb_substr($reason, 0, 255) : null,
            'remember_token' => null,
        ])->save();

        GameSession::where('user_id', $this->id)->delete();
        // Open website sessions are closed by the EnsureNotBanned middleware.
    }

    public function unban(): void
    {
        $this->forceFill(['banned_at' => null, 'banned_until' => null, 'ban_reason' => null])->save();
    }

    /** Muted in the in-game chat (until chat_muted_until). */
    public function isChatMuted(): bool
    {
        return $this->chat_muted_until !== null && $this->chat_muted_until->isFuture();
    }

    /** Any staff member (support and above). */
    public function isStaff(): bool
    {
        return $this->hasRoleAtLeast(self::ROLE_SUPPORT);
    }

    /** May use in-game developer tools and grant items. */
    public function isGameAdmin(): bool
    {
        return $this->hasRoleAtLeast(self::ROLE_ADMIN);
    }

    /**
     * Determine if the user can access the Filament panel.
     *
     * Staff only, and only with a verified e-mail address. Two-factor
     * authentication is enforced by the panel itself.
     */
    public function canAccessPanel(Panel $panel): bool
    {
        return $this->isStaff() && $this->email_verified_at !== null && !$this->isBanned();
    }
}
