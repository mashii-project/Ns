<?php

namespace App\Game\Ui\Panels;

use App\Game\Amf\GameError;
use App\Game\Services\InviteService;
use App\Game\Support\CharacterPresenter;
use App\Game\Support\GameDb;
use App\Game\Support\Leveling;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Game\Ui\Panel;
use App\Models\CharacterPet;

/**
 * Pet Villa (Ninja Sage's PetVilla on Ninja Sage's own rules, client gj/ns/PetVilla.swf): four
 * training rooms, two open and two bought with 400 tokens or 300 Friendship Kunai (all open while an
 * emblem runs). Training a pet one level costs level x 2,000 gold and takes level x 24 minutes;
 * skipping costs a token per minute left; a cancel gives no gold back. A pet trains up to its
 * owner's level and comes out at the start of its next level (3.3 keeps a pet's total XP).
 * Opened from the Pet Centre's Pet Villa and the pet screen's Pet Villa button (Panel.show "pet_hotel").
 */
class PetVilla extends Panel
{
    public const ROOMS = 4;

    public const OPEN = 2;

    public const UNLOCK_TOKENS = 400;

    public const UNLOCK_KUNAI = 300;

    public static function seconds(int $level): int
    {
        return max(1, $level) * 1440;
    }

    public static function gold(int $level): int
    {
        return max(1, $level) * 2000;
    }

    public static function skipPrice(int $secondsLeft): int
    {
        return max(1, (int) ceil($secondsLeft / 60));
    }

    public function title(): string
    {
        return 'Pet Villa';
    }

    public function view(string $tab): array
    {
        $premium = $this->user->isPremium();
        $now = now()->getTimestamp();
        $slots = [];
        foreach ($this->rooms() as $i => $room) {
            if ($room->pet_id) {
                $left = max(0, strtotime((string) $room->ends_at) - $now);
                $slots[] = ['status' => $left > 0 ? 2 : 3, 'pet_id' => (int) $room->pet_id, 'skip_price' => $left > 0 ? self::skipPrice($left) : 0, 'completed_at' => $left];
            } else {
                $slots[] = ['status' => $this->open($i, $room, $premium) ? 1 : 0, 'pet_id' => 0, 'skip_price' => 0, 'completed_at' => 0];
            }
        }
        $pets = [];
        foreach (CharacterPet::where('character_id', $this->c->id)->orderByDesc('level')->orderBy('id')->get() as $pet) {
            $level = (int) $pet->level;
            $from = Leveling::xpForLevel($level, 0.2);
            $data = CharacterPresenter::pet($pet);
            $pets[] = [
                'pet_id' => (int) $pet->id,
                'pet_name' => (string) $pet->name,
                'pet_level' => $level,
                'pet_xp' => max(0, (int) $pet->xp - $from),
                'pet_xp_next' => max(1, Leveling::xpForLevel($level + 1, 0.2) - $from),
                'swf' => $data['swfName'],
                'cls' => $data['clsName'],
                'train_time_text' => self::duration(self::seconds($level)),
                'train_gold' => self::gold($level),
            ];
        }

        return ['ns' => [
            'slots' => $slots,
            'pets' => $pets,
            'level' => (int) $this->c->level,
            'gold' => (int) $this->c->gold,
            'tokens' => Wallet::tokens((int) $this->user->id),
            'kunai' => (int) State::userGet((int) $this->user->id, InviteService::KUNAI, 0),
            'premium' => $premium,
            'unlock_tokens' => self::UNLOCK_TOKENS,
            'unlock_kunai' => self::UNLOCK_KUNAI,
        ]];
    }

    public function act(string $action, string $arg): array
    {
        return match ($action) {
            'train' => $this->train((int) $arg),
            'skip' => $this->skip((int) $arg),
            'cancel' => $this->cancel((int) $arg),
            'checkout' => $this->checkout((int) $arg),
            'unlock' => $this->unlock($arg),
            default => throw new GameError('Invalid request.'),
        };
    }

    private function train(int $petId): array
    {
        $pet = $this->pet($petId);
        if ((int) $pet->level >= (int) $this->c->level) {
            throw new GameError('Your pet has reached your level. Level up to train it further.');
        }
        if (GameDb::table('gj_pet_villa')->where('character_id', $this->c->id)->where('pet_id', $pet->id)->exists()) {
            throw new GameError('This pet is already in a training room.');
        }
        $premium = $this->user->isPremium();
        $slot = null;
        foreach ($this->rooms(true) as $i => $room) {
            if (!$room->pet_id && $this->open($i, $room, $premium)) {
                $slot = $i;
                break;
            }
        }
        if ($slot === null) {
            throw new GameError('No training room is free. Unlock a room or wait for a training to finish.');
        }
        $gold = self::gold((int) $pet->level);
        Wallet::spend($this->c, $gold, 0, 'pet_villa.train');
        GameDb::table('gj_pet_villa')->where(['character_id' => $this->c->id, 'slot' => $slot])->update([
            'pet_id' => $pet->id, 'ends_at' => now()->addSeconds(self::seconds((int) $pet->level)), 'gold_spent' => $gold, 'updated_at' => now(),
        ]);

        return ['spent' => true, 'message' => 'Training started!'];
    }

    private function skip(int $petId): array
    {
        $room = $this->room($petId);
        $left = max(0, strtotime((string) $room->ends_at) - now()->getTimestamp());
        if ($left <= 0) {
            throw new GameError('This training is already finished.');
        }
        Wallet::spend($this->c, 0, self::skipPrice($left), 'pet_villa.skip');
        GameDb::table('gj_pet_villa')->where(['character_id' => $this->c->id, 'slot' => $room->slot])->update(['ends_at' => now(), 'updated_at' => now()]);

        return ['spent' => true, 'message' => 'Training finished! Your pet is ready for checkout.'];
    }

    private function cancel(int $petId): array
    {
        $room = $this->room($petId);
        if (strtotime((string) $room->ends_at) <= now()->getTimestamp()) {
            throw new GameError('This training is finished: check your pet out.');
        }
        $this->free((int) $room->slot);

        return ['message' => 'Training cancelled.'];
    }

    private function checkout(int $petId): array
    {
        $room = $this->room($petId);
        if (strtotime((string) $room->ends_at) > now()->getTimestamp()) {
            throw new GameError('This training is not finished yet.');
        }
        $pet = $this->pet($petId);
        $level = min((int) $this->c->level, (int) $pet->level + 1);
        $pet->forceFill(['level' => $level, 'xp' => max((int) $pet->xp, Leveling::xpForLevel($level, 0.2))])->save();
        $this->free((int) $room->slot);

        return ['message' => 'Training completed', 'client' => ['pet_id' => (int) $pet->id, 'pet_level' => $level, 'pet_xp' => (int) $pet->xp, 'max' => $level >= (int) $this->c->level]];
    }

    private function unlock(string $method): array
    {
        $premium = $this->user->isPremium();
        $slot = null;
        foreach ($this->rooms(true) as $i => $room) {
            if (!$this->open($i, $room, $premium)) {
                $slot = $i;
                break;
            }
        }
        if ($slot === null) {
            throw new GameError('All training rooms are already open.');
        }
        if ($method === 'tokens') {
            Wallet::spend($this->c, 0, self::UNLOCK_TOKENS, 'pet_villa.unlock');
        } elseif ($method === 'kunai') {
            $this->spendKunai(self::UNLOCK_KUNAI);
        } else {
            throw new GameError('Invalid request.');
        }
        GameDb::table('gj_pet_villa')->where(['character_id' => $this->c->id, 'slot' => $slot])->update(['unlocked' => true, 'updated_at' => now()]);

        return ['spent' => true, 'message' => 'Room unlocked!'];
    }

    /** @return array<int, object> the character's rooms by slot (made the first time) */
    private function rooms(bool $lock = false): array
    {
        $rows = GameDb::table('gj_pet_villa')->where('character_id', $this->c->id)->when($lock, fn ($q) => $q->lockForUpdate())->get()->keyBy('slot');
        if ($rows->count() < self::ROOMS) {
            for ($i = 0; $i < self::ROOMS; $i++) {
                if (!$rows->has($i)) {
                    GameDb::table('gj_pet_villa')->insertOrIgnore(['character_id' => $this->c->id, 'slot' => $i, 'created_at' => now(), 'updated_at' => now()]);
                }
            }
            $rows = GameDb::table('gj_pet_villa')->where('character_id', $this->c->id)->when($lock, fn ($q) => $q->lockForUpdate())->get()->keyBy('slot');
        }
        $out = [];
        for ($i = 0; $i < self::ROOMS; $i++) {
            $out[$i] = $rows[$i];
        }

        return $out;
    }

    private function open(int $slot, object $room, bool $premium): bool
    {
        return $slot < self::OPEN || (bool) $room->unlocked || $premium;
    }

    private function pet(int $petId): CharacterPet
    {
        return CharacterPet::where('character_id', $this->c->id)->whereKey($petId)->first() ?? throw new GameError('Pet not found.');
    }

    private function room(int $petId): object
    {
        return GameDb::table('gj_pet_villa')->where('character_id', $this->c->id)->where('pet_id', $petId)->lockForUpdate()->first()
            ?? throw new GameError('This pet is not in a training room.');
    }

    private function free(int $slot): void
    {
        GameDb::table('gj_pet_villa')->where(['character_id' => $this->c->id, 'slot' => $slot])
            ->update(['pet_id' => null, 'ends_at' => null, 'gold_spent' => 0, 'updated_at' => now()]);
    }

    /** Friendship Kunai are an account count (InviteService); taken under a row lock. */
    private function spendKunai(int $amount): void
    {
        $row = GameDb::table('user_states')->where(['user_id' => $this->user->id, 'key' => InviteService::KUNAI])->lockForUpdate()->first();
        $have = $row ? (int) json_decode((string) $row->value, true) : 0;
        if ($have < $amount) {
            throw new GameError("Not enough Friendship Kunai. Unlocking needs $amount.");
        }
        State::userPut((int) $this->user->id, InviteService::KUNAI, $have - $amount);
    }

    /** 3600 -> "1h 0m", 1440 -> "24m" */
    private static function duration(int $seconds): string
    {
        $h = intdiv($seconds, 3600);
        $m = intdiv($seconds % 3600, 60);

        return $h > 0 ? "{$h}h {$m}m" : "{$m}m";
    }
}
