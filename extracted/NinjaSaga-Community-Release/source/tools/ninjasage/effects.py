# Ninja Sage equipment effects -> 3.3 effect types. Ninja Sage names an effect by what it does
# ("inflict_bleeding" on "enemy", "number" or "percent"); 3.3 has one type per variant. The table was
# read off items both games have under the same name (same numbers, 3.3 durations one turn longer:
# 3.3 counts the turn the effect starts). Only types the 3.3 battle code already uses for that kind
# of item are targets, so every ported effect works; effects without a 3.3 type are left out.
import hashlib
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))

# ---------------------------------------------------------------------------------------------
# Ninja Sage effects as Genjutsu runs them: "ns_<name>" with Ninja Sage's own numbers. The battle
# code (patches/code_library/ninjasaga/battle/BattleProcessor.as, gjNs*) applies Ninja Sage's rules
# (its Combat/EffectsManager and Battle): damage lists, chances, every-turn HP/CP, skipped turns,
# instant effects and reactions; stun, sleep, fear, restriction, meridian seal, dismantle and
# internal injury run as 3.3's own types (same rules, and the client knows them). 3.3 counts the
# turn an effect starts in, so durations are one longer. data/ns-effects.json: Ninja Sage's effect
# table (name, buff or debuff).
NS_EFFECTS = json.load(open(os.path.join(HERE, 'data', 'ns-effects.json'), encoding='utf-8'))
NS_FIELDS = ('amount_cp', 'amount_hp', 'amount_reduce', 'frostbite_amount', 'amount_protection', 'amount_duration',
             'amount_dodge', 'amount_reactive', 'amount_bloodfeed', 'increase_accuracy', 'increase_purify',
             'amount_injury', 'amount_stun', 'new_amount')
# Gear effects Ninja Sage fires with an attack (Effects.doesEffectGoesToActiveAfterPassive), under
# the name they get then (convertPassiveToActiveEffect). With a chance: weapon attacks only.
GEAR_ON_ATTACK = {
    'reduce_cd', 'stun_when_attack', 'sleep', 'pet_mortal', 'reduce_hp', 'transform', 'frozen', 'instant_kill',
    'add_buff_duration', 'add_debuff_duration', 'infection', 'cp_recover_with_attack', 'drain_hp_with_attack',
    'drain_cp_with_attack', 'hp_recover_with_attack', 'instant_hp_recover', 'instant_cp_recover', 'dismantle', 'heal',
    'kira_kuin', 'bloodfeed', 'distract', 'pet_distract', 'burning', 'dark_curse', 'demonic_curse', 'internal_injury',
    'kill_instant_under', 'plague', 'disperse', 'locked', 'stun', 'chaos', 'blaze', 'burningX', 'freeze', 'parasite',
    'absorb_cp', 'drain_cp', 'weaken', 'meridian_injury', 'restriction', 'blind', 'darkness', 'concentration', 'bleeding',
    'poison', 'burn', 'numb', 'petrify', 'frostbite', 'reduceCP', 'double_cp_consumption', 'rare_reduce_hp', 'rare_kill',
    'insta_reduce_max_cp', 'insta_reduce_max_hp', 'instant_reduce_hp', 'instant_reduce_cp', 'inflict_bleeding',
    'inflict_burn', 'inflict_burning', 'inflict_weaken', 'inflict_restriction', 'inflict_slow', 'slow', 'inflict_numb',
    'inflict_blind', 'inflict_poison', 'inflict_petrify'}
GEAR_ACTIVE_NAME = {
    'cp_recover_with_attack': 'instant_cp_recover', 'hp_recover_with_attack': 'instant_hp_recover', 'freeze': 'frozen',
    'absorb_cp': 'cp_drain', 'drain_cp': 'instant_reduce_cp', 'rare_reduce_hp': 'instant_reduce_hp',
    'rare_kill': 'instant_reduce_hp', 'insta_reduce_max_hp': 'instant_reduce_hp', 'insta_reduce_max_cp': 'instant_reduce_cp',
    'inflict_bleeding': 'bleeding', 'inflict_burn': 'burn', 'inflict_burning': 'burning', 'inflict_weaken': 'weaken',
    'inflict_restriction': 'restriction', 'inflict_slow': 'slow', 'inflict_numb': 'numb', 'inflict_blind': 'blind',
    'inflict_poison': 'poison', 'inflict_petrify': 'petrify', 'stun_when_attack': 'stun'}
# Gear effects of a critical hit (checkBurnAfterCritical / checkStunAfterCritical /
# checkConcentrationAfterCritical / checkRecoverHPAfterCritical): name, buff, chance, duration
GEAR_ON_CRIT = {'hemorrhage': ('hemorrhage', False, None, None), 'stun_when_crit': ('stun', False, 100, 1),
                'concentration_when_crit': ('concentration', True, 100, None),
                'recover_hp_after_critical': ('instant_hp_recover', True, 100, 0)}
# Gear effects that answer a hit on the wearer (checkPassiveEffectsAfterBeingHit): the effect,
# and whether it is a buff on the wearer (otherwise a debuff on the attacker)
GEAR_ON_HURT = {
    'concentration_when_attacked': ('concentration', True), 'attacker_chaos': ('chaos', False), 'chaos_attacker': ('chaos', False),
    'attacker_restrict': ('restriction', False), 'restrict_attacker': ('restriction', False),
    'attacker_petrify': ('petrify', False), 'petrify_attacker': ('petrify', False), 'attacker_fear': ('fear', False),
    'fear_attacker': ('fear', False), 'attacker_stun': ('stun', False), 'stun_attacker': ('stun', False),
    'attacker_freeze': ('frozen', False), 'freeze_attacker': ('frozen', False), 'attacker_blind': ('blind', False),
    'blind_attacker': ('blind', False), 'attacker_poison': ('poison', False), 'poison_attacker': ('poison', False),
    'attacker_slow': ('slow', False), 'slow_attacker': ('slow', False), 'attacker_burn': ('burn', False),
    'burn_attacker': ('burn', False), 'attacker_bleeding': ('bleeding', False), 'bleeding_attacker': ('bleeding', False),
    'attacker_numb': ('numb', False), 'numb_attacker': ('numb', False), 'attacker_weaken': ('weaken', False),
    'weaken_attacker': ('weaken', False), 'attacker_concentration': ('concentration', True),
    'concentration_attacker': ('concentration', True)}


# Gear effects of the start of the wearer's turn (checkPassiveEffects, checkAddHealth/CPAfterGotBuff
# and Debuff, getAccuracyBelowHP), of a purify (checkRecoverHP/CPAfterPurified), of damage taken
# (checkAbsorbDamage), added to every attack (increaseFromPassiveEffects_Gear_Additive), of a
# jutsu's CP cost (getSkillCpAmount / HealthManager.reduceCP) and of a charge
GEAR_ON = {
    'turn': {'hp_recover', 'recover_hp_every_turn', 'cp_recover', 'hp_cp_recover', 'sp_recover', 'hp_recover_below',
             'hp_recover_below_cp', 'cp_recover_below', 'rewind', 'attribute_change', 'dodge_change', 'power_up_when',
             'agility_up_when', 'accuracy_up_below_hp', 'recover_hp_debuff', 'recover_cp_debuff', 'recover_hp_cp_debuff',
             'recover_hp_buff', 'recover_cp_buff', 'recover_hp_cp_buff'},
    'purify': {'recover_hp_after_purify', 'recover_cp_after_purify'},
    'absorb': {'absorb_damage_to_hp'},
    'passive': {'power_up_by_hp'},
    'cost': {'reduce_cp_cost', 'reduce_cp_consumption', 'reduce_cp_consumption_prc'},
    'charge': {'increase_cp_charge', 'increase_hp_charge'},   # chargePlayer / checkRecoverHPAfterCharge
}
# Gear effects Ninja Sage's client never runs (no code reads them from gear): left out, as in
# Ninja Sage. damage_to_hp is only an instant effect; expose_defense is a misspelling of
# expose_defence; senjutsu_strengthen only counts as an active buff; the others have no code.
GEAR_NOOP = {'damage_to_hp', 'expose_defense', 'senjutsu_strengthen', 'cp_absorption', 'rewind_turn'}


def ns_num(v):
    v = float(v or 0)
    return int(v) if v.is_integer() else v


def ns_effect(e, name=None, buff=None, on=None, chance=None, duration=None):
    """One Ninja Sage effect -> the "ns_<name>" effect the battle code runs with Ninja Sage's rules."""
    name = name or e.get('effect')
    info = NS_EFFECTS.get(name, {})
    if buff is None:
        buff = e.get('type') == 'Buff' if e.get('type') in ('Buff', 'Debuff') else info.get('k') == 'b'
    d = int(e.get('duration') or 0) if duration is None else duration
    calc = e.get('calc_type') or ''
    out = {'type': 'ns_' + name, 'duration': d + 1, 'amount': ns_num(e.get('amount')), 'k': 'b' if buff else 'd',
           'calc': CALC_TYPOS.get(calc, calc), 'target': e.get('target') or ('self' if buff else 'enemy'),
           'n': e.get('effect_name') or info.get('n') or name.replace('_', ' ').title()}
    if chance is not None:
        out['chance'] = int(chance)
    elif e.get('chance') is not None:
        out['chance'] = int(float(e['chance']))
    if e.get('reduce_type'):
        out['rt'] = e['reduce_type']
    if e.get('multi_hit') is False:
        out['mh'] = 0
    for f in NS_FIELDS:
        if e.get(f) is not None:
            out[f] = ns_num(e[f])
    if on:
        out['on'] = on
    return out


def ns_skill_effects(effects):
    """A Ninja Sage jutsu's (or pet / enemy attack's) effects -> what the battle code runs. Passive
    ones never land when the jutsu is used (Battle.handlingEffect)."""
    return [ns_effect(e) for e in effects or [] if e.get('effect') and not e.get('passive')]


def ns_gear_effect(e):
    """A Ninja Sage gear effect Ninja Sage runs from code (with an attack, a critical hit, a hit on
    the wearer, a turn, a purify, damage taken, every attack, a jutsu's cost) -> its "ns_" effect
    ({} when Ninja Sage never runs it; None for the always-on stats 3.3 has the same)."""
    name = e.get('effect')
    for on, names in GEAR_ON.items():
        if name in names:
            fx = ns_effect(e, on=on, duration=int(e.get('duration') or 0))
            for f in ('active_when', 'hp_requirement', 'cost_cp'):
                if e.get(f) is not None:
                    fx[f] = ns_num(e[f])
            if e.get('chance') is None:
                fx.pop('chance', None)
            return fx
    if name in GEAR_NOOP:
        return {}
    if name in GEAR_ON_ATTACK:
        # with a chance: weapon attacks only; without: every attack (shouldActivateEffect)
        fx = ns_effect(e, GEAR_ACTIVE_NAME.get(name, name), on='hit' if e.get('chance') is not None else 'any')
        if name == 'kill_instant_under':
            fx['calc'], fx['rt'] = 'percent', 'MAX'
        return fx
    if name in GEAR_ON_CRIT:
        active, buff, chance, duration = GEAR_ON_CRIT[name]
        fx = ns_effect(e, active, buff=buff, on='crit', duration=duration)
        fx.pop('chance', None)
        if chance is not None and chance < 100:
            fx['chance'] = chance
        return fx
    if name in GEAR_ON_HURT:
        active, buff = GEAR_ON_HURT[name]
        # Ninja Sage reads int(chance): none given never fires
        fx = ns_effect(e, active, buff=buff, on='hurt', chance=int(float(e.get('chance') or 0)))
        fx['rt'] = 'MAX'
        return fx
    return None


# (effect, target, calc_type) -> 3.3 type; calc_type '*' = any. A list = several 3.3 effects.
COMMON = {
    ('accuracy_increase', 'self', '*'): 'add_dodge_reduction',
    ('ignore_dodge', 'self', '*'): 'add_dodge_reduction',
    ('critical_increase', 'self', '*'): 'add_critical_chance',
    ('dodge_increase', 'self', '*'): 'add_dodge_random',
    ('purify_increase', 'self', '*'): 'add_purify_chance',
    ('combustion_increase', 'self', '*'): 'add_combustion_chance',
    ('agility_increase', 'self', '*'): 'effect_agility',
    ('increase_reactive', 'self', '*'): 'add_feedback_chance',
    ('reduce_cp_consumption_prc', 'self', '*'): 'reduce_cp_require',
    ('recover_hp_after_purify', 'self', '*'): 'purify_restore_hp',
    ('guard_below_hp', 'self', '*'): 'guard_below_damage',
    ('rewind', 'self', '*'): 'rewind',
    ('rewind_turn', 'self', '*'): 'rewind',
    ('hp_recover', 'self', 'number'): 'add_hp_amount',
    ('hp_recover', 'self', 'percent'): 'add_hp_amount_present',
    ('cp_recover', 'self', 'number'): 'add_cp_amount',
    ('cp_recover', 'self', 'percent'): 'add_cp_amount_present',
    ('hp_cp_recover', 'self', 'percent'): ['add_hp_amount_present', 'add_cp_amount_present'],
    ('hp_cp_recover', 'self', 'number'): ['add_hp_amount', 'add_cp_amount'],
    ('mortal', 'self', 'percent'): 'attacker_critical_damage_bonus',
    ('absorb_damage_to_cp', 'self', '*'): 'recieve_damage_cp',
    ('convert_damage_taken_cp', 'self', '*'): 'recieve_damage_cp',
    ('recover_hp_every_turn', 'self', 'percent'): 'add_hp_amount_present',
    ('recover_hp_every_turn', 'self', 'number'): 'add_hp_amount',
    ('reduce_dodge', 'enemy', '*'): 'add_dodge_reduction',
    ('dodge_decrease', 'self', '*'): ('add_dodge_random', -1),     # own dodge chance down
    ('reduce_cp_cost', 'self', '*'): 'reduce_cp_require',
}

WEAPON = {**COMMON, **{
    ('damage_increase', 'self', 'number'): 'damage_bonus_weapon_fix_num',
    ('damage_increase', 'self', 'percent'): 'add_damage_bonus',
    ('damage_reduce', 'self', 'number'): 'reduce_damage_bonus',
    ('damage_reduce', 'self', 'percent'): 'reduce_damage_bonus_present',
    ('mortal', 'self', 'number'): 'cri_dmg_bonus_wpn_fix_num',
    ('max_hp_increase', 'self', 'number'): 'effect_max_hp',
    ('max_cp_increase', 'self', 'number'): 'effect_max_cp',
    ('max_hp_increase', 'self', 'percent'): 'effect_max_hp_present',
    ('max_cp_increase', 'self', 'percent'): 'effect_max_cp_present',
    ('hp_recover_with_attack', 'self', '*'): 'attacker_restore_hp',
    ('cp_recover_with_attack', 'self', '*'): 'attacker_restore_cp',
    ('bloodfeed_attack', 'self', '*'): 'blood_feed',
    ('inflict_bleeding', 'enemy', 'number'): 'bleeding_fix_num',
    ('inflict_bleeding', 'enemy', 'percent'): 'bleeding',
    ('inflict_burn', 'enemy', 'number'): 'burn_fix_num',
    ('inflict_burn', 'enemy', 'percent'): 'defender_burning',
    ('inflict_burning', 'enemy', '*'): 'defender_burning',
    ('burn', 'enemy', 'percent'): 'defender_burning',
    ('burning', 'enemy', '*'): 'defender_burning',
    ('poison', 'enemy', '*'): 'defender_poison',
    ('inflict_poison', 'enemy', '*'): 'defender_poison',
    ('frozen', 'enemy', '*'): 'defender_freeze',
    ('blind', 'enemy', '*'): 'blind',
    ('inflict_blind', 'enemy', '*'): 'blind',
    ('blind_attacker', 'enemy', '*'): 'attacker_blind',
    ('restriction', 'enemy', '*'): 'defender_bundle',
    ('inflict_restriction', 'enemy', '*'): 'defender_bundle',
    ('inflict_petrify', 'enemy', '*'): 'defender_petrification',
    ('disperse', 'enemy', '*'): 'defender_clear_buff',
    ('kill_instant_under', 'enemy', '*'): 'instant_kill_below_hp',
    ('instant_kill', 'enemy', '*'): 'instant_kill',
    ('insta_reduce_max_hp', 'enemy', 'percent'): 'reduce_hp_present',
    ('insta_reduce_max_cp', 'enemy', 'number'): 'defender_damage_cp',
    ('insta_reduce_max_cp', 'enemy', 'percent'): 'reduce_target_cp',
    ('drain_hp_with_attack', 'enemy', '*'): 'drain_hp_weapon',
    ('drain_cp_with_attack', 'enemy', '*'): 'drain_cp',
    ('chaos', 'enemy', '*'): 'chaos_percent',
    ('recover_cp_debuff', 'self', '*'): 'debuff_restore_cp_present',
    ('recover_hp_debuff', 'self', '*'): 'debuff_restore_hp_present',
    ('recover_hp_cp_debuff', 'self', '*'): 'debuff_restore_cp_hp_present',
    ('recover_hp_by_cp_cost', 'self', '*'): 'cp_consume_to_hp',
    ('cp_shield_weapon', 'self', '*'): 'weapon_mana_shield',
    ('protection', 'self', '*'): 'attacker_damage_reduction',
    ('power_up', 'self', '*'): 'attacker_damage_bonus',
    ('concentration_attacker', 'self', '*'): 'defender_critical_chance',
    ('pet_mortal', 'self', '*'): 'critical_chance_bonus_weapon',
    ('stun_when_crit', 'self', '*'): 'critical_stun',
    ('attack_reduce_gen_cooldown', 'self', '*'): 'attack_reduce_cooldown',
    ('reduce_cd', 'self', '*'): 'attack_reduce_cooldown',
    ('transform', 'self', '*'): 'transform',
    ('concentration_when_crit', 'self', '*'): 'critical_success_to_add_chance',
    ('reduceCP', 'enemy', '*'): 'reduce_target_cp',          # Ninja Sage keeps the % in amount_cp
    # Ninja Sage HP-every-turn debuffs on hit, as 3.3's own (burning / poison by %)
    ('frostbite', 'enemy', '*'): 'defender_burning',
    ('blaze', 'enemy', '*'): 'defender_burning',
    ('hemorrhage', 'enemy', '*'): 'defender_poison',
    ('demonic_curse', 'enemy', '*'): 'defender_poison',
    # Darkness: the target dodges and hits less
    ('darkness', 'enemy', '*'): ['dodge_reduction', 'blind'],
    ('stun', 'enemy', '*'): 'defender_stun',
    ('bleeding', 'enemy', '*'): 'bleeding',
    ('burn_attacker', 'enemy', '*'): 'received_damage_burn_target',
    ('insta_reduce_max_hp', 'enemy', 'number'): 'damage_bonus_weapon_fix_num',   # "reduce enemy HP by x on hit"
    ('recover_hp_when_attacked', 'self', '*'): 'defender_restore_hp_present',
    ('recover_hp_after_critical', 'self', '*'): 'critical_add_hp_percent',
    ('absorb_damage_to_hp', 'self', '*'): 'received_dmg_restore_hp',
    ('cp_absorption', 'self', '*'): 'recieve_damage_cp',
    ('serene_mind_item', 'self', '*'): ('rebound_dmg_percent', 'all'),          # x% chance to rebound all damage
    ('accuracy_up_below_hp', 'self', '*'): 'add_dodge_reduction_below_hp',     # both keep the HP % in chance
    ('transform', 'enemy', '*'): 'transform',
    ('power_up_by_hp', 'self', '*'): 'power_up_by_hp',      # extra damage = x% of own max HP
    # "recover x% when CP is below y%": Ninja Sage keeps y in active_when, 3.3 in chance
    ('cp_recover_below', 'self', '*'): ('add_cp_below_cp', 'active_when'),
    ('hp_recover_below_cp', 'self', '*'): ('add_hp_below_cp', 'active_when'),
    # Weaken: the target deals less damage (3.3 "pet_weaken" %, "pet_weaken_fix_num" flat)
    ('weaken', 'enemy', 'percent'): 'pet_weaken',
    ('weaken', 'enemy', 'number'): 'pet_weaken_fix_num',
    ('inflict_weaken', 'enemy', 'percent'): 'pet_weaken',
    ('inflict_weaken', 'enemy', 'number'): 'pet_weaken_fix_num',
    ('dodge_damage_bonus', 'self', '*'): 'dodge_success_damage_bonus',
    # "x% chance to block an attack": 3.3 keeps the chance in `chance`
    ('block_damage', 'self', '*'): ('weapon_full_guard', 'chance'),
    ('bleeding_attacker', 'enemy', '*'): 'attacker_bleeding',
    ('inflict_numb', 'enemy', '*'): 'dodge_reduction',     # Numb: target dodge chance down
    ('numb', 'enemy', '*'): 'dodge_reduction',
    ('reduce_hp', 'enemy', 'percent'): 'defender_poison',  # HP % lost every turn
    ('reduce_hp', 'enemy', 'number'): 'burn_fix_num',      # fixed HP lost every turn
    ('burn', 'enemy', 'number'): 'burn_fix_num',
    ('slow', 'enemy', '*'): 'reduce_agility',
    ('inflict_slow', 'enemy', '*'): 'reduce_agility',
    ('internal_injury', 'enemy', '*'): 'weapon_internal_injury',
    ('dismantle', 'enemy', '*'): 'weapon_dismantle',
}}

BACK = {**COMMON, **{
    ('damage_increase', 'self', 'number'): 'dmgbonus_fix_num',
    ('damage_increase', 'self', 'percent'): 'attacker_damage_bonus',
    ('damage_reduce', 'self', 'number'): 'reduce_damage_bonus',
    ('damage_reduce', 'self', 'percent'): 'reduce_damage_amount',
    ('max_hp_increase', 'self', 'number'): 'effect_max_hp_fix_num',
    ('max_hp_increase', 'self', 'percent'): 'effect_max_hp_present',
    ('max_cp_increase', 'self', 'number'): 'effect_max_cp',
    ('max_cp_increase', 'self', 'percent'): 'effect_max_cp_present',
    ('agility_decrease', 'self', '*'): ('effect_agility', -1),
    ('max_cp_decrease', 'self', 'percent'): ('effect_max_cp_present', -1),
    ('max_hp_decrease', 'self', 'percent'): ('effect_max_hp_present', -1),
    ('convert_damage_taken_hp', 'self', '*'): 'convert_fulldmg_to_hp',
    ('absorb_hp_attacker', 'enemy', '*'): 'absorb_attacker_hp_present',
    ('freeze_attacker', 'enemy', '*'): 'attacker_freeze',
    ('restrict_attacker', 'enemy', '*'): 'attacker_bundle',
    ('burn_attacker', 'enemy', '*'): 'attacker_burning',
    ('stun', 'enemy', '*'): 'defender_stun',
    ('immune_burn', 'self', '*'): ('burn_protection', 100),
    ('immune_internal_injury', 'self', '*'): ('internal_injury_protection', 100),
    ('increase_cp_charge', 'self', '*'): 'charge_cp_bonus',
    ('increase_hp_charge', 'self', '*'): 'charge_recover_hp',
    ('item_restore_hp_bonus', 'self', '*'): 'item_restore_bonus_present',
    ('item_restore_cp_bonus', 'self', '*'): 'item_restore_cp_bonus_present',
    ('sp_recover', 'self', '*'): 'add_sp_amount_present',
    ('cp_recover_with_attack', 'self', '*'): 'attacker_restore_cp_present',
    ('recover_hp_debuff', 'self', '*'): 'debuff_restore_hp_present',
    ('cp_recover_below', 'self', '*'): 'add_cp_below_cp',
    ('block_damage', 'self', '*'): 'backitem_guard',
    ('ignore_block_damage', 'self', '*'): 'ignore_block_damage',   # x% chance the target's block fails
    # "inflict X on whoever attacks the wearer"
    ('bleeding_attacker', 'enemy', '*'): 'attacker_bleeding',
    ('blind_attacker', 'enemy', '*'): 'attacker_blind',
    ('chaos_attacker', 'enemy', '*'): 'chaos_percent',
    ('stun_attacker', 'enemy', '*'): 'attacker_stun',
    ('weaken_attacker', 'enemy', 'percent'): 'attacker_weaken',
    ('weaken_attacker', 'enemy', 'number'): 'attacker_weaken_fix_num',
    ('slow_attacker', 'enemy', '*'): 'attacker_slow',
    ('numb_attacker', 'enemy', '*'): 'attacker_numb',
    ('stun_when_attack', 'enemy', '*'): 'defender_stun',
    ('instant_reduce_cp', 'enemy', '*'): 'reduce_target_cp',
}}
ACCESSORY = {**BACK, **{
    ('bleeding_attacker', 'enemy', '*'): 'attacker_bleeding',
}}

# Effects 3.3 keeps for the whole battle (duration 0); the others last NS duration + 1 turns.
PASSIVE = {'add_dodge_reduction', 'add_critical_chance', 'add_dodge_random', 'add_purify_chance',
           'add_combustion_chance', 'effect_agility', 'add_feedback_chance', 'reduce_cp_require',
           'purify_restore_hp', 'add_hp_amount', 'add_hp_amount_present', 'add_cp_amount',
           'add_cp_amount_present', 'attacker_critical_damage_bonus', 'recieve_damage_cp',
           'damage_bonus_weapon_fix_num', 'add_damage_bonus', 'reduce_damage_bonus',
           'reduce_damage_bonus_present', 'cri_dmg_bonus_wpn_fix_num', 'effect_max_hp', 'effect_max_cp',
           'instant_kill_below_hp', 'instant_kill', 'reduce_hp_present', 'defender_damage_cp',
           'reduce_target_cp', 'drain_hp_weapon', 'debuff_restore_cp_present', 'debuff_restore_hp_present',
           'debuff_restore_cp_hp_present', 'cp_consume_to_hp', 'weapon_mana_shield', 'defender_clear_buff',
           'attack_reduce_cooldown', 'dmgbonus_fix_num', 'attacker_damage_bonus', 'reduce_damage_amount',
           'effect_max_hp_fix_num', 'effect_max_hp_present', 'effect_max_cp_present',
           'convert_fulldmg_to_hp', 'absorb_attacker_hp_present', 'burn_protection',
           'internal_injury_protection', 'charge_cp_bonus', 'charge_recover_hp', 'item_restore_bonus_present',
           'item_restore_cp_bonus_present', 'add_sp_amount_present', 'attacker_restore_cp_present',
           'add_cp_below_cp', 'guard_below_damage', 'weapon_full_guard', 'backitem_guard', 'ignore_block_damage',
           'rebound_dmg_percent', 'critical_add_hp_percent', 'defender_restore_hp_present',
           'received_dmg_restore_hp', 'add_hp_below_cp', 'power_up_by_hp'}
ONE_TURN = {'attacker_restore_hp', 'attacker_restore_cp'}

TABLES = {'wpn': WEAPON, 'back': BACK, 'accessory': ACCESSORY}


CALC_TYPOS = {'nunber': 'number', 'precent': 'percent'}


def lookup(table, e):
    calc0 = CALC_TYPOS.get(e.get('calc_type') or '', e.get('calc_type') or '')
    targets = [e.get('target')] if e.get('target') else ['self', 'enemy']
    # Ninja Sage data entry slips: passive self buffs ("recover 5% HP every turn", "increase accuracy")
    # filed as target "enemy" / type "Debuff". Their descriptions all describe the wearer.
    if e.get('target') == 'enemy' and e.get('passive') and not int(e.get('duration') or 0):
        targets.append('self')
    for target in targets:
        for calc in (calc0, '*'):
            key = (e.get('effect'), target, calc)
            if key in table:
                return table[key]
    return None


def port_effects(cat, effects):
    """Returns (3.3 effect list, Ninja Sage effects left out)."""
    table = TABLES[cat]
    out, left = [], []
    for e in effects or []:
        # effects that fire (attacks, critical hits, hits on the wearer): Ninja Sage's own rules
        fx = ns_gear_effect(e)
        if fx == {}:
            continue   # Ninja Sage never runs it from gear
        if fx is not None:
            if cat != 'wpn':
                fx['hit_num'] = 0
            fx['hash'] = hashlib.sha1(f"{fx['type']}{fx['duration']}{fx['amount']}{fx.get('chance', '')}".encode()).hexdigest()
            out.append(fx)
            continue
        target = lookup(table, e)
        if target is None:
            left.append(e)
            continue
        targets = target if isinstance(target, list) else [target]
        for t in targets:
            amount = abs(float(e.get('amount') or e.get('amount_cp') or e.get('amount_hp') or 0))
            chance = int(e.get('chance') or 100)
            if isinstance(t, tuple):
                t, how = t
                if how == 'chance':
                    chance, amount = int(amount), 0
                elif how == 'all':
                    amount = 100
                elif how == 'active_when':
                    chance = int(e.get('active_when') or 50)
                else:
                    amount = 100 if how == 100 else -amount
            if t == 'reduce_cp_require' and e.get('effect_name') == 'No CP Cost':
                amount = 0 if cat == 'wpn' else 100   # "x% chance to use a jutsu without CP"
            elif cat == 'wpn' and t == 'reduce_cp_require':
                amount = max(0, 100 - amount)   # 3.3 weapons keep the CP share still paid (95 = 5% off)
            amount = int(amount) if float(amount).is_integer() else amount
            d = int(e.get('duration') or 0)
            if t in PASSIVE:
                d = 0
            elif t in ONE_TURN:
                d = 1
            else:
                d = max(2, d + 1)
            fx = {'type': t, 'duration': d, 'amount': amount, 'chance': chance}
            if cat != 'wpn':
                fx['hit_num'] = 0
            fx['hash'] = hashlib.sha1(f"{t}{d}{amount}{fx['chance']}".encode()).hexdigest()
            out.append(fx)
    return out, left

# Types 3.3's own items of that kind never carry but the battle code reads for it (checked in the
# client source), or that Genjutsu added (tools/client-build/patches/code_library + the engine).
CODE_VERIFIED = {
    'wpn': {
        'add_cp_amount',            # BattleProcessor.checkRestore, weapon branch (Genjutsu patch)
        'power_up_by_hp',           # BattleProcessor damage, attacker weapon branch (Genjutsu patch)
        'effect_max_hp_present',    # Formula.calcHP, weapon branch (Genjutsu patch)
        'effect_max_cp_present',    # Formula.calcCP, weapon branch (Genjutsu patch)
    },
    'back': {
        'attacker_stun',            # BattleProcessor, defender back item branch (3.3 code, unused by 3.3 items)
        'attacker_bleeding',        # same branch (Genjutsu patch)
        'attacker_blind',           # same branch (Genjutsu patch)
        'chaos_percent',            # same branch, chaos on the attacker (Genjutsu patch)
        'attacker_weaken', 'attacker_weaken_fix_num', 'attacker_slow', 'attacker_numb',   # same (Genjutsu patch)
        'guard_below_damage',       # BattleProcessor damage taken, back item branch (Genjutsu patch)
    },
    'accessory': {
        'effect_max_cp_present',    # Formula.calcCP, accessory branch
        'effect_max_hp_fix_num',    # Formula.calcHP, accessory branch (Genjutsu patch)
        'backitem_guard',           # BattleProcessor damage taken, accessory branch (Genjutsu patch)
        'ignore_block_damage',      # BattleProcessor damage taken: skips the defender's guards (Genjutsu patch)
        'attacker_bleeding',        # BattleProcessor, defender accessory branch (Genjutsu patch)
    },
}


# ---------------------------------------------------------------------------------------------
# Skills. Read off the 551 jutsu both games have under the same name (same amounts, 3.3 durations
# one turn longer). 3.3 gives a skill one effect; the other Ninja Sage effects go in gj_effects,
# applied by the same code (patches/code_library/ninjasaga/battle/BattleProcessor.as).
SKILL = {
    ('stun', 'enemy', '*'): 'stun',
    ('bleeding', 'enemy', '*'): 'bleeding',
    ('blind', 'enemy', '*'): 'blind',
    ('weaken', 'enemy', 'percent'): 'fear_weaken',
    ('weaken', 'enemy', 'number'): 'pet_weaken_fix_num',
    ('restriction', 'enemy', '*'): 'bundle',
    ('burn', 'enemy', '*'): 'burn',
    ('burning', 'enemy', '*'): 'burning',
    ('flaming', 'enemy', '*'): 'flame',
    ('chaos', 'enemy', '*'): 'chaos',
    ('poison', 'enemy', '*'): 'poison',
    ('dark_curse', 'enemy', '*'): 'dark_curse',
    ('theft', 'enemy', '*'): 'theft_hp',
    ('prison', 'enemy', '*'): 'colliding_wave',
    ('meridian_seal', 'enemy', '*'): 'meridians_seal',
    ('disorient', 'enemy', '*'): 'pet_disoriented',
    ('numb', 'enemy', '*'): 'dodge_reduction',
    ('slow', 'enemy', '*'): 'reduce_defender_agility',          # skill switch: reduce_agility on the target
    ('internal_injury', 'enemy', '*'): 'battle_internal_injury',
    ('darkness', 'enemy', '*'): 'effect_darkness',
    ('muddy', 'enemy', '*'): 'reduce_purify_chance',
    ('frozen', 'enemy', 'percent'): 'fear_weaken',               # "Frozen reduces damage made by x%"
    ('cp_drain', 'enemy', 'percent'): 'burn_cp',                 # x% of max CP
    ('drain_HpCp', 'enemy', '*'): 'drain_hp_cp',
    ('debuff_resist', 'self', '*'): 'pet_debuff_resist',
    ('increase_agility', 'self', '*'): 'agility_bonus',
    ('insta_reduce_max_hp', 'enemy', 'percent'): 'burn_hp',
    ('insta_reduce_max_hp', 'enemy', 'number'): 'burn_hp_fix_num',
    ('insta_reduce_max_cp', 'enemy', 'percent'): 'burn_cp',
    ('insta_reduce_max_cp', 'enemy', 'number'): 'burn_cp_fix_num',
    ('current_cp_drain', 'enemy', '*'): 'drain_chakra',
    ('reduce_hp', 'enemy', 'number'): 'damage_hp_fix_num',
    ('reduce_hp', 'enemy', 'percent'): 'burn',                 # x% HP lost every turn, as burn
    ('petrify', 'enemy', '*'): ('effect_petrification', 'hundred'),
    ('disperse', 'enemy', '*'): ('clear_buff', 'chance'),     # 3.3 keeps the chance in amount
    ('heal', 'self', '*'): 'heal',
    ('power_up', 'self', 'percent'): 'damage_bonus',
    ('power_up', 'self', 'number'): 'dmgbonus_fix_num',
    ('protection', 'self', '*'): 'damage_reduction',
    ('reflexes', 'self', '*'): 'dodge_bonus',
    ('concentration', 'self', '*'): 'critical_chance_bonus',
    ('regenHP', 'self', 'percent'): 'heal_overtime',
    ('regenHP', 'self', 'number'): 'heal_overtime_fix_num',
    ('stealth', 'self', '*'): 'among_rocks',
    ('rapid_cooldown', 'self', '*'): 'cooldown_reduction',
    ('rage', 'self', '*'): 'berserker_mode',
    ('lightning_armor', 'self', '*'): 'thunderstorm_mode',
    ('cp_shield', 'self', '*'): 'mana_shield',
    ('purify', 'self', '*'): 'gj_purify',                    # clear own debuffs (BattleProcessor patch)
    # Ninja Sage-only names with a 3.3 type that does the same (checked in BattleProcessor)
    ('blaze', 'enemy', '*'): 'burn',                          # x% HP lost every turn
    ('burningX', 'enemy', '*'): 'burning',
    ('instant_reduce_hp', 'enemy', 'percent'): 'burn_hp',
    ('instant_reduce_hp', 'enemy', 'number'): 'burn_hp_fix_num',
    ('reduceCP', 'enemy', '*'): 'burn_cp',
    ('reduce_hp_cp', 'enemy', '*'): 'reduce_hp_cp',
    ('negate', 'enemy', '*'): 'clear_buff_no_random',         # every positive status removed
    ('dismantle', 'enemy', '*'): 'dismantle',
    ('sleep', 'enemy', '*'): 'sleep',                         # hitTarget debuff (skill's own effect only)
    ('chill', 'enemy', '*'): 'reduce_defender_agility',
    ('covid', 'enemy', '*'): 'poison',
    ('energize', 'self', '*'): 'pet_energize',                # crit/dodge/combustion/purify/reactive +x% (read as a buff)
    ('attention', 'self', '*'): 'pet_attention',              # accuracy +x% (read as a buff)
    ('serene_mind', 'self', '*'): 'serene_mind',              # attacks rebound (read as a buff)
    ('hpcp_up', 'self', '*'): 'heal',
}
# Types no 3.3 skill carries but processDamage applies to the target (checked in the client source).
SKILL_CODE_VERIFIED = {'poison', 'pet_weaken_fix_num', 'reduce_defender_agility', 'burn', 'burn_hp_fix_num', 'reduce_hp_cp',
                       'clear_buff_no_random', 'dismantle', 'sleep'}
SKILL_PASSIVE = {'gj_purify', 'drain_hp_cp', 'heal', 'burn_hp', 'burn_hp_fix_num', 'burn_cp', 'burn_cp_fix_num', 'drain_chakra', 'clear_buff',
                 'cooldown_reduction', 'clear_buff_no_random'}


def port_skill_effects(effects):
    """Ninja Sage skill effects -> ([3.3 effects], [left out]). Same conversions as equipment."""
    out, left = [], []
    for e in effects or []:
        t = lookup(SKILL, e)
        if t is None:
            left.append(e)
            continue
        amount = abs(float(e.get('amount') or e.get('amount_cp') or e.get('amount_hp') or 0))
        chance = int(e.get('chance') or 100)
        if isinstance(t, tuple):
            t, how = t
            if how == 'chance':
                amount, chance = chance, 100
            elif how == 'hundred':
                amount = 100
        d = int(e.get('duration') or 0)
        d = 0 if t in SKILL_PASSIVE else (d + 1 if d > 0 else 0)
        amount = int(amount) if float(amount).is_integer() else amount
        out.append({'type': t, 'duration': d, 'amount': amount, 'chance': chance,
                    'target': e.get('target') or 'enemy',
                    'calc': CALC_TYPOS.get(e.get('calc_type') or '', e.get('calc_type') or '')})
    return out, left

# Two Ninja Sage effects that 3.3 has as one combined type: (first, second) -> (type, which effect
# gives amount, which gives duration), read off the same-name pairs.
SKILL_COMBINED = {
    ('bleeding', 'stun'): ('bleeding_stun', 0, 0),
    ('disperse', 'stun'): ('clearbuff_stun', 1, 1),
    ('disperse', 'numb'): ('clearbuff_dodgereduction', 1, 1),
    ('disperse', 'disorient'): ('clear_buff_n_disoriented', 1, 1),
    ('disperse', 'reduce_hp_cp'): ('clearbuff_reduce_hp_cp', 1, 1),
    ('insta_reduce_max_hp', 'internal_injury'): ('burn_hp_n_internal_injury', 0, 1),
    ('burning', 'muddy'): ('reduce_purify_n_burning', 0, 0),
    ('rapid_cooldown', 'reflexes'): ('dodge_bonus_n_cd_reduction', 1, 1),
    ('regenHP', 'debuff_resist'): ('heal_overtime', 0, 0),
    ('blind', 'bleeding'): ('blind_n_bleeding', 0, 0),
    ('chaos', 'bleeding'): ('chaos_n_bleeding', 0, 0),
    ('internal_injury', 'bleeding'): ('internal_injury_bleeding', 1, 1),
    ('internal_injury', 'chaos'): ('internal_injury_chaos', 0, 0),
    ('fear', 'weaken'): ('fear_weaken', 1, 1),
}


def combined_skill_effect(effects):
    """Two raw Ninja Sage effects -> one 3.3 effect, or None."""
    if len(effects) != 2:
        return None
    names = (effects[0].get('effect'), effects[1].get('effect'))
    for order in (names, names[::-1]):
        if order in SKILL_COMBINED:
            t, ai, di = SKILL_COMBINED[order]
            pair = effects if order == names else effects[::-1]
            if any(int(e.get('chance') or 100) < 100 for e in pair):
                return None
            a = pair[ai]
            amount = abs(float(a.get('amount') or a.get('amount_cp') or a.get('amount_hp') or 0))
            d = int(pair[di].get('duration') or 0)
            return {'type': t, 'duration': d + 1 if d > 0 else 0, 'amount': int(amount) if amount.is_integer() else amount}
    return None
