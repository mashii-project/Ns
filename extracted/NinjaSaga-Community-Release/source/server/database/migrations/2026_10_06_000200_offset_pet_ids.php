<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Pet row ids start at 100000001. In a battle the client looks characters and
 * pets up by the same id, so a pet must never share an id with a character.
 */
return new class extends Migration
{
    protected $connection = 'classic';

    private const BASE = 100000000;

    public function up(): void
    {
        $db = DB::connection($this->connection);
        $db->table('character_pets')->where('id', '<=', self::BASE)->orderByDesc('id')->update(['id' => $db->raw('id + ' . self::BASE)]);
        $next = max(self::BASE + 1, (int) $db->table('character_pets')->max('id') + 1);
        if ($db->getDriverName() === 'mysql') {
            $db->statement('ALTER TABLE character_pets AUTO_INCREMENT = ' . $next);
        }
    }

    public function down(): void
    {
        // ids stay as they are
    }
};
