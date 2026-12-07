<?php

namespace App\Game\Support;

use App\Models\Character;
use App\Models\CharacterPet;
use Illuminate\Support\Facades\DB;

/**
 * Builds the character records the client parses (DataParser.parseRawCharacter
 * and parseCharacterData), including the checksums it verifies. Field order and
 * string conversions follow the client code exactly; a mismatch makes the client
 * show "Character Data Error".
 */
final class CharacterPresenter
{
    public static function raw(Character $c, string $sessionKey, bool $withExpiry = true): array
    {
        $inv = $c->inventory();

        $raw = [
            'character_id' => (int) $c->id,
            'character_name' => (string) $c->name,
            'character_level' => (int) $c->level,
            'character_xp' => (int) $c->xp,
            'character_rank' => (int) $c->rank,
            'character_gold' => (int) $c->gold,
            'character_armor' => 0,
            'character_inv_slots' => self::invSlots($c),
            'character_equipped_skills' => (string) $c->equipped_skills,
            'character_equipped_weapon' => (int) $c->equipped_weapon,
            'character_equipped_trade_weapon' => '',
            'character_equipped_back_item' => (int) $c->equipped_back_item,
            'character_equipped_trade_back_item' => '',
            'character_equipped_accessory' => (int) $c->equipped_accessory,
            'character_equipped_body_set' => (int) $c->equipped_body_set,
            'character_equipped_trade_body_set' => '',
            'character_trade_item' => '',
            'character_body_set' => $inv->idCsv('set'),
            'character_item' => $inv->repeatedCsv('item'),
            'character_ninja_essence' => $inv->repeatedCsv('essence'),
            'character_material' => $inv->countCsv('material'),
            'character_common_currency' => $inv->countCsv('currency'),
            'character_inv_hair' => $inv->idCsv('hair'),
            'character_weapon' => $inv->repeatedCsv('weapon'),
            'character_back_item' => $inv->idCsv('back'),
            'character_accessory' => $inv->idCsv('accessory'),
            'character_skill' => $inv->idCsv('skill'),
            'character_magatama' => $inv->countCsv('magatama'),
            'character_npc' => (string) $c->active_npc,
            'character_hair_color' => (int) $c->hair_color,
            'character_gender' => (int) $c->gender,
            'character_skin_color' => (int) $c->skin_color,
            'character_face' => (string) $c->face,
            'character_hair' => (string) $c->hair,
            'character_fire' => (int) $c->fire,
            'character_water' => (int) $c->water,
            'character_wind' => (int) $c->wind,
            'character_earth' => (int) $c->earth,
            'character_lightning' => (int) $c->lightning,
            'character_taijutsu' => (int) $c->taijutsu,
            'character_genjutsu' => (int) $c->genjutsu,
            'character_summon' => (int) $c->summon,
            'character_control' => (int) $c->control,
            'character_bloodline' => (int) $c->bloodline,      // talent points
            'bloodline' => Talents::all($c),
            'senjutsu_spirit' => (int) $c->senjutsu_spirit,
            'character_mission' => self::missionCsv($c),
        ];
        if ($state = \App\Game\Events\Gauntlet::stateInv($c)) {
            $raw['stateInv'] = $state;   // StateInventory: the Six-Element Gauntlet's stone slots (not hashed)
        }

        $s = static fn (string $k) => ClientHash::str($raw[$k]);
        $str = $s('character_id') . $s('character_level') . $s('character_xp') . $s('character_rank')
            . $s('character_gold') . $s('character_armor') . $s('character_equipped_skills') . $s('character_equipped_weapon')
            . $s('character_equipped_body_set') . $s('character_body_set') . $s('character_item') . $s('character_weapon')
            . $s('character_skill') . $s('character_magatama') . $s('character_npc') . $s('character_equipped_back_item')
            . $s('character_back_item') . $s('character_equipped_accessory') . $s('character_accessory')
            . $s('character_hair_color') . $s('character_gender') . $s('character_skin_color') . $s('character_face')
            . $s('character_hair') . $s('character_fire') . $s('character_water') . $s('character_wind')
            . $s('character_earth') . $s('character_lightning') . $s('character_taijutsu') . $s('character_genjutsu')
            . $s('character_summon') . $s('character_control') . $s('character_bloodline') . $s('character_mission')
            . $s('character_ninja_essence') . $s('character_material') . $s('character_inv_hair');

        // Today's daily task (DailyTaskService::assign gives it when the character loads).
        if ($task = \App\Game\Services\DailyTaskService::today($c)) {
            $daily = ['total' => (int) $task['total'], 'amount' => (int) $task['amount'],
                'completeTime' => (int) $task['completeTime'], 'type' => (string) $task['type']];
            $raw['daily'] = $daily;
            $str .= ClientHash::str($daily['total'] ?? 0) . ClientHash::str($daily['amount'] ?? 0)
                . ClientHash::str($daily['completeTime'] ?? null) . ClientHash::str($daily['type'] ?? null);
        }

        $raw['character_hash'] = ClientHash::make($sessionKey, $str);
        $raw['character_pre_hash'] = ClientHash::make($sessionKey, implode(',', [
            $s('character_level'), $s('character_xp'), $s('character_rank'), $s('character_equipped_skills'),
            $s('character_fire'), $s('character_water'), $s('character_earth'), $s('character_lightning'),
        ]));

        if ($withExpiry) {
            // FEATURE_EXPIRY_ITEM: lists of expired/expiring items; the hash covers their joined contents.
            $raw['expiry_data'] = [
                'remove_inv_arr' => [], 'add_inv_arr' => [], 'equip_arr' => [], 'remove_equip_arr' => [],
                'current_expiry_arr' => [], 'expiry_pet_data' => [],
                'expiry_hash' => ClientHash::make($sessionKey, ''),
            ];
        }

        return $raw;
    }

    /** Inventory upgrades bought per tab (Data.INV_SPACE_*_CURNUM). */
    public static function invSlots(Character $c): array
    {
        $s = is_array($c->inv_slots) ? $c->inv_slots : [];
        $out = [];
        foreach (['weapon', 'body_set', 'item', 'essence', 'material', 'back', 'pet', 'accessory'] as $k) {
            $out[$k] = (int) ($s[$k] ?? 0);
        }

        return $out;
    }

    /** "id:success:fail:time,..." */
    public static function missionCsv(Character $c): string
    {
        return GameDb::table('character_missions')->where('character_id', $c->id)->orderBy('mission_id')
            ->get()->map(fn ($m) => "{$m->mission_id}:{$m->success}:{$m->fail}:{$m->last_time}")->implode(',');
    }

    /** One pet as parseCharacterData / parsePetData read it. */
    public static function pet(CharacterPet $p): array
    {
        $data = GameData::pet('pet' . $p->pet_id) ?? [];
        // skill 0 (the basic attack) is always known; the pet AI has nothing to pick without it
        $skills = array_values(array_unique([0, ...array_map('intval', array_filter(explode(',', (string) $p->skills), 'strlen'))]));

        return [
            'id' => (int) $p->id,
            'petId' => (int) $p->pet_id,
            'pet_id' => (int) $p->pet_id,
            'name' => (string) $p->name,
            'level' => (int) $p->level,
            'xp' => (int) $p->xp,
            'skills' => $skills,
            'swfName' => (string) ($data['swfName'] ?? ''),
            'clsName' => (string) ($data['clsName'] ?? ''),
            'equipped' => (bool) $p->equipped,
            'maturity' => (int) $p->maturity,
            'ep' => (int) $p->ep,
            'train_status' => $p->train_status ?: 0,
        ];
    }

    /** "id,swf,cls,level,xp,equipped," + skills — part of extra_data_hash (parseCharacterData). */
    public static function petHashPart(array $pet): string
    {
        return $pet['id'] . ',' . $pet['swfName'] . ',' . $pet['clsName'] . ',' . $pet['level'] . ',' . $pet['xp']
            . ',' . ($pet['equipped'] ? '1' : '0') . ',' . ClientHash::str($pet['skills']);
    }
}
