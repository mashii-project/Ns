# Ninja Sage's Crew data (game_data "crew" and "shop".crew) in our ids, for the server's Crew
# (App\Game\Crew) and the client's crew screens: server/storage/app/gamedata/ns/crew.json.
#   - NS items ported by port_items.py: 20000 + n (gendered sets/hairs: 20000 + 2n + gender, the
#     boy id is stored; the server picks the ninja's version);
#   - NS materials 3.3 already has keep their number (material_939 -> item939 Vitality Gourd);
#   - NS enemies: enemy_ids.json, or 3.3's own enemy<n>;
#   - the Crew Shop adds 3.3's own merit items (its 2015 crew season: wpn1173, back532, back533).
#   python tools/ninjasage/port_crew.py
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.path.join(ROOT, 'sources', 'ninja-sage', 'game_data', '56')
GAMEDATA = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
OUT = os.path.join(GAMEDATA, 'ns', 'crew.json')
BASE = 20000

# 3.3's own items sold for merit (the client's data has their merit price)
OWN_SHOP = ['wpn1173', 'back532', 'back533']

BUILDINGS = {'KushiDangoBtn': 'kushi_dango', 'teahouseBtn': 'tea_house', 'bathhouseBtn': 'bath_house', 'trainingBtn': 'training_centre'}


def load(path):
    return json.load(open(path, encoding='utf-8'))


def ours():
    files = {'wpn': 'weapons.json', 'back': 'back_items.json', 'acsy': 'accessories.json', 'set': 'body_sets_boy.json',
             'hair': 'hairs.json', 'item': 'items.json', 'skill': 'skills.json', 'enemy': 'enemies.json'}
    known = {}
    for prefix, f in files.items():
        ids = set()
        for root in (GAMEDATA, os.path.join(GAMEDATA, 'ns')):
            p = os.path.join(root, f)
            if os.path.exists(p):
                ids |= set(load(p).keys())
        known[prefix] = ids
    return known


def our_item(ns_id, known):
    """'wpn_4037' -> 'wpn24037', 'set_8001_%s' -> 'set36002', 'material_939' -> 'item939'."""
    parts = ns_id.replace('%s', '0').split('_')
    cat, n = parts[0], int(parts[1])
    if cat == 'material':
        own = f'item{n}'
        return own if own in known['item'] else f'item{BASE + n}'
    prefix = {'wpn': 'wpn', 'back': 'back', 'accessory': 'acsy', 'skill': 'skill', 'set': 'set', 'hair': 'hair'}[cat]
    nid = BASE + 2 * n if cat in ('set', 'hair') else BASE + n
    out = f'{prefix}{nid}'
    if out not in known[prefix]:
        raise SystemExit(f'{ns_id} -> {out} is not in our data (port it with port_items.py first)')
    return out


def main():
    known = ours()
    library = {x['id']: x for x in load(os.path.join(NS_DATA, 'library.json')) if isinstance(x, dict) and 'id' in x}

    def own_price(item):
        files = {'wpn': 'weapons.json', 'bac': 'back_items.json'}
        return int(load(os.path.join(GAMEDATA, files[item[:3]]))[item].get('merit') or 0)

    ns = {e['id']: e['data'] for e in load(os.path.join(NS_DATA, 'gamedata.json')) if isinstance(e, dict) and 'id' in e}
    crew, shop = ns['crew'], ns['shop']['crew']
    enemy_ids = load(os.path.join(HERE, 'enemy_ids.json'))

    def enemy(ns_id):
        mapped = enemy_ids.get(ns_id)
        out = f'enemy{mapped}' if mapped else 'enemy' + ns_id.split('_')[1]
        if out not in known['enemy']:
            raise SystemExit(f'{ns_id} -> {out} is not in our enemies')
        return out

    data = {
        'buildings': {BUILDINGS[k]: {'button': k, 'name': b['name'], 'price': b['price'], 'amount': b['amount'],
                                     'description': b['description'].strip()} for k, b in crew['building'].items()},
        'castles': crew['castle'],
        'bosses': [{'enemy': enemy(b['id'][0]), 'name': b['name'], 'description': b['description'], 'levels': b['levels'],
                    'bg': b['background']} for b in crew['boss']],
        'rewards': {phase: [our_item(i, known) for i in items] for phase, items in crew['rewards'].items()},
        'minigame_rewards': [our_item(i, known) for i in crew['minigame_rewards']],
        'token_pool': crew['token_pool'],
        # [{item, merit}]: Ninja Sage's price_merit, then 3.3's own merit items at their 3.3 price
        'shop': [{'item': our_item(i, known), 'merit': int(library[i.replace('%s', '0')].get('price_merit') or 0)}
                 for key in ('weapons', 'sets', 'hairs', 'backs', 'accs', 'items', 'essentials', 'skills') for i in shop.get(key, [])]
                + [{'item': i, 'merit': own_price(i)} for i in OWN_SHOP],
    }
    bad = [s['item'] for s in data['shop'] if s['merit'] <= 0]
    if bad:
        raise SystemExit(f'no merit price: {bad}')
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=1)
    print(OUT, len(data['shop']), 'shop items,', len(data['bosses']), 'bosses')


if __name__ == '__main__':
    sys.exit(main())
