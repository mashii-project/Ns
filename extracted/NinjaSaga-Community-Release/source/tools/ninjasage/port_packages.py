# Ninja Sage's real-money package sets (game_data "shangri-la": the packages its ElementalArsPackage
# screen sells) with our item ids, for the server (App\Support\StorePackages):
#   python tools/ninjasage/port_packages.py   -> server/storage/app/gamedata/ns/packages.json
# Per package: name, Ninja Sage's price text, tokens, emblem, items (the Store's bonus items; hair
# and costumes as the boy's, the server gives each ninja its own gender's) and outfits (preview).
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import port_events as pe  # noqa: E402

SETS = ['shangri-la']
OUT = os.path.join(pe.OURS, 'packages.json')
TABS = ['hair', 'set', 'back', 'weapon', 'accessory', 'pet', 'skill']


def ours(ns_ids):
    out = []
    for x in ns_ids or []:
        if not x:
            continue
        r = pe.reward(x)
        if not r:
            raise SystemExit(f'{x}: not ported')
        out.append(r)
    return out


def main():
    data = {x['id']: x['data'] for x in json.load(open(os.path.join(pe.NS_DATA, 'gamedata.json'), encoding='utf-8'))}
    out = {}
    for key in SETS:
        packages = []
        for p in data[key]['packages']:
            tokens, emblem, items = 0, False, []
            for r in p['rewards']:
                if r == 'emblem':
                    emblem = True
                elif r.startswith('tokens_'):
                    tokens += int(r.split('_')[1])
                else:
                    items += ours([r])
            packages.append({'name': p['name'], 'ns_price': p['price'], 'tokens': tokens, 'emblem': emblem, 'items': items,
                             'outfits': {t: ours(p['outfits'].get(t)) for t in TABS}})
        out[key] = packages
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out, f, ensure_ascii=False, indent=1)
    print(OUT, {k: len(v) for k, v in out.items()})


if __name__ == '__main__':
    main()
