<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;
use App\Models\Character;
use Illuminate\Support\Facades\DB;

/**
 * What a character owns (character_items), in the shapes the client expects.
 *
 * Client ids look like "wpn12", "back3", "acsy2", "set7", "hair4", "item55",
 * "skill101"; rewards may carry a count: "item55_3". Plain items are split into
 * item / essence / material / currency by their data ("animation" field), the
 * same way the client sorts them (DataParser.parseSystemData).
 */
final class Inventory
{
    public const CATEGORIES = ['weapon', 'back', 'accessory', 'set', 'hair', 'item', 'essence', 'material', 'currency', 'magatama', 'skill'];

    private const PREFIX = [
        'wpn' => 'weapon', 'back' => 'back', 'acsy' => 'accessory', 'set' => 'set', 'hair' => 'hair',
        'item' => 'item', 'skill' => 'skill', 'mgt' => 'magatama',
    ];

    /** Categories the Market trades, with their client id prefix. */
    private const MARKET_PREFIX = ['weapon' => 'wpn', 'set' => 'set', 'back' => 'back'];

    /** @var array<string, array<int, int>>|null category => [item_id => quantity] */
    private ?array $items = null;

    public function __construct(private readonly Character $character)
    {
    }

    /** "wpn12" -> ['weapon', 12]; "item55" -> ['material', 55] (by item data). Null when unknown. */
    public static function parse(string $clientId): ?array
    {
        if (!preg_match('/^(wpn|back|acsy|set|hair|item|skill|mgt)(\d+)$/', $clientId, $m)) {
            return null;
        }
        $category = self::PREFIX[$m[1]];
        if ($category === 'item') {
            $data = GameData::item($clientId);
            if (!$data) {
                return null;
            }
            $category = match ($data['animation'] ?? '') {
                'essence' => 'essence',
                'material' => 'material',
                'currency' => 'currency',
                default => 'item',
            };
        }

        return [$category, (int) $m[2]];
    }

    public static function clientId(string $category, int $id): string
    {
        return match ($category) {
            'weapon' => "wpn$id",
            'accessory' => "acsy$id",
            'item', 'essence', 'material', 'currency' => "item$id",
            'magatama' => "mgt$id",
            default => "$category$id",
        };
    }

    public function all(): array
    {
        if ($this->items === null) {
            $this->items = array_fill_keys(self::CATEGORIES, []);
            foreach (GameDb::table('character_items')->where('character_id', $this->character->id)
                ->where(fn ($q) => $q->whereNull('expires_at')->orWhere('expires_at', '>', now()))
                ->get(['category', 'item_id', 'quantity']) as $row) {
                $this->items[$row->category][(int) $row->item_id] = (int) $row->quantity;
            }
        }

        return $this->items;
    }

    public function count(string $category, int $id): int
    {
        return $this->all()[$category][$id] ?? 0;
    }

    public function has(string $category, int $id, int $quantity = 1): bool
    {
        return $this->count($category, $id) >= $quantity;
    }

    public function hasClientId(string $clientId, int $quantity = 1): bool
    {
        $p = self::parse($clientId);

        return $p !== null && $this->has($p[0], $p[1], $quantity);
    }

    public function add(string $category, int $id, int $quantity = 1, ?\DateTimeInterface $expiresAt = null): void
    {
        if ($quantity <= 0) {
            return;
        }
        // staff and test gear never lands in a ninja's bag, whatever hands it out
        if (GameData::blocked($category, $id)) {
            \Illuminate\Support\Facades\Log::channel('game')->warning('staff item refused', ['char' => $this->character->id, 'item' => "$category:$id"]);

            return;
        }
        $now = now();
        if (GameDb::conn()->getDriverName() === 'mysql') {
            GameDb::statement(
                'INSERT INTO character_items (character_id, category, item_id, quantity, expires_at, created_at, updated_at)
                 VALUES (?, ?, ?, ?, ?, ?, ?)
                 ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity), updated_at = VALUES(updated_at)',
                [$this->character->id, $category, $id, $quantity, $expiresAt, $now, $now]
            );
        } else {   // tests (SQLite)
            $key = ['character_id' => $this->character->id, 'category' => $category, 'item_id' => $id];
            if (!GameDb::table('character_items')->where($key)->increment('quantity', $quantity, ['updated_at' => $now])) {
                GameDb::table('character_items')->insert($key + ['quantity' => $quantity, 'expires_at' => $expiresAt, 'created_at' => $now, 'updated_at' => $now]);
            }
        }
        if ($this->items !== null) {
            $this->items[$category][$id] = ($this->items[$category][$id] ?? 0) + $quantity;
        }
        // Gear the Market trades, bought with Free Tokens in this request: it stays with this account
        if (isset(self::MARKET_PREFIX[$category]) && Wallet::boughtFree((int) $this->character->id)
            && \App\Game\Ui\Panels\Market::tradable(self::MARKET_PREFIX[$category] . $id)) {
            GameDb::table('character_items')->where(['character_id' => $this->character->id, 'category' => $category, 'item_id' => $id])
                ->increment('bound', $quantity);
        }
    }

    /** How many of each piece cannot be sold in the Market (bought with Free Tokens): ["weapon:12" => 1]. */
    public function bound(): array
    {
        $out = [];
        foreach (GameDb::table('character_items')->where('character_id', $this->character->id)->where('bound', '>', 0)
            ->get(['category', 'item_id', 'quantity', 'bound']) as $r) {
            $out[$r->category . ':' . $r->item_id] = min((int) $r->bound, (int) $r->quantity);
        }

        return $out;
    }

    /** Remove; fails (GameError) when the character does not have enough. */
    public function remove(string $category, int $id, int $quantity = 1): void
    {
        if ($quantity <= 0) {
            return;
        }
        $affected = GameDb::table('character_items')
            ->where(['character_id' => $this->character->id, 'category' => $category, 'item_id' => $id])
            ->where('quantity', '>=', $quantity)
            ->decrement('quantity', $quantity);
        if ($affected !== 1) {
            throw new GameError('Not enough items.');
        }
        GameDb::table('character_items')
            ->where(['character_id' => $this->character->id, 'category' => $category, 'item_id' => $id])
            ->where('quantity', '<=', 0)->delete();
        if ($this->items !== null) {
            $left = ($this->items[$category][$id] ?? 0) - $quantity;
            if ($left > 0) {
                $this->items[$category][$id] = $left;
            } else {
                unset($this->items[$category][$id]);
            }
        }
    }

    /** "1,2,2,5" with one entry per unit (weapons, items, essences, sets...). */
    public function repeatedCsv(string $category): string
    {
        $out = [];
        foreach ($this->all()[$category] as $id => $qty) {
            for ($i = 0; $i < $qty; $i++) {
                $out[] = $id;
            }
        }

        return implode(',', $out);
    }

    /** "1,2,5" one entry per id. */
    public function idCsv(string $category): string
    {
        return implode(',', array_keys($this->all()[$category]));
    }

    /** "55:3,60:1" (materials, currencies, magatama). */
    public function countCsv(string $category): string
    {
        $out = [];
        foreach ($this->all()[$category] as $id => $qty) {
            $out[] = "$id:$qty";
        }

        return implode(',', $out);
    }
}
