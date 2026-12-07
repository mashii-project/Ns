<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\Ledger;
use App\Game\Support\Wallet;
use App\Models\Character;

/**
 * Style Shop: hair styles, hair colour and skin colour.
 *
 * Free accounts buy a hair style once (its token price) and can wear it any time;
 * emblem accounts wear every shop style for free while the emblem is active.
 * Changing colours costs tokens for free accounts (TokenData.TOKEN_FOR_RECUSTOMIZATION).
 */
class StyleService
{
    public const RECUSTOMIZE_TOKENS = 300;
    public const COLORS = 20;   // Data.getHairColorArr / getSkinColorArr

    /**
     * SystemData.getHairData(key, lang) -> hair_data: [{id, name, token, swfName, gender, ...}]
     * The Style Shop lists the styles it sells and the owned ones of rarity 5 (StyleShop.as). Ported
     * reward styles (gacha, events, packages) are rarity 6 in the data, so they go out as 5: a ninja
     * who won one finds it there and can wear it.
     */
    public function getHairData(Context $ctx): array
    {
        $hairs = [];
        foreach (GameData::get('hairs') as $h) {
            $rarity = (int) $h['rarity'];
            $hairs[] = [
                'id' => $h['id'], 'name' => $h['name'], 'description' => $h['description'] ?? '',
                'swfName' => $h['swfName'], 'gender' => (int) $h['gender'], 'token' => (int) $h['token'],
                'gold' => (int) $h['gold'], 'rarity' => $rarity === 6 ? 5 : $rarity, 'level' => (int) $h['level'],
                'premium' => (bool) $h['premium'], 'vendor' => (bool) $h['vendor'], 'is_new' => (int) $h['is_new'],
            ];
        }

        return ['status' => 1, 'hair_data' => $hairs];
    }

    /** CharacterManagement.getInvHair(key) -> inv_hair: [hair numbers] */
    public function getInvHair(Context $ctx): array
    {
        $c = $ctx->character();
        $this->ownCurrentHair($c);

        return ['status' => 1, 'inv_hair' => array_map('intval', array_filter(explode(',', $c->inventory()->idCsv('hair')), 'strlen'))];
    }

    /** CharacterManagement.buyHair(key, seq, hash(hairId), "hair12") — buy and wear it. */
    public function buyHair(Context $ctx): array
    {
        $c = $ctx->character();
        [$id, $num, $hair] = $this->hair($ctx, $c);
        if (empty($hair['vendor'])) {
            throw new GameError('This hair style is not sold.');
        }
        if (!empty($hair['premium']) && !$ctx->user()->isPremium()) {
            throw new GameError('This hair style needs a Ninja Emblem.');
        }
        if ($c->inventory()->has('hair', $num)) {
            throw new GameError('You already own this hair style.');
        }

        GameDb::transaction(function () use ($c, $id, $num, $hair) {
            Wallet::spend($c, (int) $hair['gold'], (int) $hair['token'], 'style.hair.' . $id);
            $c->inventory()->add('hair', $num);
            $c->forceFill(['hair' => $hair['swfName']])->save();
        });

        return ['status' => 1];
    }

    /** CharacterManagement.changeHair(key, seq, hash(hairId), "hair12") — wear an owned (or emblem) style. */
    public function changeHair(Context $ctx): array
    {
        $c = $ctx->character();
        [, $num, $hair] = $this->hair($ctx, $c);
        $owned = $c->inventory()->has('hair', $num);
        $emblem = $ctx->user()->isPremium() && !empty($hair['vendor']);
        if (!$owned && !$emblem) {
            throw new GameError('Buy this hair style first.');
        }
        $c->forceFill(['hair' => $hair['swfName']])->save();

        return ['status' => 1];
    }

    /**
     * CharacterDAO.changeAppearance(key, characterId, hair, hairColor, skinColor)
     * The hair is the style already worn (changeHair); colours are indexes into the client palettes.
     */
    public function changeAppearance(Context $ctx): array
    {
        $c = $ctx->character();
        if ($ctx->int(1) !== (int) $c->id) {
            throw new GameError('Invalid character.');
        }
        $hair = $ctx->str(2, 10, '/^\d{1,5}_[01]$/');
        $hairColor = $ctx->int(3, 0, self::COLORS - 1);
        $skinColor = $ctx->int(4, 0, self::COLORS - 1);
        if ($hair !== (string) $c->hair) {
            throw new GameError('Save the hair style first.');
        }
        if ($hairColor === (int) $c->hair_color && $skinColor === (int) $c->skin_color) {
            return ['status' => 1];
        }

        GameDb::transaction(function () use ($ctx, $c, $hairColor, $skinColor) {
            if (!$ctx->user()->isPremium()) {
                Wallet::spend($c, 0, self::RECUSTOMIZE_TOKENS, 'style.colors');
            }
            $c->forceFill(['hair_color' => $hairColor, 'skin_color' => $skinColor])->save();
            Ledger::record($c, 'style.colors');
        });

        return ['status' => 1];
    }

    // ---------------------------------------------------------------------

    /** @return array{0: string, 1: int, 2: array} */
    private function hair(Context $ctx, Character $c): array
    {
        $id = $ctx->str(3, 12, '/^hair\d{1,5}$/');
        if (!$ctx->signed($id, (string) $ctx->arg(2))) {
            throw new GameError('Invalid request.');
        }
        $hair = GameData::hair($id) ?? throw new GameError('Unknown hair style.');
        if ((int) $hair['gender'] !== (int) $c->gender) {
            throw new GameError('This hair style is for the other gender.');
        }

        return [$id, (int) substr($id, 4), $hair];
    }

    /** Older characters did not get their starting style into the inventory. */
    private function ownCurrentHair(Character $c): void
    {
        $num = self::hairNumber((string) $c->hair, (int) $c->gender);
        if ($num !== null && !$c->inventory()->has('hair', $num)) {
            $c->inventory()->add('hair', $num);
        }
    }

    /** "01_0" -> 1 (the hair data entry using that SWF). */
    public static function hairNumber(string $swf, int $gender): ?int
    {
        static $bySwf = null;
        if ($bySwf === null) {
            $bySwf = [];
            foreach (GameData::get('hairs') as $h) {
                $bySwf[$h['swfName'] . '|' . (int) $h['gender']] ??= (int) substr($h['id'], 4);
            }
        }

        return $bySwf[$swf . '|' . $gender] ?? null;
    }
}
