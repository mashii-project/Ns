<?php

namespace App\Models;

use App\Game\Support\Inventory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * A ninja (classic Ninja Saga 3.3). Gold, xp and equipment live here; owned items
 * live in character_items (see App\Game\Support\Inventory).
 */
class Character extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    use SoftDeletes;

    /** Ranks as the client numbers them (ninjasaga.data.RankData). */
    public const RANK_GENIN = 1;
    public const RANK_CHUNIN = 2;
    public const RANK_TENSAI_CHUNIN = 3;
    public const RANK_JOUNIN = 4;
    public const RANK_TENSAI_JOUNIN = 5;
    public const RANK_SPECIAL_JOUNIN = 6;
    public const RANK_TENSAI_SPECIAL_JOUNIN = 7;
    public const RANK_TUTOR = 8;
    public const RANK_SENIOR_TUTOR = 9;

    public const RANK_NAMES = [
        0 => 'Student', 1 => 'Genin', 2 => 'Chunin', 3 => 'Tensai Chunin', 4 => 'Jounin', 5 => 'Tensai Jounin',
        6 => 'Special Jounin', 7 => 'Tensai Special Jounin', 8 => 'Ninja Tutor', 9 => 'Senior Ninja Tutor',
    ];

    /** Highest level each rank can reach before its exam (RankData.*_LEVEL_CAP). */
    public const LEVEL_CAP = [1 => 20, 2 => 40, 3 => 40, 4 => 60, 5 => 60, 6 => 80, 7 => 80, 8 => 100, 9 => 100];

    protected $guarded = ['id', 'user_id', 'gold', 'xp', 'level', 'rank'];

    protected $casts = [
        'inv_slots' => 'array',
        'daily_task' => 'array',
        'last_login_at' => 'datetime',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function pets(): HasMany
    {
        return $this->hasMany(CharacterPet::class);
    }

    public function mails(): HasMany
    {
        return $this->hasMany(CharacterMail::class);
    }

    public function inventory(): Inventory
    {
        return new Inventory($this);
    }

    /**
     * Characters whose account is not banned. Accounts live in the website
     * database, so this filters by id instead of joining across databases.
     */
    public function scopeNotBanned($query)
    {
        return $query->whereNotIn('user_id', User::whereNotNull('banned_at')->pluck('id'));
    }

    public static function rankName(int $rank): string
    {
        return self::RANK_NAMES[$rank] ?? 'Genin';
    }

    public function levelCap(): int
    {
        return self::LEVEL_CAP[(int) $this->rank] ?? 20;
    }

    /** Equipped skill numbers, in slot order. */
    public function equippedSkillIds(): array
    {
        return array_values(array_filter(array_map('intval', explode(',', (string) $this->equipped_skills))));
    }
}
