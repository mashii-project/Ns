<?php

namespace App\Game\Support;

use App\Game\Events\Calendar;
use App\Models\Character;
use App\Models\User;

/**
 * Special Deals (the "offer.deals" event): token deals of game items, shown in the client's own
 * Special Deals window (patched Panel.as). A deal is
 *   {title, items: ["set24802", "hair24722", ...], free: tokens, emblem: tokens, limit: per account}
 * Automatic by default: every week a new set of deals comes from the items ported from Ninja Sage
 * (a costume with its matching hairstyle, a weapon, a back item, an accessory, a jutsu), priced by
 * kind and level. Deals typed in the admin panel replace them while set (the owner's choice).
 * Clothing and hair go to each character in its own gender's version (Rewards::grant).
 */
final class Deals
{
    public const KEY = 'offer.deals';
    public const MAX_ITEMS = 4;

    /** The running deals event: ['deals' => [...valid deals], 'start' => ..., 'end' => ...] or null. */
    public static function current(): ?array
    {
        $run = Calendar::run(self::KEY);
        if (!$run) {
            return null;
        }
        $week = intdiv(time(), self::WEEK);
        $deals = [];
        $source = (array) ($run['params']['deals'] ?? []) ?: self::weekly($week);
        foreach ($source as $i => $d) {
            $items = array_values(array_filter((array) ($d['items'] ?? []), fn ($r) => is_string($r) && Rewards::isValid($r)));
            if (!$items || (int) ($d['free'] ?? 0) <= 0 || (int) ($d['emblem'] ?? 0) <= 0) {
                continue;
            }
            $deals[(int) $i] = [
                'title' => trim((string) ($d['title'] ?? '')) ?: 'Special Deal',
                'items' => array_slice($items, 0, self::MAX_ITEMS),
                'free' => (int) $d['free'],
                'emblem' => (int) $d['emblem'],
                'limit' => max(0, (int) ($d['limit'] ?? 1)),
            ];
        }

        $weekEnd = (new \DateTimeImmutable('@' . (($week + 1) * self::WEEK)));
        $end = $run['end'] && $run['end']->getTimestamp() < $weekEnd->getTimestamp() ? $run['end'] : \Carbon\CarbonImmutable::createFromTimestamp(($week + 1) * self::WEEK);

        return $deals ? ['deals' => $deals, 'start' => $run['start'], 'end' => $end, 'week' => $week] : null;
    }

    public const WEEK = 604800;

    /** Highest item level of the automatic deals. */
    public const MAX_LEVEL = 40;

    /** Highest level any item of a deal needs (weapons, jutsu, gear). */
    public static function levelNeeded(array $items): int
    {
        $need = 1;
        foreach ($items as $r) {
            $id = Rewards::splitCount((string) $r)[0];
            $data = match (true) {
                str_starts_with($id, 'wpn') => GameData::weapon($id),
                str_starts_with($id, 'back') => GameData::backItem($id),
                str_starts_with($id, 'acsy') => GameData::accessory($id),
                str_starts_with($id, 'skill') => GameData::skill($id),
                default => null,
            };
            $need = max($need, (int) ($data['level'] ?? 1));
        }

        return $need;
    }

    /**
     * This week's automatic deals: one pick per kind from the Ninja Sage items (NsPools), a
     * different one every week. Same week, same deals, on every server process.
     */
    public static function weekly(int $week): array
    {
        $deals = [];
        // costumes: boy sets (each character gets its own gender's version) with the hair of the same name
        $sets = array_filter(NsPools::ported('body_sets_boy'), fn ($x) => (int) ($x['level'] ?? 1) <= 80);
        foreach ([1, 2] as $salt) {
            $set = NsPools::pick($sets, $week, $salt);
            if (!$set) {
                continue;
            }
            $hair = NsPools::matchingHair($set);
            $items = $hair ? [$set['id'], $hair['id']] : [$set['id']];
            $deals[] = self::priced($set['name'], $items, $hair ? 790 : 590, (int) ($set['level'] ?? 1), 3);
            unset($sets[array_search($set, $sets, true)]);
        }
        foreach ([['weapons', 390, 4], ['back_items', 350, 3], ['accessories', 290, 3], ['skills', 490, 5]] as $k => [$set, $base, $perLevel]) {
            // gear most ninjas can use now (balanced levels, GameData::balance)
            $item = NsPools::pick(array_filter(NsPools::ported($set), fn ($x) => (int) ($x['level'] ?? 1) <= self::MAX_LEVEL), $week, 3 + $k);
            if ($item) {
                $deals[] = self::priced($item['name'], [$item['id']], $base, (int) ($item['level'] ?? 1), $perLevel);
            }
        }
        // a pet ported from Ninja Sage
        $pet = NsPools::pick(NsPools::ported('pets'), $week, 9);
        if ($pet) {
            $deals[] = self::priced((string) $pet['name'], ['pet' . $pet['id']], 990, 1, 0);
        }

        return $deals;
    }

    /** Free-account price rounded to x90, Ninja Emblem 20% less (rounded to x0), once per account. */
    private static function priced(string $title, array $items, int $base, int $level, int $perLevel): array
    {
        $free = (int) (ceil(($base + $level * $perLevel) / 100) * 100 - 10);

        return ['title' => mb_substr($title, 0, 40), 'items' => $items, 'free' => $free,
            'emblem' => (int) (round($free * 0.8 / 10) * 10), 'limit' => 1];
    }

    /** Per-account purchase counter of this week's deals. */
    public static function stateKey(array $run): string
    {
        return 'deals:' . ($run['week'] ?? intdiv(time(), self::WEEK));
    }

    public static function bought(User $user, array $run): array
    {
        return (array) State::userGet($user->id, self::stateKey($run), []);
    }

    /** What the client needs to show an item: name and where its icon is. */
    public static function itemView(string $reward, Character $c): array
    {
        [$id, $count] = Rewards::splitCount($reward);
        if (str_starts_with($id, 'set') || str_starts_with($id, 'hair')) {
            $id = GameData::forGender($id, (int) $c->gender) ?? $id;
        }
        $data = match (true) {
            str_starts_with($id, 'wpn') => GameData::weapon($id),
            str_starts_with($id, 'back') => GameData::backItem($id),
            str_starts_with($id, 'acsy') => GameData::accessory($id),
            str_starts_with($id, 'set') => GameData::bodySet($id, (int) $c->gender),
            str_starts_with($id, 'hair') => GameData::hair($id),
            str_starts_with($id, 'skill') => GameData::skill($id),
            str_starts_with($id, 'item') => GameData::item($id),
            str_starts_with($id, 'pet') => GameData::pet($id),
            default => null,
        };
        $swf = (string) ($data['swfName'] ?? '');
        $icon = match (true) {
            str_starts_with($id, 'skill') => ['skills', $swf],
            str_starts_with($id, 'pet') => ['pets', $swf],
            str_starts_with($id, 'hair') => ['items', 'hair_' . $swf],
            str_starts_with($id, 'item') => ['item', $id],   // the client's item icon library
            $swf !== '' => ['items', $swf],
            default => ['', ''],
        };

        return ['id' => $id, 'count' => $count, 'name' => (string) ($data['name'] ?? $id), 'dir' => $icon[0], 'swf' => $icon[1]];
    }
}
