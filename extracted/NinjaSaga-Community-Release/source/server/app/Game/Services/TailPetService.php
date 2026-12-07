<?php

namespace App\Game\Services;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Support\GameData;
use App\Game\Support\GameDb;
use App\Game\Support\PackageShop;
use App\Game\Support\Rewards;
use App\Game\Support\Wallet;
use App\Models\CharacterPet;

/**
 * Anni5th.getTailPet / buyPet — the Tailed Beast pet shop (popup_tail_pet, paymentTailPet):
 * the nine Bijuu pets for their token price, while the "offer.tailed_beasts" event runs.
 */
class TailPetService
{
    /** Panel slot (1-9) => pet id, as paymentTailPet.tailPetArr. */
    public const SLOTS = [1 => 146, 2 => 141, 3 => 131, 4 => 86, 5 => 74, 6 => 73, 7 => 71, 8 => 68, 9 => 65];

    /** Anni5th.getTailPet(key) -> active_tail_number [slots on sale], owned_tail_number [slots owned] */
    public function getTailPet(Context $ctx): array
    {
        $c = $ctx->character();
        $owned = CharacterPet::where('character_id', $c->id)->whereIn('pet_id', self::SLOTS)->pluck('pet_id')->map(fn ($id) => (int) $id)->all();

        return [
            'status' => 1,
            'active_tail_number' => PackageShop::open('tailed_beasts') ? array_keys(self::SLOTS) : [],
            'owned_tail_number' => array_values(array_keys(array_intersect(self::SLOTS, $owned))),
        ];
    }

    /** Anni5th.buyPet(key, petId, name, lang) -> result: the new pet (the panel takes the tokens off itself). */
    public function buyPet(Context $ctx): array
    {
        $c = $ctx->character();
        $petId = $ctx->int(1, 1, 99999);
        if (!in_array($petId, self::SLOTS, true)) {
            throw new GameError('This pet is not sold here.');
        }
        if (!PackageShop::open('tailed_beasts')) {
            throw new GameError('The Tailed Beasts are not on sale right now. Watch the news!');
        }
        if (CharacterPet::where('character_id', $c->id)->where('pet_id', $petId)->exists()) {
            throw new GameError('You already own this pet.');
        }
        PetService::checkSlots($c);
        $price = (int) (GameData::pet('pet' . $petId)['token'] ?? 0);
        if ($price <= 0) {
            throw new GameError('This pet is not sold here.');
        }
        $pet = GameDb::transaction(function () use ($c, $petId, $price) {
            Wallet::spend($c, 0, $price, 'tailpet.pet' . $petId);
            $pet = Rewards::createPet($c, $petId);
            if (!CharacterPet::where('character_id', $c->id)->where('equipped', true)->exists()) {
                $pet->forceFill(['equipped' => true])->save();
            }

            return $pet;
        });

        return ['status' => 1, 'result' => PetService::clientPet($ctx, $pet)];
    }
}
