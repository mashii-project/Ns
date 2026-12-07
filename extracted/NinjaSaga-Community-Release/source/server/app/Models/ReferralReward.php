<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * The invite reward of one invited player (App\Support\Referrals). Changed only by Referrals, inside a
 * transaction with the row locked, so it is paid once at most.
 */
class ReferralReward extends Model
{
    use UsesWebsiteDatabase;

    public const PENDING = 'pending';

    public const REVIEW = 'review';

    public const PAID = 'paid';

    public const REJECTED = 'rejected';

    public const STATES = [self::PENDING => 'Waiting', self::REVIEW => 'Needs review', self::PAID => 'Paid', self::REJECTED => 'Rejected'];

    /** What the fair-play check found (staff only; players see a general line). */
    public const REASONS = [
        'account_gone' => 'Account removed',
        'not_verified' => 'E-mail not verified',
        'banned' => 'Banned',
        'same_device' => 'Same device as the inviter',
        'failed_audit' => 'Failed battle check',
        'audit_note' => 'Battle check without weight',
        'same_ip' => 'Same sign-up network as the inviter',
        'cheat_signals' => 'Cheat signals in the last 7 days',
        'monthly_limit' => 'Inviter reached the monthly limit',
        'staff' => 'Staff note',
    ];

    protected $table = 'referral_rewards';

    protected $guarded = ['*'];

    protected function casts(): array
    {
        return [
            'reasons' => 'array',
            'reached_at' => 'datetime',
            'due_at' => 'datetime',
            'paid_at' => 'datetime',
        ];
    }

    public function invitee(): BelongsTo
    {
        return $this->belongsTo(User::class, 'invitee_id');
    }

    public function inviter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'inviter_id');
    }

    public function decider(): BelongsTo
    {
        return $this->belongsTo(User::class, 'decided_by');
    }

    /** "Same sign-up network as the inviter, Cheat signals in the last 7 days: friend 4" */
    public function reasonText(): string
    {
        return collect((array) $this->reasons)
            ->map(fn ($detail, $code) => (self::REASONS[$code] ?? $code) . (filled($detail) && !is_bool($detail) ? ': ' . (is_scalar($detail) ? $detail : json_encode($detail)) : ''))
            ->implode(', ');
    }
}
