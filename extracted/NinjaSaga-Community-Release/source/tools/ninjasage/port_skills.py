# Ports the Ninja Sage jutsu 3.3 does not have (by name; elements, taijutsu and genjutsu — bloodline
# and senjutsu skills are separate systems): the SWF becomes a 3.3 skill SWF (skill_convert.py) in
# client/ns-port/swf/skills/, the data goes next to the ported items (key "skill" in
# client/ns-port/data/items.json, server gamedata/ns/skills.json). Ids: Ninja Sage number + 20000.
# Their effects run with Ninja Sage's rules (effects.ns_effect). Skills Ninja Sage ran from special
# code only (no damage, no listed effect) are left out (out/deferred-skills.json).
#   python tools/ninjasage/port_skills.py [--only skill_525,skill_344]
import argparse
import hashlib
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from skill_convert import convert_skill  # noqa: E402
from effects import ns_skill_effects  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
NS_SKILLS = os.environ.get('NS_SKILLS', 'C:/Genjutsu/sources/ninja-sage/client/skills')
OUT_SWF = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'skills')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
OUT_SERVER = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'skills.json')
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'skills.json')
BASE = 20000
CONVERTER = '1'

# Jutsu Ninja Sage runs from special code (no effects in its data) that a ported feature hands out,
# with effects in Ninja Sage's own terms: Divine Tree's Kinjutsu: Sacred Tree Blessing ("heal and
# purify", as its description says), like Ninja Sage's other self heal + purify jutsu.
OWN_EFFECTS = {
    'skill_2254': [
        {'target': 'self', 'type': 'Buff', 'effect': 'purify', 'effect_name': 'Purify', 'duration': 1, 'calc_type': 'number', 'amount': 0, 'chance': 100},
        {'target': 'self', 'type': 'Buff', 'effect': 'heal', 'effect_name': 'Heal', 'duration': 0, 'calc_type': 'percent', 'amount': 30, 'chance': 100},
    ],
}

TYPES = {'1': 'wind', '2': 'fire', '3': 'lightning', '4': 'earth', '5': 'water', '6': 'taijutsu', '7': 'genjutsu'}
TARGETS = {'Single': 0, 'Self': 1, 'All': 2}


def sha1(s):
    return hashlib.sha1(s.encode('utf-8')).hexdigest()


def num(x):
    try:
        return int(x or 0)
    except (TypeError, ValueError):
        return 0


def norm(s):
    return re.sub(r'[^a-z0-9]+', ' ', str(s or '').lower()).strip()


def pos_type(p):
    m = re.match(r'(meele|melee|range)_(\d)', str(p or ''))
    if m:
        return ('melee' if m.group(1) != 'range' else 'range') + m.group(2)
    return 'range3' if p == 'startpos' else 'melee1'


def as3(v):
    """String() of a value the way ActionScript writes it (the client hashes these strings)."""
    if v is True:
        return 'true'
    if v is False:
        return 'false'
    return str(v)


def skill_entry(x, n, effect):
    sid = BASE + n
    d = {
        'id': f'skill{sid}', 'dbid': sid, 'name': x.get('name') or '',
        'gold': num(x.get('price_gold')), 'crystal': num(x.get('price_tokens')), 'prestige': 0, 'pvp_point': 0, 'merit': 0,
        'damage': num(x.get('damage')),
        'rarity': 5 if num(x.get('price_tokens')) > 0 else 1,
        'swfName': f'skill_{sid}', 'description': x.get('description') or '', 'cp': num(x.get('cp_cost')),
        'cooldown': num(x.get('cooldown')), 'posType': pos_type(x.get('attack_hit_position')),
        'tooltip': x.get('description') or '', 'type': TYPES[str(x.get('type'))],
        'effect': effect, 'extra_effect': None, 'level': max(1, num(x.get('level'))),
        'premium': bool(x.get('premium')),
        'vendor': bool(x.get('buyable')) and (num(x.get('price_gold')) > 0 or num(x.get('price_tokens')) > 0),
        'train_time': 0, 'skill_hit_num': 0, 'skill_hit_chance': 0, 'expiry_day': 0, 'depend_skill': 0,
        'special_class': 0, 'skill_cooldown_group': 0, 'target': TARGETS.get(x.get('target'), 0),
        'effect_nature': 0, 'upgrade_skill': 0, 'upgrade_group': 0, 'forge_material': {'material': ''},
        'forge_base': 0, 'forge_group_id': 0,
    }
    if num(x.get('hit_chance')):
        d['gj_hit_chance'] = num(x.get('hit_chance'))   # Ninja Sage: the target's dodge chance minus this
    e = d['effect']
    e['hash'] = sha1(d['id'] + as3(e['type']) + as3(e['duration']) + as3(e['amount']) + d['swfName'])
    d['hash'] = sha1(''.join(as3(d[k]) for k in ('id', 'dbid', 'gold', 'crystal', 'prestige', 'pvp_point', 'merit',
                                                 'damage', 'rarity', 'cp', 'cooldown', 'level', 'premium', 'vendor',
                                                 'train_time')))
    return d


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--only', default='')
    a = ap.parse_args()
    only = set(filter(None, a.only.split(',')))

    def values(j):
        return j if isinstance(j, list) else list(j.values())

    ns = values(json.load(open(os.path.join(NS_DATA, 'skills.json'), encoding='utf-8')))
    fx = {x['skill_id']: x.get('skill_effect') or [] for x in values(json.load(open(os.path.join(NS_DATA, 'skill-effect.json'), encoding='utf-8')))}
    ours_list = values(json.load(open(OURS, encoding='utf-8')))
    ours = {norm(x['name']) for x in ours_list}

    skills, deferred = {}, []
    converted = unchanged = failed = 0
    for x in ns:
        if only and x['id'] not in only:
            continue
        if str(x.get('type')) not in TYPES or norm(x.get('name')) in ours or re.search(r'\btest', str(x.get('name')), re.I):
            continue
        src = os.path.join(NS_SKILLS, x['id'] + '.swf')
        if not os.path.exists(src):
            continue
        n = int(x['id'].split('_')[1])
        swf = f'skill_{BASE + n}'
        dst = os.path.join(OUT_SWF, swf + '.swf')
        stamp = dst + '.v'
        if os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == CONVERTER and os.path.getmtime(dst) >= os.path.getmtime(src):
            unchanged += 1
        else:
            try:
                convert_skill(src, dst, x['id'], swf, x.get('anims') or {})
                open(stamp, 'w').write(CONVERTER)
                converted += 1
            except Exception as e:   # broken source: leave the skill out
                print('skip', x['id'], e)
                failed += 1
                continue
        effects = fx.get(x['id']) or OWN_EFFECTS.get(x['id'], [])
        # every Ninja Sage effect rides in gj_effects as "ns_<name>" with Ninja Sage's numbers; the
        # battle code applies Ninja Sage's rules (BattleProcessor.gjNs*). The 3.3 effect stays empty.
        effect = {'type': '', 'duration': 0, 'amount': 0}
        extras = ns_skill_effects(effects)
        if not extras and not num(x.get('damage')):
            # no damage and no effect: Ninja Sage ran it from special code, nothing to port yet
            deferred.append({'id': x['id'], 'name': x.get('name'), 'effects': ['(special code)']})
            continue
        d = skill_entry(x, n, effect)
        if TARGETS.get(x.get('target'), 0) == 1 and d['damage']:
            # Ninja Sage never damages with a jutsu on oneself (handleDamageAndEffects)
            d['damage'] = 0
            d['hash'] = skill_entry(dict(x, damage=0), n, dict(effect))['hash']
        if extras:
            d['gj_effects'] = extras
        skills[d['id']] = d

    data = json.load(open(OUT_DATA, encoding='utf-8')) if os.path.exists(OUT_DATA) else {}
    data['skill'] = skills
    with open(OUT_DATA, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    with open(OUT_SERVER, 'w', encoding='utf-8') as f:
        json.dump(skills, f, ensure_ascii=False, indent=1)
    with open(os.path.join(HERE, 'out', 'deferred-skills.json'), 'w', encoding='utf-8') as f:
        json.dump(deferred, f, ensure_ascii=False, indent=1)
    print(f'converted {converted}, unchanged {unchanged}, failed {failed}; ported {len(skills)}, waiting for effects {len(deferred)}')


if __name__ == '__main__':
    main()
