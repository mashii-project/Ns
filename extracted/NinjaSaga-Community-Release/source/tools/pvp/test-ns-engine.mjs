// Ninja Sage battle effects in the battle engine (BattleProcessor.gjNs*, the same code the client
// runs): Ninja Sage's damage lists, critical extras, every-turn HP/CP, skipped turns, resistances,
// purify / disperse exceptions, chances, rebounds and shields, instant effects.
//   node test-ns-engine.mjs
import { session, check, done, ensureFriend } from '../amf/lib.mjs';
import { battleCharacters } from '../../pvp-server/src/api.js';
import { BattleDirector } from '../../pvp-server/src/battle.js';
import { config } from '../../pvp-server/src/config.js';

const s = await session();
const friendId = String(ensureFriend(s.charId, Number(s.char.character_level)));
const chars = await battleCharacters([String(s.charId), friendId]);
const team = (id) => [{ id, raw: chars[id].raw, senjutsu: chars[id].senjutsu, pet: null }];
const d = new BattleDirector({ dataDir: config.dataDir, teams: { a: team(String(s.charId)), b: team(friendId) }, send() {}, onFinish() {} });
const P = d.P;
const a = d.all.find((e) => e.id === String(s.charId)).char;
const b = d.all.find((e) => e.id === friendId).char;

function reset() {
  for (const c of [a, b]) {
    c.setActiveBuff({});
    c.setActiveDebuff({});
    c.updateHP(c.maxHP);
    c.updateCP(c.maxCP);
  }
  P.attacker = a;
  P.defender = b;
}
const ns = (c, name, fx, buff) => { (buff ? c.getBattleBuff() : c.getBattleDebuff())['ns_' + name] = { type: 'ns_' + name, duration: 3, amount: 0, ...fx }; };
const dmg = (n, action = {}) => -P.gjNsDamage(b, -n, action);

// ---- damage lists (EffectsManager.increaseDamage / decreaseDamage) ----
reset(); ns(a, 'power_up', { calc: 'percent', amount: 50 }, true);
check(dmg(1000) === 1500, 'Strengthen 50%: 1000 -> 1500', dmg(1000));
reset(); ns(a, 'power_up', { calc: 'number', amount: 100 }, true);
check(dmg(1000) === 1100, 'Strengthen +100 (number): 1000 -> 1100', dmg(1000));
reset(); ns(b, 'bleeding', { calc: 'percent', amount: 25 });
check(dmg(1000) === 1250, 'Bleeding 25% on the target: 1000 -> 1250', dmg(1000));
reset(); ns(a, 'weaken', { calc: 'percent', amount: 30 });
check(dmg(1000) === 700, 'Weaken 30% on the attacker: 1000 -> 700', dmg(1000));
reset(); ns(b, 'protection', { calc: 'percent', amount: 40 }, true);
check(dmg(1000) === 360, 'Protection 40% counts twice in Ninja Sage (buff and debuff lists): 1000 -> 360', dmg(1000));
reset(); ns(b, 'chill', { calc: 'percent', amount: 0 });
check(dmg(1000) === 360, 'Chill: +80% then -80%: 1000 -> 360', dmg(1000));
reset(); ns(b, 'petrify', { calc: 'number', amount: 0 });
check(dmg(1000) === 0, 'Petrify: no damage', dmg(1000));
reset(); ns(b, 'frozen', { calc: 'percent', amount: 80 });
check(dmg(1000) === 200, 'Frozen 80%: 1000 -> 200', dmg(1000));
reset(); ns(a, 'infection', { calc: 'percent', amount: 0, amount_reduce: 20 });
check(dmg(1000) === 800, 'Infection on the attacker: -amount_reduce%', dmg(1000));
reset(); ns(b, 'stealth', { calc: 'percent', amount: 30, amount_protection: 50 }, true);
check(dmg(1000) === 350, 'Stealth: amount_protection, then amount (Ninja Sage debuff list): 1000 -> 350', dmg(1000));
reset(); ns(a, 'pet_mortal', { calc: 'percent', amount: 30 }, true);
{
  const bonus = Number(a.criticalBonus) > 0 ? Number(a.criticalBonus) : 1.5;
  const want = Math.round(1000 * (bonus + 0.3) / bonus);
  check(dmg(1000, { critical: true }) === want, 'Pet Mortal +30% critical damage on a critical hit', `${dmg(1000, { critical: true })} vs ${want}`);
  check(dmg(1000) === 1000, 'Pet Mortal does nothing without a critical hit');
}

// ---- damage taken (handlingDamage / checkReduceHealthEffects) ----
reset(); ns(b, 'serene_mind', {}, true);
{
  const hpA = a.hp;
  const left = P.gjNsTaken(b, -20, {});
  check(left === 0 && hpA - a.hp === 20, 'Serene Mind: the attacker takes the damage', `${left}, ${hpA - a.hp}`);
}
reset(); ns(b, 'cp_shield', { amount: 2 }, true);
{
  const cp = b.cp;
  const left = P.gjNsTaken(b, -40, {});
  check(left === 0 && cp - b.cp === 20, 'CP Shield: no HP lost, floor(damage / amount) CP instead', `${left}, ${cp - b.cp}`);
  const big = P.gjNsTaken(b, -10 * b.maxCP, {});
  check(big === -10 * b.maxCP, 'CP Shield: not enough CP, the damage goes through', big);
}
reset(); ns(b, 'rage', { calc: 'percent', amount: 20 }, true);
{
  const hpA = a.hp;
  const left = P.gjNsTaken(b, -30, {});
  check(left === -30 && hpA - a.hp === 30, 'Rage: the target still takes it and the attacker takes the same', `${left}, ${hpA - a.hp}`);
}

// ---- every turn (handleEffectIfImmediately) ----
reset(); ns(b, 'burn', { calc: 'percent', amount: 5 });
check(P.gjNsTick(b, b.getBattleDebuff().ns_burn, 'burn') === -Math.floor(b.maxHP * 5 / 100), 'Burn: 5% of max HP every turn');
reset(); ns(b, 'reduce_hp_cp', { calc: 'percent', amount: 3, amount_cp: 4 });
{
  const hp = P.gjNsTick(b, b.getBattleDebuff().ns_reduce_hp_cp, 'reduce_hp_cp');
  check(hp === -Math.floor(b.maxHP * 3 / 100) && P.gjNsTickCp === -Math.floor(b.maxCP * 4 / 100), 'Reduce HP CP: amount% HP and amount_cp% CP', `${hp} ${P.gjNsTickCp}`);
}
reset(); ns(b, 'chill', { calc: 'percent', amount: 0, frostbite_amount: 6 });
check(P.gjNsTick(b, b.getBattleDebuff().ns_chill, 'chill') === -Math.floor(b.maxHP * 6 / 100), 'Chill: frostbite_amount% every turn');
reset(); ns(b, 'regenHP', { calc: 'number', amount: 120 }, true);
check(P.gjNsTick(b, b.getBattleBuff().ns_regenHP, 'regenHP') === 120, 'Regenerate HP: +120 every turn');

// a turn of b: the burn ticks (and is named for the client), the frozen turn is skipped
reset();
b.updateHP(-Math.floor(b.maxHP / 2));
ns(b, 'burn', { calc: 'percent', amount: 5, duration: 3, n: 'Burn' });
ns(b, 'frozen', { calc: 'percent', amount: 80, duration: 2, n: 'Frozen' });
{
  const hp = b.hp;
  P.characterTurn('player', Number(friendId));
  const round = P.nextRound();
  const tick = round.restore.arr.find((x) => x.type === 'ns_burn');
  check(tick && tick.hp === -Math.floor(b.maxHP * 5 / 100) && tick.n === 'Burn', 'the burn ticks at the start of the turn, named', JSON.stringify(tick));
  check(hp - b.hp === Math.floor(b.maxHP * 5 / 100), 'the HP is lost');
  check(b.getBattleDebuff().ns_burn.duration === 2, 'the burn has a turn less');
  const act = P.setupAction();
  check(act && act.action === 'ns_frozen', 'Frozen takes the turn', JSON.stringify(act));
}

// ---- applying (addBuff / addDebuff) ----
reset(); ns(b, 'debuff_resist', {}, true);
P.gjNsApply(b, { type: 'ns_bleeding', k: 'd', duration: 3, amount: 20, calc: 'percent' });
check(!b.getBattleDebuff().ns_bleeding, 'Debuff Resist: the bleeding does not land');
reset(); ns(b, 'negate', {});
P.gjNsApply(b, { type: 'ns_power_up', k: 'b', duration: 3, amount: 20, calc: 'percent' });
check(!b.getBattleBuff().ns_power_up, 'Negate: no buff lands');
reset();
P.gjNsApply(b, { type: 'ns_bleeding', k: 'd', duration: 3, amount: 20, calc: 'percent', n: 'Bleeding', chance: 100 });
check(b.getBattleDebuff().ns_bleeding?.amount === 20 && b.getBattleDebuff().ns_bleeding?.calc === 'percent', 'a debuff lands with all its Ninja Sage fields');
reset();
P.gjNsApply(b, { type: 'ns_stun', k: 'd', duration: 2, amount: 0, n: 'Stun' });
P.gjNsApply(b, { type: 'ns_restriction', k: 'd', duration: 3, amount: 0, n: 'Restriction' });
check(b.isBattleDebuffActive('stun') && b.isBattleDebuffActive('bundle'), 'Stun and Restriction run as 3.3 stun / bundle');
reset();
P.gjNsApply(b, { type: 'ns_bleeding', k: 'd', duration: 3, amount: 20, calc: 'percent', chance: 0 });
check(!b.getBattleDebuff().ns_bleeding, 'chance 0 never lands');
reset();
P.gjNsApply(b, { type: 'ns_cosmic_flame', k: 'd', duration: 3, amount: 5, calc: 'percent' });
check(!b.isBattleDebuffActive('battle_internal_injury'), 'Cosmic Flame on a clean target: no internal injury');
P.gjNsApply(b, { type: 'ns_cosmic_flame', k: 'd', duration: 3, amount: 5, calc: 'percent' });
check(b.isBattleDebuffActive('battle_internal_injury'), 'Cosmic Flame on a debuffed target: internal injury too');

// instant effects (handleInstantEffect)
reset(); b.updateHP(-Math.floor(b.maxHP / 2));
{
  const hp = b.hp;
  P.gjNsApply(b, { type: 'ns_heal', k: 'b', duration: 1, amount: 20, calc: 'percent' });
  const base = Math.floor(b.maxHP * 20 / 100);
  check(b.hp - hp >= base, 'Heal 20%: at least 20% of max HP (+ water %)', `${b.hp - hp} vs ${base}`);
}
reset();
{
  const hp = b.hp;
  P.gjNsApply(b, { type: 'ns_instant_reduce_hp', k: 'd', duration: 1, amount: 10, calc: 'percent', rt: 'MAX' });
  check(hp - b.hp === Math.floor(b.maxHP * 10 / 100), 'Instant Reduce HP 10% of max HP');
}
reset(); b.updateCP(-Math.floor(b.maxCP / 2));
{
  const cpA = a.cp, cpB = b.cp;
  a.updateCP(-200);
  const cpA2 = a.cp;
  P.gjNsApply(b, { type: 'ns_cp_drain', k: 'd', duration: 1, amount: 10, calc: 'percent' });
  const got = Math.floor(10 * cpB / 100);
  check(cpB - b.cp === got && a.cp - cpA2 === got, 'CP Drain: 10% of the target\'s current CP to the attacker', `${cpB - b.cp}/${a.cp - cpA2} vs ${got} (${cpA})`);
}
reset(); ns(b, 'power_up', { calc: 'percent', amount: 20 }, true); ns(b, 'preservation', { calc: 'percent', amount: 20 }, true);
P.gjNsApply(b, { type: 'ns_disperse', k: 'd', duration: 1, amount: 0 });
check(!b.getBattleBuff().ns_power_up && b.getBattleBuff().ns_preservation, 'Disperse: buffs go, Preservation (cannot be dispersed) stays');
reset(); ns(b, 'burn', { calc: 'percent', amount: 5 }); ns(b, 'blaze', { calc: 'percent', amount: 5 });
b.clearAllDebuff();
check(!b.getBattleDebuff().ns_burn && b.getBattleDebuff().ns_blaze, 'Purify: Blaze (cannot be purified) stays, Burn goes');

// ---- chances (BattleManager.modifyChance) ----
reset(); ns(a, 'concentration', { calc: 'percent', amount: 40 }, true);
check(P.gjNsChance(a, 'critical', 10) === 50, 'Concentration +40 critical chance');
ns(a, 'disorient', { calc: 'percent', amount: 15 });
check(P.gjNsChance(a, 'critical', 10) === 35, 'Disorient -15 critical chance');
check(P.gjNsChance(a, 'dodge', 5) === -10, 'Disorient -15 dodge');
reset(); ns(a, 'energize', { calc: 'percent', amount: 20 }, true);
check(P.gjNsChance(a, 'combustion', 10) === 36, 'Energize: combustion (10 + 20) * 1.2 (Ninja Sage formula)');
reset(); ns(b, 'slow', { calc: 'percent', amount: 30 });
check(P.gjNsChance(b, 'agility', 100) === 70, 'Slow 30%: agility 100 -> 70');

// ---- jutsu CP cost (getSkillCpAmount), charge (chargePlayer) ----
reset(); ns(a, 'cp_cost', { calc: '', amount: 2 });
check(P.gjNsCpCost(a, 100) === 200, 'Double CP consumption: cost x2');
reset(); ns(a, 'reduce_cp_consumption', { calc: 'percent', amount: 30 }, true);
check(P.gjNsCpCost(a, 100) === 49, 'Reduce CP consumption 30 (Ninja Sage formula): 100 -> 49');
reset(); ns(a, 'excitation', { calc: 'number', amount: 0 }, true);
check(P.gjNsCpCost(a, 100) === 0, 'Excitation: jutsu cost no CP');
reset(); ns(a, 'increase_charge_master', { calc: 'percent', amount: 20 }, true);
check(P.gjNsChargeBonus(a) === Math.round(a.maxCP * 0.25 * 20 / 100), 'Increase Charge Master +20%: charge 25% -> 30% of max CP');

// ---- maximum HP / CP (self love) ----
reset();
{
  const maxHp = a.maxHP, maxCp = a.maxCP;
  P.gjNsApply(a, { type: 'ns_self_love', k: 'b', calc: 'percent', duration: 3, amount: 0, amount_hp: 50, amount_cp: 50 });
  check(a.maxHP === maxHp + Math.floor(maxHp / 2) && a.maxCP === maxCp + Math.floor(maxCp / 2), 'Self Love: max HP and CP +50%', `${maxHp}->${a.maxHP} ${maxCp}->${a.maxCP}`);
  P.gjNsExpire(a, a.getBattleBuff().ns_self_love);
  check(a.maxHP === maxHp && a.maxCP === maxCp && a.hp <= a.maxHP, 'Self Love ends: back to the maximum it had');
}

// ---- gear (checkPassiveEffects, checkAbsorbDamage, reduceCP) ----
const main = d.R.Central.main;
const realFind = main.WEAPON_DATA.find.bind(main.WEAPON_DATA);
let testGear = [];
main.WEAPON_DATA.find = (id) => (id === 'wpnGjTest' ? { id, effect: testGear } : realFind(id));
const realWeapon = a.getWeapon.bind(a);
a.getWeapon = () => 'wpnGjTest';
reset(); a.updateHP(-Math.floor(a.maxHP * 0.8)); a.updateCP(-Math.floor(a.maxCP / 2));
testGear = [
  { type: 'ns_hp_recover', on: 'turn', calc: 'percent', amount: 10, chance: 100 },
  { type: 'ns_cp_recover', on: 'turn', calc: 'percent', amount: 10 },
  { type: 'ns_power_up_when', on: 'turn', calc: 'percent', amount: 0, chance: 50, duration: 4 },
];
{
  const hp = a.hp, cp = a.cp;
  P.roundObj = { restore: { hp: 0, cp: 0, arr: [] } };
  P.gjNsGearTurn(a);
  check(a.hp - hp === Math.floor(a.maxHP * 10 / 100) && a.cp - cp === Math.floor(a.maxCP * 10 / 100), 'Gear: HP and CP recovered at the start of the turn', `${a.hp - hp} ${a.cp - cp}`);
  check(!!a.getBattleBuff().ns_power_up, 'Gear: Strengthen below the HP threshold (power_up_when)');
}
reset(); testGear = [{ type: 'ns_hp_recover', on: 'turn', calc: 'percent', amount: 10 }];
{
  a.updateHP(-10);
  const hp = a.hp;
  P.gjNsGearTurn(a);
  check(a.hp === hp, 'Gear: HP recover without a chance never heals (Ninja Sage needs one)');
}
reset(); testGear = [{ type: 'ns_reduce_cp_consumption_prc', on: 'cost', calc: 'percent', amount: 20, chance: 100 }];
check(P.gjNsCpCost(a, 100) === 0, 'Gear: No CP Cost at 100% chance');
reset(); testGear = [{ type: 'ns_absorb_damage_to_hp', on: 'absorb', calc: 'percent', amount: 40, chance: 100 }];
P.attacker = b; P.defender = a;
a.updateHP(-50);
{
  const hp = a.hp;
  const left = P.gjNsTaken(a, -50, {});
  check(left === -30 && a.hp - hp === 20, 'Gear: 40% of the damage taken heals', `${left} ${a.hp - hp}`);
}
reset(); testGear = [{ type: 'ns_bleeding', on: 'hit', k: 'd', calc: 'percent', amount: 20, duration: 2, chance: 100, n: 'Bleeding' }];
{
  const act = { action: 'weapon_attack', dmgArr: [{ characterId: b.getCharacterId(), dmg: -10 }] };
  P.gjNsGearAction(act);
  check(b.getBattleDebuff().ns_bleeding?.amount === 20, 'Gear: a weapon hit inflicts its effect');
  b.setActiveDebuff({});
  P.gjNsGearAction({ action: 'skill', skillId: 'skill1', dmgArr: [] });
  check(!b.getBattleDebuff().ns_bleeding, 'Gear: an effect with a chance needs a weapon attack');
}
testGear = [];
a.getWeapon = realWeapon;

// ---- jutsu Ninja Sage casts by itself (afterAttackChecks) ----
reset(); ns(a, 'overload', { calc: 'percent', amount: 0 }, true);
{
  const act = { action: 'weapon_attack', dmgArr: [{ characterId: b.getCharacterId(), dmg: -10 }] };
  P.gjNsPlanFollowUp(act);
  check(act.gjNsFollowSkill === 'skill22113', 'Overload: Overload Cannon follows a weapon attack', act.gjNsFollowSkill);
  a.setBattleAction(act);
  const cp = a.cp;
  const extra = P.checkExtraTurn();
  const follow = a.getBattleAction();
  check(extra && follow.skillId === 'skill22113' && follow.gjNsFollow === true, 'Overload Cannon is cast as an extra action', JSON.stringify({ extra, id: follow.skillId, action: follow.action }));
  check(follow.dodge !== true && a.cp === cp, 'Overload Cannon: cannot be dodged, costs no CP', `${follow.dodge} ${cp}->${a.cp}`);
  check(P.checkExtraTurn() === false || a.getBattleAction().skillId !== 'skill22113', 'Overload Cannon does not follow itself');
}
reset(); ns(b, 'counter_effect', {}, true);
{
  const realList = b.getSkillListArr.bind(b);
  b.getSkillListArr = () => ['skill27036'];
  const act = { action: 'weapon_attack', dmgArr: [{ characterId: b.getCharacterId(), dmg: -10 }] };
  P.gjNsPlanFollowUp(act);
  check(act.gjNsCounter === 'skill27038' && act.copyJutsu === true, 'Counter Effect: the target strikes back with Demonic Strike', JSON.stringify([act.gjNsCounter, act.copyJutsu]));
  const dodged = { action: 'weapon_attack', dodge: true, dmgArr: [{ characterId: b.getCharacterId(), dmg: 0 }] };
  P.gjNsPlanFollowUp(dodged);
  check(!dodged.gjNsCounter, 'Counter Effect: no counter when nothing was dealt');
  b.getSkillListArr = realList;
}

// ---- Dodge (Kawarimi): attacks miss until the next turn, not two turns in a row ----
reset();
P.attacker = b; P.defender = a;
P.setupAction();
P.setCharacterCommand({ action: 'dodge' });
check(b.gjDodgeStance === true && b.getBattleAction().action === 'dodge', 'Dodge: the dodge stance');
P.attacker = a; P.defender = b;
{
  let missed = 0;
  for (let i = 0; i < 20; i++) {
    a.setBattleAction({ action: 'weapon_attack' });
    P.checkDodge();
    if (a.getBattleAction().dodge === true) missed++;
  }
  check(missed === 20, 'Dodge stance: every attack misses', missed);
  a.setBattleAction({ action: 'weapon_attack' });
  P.gjNsFollowing = { skill: 'skill22113', bonus: 0 };
  P.checkDodge();
  P.gjNsFollowing = null;
  check(a.getBattleAction().dodge !== true, 'Dodge stance: a sure hit still lands');
}
P.attacker = b; P.defender = a;
P.setupAction();
check(b.gjDodgeStance === false && b.gjDodgeRest === true, 'next turn: the stance ends and this turn cannot dodge');
P.setCharacterCommand({ action: 'dodge' });
check(b.gjDodgeStance === false && b.getBattleAction().gjDodgeRest === true, 'Dodge right after a dodge only passes the turn');
P.setupAction();
check(b.gjDodgeRest === false, 'the turn after that can dodge again');

done();
process.exit(0);
