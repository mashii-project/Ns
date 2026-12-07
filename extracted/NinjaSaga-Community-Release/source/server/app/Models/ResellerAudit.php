<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;
use LogicException;

/**
 * The reseller audit log: which code, which reseller, which buyer, from where, when, and what
 * happened to it later. Rows are only ever added.
 */
class ResellerAudit extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $table = 'reseller_audit';

    protected $fillable = ['reseller_id', 'request_id', 'code_id', 'actor_id', 'event', 'ip', 'device', 'data'];

    protected function casts(): array
    {
        return ['data' => 'array', 'created_at' => 'datetime'];
    }

    protected static function booted(): void
    {
        static::updating(fn () => throw new LogicException('The reseller audit log cannot be changed.'));
        static::deleting(fn () => throw new LogicException('The reseller audit log cannot be changed.'));
    }

    /** Adds one row, with the current request's address and device when there is one. */
    public static function log(string $event, array $ids = [], array $data = []): self
    {
        $request = app()->runningInConsole() ? null : request();

        return self::create($ids + [
            'event' => $event,
            'actor_id' => auth()->id(),
            'ip' => $request?->ip(),
            'device' => \App\Resellers\Traces::device($request),
            'data' => $data ?: null,
        ]);
    }
}
