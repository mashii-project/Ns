# Ports Ninja Sage's Dragon Hunt and Dragon Gacha (game_data: dragon_hunt, dragon_gacha) to
# App\Game\Ui\Panels\DragonHunt / DragonGacha. Dragon Hunt is 3.3's own Easter dragon hunt: the five
# dragons (enemy338-342), their Dragon Balls (item775-809), Seal Reel (item774), Futomaki Sushi
# (item92), Dragon Coins (item773) and the dragon pets are all 3.3's, so Ninja Sage's ids are moved
# to 3.3's by name first, then to our ported ids (port_events.reward).
#   python tools/ninjasage/port_dragon.py   -> server/storage/app/gamedata/ns/dragon.json
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import port_events as pe  # noqa: E402

GAMEDATA = os.path.join(pe.ROOT, 'server', 'storage', 'app', 'gamedata')
OUT = os.path.join(GAMEDATA, 'ns', 'dragon.json')
# Ninja Sage's battle items under other names in 3.3
RENAMED = {'item_52': 'item774', 'item_54': 'item92', 'material_773': 'item773'}


def norm(name):
    s = str(name or '').lower().replace('level', 'lv')
    s = re.sub(r'\((i|ii|iii|iv|v)\)', '', s)
    return re.sub(r'[^a-z0-9]', '', s)


def load_old():
    """3.3's own ids by (category, normalized name)."""
    out = {}
    for cat, f in (('item', 'items'), ('skill', 'skills'), ('wpn', 'weapons'), ('back', 'back_items'),
                   ('accessory', 'accessories'), ('set', 'body_sets_boy'), ('hair', 'hairs'), ('pet', 'pets')):
        with open(os.path.join(GAMEDATA, f + '.json'), encoding='utf-8') as fh:
            data = json.load(fh)
        for k, v in (data.items() if isinstance(data, dict) else [(x['id'], x) for x in data]):
            if int(v.get('gender') or 0) == 0 and v.get('name'):
                out.setdefault((cat, norm(v['name'])), k if not str(k).isdigit() else f'pet{k}')
    return out


OLD = load_old()
NS_NAMES = {}
for _f in ('library', 'skills', 'pet'):
    with open(os.path.join(pe.NS_DATA, _f + '.json'), encoding='utf-8') as _fh:
        NS_NAMES.update({x['id']: x.get('name', '') for x in json.load(_fh) if isinstance(x, dict) and 'id' in x})


def ours(ns_id):
    """Our reward code for a Ninja Sage id, or None."""
    if ns_id in RENAMED:
        return RENAMED[ns_id]
    m = re.match(r'^tokens_(\d+)$', ns_id)
    if m:
        return 'token' + m[1]
    if ns_id == 'tokens_':
        return None
    cat = ns_id.split('_')[0]
    cat = {'material': 'item', 'essential': 'item'}.get(cat, cat)
    name = NS_NAMES.get(ns_id.replace('_%s', '_0'), '')
    hit = OLD.get((cat, norm(name)))
    if hit:
        return hit
    if cat == 'pet' and ns_id in pe.PET_IDS:
        return f'pet{pe.PET_IDS[ns_id]}'
    return pe.reward(ns_id)


def pool(ids):
    out = []
    for x in ids:
        r = ours(x)
        if r and r not in out:
            out.append(r)
    return out


def main():
    ns = {e['id']: e['data'] for e in json.load(open(os.path.join(pe.NS_DATA, 'gamedata.json'), encoding='utf-8'))}
    hunt, gacha = ns['dragon_hunt'], ns['dragon_gacha']
    bosses = []
    for b in hunt['bosses']:
        enemy = pe.enemy(b['id'][0])
        balls = [ours(x) for x in b['requirement']]
        rewards = [ours(x) for x in b['rewards']]
        if not enemy or None in balls or not rewards[0]:
            raise SystemExit(f"{b['name']}: not every part is in 3.3 ({enemy}, {balls}, {rewards})")
        bosses.append({'name': b['name'], 'enemy': enemy, 'levels': b.get('levels', [0, 5]), 'balls': balls,
                       'pet': rewards[0], 'drops': [r for r in rewards[1:] if r]})
    out = {
        'bosses': bosses,
        'pets': {rank: pool(ids) for rank, ids in hunt['pets'].items()},
        'gacha': {tier: pool(gacha[tier]) for tier in ('top', 'mid', 'common')},
    }
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump(out, f, indent=1)
    for b in bosses:
        print(f"{b['name']:24} {b['enemy']:9} {b['pet']:7} balls {b['balls'][0]}..{b['balls'][-1]} drops {b['drops']}")
    print('pets', {k: len(v) for k, v in out['pets'].items()}, 'gacha', {k: len(v) for k, v in out['gacha'].items()},
          'of', {k: len(gacha[k]) for k in ('top', 'mid', 'common')})
    missing = [x for t in ('top', 'mid', 'common') for x in gacha[t] if not ours(x)]
    print('left out', missing)
    print('->', OUT)


if __name__ == '__main__':
    main()
