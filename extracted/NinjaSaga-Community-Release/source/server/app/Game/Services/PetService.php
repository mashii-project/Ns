<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\ClientHash;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\PetSkills;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterPet;

/** Pets: shop, equip, skills, evolution, maturity, release. */
class PetService
{
    public const SLOTS = [99, 149];            // Data.INV_SPACE_PET_FREE / PREMIUM before upgrades
    public const SLOTS_PER_UPGRADE = 10;

    /** CharacterDAO.buyPet(key, "12" (the Pet Shop sends the bare id) or "pet12", name, lang) -> result: pet data */
    public function buyPet(Context $ctx): array
    {
        $c = $ctx->character();
        $key = $ctx->str(1, 20, '/^(pet)?\d+$/');
        $key = ctype_digit($key) ? 'pet' . $key : $key;
        $data = GameData::pet($key);
        if (!$data || empty($data['vendor'])) {
            throw new GameError('This pet is not sold.');
        }
        if (!empty($data['premium']) && !$c->user->isPremium()) {
            throw new GameError('This pet needs a Ninja Emblem.');
        }
        self::checkSlots($c);

        $pet = GameDb::transaction(function () use ($c, $data, $key) {
            Wallet::spend($c, (int) $data['gold'], (int) $data['token'], 'petshop.' . $key);
            $pet = \App\Game\Support\Rewards::createPet($c, (int) substr($key, 3));
            if (!CharacterPet::where('character_id', $c->id)->where('equipped', true)->exists()) {
                $pet->forceFill(['equipped' => true])->save();
            }

            return $pet;
        });

        return ['status' => 1, 'result' => self::clientPet($ctx, $pet)];
    }

    /** CharacterDAO.activatePet(key, petId) */
    public function activatePet(Context $ctx): array
    {
        $c = $ctx->character();
        $pet = $this->ownPet($c, $ctx->int(1, 1));
        GameDb::transaction(function () use ($c, $pet) {
            CharacterPet::where('character_id', $c->id)->where('equipped', true)->update(['equipped' => false]);
            $pet->forceFill(['equipped' => true])->save();
        });

        return ['status' => 1];
    }

    /** CharacterDAO.deactivatePet(key, petId) */
    public function deactivatePet(Context $ctx): array
    {
        $c = $ctx->character();
        CharacterPet::where('character_id', $c->id)->where('equipped', true)->update(['equipped' => false]);

        return ['status' => 1];
    }

    /** CharacterDAO.deletePet(key, secureCodeHash, petId, log, logHash) — needs the account secure code. */
    public function deletePet(Context $ctx): array
    {
        $c = $ctx->character();
        $user = $ctx->user();
        if (!$user->hasSecureCode()) {
            throw new GameError('Set a secure code on the website (Settings) before releasing a pet.');
        }
        if (!$user->secureCodeMatches($ctx->sessionKey(), $ctx->arg(1))) {
            return ['status' => 1, 'msg' => 'wrong_password'];
        }
        $pet = $this->ownPet($c, $ctx->int(2, 1));
        $pet->delete();
        Ledger::record($c, 'pet.release', 0, 0, ['pet' . $pet->pet_id]);

        return ['status' => 1];
    }

    /**
     * CharacterDAO.trainPetSkill(key, petId, skillId, "token"|"mgt"|"material") -> result: learned skill ids
     * Costs per skill slot come from the pet data (trainskill_*).
     */
    public function trainPetSkill(Context $ctx): array
    {
        $c = $ctx->character();
        $pet = $this->ownPet($c, $ctx->int(1, 1));
        $skill = $ctx->int(2, 0, 5);
        $type = $ctx->str(3, 10);
        $data = GameData::pet('pet' . $pet->pet_id) ?? throw new GameError('Unknown pet.');
        $learned = self::skillList($pet);
        if (in_array($skill, $learned, true)) {
            throw new GameError('Your pet already knows this skill.');
        }
        if ((int) $pet->level < PetSkills::level((int) $pet->pet_id, $skill)) {
            throw new GameError('Your pet level is too low for this skill.');
        }

        $reply = ['status' => 1];
        GameDb::transaction(function () use ($c, $pet, $skill, $type, $data, $learned, &$reply) {
            $inv = $c->inventory();
            switch ($type) {
                case 'token':
                    Wallet::spend($c, 0, (int) ($data['trainskill_token'][$skill] ?? 0), 'pet.skill');
                    break;
                case 'mgt':
                    Wallet::spend($c, (int) ($data['trainskill_gold'][$skill] ?? 0), 0, 'pet.skill');
                    foreach (($data['trainskill_magatama'][$skill] ?? []) as $mgt => $n) {
                        if ((int) $n > 0) {
                            $inv->remove('magatama', (int) $mgt, (int) $n);
                        }
                    }
                    $reply['mgt_str'] = $inv->countCsv('magatama');
                    break;
                case 'material':
                    Wallet::spend($c, (int) ($data['trainskill_gold'][$skill] ?? 0), 0, 'pet.skill');
                    foreach (($data['trainskill_material'][$skill] ?? []) as $item => $n) {
                        if ((int) $n > 0) {
                            [$cat, $num] = Inventory::parse($item) ?? throw new GameError('Invalid material.');
                            $inv->remove($cat, $num, (int) $n);
                        }
                    }
                    break;
                default:
                    throw new GameError('Invalid request.');
            }
            $learned[] = $skill;
            sort($learned);
            $pet->forceFill(['skills' => implode(',', $learned)])->save();
            $reply['result'] = $learned;
        });

        return $reply;
    }

    /** CharacterDAO.upgradePet(key, petId, targetPetId, lang) — evolve along the pet's update_group line. */
    public function upgradePet(Context $ctx): array
    {
        $c = $ctx->character();
        $pet = $this->ownPet($c, $ctx->int(1, 1));
        $target = $ctx->int(2, 1);
        $line = self::evolutionLine((int) $pet->pet_id);
        $ids = array_keys($line);
        $pos = array_search((int) $pet->pet_id, $ids, true);
        if ($pos === false || ($ids[$pos + 1] ?? null) !== $target) {
            throw new GameError('This pet cannot evolve into that form.');
        }
        if ((int) $pet->level < $line[(int) $pet->pet_id]) {
            throw new GameError('Your pet level is too low to evolve.');
        }
        $targetData = GameData::pet('pet' . $target) ?? throw new GameError('Unknown pet.');
        $material = (string) ($targetData['update_material']['material'] ?? '');

        GameDb::transaction(function () use ($c, $pet, $target, $targetData, $material) {
            Wallet::spend($c, (int) $targetData['update_gold'], (int) $targetData['update_token'], 'pet.evolve.' . $target);
            if ($material !== '') {
                foreach (explode(',', $material) as $pair) {
                    [$item, $n] = array_map('intval', explode(':', $pair) + [1 => 0]);
                    if ($n > 0) {
                        [$cat, $num] = Inventory::parse('item' . $item) ?? throw new GameError('Invalid material.');
                        $c->inventory()->remove($cat, $num, $n);
                    }
                }
            }
            $pet->forceFill(['pet_id' => $target, 'name' => mb_substr((string) $targetData['name'], 0, 30)])->save();
        });

        return ['status' => 1, 'result' => self::clientPet($ctx, $pet->fresh())];
    }

    /** PetDAO.addPetMaturityByItem(key, petId, itemId) -> pet_maturity */
    public function addPetMaturityByItem(Context $ctx): array
    {
        $c = $ctx->character();
        $pet = $this->ownPet($c, $ctx->int(1, 1));
        $itemId = $ctx->str(2, 20);
        $item = GameData::item($itemId);
        $p = Inventory::parse($itemId);
        if (!$item || !$p || ($item['effect'] ?? '') !== 'pet_maturity') {
            throw new GameError('This item cannot be fed to pets.');
        }
        GameDb::transaction(function () use ($c, $pet, $p, $item) {
            $c->inventory()->remove($p[0], $p[1]);
            $pet->forceFill(['maturity' => min(100, (int) $pet->maturity + max(1, (int) ($item['amount'] ?? 1)))])->save();
        });

        return ['status' => 1, 'pet_maturity' => (int) $pet->maturity];
    }

    // ---------------------------------------------------------------------

    /** Pet as the client parses it, signed (parsePetData with hash check). */
    public static function clientPet(Context $ctx, CharacterPet $pet): array
    {
        $p = CharacterPresenter::pet($pet);
        $p['hash'] = $ctx->hash($p['id'] . ',' . $p['swfName'] . ',' . $p['clsName'] . ',' . $p['level'] . ',' . $p['xp']);

        return $p;
    }

    public static function skillList(CharacterPet $pet): array
    {
        return array_values(array_unique(array_map('intval', array_filter(explode(',', (string) $pet->skills), 'strlen'))));
    }

    /** pet id => level needed to evolve further, from the update_group "94:20,95:40,96:60". */
    public static function evolutionLine(int $petId): array
    {
        $group = (string) (GameData::pet('pet' . $petId)['update_group'] ?? '');
        $line = [];
        foreach (array_filter(explode(',', $group)) as $pair) {
            [$id, $lv] = array_map('intval', explode(':', $pair) + [1 => 0]);
            $line[$id] = $lv;
        }

        return $line;
    }

    private function ownPet(Character $c, int $petId): CharacterPet
    {
        return CharacterPet::where('character_id', $c->id)->whereKey($petId)->first() ?? throw new GameError('Pet not found.');
    }

    public static function checkSlots(Character $c): void
    {
        $upgrades = (int) (((array) $c->inv_slots)['pet'] ?? 0);
        $limit = self::SLOTS[$c->user->isPremium() ? 1 : 0] + $upgrades * self::SLOTS_PER_UPGRADE;
        if (CharacterPet::where('character_id', $c->id)->count() >= $limit) {
            throw new GameError('Your pet slots are full.');
        }
    }
}
