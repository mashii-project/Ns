<?php

namespace App\Game\Support;

use App\Game\Amf\GameError;
use App\Game\Events\Calendar;
use App\Game\Services\AcademyService;
use App\Models\Character;
use App\Models\CharacterPet;
use App\Models\User;

/**
 * Token/gold packages of the limited offer panels (config/packages.php). A package is
 * sold only while its offer event runs; prices follow the panel (free / Ninja Emblem).
 */
final class PackageShop
{
    /** The package definition of an AMF call, or null. */
    public static function definition(string $target): ?array
    {
        return ((array) config('packages.buy'))[$target] ?? null;
    }

    public static function open(string $offer): bool
    {
        return Calendar::active('offer.' . $offer);
    }

    /** Rewards of an option for this character (options may list [male, female]). */
    public static function items(Character $c, array $option): array
    {
        $items = (array) $option['items'];

        return isset($items[0]) && is_array($items[0]) ? (array) $items[(int) $c->gender === 0 ? 0 : 1] : $items;
    }

    public static function tokenPrice(User $user, array $option): int
    {
        $tokens = $option['tokens'] ?? 0;

        return (int) (is_array($tokens) ? $tokens[$user->isPremium() ? 1 : 0] : $tokens);
    }

    /**
     * Buy an option: checks, payment, items (an upgrade replaces the jutsu it needs).
     * Returns ['cost' => tokens, 'granted' => Rewards::grant() result, 'replaced' => ids taken away].
     */
    public static function buy(Character $c, User $user, array $option, string $reason): array
    {
        $items = array_map(fn ($id) => self::forCharacter($c, (string) $id), self::items($c, $option));
        $inv = $c->inventory();
        foreach ((array) ($option['requires'] ?? []) as $need) {
            if (!$inv->hasClientId($need)) {
                throw new GameError('You need ' . self::name($need) . ' first.');
            }
        }
        if (self::owns($c, $items[0])) {
            throw new GameError('You already have this.');
        }
        $tokens = self::tokenPrice($user, $option);
        $gold = (int) ($option['gold'] ?? 0);
        $replaced = array_values(array_filter((array) ($option['replaces'] ?? []), fn ($id) => $inv->hasClientId($id)));

        $granted = GameDb::transaction(function () use ($c, $inv, $items, $tokens, $gold, $replaced, $reason) {
            Wallet::spend($c, $gold, $tokens, $reason);
            $newSkill = collect($items)->first(fn ($id) => str_starts_with($id, 'skill'));
            foreach ($replaced as $old) {
                [$cat, $num] = Inventory::parse($old);
                $inv->remove($cat, $num);
                if ($cat === 'skill') {
                    AcademyService::replaceEquipped($c, $num, $newSkill ? (int) substr($newSkill, 5) : null);
                }
            }

            return Rewards::grant($c, $items, $reason);
        });

        return ['cost' => $tokens, 'granted' => $granted, 'replaced' => $replaced];
    }

    /**
     * buy() for the panels' own AMF calls.
     * Returns ['cost' => tokens, 'update_inventory' => block for validateAmfResponse].
     */
    public static function purchase(Character $c, User $user, array $option, string $reason, bool $sendTokens = true): array
    {
        $bought = self::buy($c, $user, $option, $reason);

        $c->refresh();
        $block = ['gold' => (int) $c->gold, 'total_token' => Wallet::tokens($c->user_id)];
        if ($sendTokens) {
            $block['token'] = $block['total_token'];
        }
        if (empty($option['client_adds'])) {
            $block['add_item_id'] = $bought['granted']['add_item_id'];
            if ($bought['replaced']) {
                $block['remove_item_id'] = $bought['replaced'];
            }
            $block['showPopup'] = false;
        }

        return ['cost' => $bought['cost'], 'update_inventory' => $block];
    }

    /** A clothing set or hairstyle as this character's gender wears it; anything else as it is. */
    public static function forCharacter(Character $c, string $id): string
    {
        return str_starts_with($id, 'set') || str_starts_with($id, 'hair') ? (GameData::forGender($id, (int) $c->gender) ?? $id) : $id;
    }

    /** Owned already: gear, hair and jutsu in the inventory, a pet among the ninja's pets. */
    public static function owns(Character $c, string $id): bool
    {
        if (preg_match('/^pet(\d+)$/', $id, $m)) {
            return CharacterPet::where(['character_id' => $c->id, 'pet_id' => (int) $m[1]])->exists();
        }

        return $c->inventory()->hasClientId($id);
    }

    // --- Mysterious Merchant ------------------------------------------------------------

    /** The running merchant stock: ['type', 'items' => [['skill', 'free', 'emblem'], ...], 'end'] or null. */
    public static function merchant(): ?array
    {
        $run = Calendar::run('offer.merchant');
        if (!$run) {
            return null;
        }
        $list = array_values(array_filter(array_map(
            fn ($stock) => array_slice(array_values(array_filter((array) ($stock['items'] ?? []), fn ($i) => is_array($i)
                && GameData::skill((string) ($i['skill'] ?? '')) && (int) ($i['free'] ?? 0) > 0 && (int) ($i['emblem'] ?? 0) > 0)), 0, 4),
            (array) (($run['params']['stock'] ?? null) ?: config('packages.merchant')),
        )));
        if (!$list) {
            return null;
        }
        $items = $list[intdiv($run['start']->getTimestamp(), 86400) % count($list)];

        // Panel layouts: 1 = one jutsu, 3 = upgrade line (2 is broken in the client).
        return ['type' => count($items) === 1 ? 1 : 3, 'items' => $items, 'end' => $run['end']];
    }

    private static function name(string $id): string
    {
        return (string) (str_starts_with($id, 'skill') ? (GameData::skill($id)['name'] ?? $id) : $id);
    }
}
