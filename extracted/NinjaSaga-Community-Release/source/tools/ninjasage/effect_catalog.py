# Catalog of the Ninja Sage battle effects used by the content ported to 3.3 (jutsu, gear, pets,
# enemies): where each effect is used, its Ninja Sage description and how Genjutsu runs it:
#   ns:rule      - "ns_<name>" with a Ninja Sage rule in the battle code (BattleProcessor gjNs*)
#   ns:3.3=<t>   - "ns_<name>" run as 3.3's own type <t> (same rules: stun, restriction...)
#   ns:none      - "ns_<name>" that carries no rule: Ninja Sage's own client has no code for it
#                  either (only its name/description tables), so it does nothing there too
#   ns:TODO      - "ns_<name>" Ninja Sage runs from code the battle code does not have yet
#   3.3:<t>      - an always-on gear effect as the 3.3 type <t> (the same numbers)
#   MISSING      - a gear effect with neither
#   python tools/ninjasage/effect_catalog.py            -> out/effect-catalog.json + a summary
import collections
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(__file__))
from effects import ACCESSORY, BACK, WEAPON, lookup, ns_gear_effect, ns_skill_effects  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
NS_COMBAT = os.environ.get('NS_COMBAT', os.path.join(ROOT, 'sources', 'decompiled', 'nsclient', 'scripts', 'Combat'))
ENGINE = os.path.join(ROOT, 'tools', 'client-build', 'patches', 'code_library', 'ninjasaga', 'battle', 'BattleProcessor.as')
NS_EFFECTS = json.load(open(os.path.join(HERE, 'data', 'ns-effects.json'), encoding='utf-8'))


def values(j):
    return j if isinstance(j, list) else list(j.values())


def engine_rules():
    """Names the battle code has a Ninja Sage rule for, and the ones it runs as 3.3 types."""
    s = open(ENGINE, encoding='utf-8').read()
    a, b = s.index('GENJUTSU: Ninja Sage battle effects.'), s.index('private function processDamage(')
    block = s[a:b]
    to33 = dict(re.findall(r'"([A-Za-z0-9_]+)":"([a-z_]+)"', block[block.index('GJNS_TO_33'):block.index('};', block.index('GJNS_TO_33'))]))
    names = set(re.findall(r'"([A-Za-z0-9_]+)"', block))
    # rules hooked elsewhere in the battle code: this.gjNsGet(x,"name")
    names |= set(re.findall(r'gjNs\w*\([^;]*?"([A-Za-z0-9_]+)"', s))
    names |= {n[3:] for n in names if n.startswith('ns_')}
    return names, to33


def ns_code_names():
    """Effect names Ninja Sage's combat code (not just its effect tables) refers to."""
    out = set()
    if not os.path.isdir(NS_COMBAT):
        return None
    for f in os.listdir(NS_COMBAT):
        if not f.endswith('.as'):
            continue
        text = open(os.path.join(NS_COMBAT, f), encoding='utf-8', errors='replace').read()
        if f == 'Effects.as':
            # only the rule lists count, not the name/description tables
            text = text[text.index('immediately_affected_effects'):text.index('all_buffs')] + text[text.index('dont_need_show_duration'):]
        out |= set(re.findall(r'"([A-Za-z0-9_]+)"', text))
    return out


def main():
    rules, to33 = engine_rules()
    ns_known = ns_code_names()
    cat = collections.defaultdict(lambda: {'uses': collections.Counter(), 'now': set(), 'examples': []})

    def how(fx):
        if fx is None:
            return 'MISSING'
        t = fx['type']
        if not t.startswith('ns_'):
            return '3.3:' + t
        name = t[3:]
        if fx.get('noop'):
            return 'ns:none'
        if name in to33:
            return 'ns:3.3=' + to33[name]
        if name in rules:
            return 'ns:rule'
        if ns_known is not None and name not in ns_known:
            return 'ns:none'
        return 'ns:TODO'

    def add(kind, e, fx, owner):
        name = e.get('effect')
        if not name:
            return
        c = cat[name]
        c['uses'][kind] += 1
        c['now'].add(how(fx))
        if len(c['examples']) < 3:
            c['examples'].append(f'{owner}: {json.dumps({k: e.get(k) for k in ("target", "calc_type", "amount", "duration", "chance") if e.get(k) is not None})}')

    skills = {x['skill_id']: x.get('skill_effect') or [] for x in values(json.load(open(os.path.join(NS_DATA, 'skill-effect.json'), encoding='utf-8')))}
    names = {x['id']: x.get('name') for x in values(json.load(open(os.path.join(NS_DATA, 'skills.json'), encoding='utf-8')))}
    # jutsu 3.3 already has (same name) are not ported: their effects are 3.3's own
    ported = set(json.load(open(os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'skills.json'), encoding='utf-8')))
    for sid, effs in skills.items():
        if 'skill%d' % (20000 + int(sid.split('_')[1])) not in ported:
            continue
        for e in effs:
            fx = ns_skill_effects([e])
            add('skill', e, fx[0] if fx else None, names.get(sid, sid))
    for f, kind, table in (('weapon-effect.json', 'weapon', WEAPON), ('back_item-effect.json', 'back', BACK), ('accessory-effect.json', 'accessory', ACCESSORY)):
        for x in values(json.load(open(os.path.join(NS_DATA, f), encoding='utf-8'))):
            for e in x.get('effects') or []:
                fx = ns_gear_effect(e)
                if fx == {}:
                    fx = {'type': 'ns_' + e.get('effect'), 'noop': True}
                if fx is None:
                    t = lookup(table, e)
                    t = t[0] if isinstance(t, list) else t
                    fx = {'type': (t[0] if isinstance(t, tuple) else t)} if t else None
                add(kind, e, fx, x.get('id'))
    for p in json.load(open(os.path.join(NS_DATA, 'pet.json'), encoding='utf-8')):
        for a in p.get('attacks', []):
            for e in a.get('effects', []):
                fx = ns_skill_effects([e])
                add('pet', e, fx[0] if fx else None, p['id'])
    for en in json.load(open(os.path.join(NS_DATA, 'enemy.json'), encoding='utf-8')):
        for a in en.get('attacks', []):
            for e in a.get('effects', []):
                fx = ns_skill_effects([e])
                add('enemy', e, fx[0] if fx else None, en['id'])

    out = []
    for name, c in sorted(cat.items(), key=lambda kv: -sum(kv[1]['uses'].values())):
        info = NS_EFFECTS.get(name, {})
        out.append({'effect': name, 'ns_name': info.get('n', ''), 'uses': dict(c['uses']), 'now': sorted(c['now']), 'examples': c['examples']})
    os.makedirs(os.path.join(HERE, 'out'), exist_ok=True)
    json.dump(out, open(os.path.join(HERE, 'out', 'effect-catalog.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    tally = collections.Counter(h.split('=')[0].split(':')[0] + ':' + h.split(':')[1].split('=')[0] if ':' in h else h for x in out for h in x['now'])
    print(f'{len(out)} Ninja Sage effects used: ' + ', '.join(f'{k} {v}' for k, v in sorted(tally.items())))
    for x in out:
        if any(h in ('ns:TODO', 'MISSING') for h in x['now']):
            print('  ', x['effect'], x['now'], x['uses'])


if __name__ == '__main__':
    main()
