<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;

/** An IP address and browser fingerprint an account used (App\Resellers\Traces). */
class UserTrace extends Model
{
    use UsesWebsiteDatabase;

    public $timestamps = false;

    protected $fillable = ['user_id', 'ip', 'device', 'hits', 'first_seen_at', 'last_seen_at'];

    protected function casts(): array
    {
        return ['first_seen_at' => 'datetime', 'last_seen_at' => 'datetime'];
    }
}
