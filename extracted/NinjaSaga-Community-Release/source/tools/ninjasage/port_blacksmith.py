# Ports Ninja Sage's Blacksmith (Panels.Blacksmith; recipes in its client, Storage/BlacksmithData.as) to
# App\Game\Ui\Panels\Blacksmith. It is 3.3's own Blacksmith House ("Upgrade your weapons with magatama or
# Tokens here!"), which 3.3 later dropped for the Material House: nearly all of its weapons are 3.3's own
# (by name), the rest our ports, and its six magatama are 3.3's materials item904-909 (same names).
# The client's list is the game's own (the old server's copy differs in one price).
#   python tools/ninjasage/port_blacksmith.py   -> server/storage/app/gamedata/ns/blacksmith.json
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import port_events as pe  # noqa: E402

SRC = os.path.join(pe.ROOT, 'sources', 'decompiled', 'nsclient', 'scripts', 'Storage', 'BlacksmithData.as')
GAMEDATA = os.path.join(pe.ROOT, 'server', 'storage', 'app', 'gamedata')
OUT = os.path.join(GAMEDATA, 'ns', 'blacksmith.json')


def recipes():
    """[(ns weapon, {req_weapon, mats: {material: n}, gold, tokens})] in the screen's order."""
    src = open(SRC, encoding='utf-8').read()
    order = json.loads(re.search(r'weaponList:\* = (\[.*?\]);', src).group(1))
    found = {}
    for part in src.split('case "')[1:]:
        wid = part.split('"', 1)[0]

        def get(key):
            return re.search(re.escape(key) + r' = (.*?);', part).group(1)

        found[wid] = {
            'req_weapon': json.loads(get('_loc2_.req_weapon')),
            'mats': dict(zip(json.loads(get('_loc2_.item_materials')), (int(x) for x in json.loads(get('_loc2_.item_mat_price'))))),
            'gold': int(get('_loc2_.gold_price')),
            'tokens': int(get('_loc2_.token_price')),
        }
    return [(w, found[w]) for w in order]


def main():
    with open(os.path.join(GAMEDATA, 'items.json'), encoding='utf-8') as f:
        items = {str(v.get('name', '')).strip().lower(): k for k, v in json.load(f).items()}
    magatama = ['material_0%d' % i for i in range(1, 7)]
    mat_ids = {m: items.get(pe.NS_NAMES.get(m, '')) for m in magatama}
    missing = [m for m, k in mat_ids.items() if not k]
    if missing:
        sys.exit('no 3.3 item for ' + ', '.join(missing))

    out, skipped = [], []
    for wid, r in recipes():
        weapon, req = pe.reward(wid), pe.reward(r['req_weapon'])
        if not weapon or not req:
            skipped.append(wid)
            continue
        out.append({'weapon': weapon, 'req': req, 'mats': {mat_ids[m]: n for m, n in r['mats'].items()},
                    'gold': r['gold'], 'tokens': r['tokens']})
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump({'magatama': [mat_ids[m] for m in magatama], 'recipes': out}, f, indent=1)
    print(f'{len(out)} recipes -> {os.path.relpath(OUT, pe.ROOT)}' + (f' (skipped {skipped})' if skipped else ''))


if __name__ == '__main__':
    main()
