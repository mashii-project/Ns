<?php

namespace App\Game\Crew;

use App\Game\Amf\Context;
use App\Game\Amf\GameError;
use App\Game\Events\EventBattles;
use App\Game\Support\BattleGuard;
use App\Game\Support\GameDb;
use App\Game\Support\Inventory;
use App\Game\Support\Ledger;
use App\Game\Support\State;
use App\Game\Support\Wallet;
use App\Models\Character;
use Carbon\CarbonImmutable;

/**
 * The seven castles of a crew season (docs/ninja-sage-port/CREW.md).
 *  - Phase 1: a castle's "mysterious foe" (a random crew boss) is fought in a turn-limited damage
 *    battle (gjUiBattle turns; the client reports the damage, EventBattles::reportedDamage); the
 *    damage counts for the crew on that castle. When Phase 2 starts every castle goes to the crew
 *    with the most damage on it, one castle per crew (assign()).
 *  - Phase 2: crews that own castles defend them (members with the defender role), the others attack
 *    (attack(): resolved here, 10 stamina). Damage hits the wall first, then the defenders; with both
 *    down the castle goes to the attacking crew with the most damage this round.
 * Merit: damage x game.crew.merit_per_damage. Every battle is logged in gj_crew_battles.
 */
final class Castles
{
    public const TABLE = 'gj_crew_castles';

    public const DAMAGE = 'gj_crew_damage';

    public const BATTLES = 'gj_crew_battles';

    /** The season's castles, made on first use. */
    public static function ensure(?int $season = null): void
    {
        $season ??= CrewSeason::number();
        if (GameDb::table(self::TABLE)->where('season', $season)->count() >= 7) {
            return;
        }
        $wall = (int) Crews::cfg('wall');
        foreach (array_slice((array) Crews::data()['castles'], 0, 7) as $slot => $name) {
            GameDb::table(self::TABLE)->insertOrIgnore(['season' => $season, 'slot' => $slot, 'name' => $name, 'wall' => $wall, 'wall_max' => $wall,
                'round' => 1, 'created_at' => now(), 'updated_at' => now()]);
        }
    }

    public static function castle(int $id, bool $lock = false): ?object
    {
        $q = GameDb::table(self::TABLE)->where('id', $id)->where('season', CrewSeason::number());

        return ($lock ? $q->lockForUpdate() : $q)->first();
    }

    /** battle/castles: what CrewBattle draws (bars in %), and the Phase 1 result given out first. */
    public static function list(?int $only = null): array
    {
        self::ensure();
        if (CrewSeason::phase() >= 2) {
            self::assign();
        }
        $q = GameDb::table(self::TABLE)->where('season', CrewSeason::number())->orderBy('slot');
        if ($only !== null) {
            $q->where('id', $only);
        }
        $rows = $q->get();
        $names = GameDb::table(Crews::CREWS)->whereIn('id', $rows->pluck('owner_crew_id')->filter())->pluck('name', 'id');
        $rewards = self::rewards();

        return $rows->map(fn ($r) => ['id' => (int) $r->id, 'slot' => (int) $r->slot, 'name' => (string) $r->name,
            'owner_id' => (int) ($r->owner_crew_id ?? 0), 'owner_name' => (string) ($names[$r->owner_crew_id] ?? ''),
            'wall_hp' => self::pct((int) $r->wall, (int) $r->wall_max), 'defender_hp' => self::defenderPct($r->owner_crew_id ? (int) $r->owner_crew_id : null),
            'reward' => (string) ($rewards[(int) $r->slot] ?? '')])->values()->all();
    }

    /** Ninja Sage's castle rewards: castle slot i -> rewards.phase_2[i], for its owner crew at the season's end. */
    public static function rewards(): array
    {
        return array_values((array) (Crews::data()['rewards']['phase_2'] ?? []));
    }

    private static function pct(int $now, int $max): int
    {
        return $max > 0 ? (int) ceil(100 * max(0, $now) / $max) : 0;
    }

    private static function defenderPct(?int $crewId): int
    {
        if ($crewId === null) {
            return 0;
        }
        $row = GameDb::table(Crews::MEMBERS)->where(['crew_id' => $crewId, 'role' => Crews::DEFENDER])->selectRaw('SUM(defender_hp) hp, SUM(defender_max) mx')->first();

        return self::pct((int) ($row->hp ?? 0), (int) ($row->mx ?? 0));
    }

    /** A wall's most life: the base and the owner's Bath House. */
    public static function wallMax(?int $crewId): int
    {
        return (int) Crews::cfg('wall') + Crews::building($crewId ? Crews::crew($crewId) : null, 'bath_house');
    }

    /** End of Phase 1: each castle to the crew with the most damage on it, one castle per crew. */
    public static function assign(?int $season = null): bool
    {
        $season ??= CrewSeason::number();
        return GameDb::transaction(function () use ($season) {
            GameDb::table(Pool::TABLE)->insertOrIgnore(['season' => $season, 'spent' => 0, 'created_at' => now(), 'updated_at' => now()]);
            $s = GameDb::table(Pool::TABLE)->where('season', $season)->lockForUpdate()->first();
            if ($s->castles_at) {
                return false;
            }
            self::ensure($season);
            $hits = GameDb::table(self::DAMAGE)->where(['season' => $season, 'phase' => 1])->where('damage', '>', 0)
                ->orderByDesc('damage')->orderBy('id')->get(['slot', 'crew_id', 'damage']);
            $taken = [];
            $owners = [];
            foreach ($hits as $h) {
                if (isset($taken[$h->slot]) || isset($owners[$h->crew_id]) || !Crews::crew((int) $h->crew_id)) {
                    continue;
                }
                $taken[$h->slot] = (int) $h->crew_id;
                $owners[$h->crew_id] = true;
            }
            foreach ($taken as $slot => $crewId) {
                $max = self::wallMax($crewId);
                GameDb::table(self::TABLE)->where(['season' => $season, 'slot' => $slot])
                    ->update(['owner_crew_id' => $crewId, 'wall' => $max, 'wall_max' => $max, 'captured_at' => now(), 'updated_at' => now()]);
                self::refillDefenders($crewId);
                $name = (string) GameDb::table(self::TABLE)->where(['season' => $season, 'slot' => $slot])->value('name');
                Crews::history($crewId, "The crew won $name in Phase 1!");
            }
            GameDb::table(Pool::TABLE)->where('season', $season)->update(['castles_at' => now(), 'updated_at' => now()]);

            return true;
        });
    }

    /** Ranks on a castle: crews by damage (Phase 1, or this round in Phase 2). */
    public static function ranks(int $castleId): array
    {
        $castle = self::castle($castleId) ?? throw new GameError('This castle does not exist.');
        $phase = CrewSeason::phase() >= 2 ? 2 : 1;
        $rows = GameDb::table(self::DAMAGE)->where(['season' => $castle->season, 'slot' => $castle->slot, 'phase' => $phase])
            ->where('round', $phase === 2 ? (int) $castle->round : 0)->orderByDesc('damage')->orderBy('id')->limit(45)->get();
        $crews = GameDb::table(Crews::CREWS)->whereIn('id', $rows->pluck('crew_id'))->get(['id', 'name', 'max_members'])->keyBy('id');
        $counts = GameDb::table(Crews::MEMBERS)->selectRaw('crew_id, COUNT(*) n')->whereIn('crew_id', $rows->pluck('crew_id'))->groupBy('crew_id')->pluck('n', 'crew_id');
        $i = 0;

        return $rows->map(fn ($r) => ['rank' => ++$i, 'crew_id' => (int) $r->crew_id, 'name' => (string) ($crews[$r->crew_id]->name ?? '?'),
            'members' => (int) ($counts[$r->crew_id] ?? 0), 'max_members' => (int) ($crews[$r->crew_id]->max_members ?? 0),
            'damage' => (int) $r->damage])->values()->all();
    }

    private static function addDamage(object $castle, int $crewId, int $phase, int $damage): void
    {
        $key = ['season' => $castle->season, 'slot' => $castle->slot, 'crew_id' => $crewId, 'phase' => $phase, 'round' => $phase === 2 ? (int) $castle->round : 0];
        GameDb::table(self::DAMAGE)->insertOrIgnore($key + ['damage' => 0]);
        GameDb::table(self::DAMAGE)->where($key)->increment('damage', $damage);
    }

    private static function log(object $castle, int $phase, int $crewId, Character $c, ?int $target, int $damage, int $merit, bool $won, string $note = ''): int
    {
        return (int) GameDb::table(self::BATTLES)->insertGetId(['season' => $castle->season, 'phase' => $phase, 'slot' => $castle->slot, 'crew_id' => $crewId,
            'character_id' => $c->id, 'target_crew_id' => $target, 'damage' => $damage, 'merit' => $merit, 'won' => $won, 'note' => $note ?: null, 'created_at' => now()]);
    }

    /** Merit for damage: Phase 1 boss damage (merit_per_damage), Phase 2 hits (attack.merit). */
    private static function merit(int $damage, int $phase = 1): int
    {
        return (int) floor($damage * (float) Crews::cfg($phase === 2 ? 'attack.merit' : 'merit_per_damage'));
    }

    // ---- Phase 1: boss battles ---------------------------------------------------------------

    /** battle/phase1/start: a damage battle against the castle's foe (a random crew boss). */
    public static function fight(Character $c, int $castleId): array
    {
        if (CrewSeason::phase() !== 1) {
            throw new GameError('Boss battles are in Phase 1.');
        }
        $m = Crews::member((int) $c->id) ?? throw new GameError('You are not in a crew.');
        self::ensure();
        $castle = self::castle($castleId) ?? throw new GameError('This castle does not exist.');
        Crews::useStamina($c, (int) Crews::cfg('stamina.cost'));
        $bosses = (array) Crews::data()['bosses'];
        $boss = $bosses[random_int(0, count($bosses) - 1)];
        BattleGuard::start($c, 'crew', $castle->id . ':' . $boss['enemy'] . ':' . $m->crew_id);
        Ledger::record($c, 'crew.fight', 0, 0, [$boss['enemy']]);

        // Ninja Sage's background (tools/client-build/ns-panels.mjs BGS), the ninja's recruited party along
        return ['enemies' => [$boss['enemy']], 'bg' => 1, 'nsbg' => 'gj/ns/bg/' . $boss['bg'] . '.swf', 'turns' => (int) config('game.crew.phase1_turns', 10),
            'solo' => false, 'gj_crew' => ['castle' => (int) $castle->id, 'boss' => (string) $boss['name']]];
    }

    /**
     * ItemDAO.getBossReward of a running crew battle; null when it is not one. The damage the client
     * reports (capped by the boss's HP) counts for the crew on the castle; killing the foe is a boss kill.
     */
    public static function bossReward(Context $ctx, Character $c, array $bosses, bool $won): ?array
    {
        $live = BattleGuard::peek($c);
        if (!$live || $live['kind'] !== 'crew') {
            return null;
        }
        $none = ['status' => 1, 'reward' => [], 'reward_get' => []];
        $ref = BattleGuard::finishAny($c, 'crew', 4.0);
        if ($ref === null || !\App\Game\Support\BattleAudit::check($ctx, $c, 'crew', $ref, 5)) {
            return $none;
        }
        [$castleId, $enemy, $crewId] = explode(':', $ref) + [1 => '', 2 => '0'];
        $castle = self::castle((int) $castleId);
        $m = Crews::member((int) $c->id);
        if (!$castle || $bosses !== [$enemy] || !$m || (int) $m->crew_id !== (int) $crewId || CrewSeason::phase() !== 1) {
            return $none;
        }
        $damage = EventBattles::reportedDamage($ctx, $bosses, (int) $c->level);
        $kill = $won && $damage > 0 && $damage >= EventBattles::maxHp($bosses, (int) $c->level);
        $merit = self::merit($damage) + ($kill ? (int) config('game.crew.kill_merit', 500) : 0);
        GameDb::transaction(function () use ($castle, $crewId, $c, $damage, $merit, $kill) {
            if ($damage > 0) {
                self::addDamage($castle, (int) $crewId, 1, $damage);
            }
            Crews::addStats((int) $c->id, ['damage' => $damage, 'boss_kill' => $kill ? 1 : 0, 'merit_earned' => $merit]);
            Crews::addMerit($c, $merit);
            self::log($castle, 1, (int) $crewId, $c, null, $damage, $merit, $kill, 'boss');
        });
        $boss = collect((array) Crews::data()['bosses'])->firstWhere('enemy', $enemy);
        $result = ['damage' => $damage, 'merit' => $merit, 'kill' => $kill, 'castle' => (string) $castle->name, 'boss' => (string) ($boss['name'] ?? 'Mysterious Foe')];
        // the battle screen shows it when the ninja is back (view "last")
        State::put((int) $c->id, self::LAST, $result + ['at' => now()->getTimestamp()]);

        return $none + ['gj_crew' => $result];
    }

    private const LAST = 'crew.fight';

    /** The ninja's last Phase 1 battle (once, within 15 minutes): what the battle screen shows on return. */
    public static function lastFight(Character $c): ?array
    {
        $last = State::get((int) $c->id, self::LAST);
        State::forget((int) $c->id, self::LAST);
        if (!is_array($last) || now()->getTimestamp() - (int) ($last['at'] ?? 0) > 900) {
            return null;
        }
        unset($last['at']);

        return $last;
    }

    // ---- Phase 2: the castle war ---------------------------------------------------------------

    /** A ninja's Phase 2 power in Ninja Sage's life bar units (config game.crew.attack): level and a roll of +-20%. */
    private static function power(Character $c): int
    {
        $p = (array) Crews::cfg('attack');

        return max(1, (int) round(((int) $c->level * (float) ($p['per_level'] ?? 2) + (float) ($p['base'] ?? 20)) * random_int(80, 120) / 100));
    }

    /** battle/phase2/start: an attack on another crew's castle. {b, w, l, d, m, s} as CrewBattle shows it. */
    public static function attack(Character $c, int $castleId): array
    {
        if (CrewSeason::phase() !== 2) {
            throw new GameError('The castle war is in Phase 2.');
        }
        $m = Crews::member((int) $c->id, true) ?? throw new GameError('You are not in a crew.');
        if ((int) $m->role !== Crews::ATTACKER) {
            throw new GameError('Defenders cannot attack. Switch your role to attacker first.');
        }
        self::assign();
        $castle = self::castle($castleId, true) ?? throw new GameError('This castle does not exist.');
        if ((int) ($castle->owner_crew_id ?? 0) === (int) $m->crew_id) {
            throw GameError::reply(['status' => 0, 'error' => 'The castle has been taken over by your crew.', 'code' => 406]);
        }
        $stamina = Crews::useStamina($c, (int) Crews::cfg('stamina.cost'));
        $mine = Crews::crew((int) $m->crew_id);
        $owner = $castle->owner_crew_id ? Crews::crew((int) $castle->owner_crew_id) : null;
        $hit = self::power($c);
        $won = true;
        if ((int) $castle->wall > 0) {
            $hit = min($hit, (int) $castle->wall);
            GameDb::table(self::TABLE)->where('id', $castle->id)->update(['wall' => (int) $castle->wall - $hit, 'updated_at' => now()]);
            $note = 'wall';
        } else {
            $defender = $owner ? GameDb::table(Crews::MEMBERS)->where(['crew_id' => $owner->id, 'role' => Crews::DEFENDER])->where('defender_hp', '>', 0)
                ->inRandomOrder()->lockForUpdate()->first() : null;
            if ($defender) {
                $foe = Character::find((int) $defender->character_id);
                $won = $foe === null || $hit >= self::power($foe);
                $hit = min($won ? $hit : intdiv($hit, 2), (int) $defender->defender_hp);
                GameDb::table(Crews::MEMBERS)->where('id', $defender->id)->update(['defender_hp' => (int) $defender->defender_hp - $hit, 'updated_at' => now()]);
                $note = 'defender';
            } else {
                $hit = 0;
                $note = 'open';
            }
        }
        $merit = self::merit($hit, 2);
        if ($hit > 0) {
            self::addDamage($castle, (int) $m->crew_id, 2, $hit);
        }
        Crews::addStats((int) $c->id, ['damage' => $hit, 'merit_earned' => $merit]);
        Crews::addMerit($c, $merit);
        $id = self::log($castle, 2, (int) $m->crew_id, $c, $owner ? (int) $owner->id : null, $hit, $merit, $won, $note);
        $taken = self::fallIfDown((int) $castle->id);

        return ['b' => $id, 'w' => $won ? (string) $mine->name : (string) ($owner->name ?? ''), 'l' => $won ? (string) ($owner->name ?? 'Castle guards') : (string) $mine->name,
            'd' => $hit, 'm' => $merit, 's' => $stamina, 'taken' => $taken];
    }

    /** Wall and defenders down: the castle goes to the attacking crew with the most damage this round. */
    private static function fallIfDown(int $castleId): string
    {
        $castle = self::castle($castleId, true);
        if (!$castle || (int) $castle->wall > 0 || self::defenderPct($castle->owner_crew_id ? (int) $castle->owner_crew_id : null) > 0) {
            return '';
        }
        $best = GameDb::table(self::DAMAGE)->where(['season' => $castle->season, 'slot' => $castle->slot, 'phase' => 2, 'round' => $castle->round])
            ->when($castle->owner_crew_id, fn ($q) => $q->where('crew_id', '!=', $castle->owner_crew_id))->orderByDesc('damage')->orderBy('id')->first();
        if (!$best) {
            return '';
        }
        $new = (int) $best->crew_id;
        $max = self::wallMax($new);
        GameDb::table(self::TABLE)->where('id', $castle->id)->update(['owner_crew_id' => $new, 'wall' => $max, 'wall_max' => $max,
            'round' => (int) $castle->round + 1, 'captured_at' => now(), 'updated_at' => now()]);
        self::refillDefenders($new);
        if ($castle->owner_crew_id) {
            Crews::history((int) $castle->owner_crew_id, "{$castle->name} fell to " . (string) (Crews::crew($new)->name ?? 'another crew') . '.');
        }
        Crews::history($new, "The crew took {$castle->name}!");

        return (string) $castle->name;
    }

    /** A crew's defenders back to full life (a castle won). */
    public static function refillDefenders(int $crewId): void
    {
        foreach (GameDb::table(Crews::MEMBERS)->where(['crew_id' => $crewId, 'role' => Crews::DEFENDER])->get() as $d) {
            $max = self::defenderLife((int) (Character::find((int) $d->character_id)->level ?? 1));
            GameDb::table(Crews::MEMBERS)->where('id', $d->id)->update(['defender_hp' => $max, 'defender_max' => $max, 'updated_at' => now()]);
        }
    }

    public static function defenderLife(int $level): int
    {
        return max(10, $level * (int) config('game.crew.defender_life_per_level', 10));
    }

    /** battle/castles/{id}/defenders: the owner crew's defenders (only its members may look). */
    public static function defenders(Character $c, int $castleId): array
    {
        $castle = self::castle($castleId) ?? throw new GameError('This castle does not exist.');
        $m = Crews::member((int) $c->id);
        if (!$m || (int) $m->crew_id !== (int) ($castle->owner_crew_id ?? 0)) {
            throw new GameError('This castle has been taken over.');
        }
        $rows = GameDb::table(Crews::MEMBERS)->where(['crew_id' => $m->crew_id, 'role' => Crews::DEFENDER])->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');

        return $rows->map(fn ($d) => ['id' => (int) $d->character_id, 'name' => (string) ($chars[$d->character_id]->name ?? '?'),
            'level' => (int) ($chars[$d->character_id]->level ?? 1), 'hp' => (int) $d->defender_hp])->values()->all();
    }

    /** battle/attackers: the crew's attackers (Phase 1's recruit list). */
    public static function attackers(Character $c): array
    {
        $m = Crews::member((int) $c->id) ?? throw new GameError('You are not in a crew.');
        $rows = GameDb::table(Crews::MEMBERS)->where(['crew_id' => $m->crew_id, 'role' => Crews::ATTACKER])->where('character_id', '!=', $c->id)->get();
        $chars = Character::whereIn('id', $rows->pluck('character_id'))->get()->keyBy('id');
        $stamina = GameDb::table(Crews::CHARS)->whereIn('character_id', $rows->pluck('character_id'))->pluck('stamina', 'character_id');

        return $rows->filter(fn ($r) => isset($chars[$r->character_id]))->map(fn ($r) => ['char_id' => (int) $r->character_id,
            'name' => (string) $chars[$r->character_id]->name, 'level' => (int) $chars[$r->character_id]->level,
            'stamina' => (int) ($stamina[$r->character_id] ?? Crews::cfg('stamina.max'))])->values()->all();
    }

    /** battle/role/switch: attacker <-> defender, once in game.crew.role_hours. */
    public static function switchRole(Character $c): int
    {
        if (CrewSeason::phase() === CrewSeason::RESULTS) {
            throw new GameError('The season is over.');
        }
        $m = Crews::member((int) $c->id, true) ?? throw new GameError('You are not in a crew.');
        $row = Crews::char($c, true);
        if ($row->role_limit_at && now()->lessThan($row->role_limit_at)) {
            throw new GameError('You can change your role again in ' . Crews::wait(CarbonImmutable::parse($row->role_limit_at)) . '.');
        }
        $role = (int) $m->role === Crews::ATTACKER ? Crews::DEFENDER : Crews::ATTACKER;
        $life = $role === Crews::DEFENDER ? self::defenderLife((int) $c->level) : 0;
        GameDb::table(Crews::MEMBERS)->where('id', $m->id)->update(['role' => $role, 'defender_hp' => $life, 'defender_max' => $life, 'updated_at' => now()]);
        GameDb::table(Crews::CHARS)->where('character_id', $c->id)->update(['role_limit_at' => now()->addHours((int) Crews::cfg('role_hours')), 'updated_at' => now()]);

        return $role;
    }

    // ---- wall recovery (defending crews) -----------------------------------------------------

    private static function ownCastle(Character $c, int $castleId, bool $lock = false): object
    {
        $castle = self::castle($castleId, $lock) ?? throw new GameError('This castle does not exist.');
        $m = Crews::member((int) $c->id);
        if (!$m || (int) $m->crew_id !== (int) ($castle->owner_crew_id ?? 0)) {
            throw new GameError('This castle has been taken over.');
        }

        return $castle;
    }

    public static function freeLife(?int $crewId): int
    {
        return (int) config('game.crew.recover.free', 20) + Crews::building($crewId ? Crews::crew($crewId) : null, 'kushi_dango');
    }

    /** castles/{id}/recovery: {a free amount, f wait ("" = claimable), g gourds, t tokens, w wall %}. */
    public static function recovery(Character $c, int $castleId): array
    {
        $castle = self::ownCastle($c, $castleId);
        $row = Crews::char($c);
        [$cat, $id] = Inventory::parse((string) Crews::cfg('gourd')) ?? ['', 0];

        return ['n' => 1, 'a' => self::freeLife((int) $castle->owner_crew_id),
            'f' => $row->recover_at && now()->lessThan($row->recover_at) ? Crews::wait(CarbonImmutable::parse($row->recover_at)) : '',
            'g' => $cat !== '' ? $c->inventory()->count($cat, $id) : 0, 't' => Wallet::tokens((int) $c->user_id),
            'w' => self::pct((int) $castle->wall, (int) $castle->wall_max)];
    }

    /** castles/{id}/recover: r 1 free (every 30 minutes), 2 a Vitality Gourd, 3 tokens. */
    public static function recover(Character $c, int $castleId, int $how): array
    {
        if (CrewSeason::phase() !== 2) {
            throw new GameError('Walls are recovered in Phase 2.');
        }
        $castle = self::ownCastle($c, $castleId, true);
        $cfg = (array) Crews::cfg('recover');
        switch ($how) {
            case 1:
                $row = Crews::char($c, true);
                if ($row->recover_at && now()->lessThan($row->recover_at)) {
                    throw new GameError('Your free recovery is back in ' . Crews::wait(CarbonImmutable::parse($row->recover_at)) . '.');
                }
                GameDb::table(Crews::CHARS)->where('character_id', $c->id)->update(['recover_at' => now()->addMinutes((int) $cfg['minutes']), 'updated_at' => now()]);
                $life = self::freeLife((int) $castle->owner_crew_id);
                break;
            case 2:
                [$cat, $id] = Inventory::parse((string) Crews::cfg('gourd')) ?? throw new GameError('Invalid request.');
                $c->inventory()->remove($cat, $id);
                $life = (int) $cfg['gourd'];
                break;
            case 3:
                Wallet::spend($c, 0, (int) $cfg['tokens'], 'crew.recover');
                Pool::spent((int) $cfg['tokens']);
                $life = (int) $cfg['token_life'];
                break;
            default:
                throw new GameError('Invalid request.');
        }
        $wall = min((int) $castle->wall_max, (int) $castle->wall + $life);
        GameDb::table(self::TABLE)->where('id', $castle->id)->update(['wall' => $wall, 'updated_at' => now()]);
        Crews::history((int) $castle->owner_crew_id, "{$c->name} repaired the wall of {$castle->name} (+$life).");

        return ['a' => $life, 'w' => self::pct($wall, (int) $castle->wall_max)];
    }
}
