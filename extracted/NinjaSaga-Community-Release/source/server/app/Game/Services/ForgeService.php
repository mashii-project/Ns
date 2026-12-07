<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\Rewards;
use App\Models\Character;
use App\Models\CharacterPet;

/**
 * Forge (Material House): turns hunting/event materials into gear, skills,
 * hair styles, items and pets. Recipes are the client's forge_material lists
 * ("materialId:count,..."); some weapons also consume a base weapon (forge_base).
 */
class ForgeService
{
    /** ItemDAO.forgeObject(key, "wpn822" | "pet142" | ..., lang) -> materials (consumed), player_pet */
    public function forgeObject(Context $ctx): array
    {
        $c = $ctx->character();
        $id = $ctx->str(1, 20, '/^(wpn|back|set|hair|skill|item|acsy|pet)\d{1,6}$/');
        [$prefix, $num] = [preg_replace('/\d+$/', '', $id), (int) preg_replace('/^\D+/', '', $id)];
        $data = match ($prefix) {
            'wpn' => GameData::weapon($id),
            'back' => GameData::backItem($id),
            'set' => GameData::bodySet($id, (int) $c->gender),
            'hair' => GameData::hair($id),
            'skill' => GameData::skill($id),
            'item' => GameData::item($id),
            'acsy' => GameData::accessory($id),
            'pet' => GameData::pet($id),
        };
        $recipe = (string) ($data['forge_material']['material'] ?? '');
        if ($recipe === '' && $data) {
            $recipe = (string) \App\Game\Events\EventForge::recipe($id);   // event prizes (Halloween...)
        }
        if (!$data || $recipe === '') {
            throw new GameError('This cannot be forged.');
        }
        if ($prefix === 'hair' && (int) $data['gender'] !== (int) $c->gender) {
            throw new GameError('This hair style is for the other gender.');
        }
        $materials = self::recipe($recipe);
        $base = (int) ($data['forge_base'] ?? 0);

        if ($prefix === 'skill' && $c->inventory()->has('skill', $num)) {
            return ['status' => 1, 'materials' => '', 'already_upgrade' => 1];
        }
        if ($prefix === 'pet' && CharacterPet::where('character_id', $c->id)->where('pet_id', $num)->exists()) {
            throw new GameError('You already have this pet.');
        }

        $reply = ['status' => 1, 'materials' => $recipe];
        GameDb::transaction(function () use ($ctx, $c, $prefix, $num, $id, $materials, $base, &$reply) {
            $inv = $c->inventory();
            foreach ($materials as [$cat, $mat, $n]) {
                $inv->remove($cat, $mat, $n);
            }
            [$cat] = $prefix === 'pet' ? ['pet'] : (Inventory::parse($id) ?? throw new GameError('This cannot be forged.'));
            if ($base > 0) {
                if (ShopService::isEquipped($c, $cat, $base)) {
                    throw new GameError('Take off the item you are upgrading before forging it.');
                }
                $inv->remove($cat, $base);
            }
            if ($cat === 'pet') {
                $reply['player_pet'] = PetService::clientPet($ctx, Rewards::createPet($c, $num));
            } else {
                if (in_array($cat, ['back', 'set', 'hair', 'accessory'], true) && $inv->has($cat, $num)) {
                    throw new GameError('You already own this.');
                }
                if ($base === 0) {
                    ShopService::checkSpace($c, $cat, 1);
                }
                $inv->add($cat, $num);
            }
            Ledger::record($c, 'forge.' . $id, 0, 0, array_map(fn ($m) => 'item' . $m[1] . '_' . $m[2], $materials));
        });

        return $reply;
    }

    /** "604:1,605:3" -> [[category, id, count], ...]; every material must be a known item. */
    public static function recipe(string $recipe): array
    {
        $out = [];
        foreach (explode(',', $recipe) as $pair) {
            [$mat, $n] = array_map('intval', explode(':', $pair) + [1 => 1]);
            $p = Inventory::parse('item' . $mat);
            if (!$p || $n <= 0) {
                throw new GameError('This recipe is not available.');
            }
            $out[] = [$p[0], $p[1], $n];
        }

        return $out;
    }
}
