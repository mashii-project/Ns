<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;
use App\Models\Character;
use App\Models\CharacterPet;
use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Grants reward ids — the one format used by mail, events, the store and the
 * website activity feed:
 *
 *   gold5000  token100  xp2500  tp5 (talent points)  emblem30 (days)      (client format; "gold_5000" is accepted too)
 *   wpn12  back3  acsy2  set7  hair4  skill101  item55  item55_3  mgt2_5  pet12
 *
 * Returns what the client needs to update itself (validateAmfResponse
 * "update_inventory": add_item_id, gold, token, xp).
 */
final class Rewards
{
    private const CURRENCY = '/^(gold|tokens|token|xp|tp|sp|emblem)_?(\d{1,9})$/';

    /** Throws GameError on an id the game does not know (never grant blindly). */
    public static function validate(array $rewards): void
    {
        foreach ($rewards as $r) {
            if (!self::isValid((string) $r)) {
                throw new GameError("Unknown reward '$r'.");
            }
        }
    }

    public static function isValid(string $r): bool
    {
        if (preg_match(self::CURRENCY, $r)) {
            return true;
        }
        if (preg_match('/^pet(\d+)$/', $r, $m)) {
            return GameData::pet($r) !== null;
        }
        [$id] = self::splitCount($r);

        return Inventory::parse($id) !== null && self::exists($id);
    }

    /**
     * @return array{add_item_id: string[], gold: int, tokens: int, xp: int, pets: array}
     */
    public static function grant(Character $character, array $rewards, string $reason): array
    {
        self::validate($rewards);
        $out = ['add_item_id' => [], 'gold' => 0, 'tokens' => 0, 'xp' => 0, 'pets' => []];

        GameDb::transaction(function () use ($character, $rewards, $reason, &$out) {
            $inv = $character->inventory();
            foreach ($rewards as $r) {
                $r = (string) $r;
                if (preg_match(self::CURRENCY, $r, $m)) {
                    $n = (int) $m[2];
                    match ($m[1]) {
                        'gold' => $out['gold'] += $n,
                        'tokens', 'token' => $out['tokens'] += $n,
                        'xp' => $out['xp'] += $n,
                        'tp' => GameDb::table('characters')->where('id', $character->id)->increment('bloodline', $n),   // talent points
                        'sp' => GameDb::table('characters')->where('id', $character->id)->increment('senjutsu_spirit', $n),   // senjutsu SS (Toolkit "sp")
                        'emblem' => self::grantEmblem($character->user, $n),
                    };
                    if ($m[1] !== 'emblem') {
                        $out['add_item_id'][] = ($m[1] === 'tokens' ? 'token' : $m[1]) . $n; // shown in the reward popup
                    }
                    continue;
                }
                if (preg_match('/^pet(\d+)$/', $r, $m)) {
                    if (GameData::blocked('pet', (int) $m[1])) {
                        \Illuminate\Support\Facades\Log::channel('game')->warning('staff pet refused', ['char' => $character->id, 'pet' => $r, 'reason' => $reason]);
                        continue;   // staff pets are never anyone's
                    }
                    $pet = self::createPet($character, (int) $m[1]);
                    $out['pets'][] = CharacterPresenter::pet($pet);
                    $out['add_item_id'][] = $r;
                    continue;
                }
                [$id, $count] = self::splitCount($r);
                if (in_array(substr($id, 0, 3), ['set', 'hai'], true)) {
                    // clothing and hair exist once per gender: give this character's version
                    $id = GameData::forGender($id, (int) $character->gender) ?? $id;
                }
                [$category, $num] = Inventory::parse($id);
                if (GameData::blocked($category, $num)) {
                    // staff and test gear: Inventory::add refuses it too; it is not shown as received
                    \Illuminate\Support\Facades\Log::channel('game')->warning('staff item refused', ['char' => $character->id, 'item' => $id, 'reason' => $reason]);
                    continue;
                }
                if (in_array($category, ['weapon', 'back', 'accessory', 'set', 'hair', 'skill'], true) && $inv->has($category, $num)) {
                    if ($category !== 'weapon') {
                        continue; // gear, hair and skills are owned once
                    }
                }
                $inv->add($category, $num, $count);
                $out['add_item_id'][] = $count > 1 ? "{$id}_{$count}" : $id;
            }

            if ($out['gold'] > 0) {
                GameDb::table('characters')->where('id', $character->id)->increment('gold', $out['gold']);
            }
            if ($out['tokens'] > 0) {
                Wallet::addTokens((int) $character->user_id, $out['tokens'], $reason);
            }
            if ($out['xp'] > 0) {
                Leveling::addXp($character, $out['xp']);
            }
            Ledger::record($character, $reason, $out['gold'], $out['tokens'], $rewards);
        });

        $character->refresh();

        return $out;
    }

    /** update_inventory block for a reply, from a grant() result. */
    public static function updateBlock(Character $character, array $granted): array
    {
        $character->refresh();
        $tokens = Wallet::tokens($character->user_id);
        $block = [
            'add_item_id' => $granted['add_item_id'],
            'gold' => (int) $character->gold,
            'token' => $tokens,
            'total_token' => $tokens,
        ];
        if ($granted['pets']) {
            $block['add_pet_data'] = $granted['pets'];
        }
        if ($granted['xp'] > 0) {
            $block['xp'] = (int) $character->xp;
        }

        return $block;
    }

    public static function createPet(Character $character, int $petId): CharacterPet
    {
        $data = GameData::pet('pet' . $petId) ?? throw new GameError('Unknown pet.');
        if (GameData::blocked('pet', $petId)) {
            throw new GameError('This pet is not available.');
        }

        return CharacterPet::create([
            'character_id' => $character->id,
            'pet_id' => $petId,
            'name' => mb_substr((string) $data['name'], 0, 30),
            'level' => 1,
            'xp' => 0,
            'skills' => '0',   // every pet starts with its first skill (id 0)
            'equipped' => false,
        ]);
    }

    public static function grantEmblem(User $user, int $days): void
    {
        if ($days <= 0) {
            return;
        }
        $user->refresh();
        if ((int) $user->account_type === User::TYPE_EMBLEM && $user->emblem_expires_at === null) {
            return; // already permanent
        }
        $from = $user->isPremium() ? $user->emblem_expires_at : now();
        $user->forceFill([
            'account_type' => User::TYPE_EMBLEM,
            'emblem_expires_at' => $days >= 36500 ? null : $from->copy()->addDays($days),
        ])->save();
    }

    /** "item55_3" -> ["item55", 3] */
    public static function splitCount(string $r): array
    {
        if (preg_match('/^([a-z]+\d+)_(\d{1,5})$/', $r, $m)) {
            return [$m[1], max(1, (int) $m[2])];
        }

        return [$r, 1];
    }

    private static function exists(string $id): bool
    {
        [$category] = Inventory::parse($id) ?? [null];

        return match ($category) {
            'weapon' => GameData::weapon($id) !== null,
            'back' => GameData::backItem($id) !== null,
            'accessory' => GameData::accessory($id) !== null,
            'set' => GameData::bodySet($id, 0) !== null || GameData::bodySet($id, 1) !== null,
            'hair' => GameData::hair($id) !== null,
            'skill' => GameData::skill($id) !== null,
            'item', 'essence', 'material', 'currency' => GameData::item($id) !== null,
            'magatama' => true,
            default => false,
        };
    }
}
