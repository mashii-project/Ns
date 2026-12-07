# Ports the Ninja Sage items 3.3 does not have (out/new-items.json from diff-items.mjs):
#   - converts their SWFs (swf_convert.py) into client/ns-port/swf/items/, a build source root;
#   - writes their data in the 3.3 format for the client (client/ns-port/data/items.json, put
#     into data_library_en.swf by the client build) and the server (gamedata/ns/*.json).
# Ninja Sage numbers are moved to a range 3.3 does not use (20000+), so ids and files never clash.
#   python tools/ninjasage/port_items.py [--categories set,hair] [--only set_2401_0,hair_8004_1]
import argparse
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from swf_convert import convert  # noqa: E402
from effects import CODE_VERIFIED, port_effects  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
NS_ITEMS = os.environ.get('NS_ITEMS', r'C:\Genjutsu\sources\ninja-sage\client\items')
OUT_SWF = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'items')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
OUT_SERVER = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns')
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
BASE = 20000
CONVERTER = '2'   # bump to reconvert every file

SET_PARTS = ['back', 'icon', 'left_hand', 'left_lower_arm', 'left_lower_leg', 'left_shoe', 'left_upper_arm',
             'left_upper_leg', 'lower_body', 'right_hand', 'right_lower_arm', 'right_lower_leg', 'right_shoe',
             'right_upper_arm', 'right_upper_leg', 'skirt', 'upper_body']
PARTS = {'set': SET_PARTS, 'hair': ['hair', 'icon'], 'wpn': ['weapon', 'icon'],
         'back': ['back_item', 'icon'], 'accessory': ['accessory', 'icon']}


def sha1(s):
    return hashlib.sha1(s.encode('utf-8')).hexdigest()


def num(x):
    try:
        return int(x or 0)
    except (TypeError, ValueError):
        return 0


def rarity(x):
    if num(x.get('price_tokens')) > 0:
        return 5
    if num(x.get('price_gold')) > 0:
        return 1
    return 6   # event / clan / package reward


def vendor(x):
    return bool(x.get('buyable')) and (num(x.get('price_tokens')) > 0 or num(x.get('price_gold')) > 0)


def split_id(ns_id):
    """'set_2401_0' -> ('set', 2401, 0); 'wpn_16' -> ('wpn', 16, None)."""
    parts = ns_id.split('_')
    cat = parts[0]
    n = int(parts[1])
    g = int(parts[2]) if len(parts) > 2 else None
    return cat, n, g


def common(x):
    return {
        'name': x.get('name') or '',
        'description': x.get('description') or x.get('name') or '',
        'level': max(1, num(x.get('level'))),
        'premium': bool(x.get('premium')),
        'vendor': vendor(x),
        'rarity': rarity(x),
        'forge_material': {'material': ''},
        'forge_base': 0,
        'forge_group_id': 0,
        'relate_set': '',
    }


def port_set(x, n, g):
    nid = BASE + n * 2 + g
    d = {'id': f'set{nid}', 'gold': num(x.get('price_gold')), 'crystal': num(x.get('price_tokens')),
         'prestige': num(x.get('price_prestige')), 'pvp_point': num(x.get('price_pvp')),
         'merit': num(x.get('price_merit')), 'type': 0, 'swfName': f'set_{BASE + n}_{g}', 'expiry_day': 0,
         'sellable': bool(x.get('sellable'))}
    d.update(common(x))
    return ('body_set_boy' if g == 0 else 'body_set_girl'), d, d['swfName']


def port_hair(x, n, g):
    nid = BASE + n * 2 + g
    d = {'id': f'hair{nid}', 'gold': num(x.get('price_gold')), 'token': num(x.get('price_tokens')),
         'swfName': f'{BASE + n}_{g}', 'gender': g, 'is_new': 1, 'is_limited': 0}
    d.update(common(x))
    return 'hair', d, 'hair_' + d['swfName']


def values(j):
    return j if isinstance(j, list) else list(j.values())


# Effects per Ninja Sage id, and the effect types the 3.3 battle code reads for each kind of item
# (the types 3.3's own items of that kind carry).
NS_EFFECTS = {}
KNOWN = {}
for _cat, _fx, _ours in (('wpn', 'weapon-effect', 'weapons'), ('back', 'back_item-effect', 'back_items'),
                         ('accessory', 'accessory-effect', 'accessories')):
    NS_EFFECTS[_cat] = {x['id']: x.get('effects') or []
                        for x in values(json.load(open(os.path.join(NS_DATA, _fx + '.json'), encoding='utf-8')))}
    KNOWN[_cat] = {e['type'].strip() for x in values(json.load(open(os.path.join(OURS, _ours + '.json'), encoding='utf-8')))
                   for e in x.get('effect') or []} | CODE_VERIFIED[_cat]
DEFERRED = []   # items whose effects 3.3 cannot run yet: art converted, data left out


def equipment(x, cat):
    """3.3 effects of a Ninja Sage weapon / back item / accessory, or None when one has no 3.3 type."""
    effects, left = port_effects(cat, NS_EFFECTS[cat].get(x['id'], []))
    # "ns_" effects run with Ninja Sage's rules (BattleProcessor gjNs*), the rest as 3.3 types
    left += [e for e in effects if e['type'] not in KNOWN[cat] and not e['type'].startswith('ns_')]
    if left:
        DEFERRED.append({'id': x['id'], 'name': x.get('name'),
                         'missing': sorted({str(e.get('effect') or e.get('type')) for e in left})})
        return None
    return effects


def port_weapon(x, n, g):
    effects = equipment(x, 'wpn')
    if effects is None:
        return None
    anim = x.get('attack_type') if str(x.get('attack_type', '')).startswith('attack_') else 'attack_01'
    d = {'id': f'wpn{BASE + n}', 'gold': num(x.get('price_gold')), 'crystal': num(x.get('price_tokens')),
         'prestige': num(x.get('price_prestige')), 'pvp_point': num(x.get('price_pvp')),
         'merit': num(x.get('price_merit')), 'sellable': bool(x.get('sellable')), 'damage': num(x.get('damage')),
         'swfName': f'wpn_{BASE + n}', 'agility': 0, 'dodge': 0, 'critical': 0, 'animation': anim,
         'expiry_hour': 0, 'expiry_group_id': 0, 'effect': effects, 'extra_effect': None}
    d.update(common(x))
    return 'weapon', d, d['swfName']


def port_back(x, n, g):
    effects = equipment(x, 'back')
    if effects is None:
        return None
    d = {'id': f'back{BASE + n}', 'gold': num(x.get('price_gold')), 'crystal': num(x.get('price_tokens')),
         'prestige': num(x.get('price_prestige')), 'pvp_point': num(x.get('price_pvp')),
         'merit': num(x.get('price_merit')), 'sellable': bool(x.get('sellable')), 'damage': 0,
         'swfName': f'back_{BASE + n}', 'agility': 0, 'dodge': 0, 'critical': 0, 'animation': '',
         'effect': effects, 'extra_effect': None, 'expiry_hour': 0, 'expiry_group_id': 0}
    d.update(common(x))
    return 'back_item', d, d['swfName']


def port_accessory(x, n, g):
    effects = equipment(x, 'accessory')
    if effects is None:
        return None
    d = {'id': f'acsy{BASE + n}', 'gold': num(x.get('price_gold')), 'crystal': num(x.get('price_tokens')),
         'prestige': num(x.get('price_prestige')), 'pvp_point': num(x.get('price_pvp')),
         'merit': num(x.get('price_merit')), 'sellable': bool(x.get('sellable')), 'damage': 0,
         'swfName': f'acsy_{BASE + n}', 'agility': 0, 'animation': '', 'effect': effects, 'extra_effect': None}
    d.update(common(x))
    return 'accessory', d, d['swfName']


PORTERS = {'set': port_set, 'hair': port_hair, 'wpn': port_weapon, 'back': port_back, 'accessory': port_accessory}
CLIENT_KEYS = ['weapon', 'back_item', 'accessory', 'body_set_boy', 'body_set_girl', 'hair']
SERVER_FILES = {'weapon': 'weapons', 'back_item': 'back_items', 'accessory': 'accessories',
                'body_set_boy': 'body_sets_boy', 'body_set_girl': 'body_sets_girl', 'hair': 'hairs'}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--categories', default='set,hair')
    ap.add_argument('--only', default='')
    a = ap.parse_args()
    cats = a.categories.split(',')
    only = set(filter(None, a.only.split(',')))
    new = json.load(open(os.path.join(HERE, 'out', 'new-items.json'), encoding='utf-8'))

    data = {k: {} for k in CLIENT_KEYS}
    if os.path.exists(OUT_DATA):     # keep earlier categories when porting one at a time
        data.update(json.load(open(OUT_DATA, encoding='utf-8')))
    keys = {'set': ['body_set_boy', 'body_set_girl'], 'hair': ['hair'], 'wpn': ['weapon'],
            'back': ['back_item'], 'accessory': ['accessory']}
    if not only:                      # a full run of a category replaces its earlier data
        for cat in cats:
            for k in keys[cat]:
                data[k] = {}
    converted = skipped = failed = 0
    for cat in cats:
        for x in new.get(cat, []):
            if only and x['id'] not in only:
                continue
            src = os.path.join(NS_ITEMS, x.get('file') or '')
            if not x.get('file') or not os.path.exists(src):
                continue
            c, n, g = split_id(x['id'])
            ported = PORTERS[cat](x, n, g)
            swf = ported[2] if ported else {'wpn': 'wpn_', 'back': 'back_', 'accessory': 'acsy_'}[cat] + str(BASE + n)
            dst = os.path.join(OUT_SWF, swf + '.swf')
            stamp = dst + '.v'
            fresh = (os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == CONVERTER
                     and os.path.getmtime(dst) >= os.path.getmtime(src))
            if fresh:
                skipped += 1
            else:
                try:
                    parts = PARTS[cat] + (['back_hair'] if cat == 'hair' and g == 1 else [])   # girls' hair
                    convert(src, dst, parts)
                    with open(stamp, 'w') as f:
                        f.write(CONVERTER)
                    converted += 1
                except Exception as e:   # broken source file: leave the item out
                    print('skip', x['id'], e)
                    failed += 1
                    continue
            if ported:
                key, d, _ = ported
                d['hash'] = sha1(d['id'] + d['name'] + d['swfName'])
                data[key][d['id']] = d

    os.makedirs(os.path.dirname(OUT_DATA), exist_ok=True)
    with open(OUT_DATA, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    os.makedirs(OUT_SERVER, exist_ok=True)
    for key, name in SERVER_FILES.items():
        with open(os.path.join(OUT_SERVER, name + '.json'), 'w', encoding='utf-8') as f:
            json.dump(data[key], f, ensure_ascii=False, indent=1)
    if DEFERRED:
        with open(os.path.join(HERE, 'out', 'deferred-effects.json'), 'w', encoding='utf-8') as f:
            json.dump(DEFERRED, f, ensure_ascii=False, indent=1)
    print(f'converted {converted}, unchanged {skipped}, failed {failed}, waiting for effects {len(DEFERRED)};',
          ', '.join(f'{k} {len(v)}' for k, v in data.items()))


if __name__ == '__main__':
    main()
