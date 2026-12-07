<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

/** A gift code of the in-game "Claim Code" box (App\Game\Services\GiftCodeService). */
class GiftCode extends Model
{
    /** Game server 1 database (config database.connections.classic). */
    protected $connection = 'classic';

    protected $fillable = ['name', 'code1', 'code2', 'rewards', 'max_uses', 'min_level', 'enabled', 'starts_at', 'expires_at'];

    /** No 0/O and 1/I/L: codes are typed by hand. */
    private const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';

    protected function casts(): array
    {
        return [
            'rewards' => 'array',
            'enabled' => 'boolean',
            'starts_at' => 'datetime',
            'expires_at' => 'datetime',
        ];
    }

    public static function randomPart(int $length): string
    {
        $out = '';
        for ($i = 0; $i < $length; $i++) {
            $out .= self::ALPHABET[random_int(0, strlen(self::ALPHABET) - 1)];
        }

        return $out;
    }

    /** "ABCD2345-EFGH6789JKMN2345" as shown to players. */
    public function fullCode(): string
    {
        return $this->code1 . '-' . $this->code2;
    }

    public static function normalize(string $part): string
    {
        return Str::upper(preg_replace('/[^A-Za-z0-9]/', '', $part) ?? '');
    }
}
