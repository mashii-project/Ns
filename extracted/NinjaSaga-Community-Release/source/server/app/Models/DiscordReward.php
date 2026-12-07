<?php

namespace App\Models;

use App\Models\Concerns\UsesWebsiteDatabase;
use Illuminate\Database\Eloquent\Model;

/** A Discord reward given (link once, daily per day): unique per game account and per Discord account. */
class DiscordReward extends Model
{
    use UsesWebsiteDatabase;

    public const UPDATED_AT = null;

    protected $fillable = ['kind', 'period', 'user_id', 'discord_id', 'character_id'];
}
