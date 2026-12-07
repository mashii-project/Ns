<?php

namespace App\Game\Support;

use App\Game\Amf\Context;
use App\Game\Services\ExamService;
use App\Models\Character;
use App\Support\AntiCheat;
use Illuminate\Support\Facades\Log;

/**
 * The server's check of a won PvE battle. 3.3 fights PvE in the client, but the client signs a flow
 * log of the fight and sends it with the result (Battle.battleFlowLog: per round the gear it fought
 * with, every action of the player's own ninja with its damage, the round count and the enemies;
 * friends and pets are not in it). The server checks that log against what it knows for itself:
 *
 *  - the log is there and signed with the session (a log removed, made up or changed on the way fails);
 *  - the gear, weapon and jutsu in the log are ones the ninja has, or had (see had());
 *  - no staff or test gear;
 *  - the fight took at least a moment per round;
 *  - hits above what the jutsu or weapon deals with the ninja's own attribute points (with generous
 *    room for critical hits, buffs and talents) are noted for staff.
 *
 * Every check is written to battle_audits (the record staff and CheatAudit read). In enforce mode
 * (config genjutsu.anticheat.battle_audit) a battle with an ENFORCED problem pays nothing and the
 * problem weighs toward an automatic ban. Only what a normal client can never send is enforced: the
 * client's own numbers can be legitimately huge (instant kill weapons, seal scrolls and jutsu that
 * take a share of the enemy's HP log the enemy's whole HP, and the server does not know enemy HP),
 * and a client whose equipment save failed fights with gear the server did not save.
 */
final class BattleAudit
{
    /** Room above the formula's damage for critical hits, buffs, talents and passive effects. */
    public const ROOM = 5.0;

    /** Flat room above that (small hits, rounding). */
    public const FLAT = 150;

    /** A hit above ROOM times this: the strongest note for staff (a flag in the admin panel). */
    public const ABSURD = 3.0;

    /** Seconds a round takes at the least (animations), and a battle in all. */
    public const ROUND_SECONDS = 1.2;

    /** The longest log read (bytes) and the rounds read of it. */
    private const MAX_LOG = 250000;

    private const MAX_ROUNDS = 60;

    /** Answers of had() and cap() during one check (a new check reads the bag again). */
    private static array $hadMemo = [];

    private static array $capMemo = [];

    /**
     * Problems that make the battle pay nothing in enforce mode, with their weight toward an
     * automatic ban (AntiCheat::evaluate). Everything else found is a note for staff and pays.
     */
    public const ENFORCED = [
        'log_signature' => 4,        // the signed log was made up or changed on the way
        'gear_mismatch' => 4,        // fought with gear the ninja never had
        'weapon_mismatch' => 4,      // attacked with a weapon the ninja never had
        'unowned_skill' => 4,        // used a jutsu the ninja never had
        'staff_gear' => 4,           // staff or test gear the ninja does not even have
        'staff_gear_owned' => 0,     // staff gear in the bag (given by staff): no pay, no weight
        'too_fast_for_rounds' => 1,  // more rounds than the time allows
        // every client sends the log with these calls (the exam panels' own old Battle and Character
        // copies never run: code_library's classes win); no weight, in case a path was missed
        'no_log' => 0,
        'bad_log' => 0,              // a log that is not one
    ];

    /** Effect types whose damage takes a share of the enemy's HP (BattleProcessor): no limit applies. */
    private const HP_EFFECT = '/kill|hp|seal|cut_half|present|percent|^skill_\d+/';

    /**
     * Check the flow log given in args $at..$at+3 (logVer, startBattleId, log JSON, logHash).
     * Returns true when the battle may pay.
     */
    public static function check(Context $ctx, Character $c, string $kind, string $ref, int $at): bool
    {
        $ok = self::audit($ctx, $c, $kind, $ref, $at);
        if ($ok) {
            \App\Game\Pass\SeasonPass::battleWon($c, $kind, $ref);   // every won battle that pays counts for the Seasonal Pass
        }

        return $ok;
    }

    private static function audit(Context $ctx, Character $c, string $kind, string $ref, int $at): bool
    {
        $mode = (string) config('genjutsu.anticheat.battle_audit', 'observe');
        if ($mode === 'off') {
            return true;
        }
        self::$hadMemo = self::$capMemo = [];
        $ver = (string) $ctx->arg($at, '');
        $battleId = (string) $ctx->arg($at + 1, '');
        $json = $ctx->arg($at + 2);
        $hash = (string) $ctx->arg($at + 3, '');
        $json = is_string($json) ? $json : '';

        $problems = [];
        $stats = ['rounds' => 0, 'hits' => 0, 'max_hit' => 0, 'max_action' => null, 'max_ratio' => 0, 'gear' => null];
        $log = $json !== '' && strlen($json) <= self::MAX_LOG ? json_decode($json, true) : null;

        if ($json === '') {
            $problems[] = ['no_log'];
        } elseif (!is_array($log) || !isset($log['battles']) || !is_array($log['battles'])) {
            $problems[] = ['bad_log'];
        } else {
            if ($ctx->sessionKey() !== '' && !hash_equals(ClientHash::make($ctx->sessionKey(), $ver . $battleId . $json), $hash)) {
                $problems[] = ['log_signature'];
            }
            self::read($c, $log, $problems, $stats, $kind, $ref);
        }

        $seconds = BattleGuard::$lastElapsed;
        if ($stats['rounds'] > 0 && $seconds > 0 && $seconds < $stats['rounds'] * self::ROUND_SECONDS) {
            $problems[] = ['too_fast_for_rounds', round($seconds, 1), $stats['rounds']];
        }

        $enforced = array_values(array_filter($problems, fn ($p) => isset(self::ENFORCED[$p[0]])));
        $fails = $enforced !== [];
        // the reason shown: what failed the battle, else the first note
        $reason = $enforced[0][0] ?? ($problems[0][0] ?? null);
        try {
            GameDb::table('battle_audits')->insert([
                'user_id' => $c->user_id, 'character_id' => $c->id, 'kind' => mb_substr($kind, 0, 16), 'ref' => mb_substr($ref, 0, 60),
                'level' => (int) $c->level, 'ok' => !$fails, 'reason' => $reason,
                'problems' => $problems ? json_encode(array_slice($problems, 0, 20)) : null,
                'rounds' => min(65535, $stats['rounds']), 'hits' => min(65535, $stats['hits']), 'max_hit' => min(4294967295, $stats['max_hit']),
                'max_action' => $stats['max_action'] !== null ? mb_substr((string) $stats['max_action'], 0, 30) : null,
                'max_ratio' => min(65535, $stats['max_ratio']), 'seconds' => round(min($seconds, 999999), 2),
                'gear' => $stats['gear'] !== null ? mb_substr((string) $stats['gear'], 0, 80) : null, 'created_at' => now(),
            ]);
        } catch (\Throwable $e) {
            Log::channel('game')->error('battle audit not saved', ['error' => $e->getMessage()]);
        }

        if (!$fails) {
            // a hit far above the limit that no effect explains: a flag for staff, never a weight
            if ($stats['max_ratio'] >= (int) (self::ABSURD * 100)) {
                AntiCheat::signal((int) $c->user_id, (int) $c->id, 'battle_damage_too_high', 0,
                    ['kind' => $kind, 'ref' => $ref, 'hit' => $stats['max_hit'], 'action' => $stats['max_action'], 'ratio' => $stats['max_ratio']]);
            }

            return true;
        }
        $weight = max(array_map(fn ($p) => self::ENFORCED[$p[0]], $enforced));
        // observe mode (while a new client's log format is checked): flags for staff only, no weight
        AntiCheat::signal((int) $c->user_id, (int) $c->id, 'battle_' . $reason, $mode === 'enforce' ? $weight : 0,
            ['kind' => $kind, 'ref' => $ref, 'problems' => array_slice($problems, 0, 5)]);

        return $mode !== 'enforce';
    }

    /** Walk the rounds: gear, jutsu, weapon and every hit. */
    private static function read(Character $c, array $log, array &$problems, array &$stats, string $kind = '', string $ref = ''): void
    {
        $inv = $c->inventory();
        $equipped = array_map('intval', array_filter(explode(',', (string) $c->equipped_skills), 'strlen'));
        $class = ExamService::classSkill($c);
        // the Special Jounin exam stages lend the class jutsu for the fight (Mission.as: the stage's
        // own class skill list), before the ninja has picked a class
        $lent = $kind === 'mission' && ExamService::lendsClassSkills($ref) ? ExamService::CLASS_SKILLS : [];
        $party = self::partyGear($c);
        $gearSeen = false;
        foreach (array_slice($log['battles'], 0, self::MAX_ROUNDS) as $round) {
            if (!is_array($round)) {
                continue;
            }
            $stats['rounds'] += max(1, (int) ($round['step'] ?? 1));
            $gear = (string) ($round['start_log'] ?? '');
            if ($gear !== '' && !$gearSeen) {
                $stats['gear'] = $gear;
                $gearSeen = true;
                foreach (self::gearDiff($c, $gear) as [$category, $id]) {
                    $problems[] = [self::had($c, $category, $id) ? 'gear_desync' : 'gear_mismatch', $gear];
                }
            }
            foreach (array_slice((array) ($round['step_log'] ?? []), 0, 100) as $step) {
                if (!is_array($step)) {
                    continue;
                }
                $action = (string) ($step['action'] ?? '');
                // a hit that landed is logged as the enemy's HP change (negative), a dodged one as the
                // damage it would have dealt
                $dmg = abs((int) ($step['dmg'] ?? 0));
                $stats['hits']++;
                if (preg_match('/^skill(\d+)$/', $action, $m)) {
                    $id = (int) $m[1];
                    $isSenjutsu = $id >= 3000 && $id < 4000;
                    if (!$isSenjutsu && !$inv->has('skill', $id) && !in_array($id, $equipped, true) && $id !== $class
                        && !in_array($id, $lent, true)) {
                        $problems[] = [match (true) {
                            self::had($c, 'skill', $id) => 'skill_desync',
                            in_array($id, $party['skill'], true) => 'party_action',
                            default => 'unowned_skill',
                        }, $action];
                    }
                } elseif (preg_match('/^wpn(\d+)$/', $action, $m) && (int) $m[1] !== (int) $c->equipped_weapon) {
                    $problems[] = [match (true) {
                        self::had($c, 'weapon', (int) $m[1]) => 'weapon_desync',
                        in_array((int) $m[1], $party['weapon'], true) => 'party_action',
                        default => 'weapon_mismatch',
                    }, $action];
                }
                // staff and test gear (an instant kill of every enemy, GM weapons): no ninja has it
                if (preg_match('/^(skill|wpn)(\d+)$/', $action, $m)) {
                    $category = $m[1] === 'wpn' ? 'weapon' : 'skill';
                    if (GameData::blocked($category, (int) $m[2])) {
                        $problems[] = [$inv->has($category, (int) $m[2]) ? 'staff_gear_owned' : 'staff_gear', $action];
                    }
                }
                if ($dmg <= 0) {
                    continue;
                }
                if ($dmg > $stats['max_hit']) {
                    $stats['max_hit'] = $dmg;
                    $stats['max_action'] = $action;
                }
                $cap = self::cap($c, $action);
                if ($cap === null) {
                    continue;
                }
                $ratio = (int) floor($dmg * 100 / max(1, $cap));
                $stats['max_ratio'] = max($stats['max_ratio'], $ratio);
                if ($dmg > $cap) {
                    $problems[] = ['damage_too_high', $action, $dmg, $cap];
                }
            }
        }
    }

    /**
     * The weapons and jutsu of the friends recruited into the party today (RecruitService::payToRecruit).
     * 3.3 can log a recruited friend's action as the player's own (a hit the friend made with its
     * weapon): a note for staff, never a failed battle.
     *
     * @return array{weapon: int[], skill: int[]}
     */
    private static function partyGear(Character $c): array
    {
        $out = ['weapon' => [], 'skill' => []];
        $recruited = (array) State::get($c->id, 'recruit.today', []);
        $ids = array_slice(array_map('intval', (array) ($recruited['ids'] ?? [])), 0, 20);
        if ($ids === [] || ($recruited['date'] ?? null) !== now(config('genjutsu.game_timezone'))->toDateString()) {
            return $out;
        }
        foreach (Character::whereKey($ids)->get(['id', 'equipped_weapon', 'equipped_skills']) as $friend) {
            $out['weapon'][] = (int) $friend->equipped_weapon;
            foreach (array_filter(explode(',', (string) $friend->equipped_skills), 'strlen') as $id) {
                $out['skill'][] = (int) $id;
            }
        }

        return $out;
    }

    /**
     * start_log "wpn12,back3,acsy7" (any part may be empty or 0) against the server's equipment:
     * the [category, id] parts the client shows that the server does not have on.
     */
    private static function gearDiff(Character $c, string $gear): array
    {
        $parts = array_map('trim', explode(',', $gear));
        $num = fn (?string $s) => (int) preg_replace('/\D/', '', (string) $s);
        $out = [];
        foreach ([['weapon', $parts[0] ?? '', (int) $c->equipped_weapon], ['back', $parts[1] ?? '', (int) $c->equipped_back_item],
            ['accessory', $parts[2] ?? '', (int) $c->equipped_accessory]] as [$category, $client, $server]) {
            if ($num($client) !== $server) {
                $out[] = [$category, $num($client)];
            }
        }

        return $out;
    }

    /**
     * Whether the ninja has or had this gear or jutsu: in the bag (rentals that ran out too), or
     * given, bought or made by a ledger line. A client a step behind the server shows these (an
     * equipment save that failed, a jutsu upgraded or reset): never a cheat.
     */
    public static function had(Character $c, string $category, int $id): bool
    {
        $memo = &self::$hadMemo;
        $key = $c->id . ':' . $category . ':' . $id;
        if (isset($memo[$key])) {
            return $memo[$key];
        }
        // nothing on, and the starting Kunai every ninja fights with
        if ($id <= 0 || ($category === 'weapon' && $id === 1)) {
            return $memo[$key] = true;
        }
        if (GameDb::table('character_items')->where(['character_id' => $c->id, 'category' => $category, 'item_id' => $id])->exists()) {
            return $memo[$key] = true;
        }
        $code = Inventory::clientId($category, $id);
        // a reward id is "wpn12", "skill57", "item55_3"; an action ends ".wpn12" (academy.skill57, market.skill815)
        $exact = '/(^|[^a-z0-9])' . preg_quote($code, '/') . '($|[^0-9])/';
        foreach (GameDb::table('game_ledger')->where('character_id', $c->id)
            ->where(fn ($q) => $q->where('action', 'like', '%' . $code)->orWhere('items', 'like', '%' . $code . '%'))
            ->limit(500)->get(['action', 'items']) as $row) {
            if (preg_match($exact, (string) $row->action)) {
                return $memo[$key] = true;
            }
            foreach ((array) json_decode((string) $row->items, true) as $item) {
                if (is_string($item) && preg_match($exact, $item)) {
                    return $memo[$key] = true;
                }
            }
        }

        return $memo[$key] = false;
    }

    /**
     * The strongest hit an action can deal for this ninja, with room (see ROOM, FLAT); null when no
     * limit applies: charge, talents, senjutsu, items (seal scrolls log the enemy's whole HP), jutsu
     * ported from Ninja Sage (their effects run in the client) and jutsu or weapons with an effect
     * that takes a share of the enemy's HP (HP_EFFECT).
     */
    public static function cap(Character $c, string $action): ?int
    {
        $memo = &self::$capMemo;
        $key = $c->id . ':' . $c->level . ':' . $c->fire . ':' . $action;
        if (array_key_exists($key, $memo)) {
            return $memo[$key];
        }
        $level = max(1, (int) $c->level);
        $fire = (int) $c->fire;
        if (preg_match('/^skill(\d+)$/', $action, $m) && ($s = GameData::skill($action))) {
            if ((int) $m[1] >= 20000 || self::takesHp($s)) {
                return $memo[$key] = null;
            }
            $base = max((int) ($s['damage'] ?? 0), $level * 10);
            $elem = in_array($s['type'] ?? '', ['fire', 'wind', 'water', 'lightning', 'earth'], true) ? (int) $c->{$s['type']} : 0;
            // BattleProcessor.calcSkillDamage: base + base*elem% + base*fire*0.4% (+30% while burning), then +-20%
            $formula = $base * (1 + $elem / 100 + $fire * 0.004 + 0.3) * 1.2;
        } elseif (preg_match('/^wpn(\d+)$/', $action) && ($w = GameData::weapon($action))) {
            if (self::takesHp($w)) {
                return $memo[$key] = null;
            }
            // Formula.calcDamage: weapon damage (+ the growing weapon's bonus) +-20%
            $formula = ((int) ($w['damage'] ?? 0) + ($action === 'wpn1596' ? 75 * 20 + $level : 0) + $level) * 1.2;
        } else {
            return $memo[$key] = null;
        }

        return $memo[$key] = (int) ceil($formula * self::ROOM + self::FLAT);
    }

    /** Whether a jutsu's or weapon's effects include one that takes a share of the enemy's HP. */
    private static function takesHp(array $data): bool
    {
        foreach (array_merge(self::effectTypes($data['effect'] ?? null), self::effectTypes($data['extra_effect'] ?? null)) as $t) {
            if (preg_match(self::HP_EFFECT, $t)) {
                return true;
            }
        }

        return false;
    }

    /** The effect type names of an effect field: "seal_gan", {type: ...} or a list of those. */
    private static function effectTypes(mixed $effect): array
    {
        if (is_string($effect)) {
            return $effect === '' ? [] : [strtolower(trim($effect))];
        }
        if (!is_array($effect)) {
            return [];
        }
        if (isset($effect['type'])) {
            return is_string($effect['type']) && $effect['type'] !== '' ? [strtolower(trim($effect['type']))] : [];
        }
        $out = [];
        foreach ($effect as $e) {
            $out = array_merge($out, self::effectTypes($e));
        }

        return $out;
    }
}
