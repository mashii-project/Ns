<?php

namespace App\Game\Support;

use App\Game\Events\Calendar;
use App\Models\Character;

/**
 * The most xp and gold a mission can pay, with the same bonuses the client adds
 * (Mission.completeMission): double xp/gold events, weapon and back item effects,
 * gear sets and the emblem xp bonus. The server pays min(client value, this cap),
 * so the client's display stays right and a modified client gains nothing.
 */
final class MissionRewards
{
    /** Missions that never get double xp (client list). */
    private const NO_DOUBLE_XP = ['msn0', 'msn46', 'msn54', 'msn105', 'msn106', 'msn107'];

    /** @return array{xp: int, gold: int, tp: int} */
    public static function cap(Character $c, array $mission): array
    {
        $id = (string) $mission['id'];
        $xp = (int) $mission['xp'];
        $gold = (int) $mission['gold'];
        $xpBonus = 0;
        $goldBonus = 0;
        $tpMultiplier = 1;

        [$eventXp, $eventGold] = self::eventBonus($mission);
        $xpBonus += $eventXp;
        $goldBonus += $eventGold;

        $weapon = GameData::weapon('wpn' . $c->equipped_weapon);
        foreach (($weapon['effect'] ?? []) as $e) {
            match ($e['type'] ?? '') {
                'xp_bouns' => $xpBonus += (int) $e['amount'],
                'gold_bouns' => $goldBonus += (int) $e['amount'],
                default => null,
            };
        }

        $level = (int) $c->level;
        $backId = 'back' . $c->equipped_back_item;
        $back = $c->equipped_back_item ? GameData::backItem($backId) : null;
        foreach (($back['effect'] ?? []) as $e) {
            switch ($e['type'] ?? '') {
                case 'xp_bouns': $xpBonus += (int) $e['amount']; break;
                case 'gold_bouns': $goldBonus += (int) $e['amount']; break;
                case 'tp_double': $tpMultiplier = 2; break;
                case 'gold_bonus_percent': $goldBonus += intdiv($gold * (int) $e['amount'], 100); break;
                case 'xp_bonus_percent': $xpBonus += intdiv($xp * (int) $e['amount'], 100); break;
                case 'xp_double':
                    $xpBonus += match ($backId) {
                        'back459' => $level <= 10 ? $xp : 0,
                        'back460' => $level >= 11 && $level <= 20 ? $xp : 0,
                        'back461' => $level <= 20 ? $xp : 0,
                        default => $xp,
                    };
                    break;
            }
        }

        foreach (self::gearSets($c) as $setId => $pieces) {
            $set = GameData::get('gear_sets')[$setId] ?? null;
            for ($i = 0; $set && $i < $pieces - 1; $i++) {
                $e = $set['effect'][$i] ?? null;
                if (($e['type'] ?? '') === 'xp_bouns') {
                    $xpBonus += (int) $e['amount'];
                }
            }
        }

        $grade = (string) ($mission['grade'] ?? '');
        if ((int) $mission['sp'] === 0 && $grade !== 'S' && \App\Game\Services\EmblemService::xpBonusActive($c)) {
            $xpBonus += (int) floor($xp * 0.30); // new emblem bonus: the client rolls 15-30%
        }

        return [
            'xp' => $xp + $xpBonus,
            'gold' => $gold + $goldBonus,
            'tp' => (int) $mission['tp'] * $tpMultiplier,
        ];
    }

    /**
     * What a won mission pays for the client's claim: at most cap(). The client adds the running
     * XP events itself since Panel.gjDoubleXp (the mission result shows them); a claim without
     * them (a client older than that, or an event that began after the client read extraData)
     * stays at or below cap - event bonus, and the server adds the bonus then. A claim with them
     * is always above that line (the bonus is the whole mission XP, every other bonus is the same
     * on both sides), so it is never paid twice.
     * @return array{xp: int, gold: int}
     */
    public static function paid(Character $c, array $mission, int $xpClaim, int $goldClaim): array
    {
        $cap = self::cap($c, $mission);
        [$eventXp, $eventGold] = self::eventBonus($mission);
        if ($eventXp > 0 && $xpClaim > 0 && $xpClaim <= $cap['xp'] - $eventXp) {
            $xpClaim += min($eventXp, $xpClaim);
        }
        if ($eventGold > 0 && $goldClaim > 0 && $goldClaim <= $cap['gold'] - $eventGold) {
            $goldClaim += min($eventGold, $goldClaim);
        }
        if ($xpClaim > $cap['xp'] || $goldClaim > $cap['gold']) {
            \Illuminate\Support\Facades\Log::channel('game')->notice('mission reward above cap', ['char' => $c->id, 'mission' => $mission['id'],
                'xp' => [$xpClaim, $cap['xp']], 'gold' => [$goldClaim, $cap['gold']]]);
        }

        return ['xp' => min($xpClaim, $cap['xp']), 'gold' => min($goldClaim, $cap['gold'])];
    }

    /**
     * XP and gold the running double XP / gold events add to a mission (see paid()).
     * @return array{0: int, 1: int}
     */
    public static function eventBonus(array $mission): array
    {
        $id = (string) $mission['id'];
        $xp = (int) $mission['xp'];
        $gold = (int) $mission['gold'];
        $xpBonus = 0;
        $goldBonus = 0;
        if (Calendar::active('double_xp') && !in_array($id, self::NO_DOUBLE_XP, true)) {
            $xpBonus += $xp;
        }
        if (Calendar::active('double_xp_gold')) {
            $xpBonus += $xp;
            $goldBonus += $gold;
        }
        if (in_array((string) ($mission['grade'] ?? ''), ['A', 'B', 'C'], true) && Calendar::active('double_xp_grade_abc')) {
            $xpBonus += $xp;
        }

        return [$xpBonus, $goldBonus];
    }

    /** XP events that double the XP of every battle, not only of missions. */
    private const BATTLE_XP_EVENTS = ['double_xp', 'double_xp_gold'];

    /**
     * XP of a battle outside the mission screen (season events, Hunting House, Eudemon Garden,
     * Monster Hunter, Dragon Hunt, S missions, sage missions, PvE) with the running XP events: the
     * weekend Double XP doubles it. These battles show the XP the server sends.
     */
    public static function battleXp(int $xp): int
    {
        $times = 1;
        foreach (self::BATTLE_XP_EVENTS as $key) {
            if (Calendar::active($key)) {
                $times++;
            }
        }

        return $xp * $times;
    }

    /**
     * extraData for the mission screen, which adds the XP events itself (Mission.completeMission;
     * Panel.gjDoubleXp sets FEATURE_DOUBLE_XP and doublexpTime from gj_xp before it counts):
     * gj_xp.<key> = [seconds until the event runs (0 while it runs), seconds until it ends], from
     * the moment the client reads extraData, for a run now or one starting within two days;
     * double_exp = 3.3's own list for the grade A/B/C event (Main.isDoubleXP).
     */
    public static function clientWindows(): array
    {
        $out = ['gj_xp' => []];
        foreach (['double_xp', 'double_xp_gold', 'double_xp_grade_abc'] as $key) {
            [$start, $end] = self::window($key);
            if ($end <= 0) {
                continue;
            }
            if ($key === 'double_xp_grade_abc') {
                $out['double_exp'] = [['start' => $start, 'end' => $end]];
            } else {
                $out['gj_xp'][$key] = [$start, $end];
            }
        }

        return $out;
    }

    /** @return array{0: int, 1: int} seconds until a run of $key starts (0 while it runs) and until it ends; [0, 0] without one */
    private static function window(string $key): array
    {
        $now = Calendar::now();
        $run = Calendar::run($key);
        if ($run === null && ($next = Calendar::next($key)) !== null && $next['start']->lt($now->addDays(2))) {
            $run = Calendar::run($key, $next['start']) ?? $next;
        }
        if ($run === null) {
            return [0, 0];
        }
        $start = max(0, $run['start']->getTimestamp() - $now->getTimestamp());
        $end = $run['end'] === null ? 30 * 86400 : $run['end']->getTimestamp() - $now->getTimestamp();

        return [$start, max(0, $end)];
    }

    /** gearset id => number of equipped pieces (Character.getGearset). */
    public static function gearSets(Character $c): array
    {
        $pieces = [
            GameData::weapon('wpn' . $c->equipped_weapon),
            $c->equipped_back_item ? GameData::backItem('back' . $c->equipped_back_item) : null,
            $c->equipped_accessory ? GameData::accessory('acsy' . $c->equipped_accessory) : null,
            GameData::bodySet('set' . $c->equipped_body_set, (int) $c->gender),
            self::hairData($c),
        ];
        $sets = [];
        foreach ($pieces as $p) {
            if (!empty($p['relate_set'])) {
                $key = 'gearset' . $p['relate_set'];
                $sets[$key] = ($sets[$key] ?? 0) + 1;
            }
        }

        return $sets;
    }

    private static function hairData(Character $c): ?array
    {
        foreach (GameData::get('hairs') as $h) {
            if (($h['swfName'] ?? null) === $c->hair) {
                return $h;
            }
        }

        return null;
    }
}
