<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** A complaint about a reseller, with evidence, for staff. */
class ResellerReport extends Model
{
    use UsesWebsiteDatabase;

    public const REASONS = [
        'not_delivered' => 'Paid but no code',
        'scam' => 'Scam or fake payment details',
        'off_site' => 'Asked to talk outside the site',
        'rude' => 'Rude or threatening',
        'other' => 'Something else',
    ];

    protected $fillable = ['reseller_id', 'request_id', 'reporter_id', 'reason', 'body', 'evidence', 'status'];

    protected function casts(): array
    {
        return ['handled_at' => 'datetime'];
    }

    public function reseller(): BelongsTo
    {
        return $this->belongsTo(Reseller::class);
    }

    public function request(): BelongsTo
    {
        return $this->belongsTo(ResellerRequest::class, 'request_id');
    }

    public function reporter(): BelongsTo
    {
        return $this->belongsTo(User::class, 'reporter_id');
    }
}
