<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

/** One line of a request's chat. Every line is kept; staff can read any chat. */
class ResellerMessage extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $fillable = ['request_id', 'sender_id', 'role', 'body'];

    protected function casts(): array
    {
        return ['created_at' => 'datetime'];
    }

    public function request(): BelongsTo
    {
        return $this->belongsTo(ResellerRequest::class, 'request_id');
    }

    public function sender(): BelongsTo
    {
        return $this->belongsTo(User::class, 'sender_id');
    }
}
