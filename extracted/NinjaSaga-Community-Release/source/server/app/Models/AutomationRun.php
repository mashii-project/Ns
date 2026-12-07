<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;

/** One run of a scheduled job (App\Automation\Automation::run). */
class AutomationRun extends Model
{
    use UsesWebsiteDatabase;

    public $timestamps = false;

    protected $fillable = ['module', 'status', 'attempts', 'manual', 'output', 'error', 'duration_ms', 'started_at', 'finished_at'];

    protected function casts(): array
    {
        return ['manual' => 'boolean', 'started_at' => 'datetime', 'finished_at' => 'datetime'];
    }
}
