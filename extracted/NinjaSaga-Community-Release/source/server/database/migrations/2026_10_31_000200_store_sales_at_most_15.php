<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/**
 * Store sales give at most 15% (App\Support\StoreOffers::MAX_PERCENT, the owner's rule of
 * 2026-10-31). The calendar rows seeded with the old bigger sales get the new numbers, and their
 * news gets the new text where it is still the old default (texts edited in the admin stay).
 */
return new class extends Migration
{
    protected $connection = 'classic';

    /** key => [old news title, percent field] */
    private const SALES = [
        'store_sale.payday' => ['Payday Bonus: +20% tokens!', 'bonus_percent'],
        'store_sale.halloween' => ['Halloween Store Bonus: +30% tokens!', 'bonus_percent'],
        'store_sale.blackfriday' => ['Black Friday: 25% off everything in the Store!', 'discount_percent'],
        'store_sale.winter' => ['Winter Festival: +30% tokens until January 3!', 'bonus_percent'],
    ];

    public function up(): void
    {
        $rows = DB::connection($this->connection)->table('game_events')->where('key', 'like', 'store_sale.%')->get(['id', 'key', 'params']);
        foreach ($rows as $row) {
            $params = (array) json_decode((string) $row->params, true);
            foreach (['bonus_percent', 'discount_percent'] as $f) {
                if (isset($params[$f])) {
                    $params[$f] = min(15, max(0, (int) $params[$f]));
                }
            }
            [$oldTitle] = self::SALES[$row->key] ?? [null];
            $news = ((array) config('events'))[$row->key]['params']['news'] ?? null;   // keys hold dots
            if ($oldTitle !== null && $news && ($params['news']['title'] ?? null) === $oldTitle) {
                $params['news'] = $news;
            }
            DB::connection($this->connection)->table('game_events')->where('id', $row->id)
                ->update(['params' => json_encode($params, JSON_UNESCAPED_UNICODE)]);
        }
    }

    public function down(): void
    {
        // the old, bigger sales are not brought back
    }
};
