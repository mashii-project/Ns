<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\Senjutsu;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Wallet;
use App\Models\Character;
use App\Models\CharacterPet;

/**
 * Gear screen: equipment and jutsu set, attribute points, renaming.
 */
class GearService
{
    public const MAX_SKILLS = 8;                     // Data.MAX_SKILL_NUMBER
    public const ATTRIBUTES = ['fire', 'water', 'wind', 'earth', 'lightning'];
    /** RankData.*_LIMIT: more than this is treated as a hacked character by the client. */
    public const ATTRIBUTE_LIMIT = ['fire' => 50, 'water' => 50, 'wind' => 30, 'earth' => 40, 'lightning' => 60];
    public const RESET_AP_TOKENS = 300;              // TokenData.TOKEN_FOR_RESET_AP
    public const RENAME_TOKENS = ['free' => 1000, 'premium' => 600];
    public const RENAME_ITEM = 519;                  // item519 rename scroll
    public const RENAME_ITEMS = ['character' => [5, 3], 'pet' => [4, 2]]; // [free, emblem]

    /**
     * CharacterDAO.equipCharacter(key, charId, bodySet, weapon, skills[], backItem, accessory)
     * Ids come as client ids ("set3", "wpn12", "skill57", "back2", "acsy4"; "" = none).
     */
    public function equipCharacter(Context $ctx): array
    {
        $c = $ctx->character();
        if ($ctx->int(1) !== (int) $c->id) {
            throw new GameError('Invalid character.');
        }
        $inv = $c->inventory();
        $premium = $ctx->user()->isPremium();
        $set = $this->owned($c, (string) $ctx->arg(2, ''), 'set', 1, $premium);
        $weapon = $this->owned($c, (string) $ctx->arg(3, ''), 'wpn', 1, $premium);
        $back = $this->owned($c, (string) $ctx->arg(5, ''), 'back', 0, $premium);
        $accessory = $this->owned($c, (string) $ctx->arg(6, ''), 'acsy', 0, $premium);

        $skills = [];
        foreach ($ctx->list(4, 20) as $s) {
            $id = (int) preg_replace('/^(senjutsu_)?skill/', '', (string) $s);
            if ($id <= 0 || in_array($id, $skills, true)) {
                continue;
            }
            $isSenjutsu = $id >= 3000 && $id < 4000;
            $known = $isSenjutsu ? Senjutsu::has($c, $id) : ($inv->has('skill', $id) || $id === ExamService::classSkill($c));
            if (!$known || (!$isSenjutsu && GameData::blocked('skill', $id))) {
                throw new GameError('You do not know one of these jutsu.');
            }
            // jutsu ported from Ninja Sage (ids 20000+) carry a balanced level (GameData::balance)
            $data = $id >= 20000 ? GameData::skill('skill' . $id) : null;
            if ($data && (int) $data['level'] > (int) $c->level) {
                throw new GameError("{$data['name']} needs level {$data['level']}.");
            }
            $skills[] = $id;
        }
        // Sage Mode stays equipped (Senjutsu::ensureTutor): a client that left it out would get
        // a battle bar that stops with an error
        if (!in_array(Senjutsu::SAGE_MODE, $skills, true) && Senjutsu::has($c, Senjutsu::SAGE_MODE)) {
            $skills[] = Senjutsu::SAGE_MODE;
        }
        $normal = array_filter($skills, fn ($id) => $id < 3000 || $id >= 4000);
        if (count($normal) > self::MAX_SKILLS) {
            throw new GameError('Too many jutsu equipped.');
        }

        $c->forceFill([
            'equipped_body_set' => $set,
            'equipped_weapon' => $weapon,
            'equipped_back_item' => $back,
            'equipped_accessory' => $accessory,
            'equipped_skills' => implode(',', $skills),
        ])->save();

        return ['status' => 1];
    }

    /**
     * CharacterValidation.validateSkill(key, hash, skills) — the client checks its jutsu
     * list (before live PvP); the answer is the equipped list the server has, signed.
     */
    public function validateSkill(Context $ctx): array
    {
        $c = $ctx->character();
        $sent = $ctx->arg(2);
        $list = is_array($sent) ? array_map('strval', array_values($sent)) : array_filter(explode(',', (string) $sent), 'strlen');
        if (!$ctx->signed('CharacterValidation.validateSkill' . implode(',', $list), (string) $ctx->arg(1))) {
            throw new GameError('Invalid request.');
        }
        $equipped = array_values(array_filter(explode(',', (string) $c->equipped_skills), 'strlen'));

        return [
            'status' => 1,
            'equipped_skill' => $equipped,
            'signature' => $ctx->hash('CharacterValidation.validateSkill' . implode(',', $equipped) . '1'),
        ];
    }

    /** CharacterDAO.updateAP(key, charId, [fire, water, wind, earth, lightning]) — points only go up. */
    public function updateAP(Context $ctx): array
    {
        $c = $ctx->character();
        if ($ctx->int(1) !== (int) $c->id) {
            throw new GameError('Invalid character.');
        }
        $values = array_map('intval', array_slice($ctx->list(2, 5), 0, 5));
        if (count($values) !== 5) {
            throw new GameError('Invalid request.');
        }
        $new = array_combine(self::ATTRIBUTES, $values);
        foreach ($new as $attr => $v) {
            if ($v < (int) $c->{$attr}) {
                throw new GameError('Invalid attribute points.');
            }
            // The 3.3 screen has no cap of its own: points past an element's limit are not
            // saved (the point stays free to spend elsewhere after a reload) instead of an error
            // the client shows as a lost connection.
            $new[$attr] = min($v, self::ATTRIBUTE_LIMIT[$attr]);
        }
        if (array_sum($new) > (int) $c->level) {
            throw new GameError('Not enough attribute points.');
        }
        $c->forceFill($new)->save();

        return ['status' => 1];
    }

    /** CharacterDAO.saveResetAP(key, type) — free attribute reset for Ninja Emblem members. */
    public function saveResetAP(Context $ctx): array
    {
        $c = $ctx->character();
        if (!$ctx->user()->isPremium()) {
            throw new GameError('Free resets need a Ninja Emblem.');
        }
        $this->clearAttributes($c);

        return ['status' => 1];
    }

    /** CharacterDAO.resetAPbyToken(key, balance) — 300 tokens. */
    public function resetAPbyToken(Context $ctx): array
    {
        $c = $ctx->character();
        GameDb::transaction(function () use ($c) {
            Wallet::spend($c, 0, self::RESET_AP_TOKENS, 'gear.reset_ap');
            $this->clearAttributes($c);
        });

        return ['status' => 1];
    }

    /** CharacterService.newChangeCharPetName(key, "character"|"pet", targetId, name) — paid with rename scrolls. */
    public function newChangeCharPetName(Context $ctx): array
    {
        $c = $ctx->character();
        $type = $ctx->str(1, 12);
        $target = $ctx->int(2, 1);
        $name = trim($ctx->str(3, 40));
        if (!isset(self::RENAME_ITEMS[$type])) {
            throw new GameError('Invalid request.');
        }
        $cost = self::RENAME_ITEMS[$type][$ctx->user()->isPremium() ? 1 : 0];

        GameDb::transaction(function () use ($c, $type, $target, $name, $cost) {
            if ($type === 'character') {
                if ($target !== (int) $c->id) {
                    throw new GameError('Invalid character.');
                }
                $this->renameCharacter($c, $name);
            } else {
                $this->renamePet($c, $target, $name);
            }
            $c->inventory()->remove('essence', self::RENAME_ITEM, $cost);
            Ledger::record($c, 'rename.' . $type, 0, 0, ['item' . self::RENAME_ITEM . '_-' . $cost]);
        });

        return ['status' => 1];
    }

    /** CharacterService.changeName(key, name) — older rename paid with tokens. */
    public function changeName(Context $ctx): array
    {
        $c = $ctx->character();
        $name = trim($ctx->str(1, 40));
        $cost = self::RENAME_TOKENS[$ctx->user()->isPremium() ? 'premium' : 'free'];
        GameDb::transaction(function () use ($c, $name, $cost) {
            $this->renameCharacter($c, $name);
            Wallet::spend($c, 0, $cost, 'rename.character');
        });

        return ['status' => 1];
    }

    /** CharacterService.changePetName(key, petId, name) — tokens. */
    public function changePetName(Context $ctx): array
    {
        $c = $ctx->character();
        $petId = $ctx->int(1, 1);
        $name = trim($ctx->str(2, 40));
        $cost = self::RENAME_TOKENS[$ctx->user()->isPremium() ? 'premium' : 'free'];
        GameDb::transaction(function () use ($c, $petId, $name, $cost) {
            $this->renamePet($c, $petId, $name);
            Wallet::spend($c, 0, $cost, 'rename.pet');
        });

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** Number of an owned item from a client id ("" or unknown = $default, which is always allowed). */
    private function owned(Character $c, string $clientId, string $prefix, int $default, bool $premium): int
    {
        if ($clientId === '' || $clientId === 'null') {
            return $default;
        }
        if (!preg_match('/^' . $prefix . '(\d+)$/', $clientId, $m)) {
            throw new GameError('Invalid equipment.');
        }
        $num = (int) $m[1];
        if ($num === $default) {
            return $num;
        }
        $category = ['set' => 'set', 'wpn' => 'weapon', 'back' => 'back', 'acsy' => 'accessory'][$prefix];
        if (!$c->inventory()->has($category, $num) || GameData::blocked($category, $num)) {
            throw new GameError('You do not own this equipment.');
        }
        $data = match ($category) {
            'set' => GameData::bodySet('set' . $num, (int) $c->gender),
            'weapon' => GameData::weapon('wpn' . $num),
            'back' => GameData::backItem('back' . $num),
            'accessory' => GameData::accessory('acsy' . $num),
        };
        if (!$data) {
            throw new GameError('This equipment does not fit your character.');
        }
        if ((int) ($data['level'] ?? 1) > (int) $c->level) {
            throw new GameError('Your level is too low for this equipment.');
        }
        if (!empty($data['premium']) && !$premium) {
            throw new GameError('This equipment needs a Ninja Emblem.');
        }

        return $num;
    }

    private function clearAttributes(Character $c): void
    {
        $c->forceFill(array_fill_keys(self::ATTRIBUTES, 0))->save();
    }

    private function renameCharacter(Character $c, string $name): void
    {
        CharacterDAO::validateName($name);
        if (Character::withTrashed()->where('name', $name)->where('id', '!=', $c->id)->exists()) {
            throw new GameError('This name is already taken.');
        }
        $c->forceFill(['name' => $name])->save();
    }

    private function renamePet(Character $c, int $petId, string $name): void
    {
        $len = mb_strlen($name);
        if ($len < 1 || $len > 20 || !preg_match('/^[\p{L}\p{N} _.\-]+$/u', $name)) {
            throw new GameError('Invalid pet name.');
        }
        $pet = CharacterPet::where('character_id', $c->id)->whereKey($petId)->first() ?? throw new GameError('Pet not found.');
        $pet->forceFill(['name' => $name])->save();
    }
}
