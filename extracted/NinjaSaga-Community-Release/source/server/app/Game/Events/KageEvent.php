<?php

namespace App\Game\Events;

use App\Game\Amf\GameError;
use App\Game\Support\Inventory;
use App\Game\Support\State;
use App\Models\Character;
use App\Models\User;

/**
 * The Nine Kage event (kage_menu, kage_battle, kageskill_package; Anni9th.*): a character
 * follows one of the five Kage, claims its 14 missions with Kage Essences won in battle,
 * then may learn the Kage's advanced kinjutsu and follow the next Kage.
 * Settings: config events.play.kage9th. Progress is kept per character for good.
 */
final class KageEvent
{
    public const EVENT = 'kage9th';
    private const STATE = 'kage9th.progress';   // {kage: prefix|null, claimed: {prefix: [index...]}, learned: [prefix...]}

    public static function cfg(): array
    {
        return EventSeeder::play(self::EVENT);
    }

    /** prefix => settings ("e1", "l1", "f1", "wa1", "wi1"). */
    public static function kages(): array
    {
        return (array) (self::cfg()['kages'] ?? []);
    }

    public static function byTicket(int $ticket): string
    {
        foreach (self::kages() as $prefix => $k) {
            if ((int) $k['ticket'] === $ticket) {
                return (string) $prefix;
            }
        }
        throw new GameError('Unknown Kage.');
    }

    public static function state(Character $c): array
    {
        $s = (array) State::get($c->id, self::STATE, []);

        return [
            'kage' => isset($s['kage']) && isset(self::kages()[$s['kage']]) ? (string) $s['kage'] : null,
            'claimed' => array_map(fn ($l) => array_values(array_map('intval', (array) $l)), (array) ($s['claimed'] ?? [])),
            'learned' => array_values(array_filter((array) ($s['learned'] ?? []), fn ($p) => isset(self::kages()[$p]))),
        ];
    }

    public static function save(Character $c, array $s): void
    {
        State::put($c->id, self::STATE, $s);
    }

    public static function completed(array $s): bool
    {
        return $s['kage'] !== null && count($s['claimed'][$s['kage']] ?? []) >= count(self::cfg()['tree']);
    }

    /** "f1" -> "f": mission ids are the prefix letters + 1..14. */
    public static function stem(string $prefix): string
    {
        return (string) preg_replace('/\d+$/', '', $prefix);
    }

    /** Essences of mission $i: ['item1126' => 10, ...]. */
    public static function needs(string $prefix, int $i): array
    {
        $kages = self::kages();
        $others = array_values(array_map(fn ($k) => $k['essence'], array_diff_key($kages, [$prefix => 1])));
        $out = [];
        foreach ((array) self::cfg()['tree'][$i][0] as $slot => $n) {
            $item = $slot === 'own' ? $kages[$prefix]['essence'] : ($others[(int) substr($slot, 1) - 1] ?? null);
            if ($item) {
                $out[$item] = ($out[$item] ?? 0) + (int) $n;
            }
        }

        return $out;
    }

    /** The reward of mission $i for this character ("gold100000", "skill888", "set2572"...). */
    public static function reward(Character $c, string $prefix, int $i): string
    {
        $k = self::kages()[$prefix];
        $r = (string) self::cfg()['tree'][$i][1];

        return match ($r) {
            'skillA' => (string) $k['skills'][0],
            'skillB' => (string) $k['skills'][1],
            'weapon' => (string) $k['weapon'],
            'set' => (string) $k['set'][(int) $c->gender === 0 ? 0 : 1],
            default => $r,
        };
    }

    /** What kageMissionStatus and the other calls answer. */
    public static function status(Character $c, ?array $s = null): array
    {
        $s ??= self::state($c);
        $missions = [];
        if ($s['kage'] !== null) {
            $claimed = $s['claimed'][$s['kage']] ?? [];
            foreach (self::cfg()['tree'] as $i => [$need, , $after]) {
                $open = !array_diff((array) $after, $claimed);
                $target = [];
                foreach (self::needs($s['kage'], $i) as $item => $n) {
                    $target['item_' . substr($item, 4)] = $n;
                }
                $missions[] = [
                    'mission_id' => self::stem($s['kage']) . ($i + 1),
                    'claim_status' => in_array($i, $claimed, true) ? 2 : ($open ? 1 : 0),
                    'target' => $target,
                    'reward' => [self::clientId(self::reward($c, $s['kage'], $i))],
                ];
            }
        }

        return ['kage' => $s['kage'], 'mission' => $missions, 'learned_kaga' => $s['learned'], 'completed' => self::completed($s)];
    }

    /** EventBattles "drops": essences of the followed Kage (any Kage when none) and one of another. */
    public static function battleDrops(Character $c, User $user, array $cfg): array
    {
        $kages = self::kages();
        $s = self::state($c);
        $own = $s['kage'] ?? array_rand($kages);
        $others = array_values(array_diff_key($kages, [$own => 1]));
        $items = [$kages[$own]['essence'] . '_' . (int) ($cfg['drop_own'][$user->isPremium() ? 1 : 0] ?? 3)];
        for ($i = 0; $i < (int) ($cfg['drop_other'] ?? 1); $i++) {
            $items[] = $others[array_rand($others)]['essence'] . '_1';
        }

        return $items;
    }

    /** Take essences: ['item1126' => 10] -> remove_item_id entries for the client. */
    public static function take(Character $c, array $essences): array
    {
        $inv = $c->inventory();
        $removed = [];
        foreach ($essences as $item => $n) {
            if ($n <= 0) {
                continue;
            }
            [$cat, $num] = Inventory::parse($item);
            if (!$inv->has($cat, $num, $n)) {
                throw new GameError('You do not have enough Kage Essences.');
            }
            $inv->remove($cat, $num, $n);
            $removed[] = $item . '_' . $n;
        }

        return $removed;
    }

    /** Each of the five essences, $n times. */
    public static function allEssences(int $n): array
    {
        return array_fill_keys(array_column(self::kages(), 'essence'), $n);
    }

    /** "gold100000" -> "gold_100000", "item500_3" -> "item_500_3" (the panel's reward format). */
    private static function clientId(string $r): string
    {
        return (string) preg_replace('/^([a-z]+)(\d+)/', '$1_$2', $r);
    }
}
