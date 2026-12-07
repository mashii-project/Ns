# Ports Ninja Sage's season events (game_data: halloween2025, christmas2025, ...) to the season
# events of App\Game\Ui\Panels\SeasonEvent: bosses, battle milestones, reward preview, training
# jutsu, the season gacha's pools and the event package, with every id moved to ours
# (port_items.py / port_skills.py numbering, enemy_ids.json, pet_ids.json). Items we do not have
# are left out (a milestone gets tokens instead); materials and essentials become Ninja Essences.
#   python tools/ninjasage/port_events.py   -> server/storage/app/gamedata/ns/events.json
import json
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', os.path.join(ROOT, 'sources', 'ninja-sage', 'game_data', '56'))
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns')
OUT = os.path.join(OURS, 'events.json')
BASE = 20000

# our season event (gjui.events key) <- Ninja Sage's event
EVENTS = {
    'ev_halloween': 'halloween2025', 'ev_christmas': 'christmas2025', 'ev_underworld': 'confrontingdeath2025',
    'ev_thanksgiving': 'thanksgiving2025', 'ev_kaiju': 'summer2025', 'ev_yinyang': 'yinyang2025',
    'ev_independence': 'independence2025', 'ev_valentine': 'valentine2025', 'ev_kyunoki': 'phantomkyunoki2026',
    'ev_easter': 'easter2025', 'ev_anniversary': 'anniv2025', 'ev_wmg': 'wmg2025', 'ev_ramadhan': 'ramadhan2025',
}

# Ninja Sage's damage battles (Ramadhan: RamadhanEvent2025.finishBattle with the total damage of the
# ninja's turns, AgilityBarManager.player_turns = 7)
DAMAGE_TURNS = 7


def damage_tiers(boss):
    """The damage each reward needs ("4k" -> 4000), for a boss that pays by damage."""
    out = []
    for r in (boss.get('rewards') or []) if isinstance(boss, dict) else []:
        if isinstance(r, dict) and 'damage' in r:
            m = re.match(r'^(\d+(?:\.\d+)?)\s*([kK]?)$', str(r['damage']).strip())
            if m:
                out.append(int(float(m[1]) * (1000 if m[2] else 1)))
    return sorted(out)

# the reward preview's tabs by id ("wpn_2339" -> weapon) for events that list it flat (World Master Games)
PREVIEW_TABS = {'hair': 'hair', 'set': 'set', 'back': 'back', 'wpn': 'weapon', 'skill': 'skill'}


def load(name):
    with open(os.path.join(OURS, name + '.json'), encoding='utf-8') as f:
        d = json.load(f)
    return set(d.keys()) if isinstance(d, dict) else {x['id'] for x in d}


HAVE = set()
for f in ('skills', 'weapons', 'back_items', 'accessories', 'body_sets_boy', 'hairs', 'enemies'):
    HAVE |= load(f)
with open(os.path.join(OURS, 'pets.json'), encoding='utf-8') as f:
    _pets = json.load(f)
HAVE |= {k if str(k).startswith('pet') else 'pet' + str(k) for k in (_pets.keys() if isinstance(_pets, dict) else [p['id'] for p in _pets])}
ENEMY_IDS = json.load(open(os.path.join(HERE, 'enemy_ids.json'), encoding='utf-8'))
# 3.3's own enemies keep their ids in Ninja Sage (ene_256 = 3.3's Kyunoki's Head = our enemy256)
with open(os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'enemies.json'), encoding='utf-8') as f:
    OLD_ENEMIES = {v['swfName']: k for k, v in json.load(f).items()}
PET_IDS = json.load(open(os.path.join(HERE, 'pet_ids.json'), encoding='utf-8'))
# Ninja Sage materials ported as 3.3 items (port_materials.py): item<20000 + n>
with open(os.path.join(OURS, 'items.json'), encoding='utf-8') as f:
    MATERIAL_ITEMS = set(json.load(f).keys())


def material(ns_id):
    """Our item for a Ninja Sage material port_materials.py ported ('material_2166' -> 'item22166'), or None."""
    m = re.match(r'^material_(\d+)$', str(ns_id))
    ours = f'item{BASE + int(m[1])}' if m else None
    return ours if ours in MATERIAL_ITEMS else None


def _old_items():
    """3.3's own items by (category, name): Ninja Sage still has some of them under other ids
    (Phantom Kyunoki's milestones: set_716 = 3.3's set1312, skill_484 = skill484)."""
    out = {}
    for cat, f in (('skill', 'skills'), ('wpn', 'weapons'), ('back', 'back_items'), ('accessory', 'accessories'),
                   ('set', 'body_sets_boy'), ('hair', 'hairs')):
        with open(os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', f + '.json'), encoding='utf-8') as fh:
            for k, v in json.load(fh).items():
                if int(v.get('gender') or 0) == 0:
                    out.setdefault((cat, str(v.get('name', '')).strip().lower()), k)
    return out


OLD_ITEMS = _old_items()
NS_NAMES = {}
for _f in ('library', 'skills'):
    with open(os.path.join(NS_DATA, _f + '.json'), encoding='utf-8') as _fh:
        NS_NAMES.update({x['id']: str(x.get('name', '')).strip().lower() for x in json.load(_fh) if isinstance(x, dict) and 'id' in x})


def reward(ns_id, qty=1):
    """Our reward code for a Ninja Sage id ('wpn22378', 'gold100000', 'item500_5'), or None."""
    q = max(1, int(qty or 1))
    m = re.match(r'^(gold|tokens|tp|xp|ss)_(\d+)$', ns_id)
    if m:
        return {'tokens': 'token', 'ss': 'sp'}.get(m[1], m[1]) + str(int(m[2]) * q)
    if ns_id.startswith(('material_', 'essential_')):
        return 'item500' + (f'_{q}' if q > 1 else '')          # Ninja Essence
    parts = ns_id.replace('_%s', '_0').split('_')
    cat = parts[0]
    if cat == 'pet':
        ours = f'pet{PET_IDS[ns_id]}' if ns_id in PET_IDS else None
    elif cat in ('set', 'hair') and len(parts) >= 3:
        ours = f'{cat}{BASE + int(parts[1]) * 2 + int(parts[2])}'
    elif cat in ('wpn', 'back', 'skill', 'accessory') and len(parts) >= 2 and parts[1].isdigit():
        ours = {'accessory': 'acsy'}.get(cat, cat) + str(BASE + int(parts[1]))
    else:
        ours = None
    if ours not in HAVE and cat in ('set', 'hair', 'wpn', 'back', 'skill', 'accessory'):
        return OLD_ITEMS.get((cat, NS_NAMES.get(ns_id.replace('_%s', '_0'), '')))
    return ours if ours in HAVE else None


def rewards(ids):
    return [r for r in (reward(x) for x in ids) if r]


def milestones(lst):
    out = []
    for m in lst or []:
        r = reward(m['id'], m.get('quantity', 1))
        out.append({'req': int(m['requirement']), 'rewards': [r or 'token100']})
    return out


def enemy(ns_id):
    n = ENEMY_IDS.get(ns_id)
    if n is None:
        return OLD_ENEMIES.get(ns_id)
    return f'enemy{n}' if f'enemy{n}' in HAVE else None


def bosses(b):
    out = []
    if isinstance(b, dict) and 'id' not in b:
        # bosses keyed by their enemy (Anniversary): a list like the others
        b = list(b.values())
    if isinstance(b, dict):
        # one boss with numbered battles (Confronting Death, Phantom Kyunoki): a page per battle
        ids = b['id']
        battles = list(ids.values()) if isinstance(ids, dict) else [ids]
        for i, group in enumerate(battles):
            ens = [e for e in (enemy(x) for x in group) if e]
            if ens:
                out.append({'name': b['name'] + (f' ({i + 1})' if len(battles) > 1 else ''), 'desc': b.get('description') or '',
                            'enemies': ens, 'levels': b.get('levels', [0, 5]), 'bg': b.get('background', '')})
        return out
    for x in b:
        ens = [e for e in (enemy(i) for i in x['id']) if e]
        if ens:
            boss = {'name': x['name'], 'desc': x.get('description') or '', 'enemies': ens,
                    'levels': x.get('levels', [0, 5]), 'bg': x.get('background', '')}
            # what a win drops besides the season's own rewards: the ported materials of its
            # rewards (the Anniversary's Lucky Gods: each its treasure for the Fukubukuro bags)
            drops = [material(r) for r in (x.get('rewards') or []) if isinstance(r, str) and material(r)]
            if drops:
                boss['drops'] = drops
            out.append(boss)
    return out


def fukubukuro(fk):
    """The Anniversary's lucky bags: [{color, rewards, need: {item: n}}], cheapest colour first;
    a bag needs every one of its treasures (else it is left out)."""
    bags = []
    for color in ('red', 'brown', 'grey', 'gold', 'rainbow'):
        for bag in fk.get(color) or []:
            need = {}
            for r in bag.get('requirement') or []:
                ours = material(r['id'])
                if ours is None:
                    need = None
                    break
                need[ours] = need.get(ours, 0) + int(r['quantity'])
            if not need:
                continue
            got = []
            for x in bag.get('rewards') or []:
                ns_id, _, qty = str(x).partition(':')
                r = reward(ns_id, int(qty or 1))
                if r:
                    got.append(r)
            if got:
                bags.append({'color': color, 'rewards': got, 'need': need})
    return {'materials': [m for m in (material(x) for x in fk.get('materials') or []) if m], 'bags': bags}


# our season events with no Ninja Sage event behind them: bosses picked from their theme (the
# last one fights as the boss); milestones, Reward List and jutsu stay this server's own
OWN = {
    'ev_summer': [('Black Shark', 'enemy20056'), ('Big Red Squid', 'enemy20059'), ('King Kappa', 'enemy20074'),
                  ('Ancient Sea Serpent', 'enemy20012'), ('Poseidon', 'enemy20071')],
    'ev_newyear': [('Firecracker Kid', 'enemy20048'), ('Hotei', 'enemy20123'), ('Ebisu', 'enemy20119'),
                   ('Wood Dragon', 'enemy20043'), ('Bishamonten', 'enemy20124')],
}


def main():
    ns = {e['id']: e['data'] for e in json.load(open(os.path.join(NS_DATA, 'gamedata.json'), encoding='utf-8'))}
    out = {}
    for key, bosses_ in OWN.items():
        out[key] = {'ns': '', 'bosses': [{'name': n, 'desc': '', 'enemies': [e], 'levels': [0, 5], 'bg': ''} for n, e in bosses_ if e in HAVE],
                    'milestones': [], 'preview': {}, 'training': []}
    for key, name in EVENTS.items():
        if key in OWN:
            continue
        h = ns[name]
        ev = {'ns': name, 'bosses': bosses(h['bosses'])}
        ms = h.get('milestone_battle') or h.get('milestone_battle_yin') or []
        ev['milestones'] = milestones(ms)
        pv = h.get('rewards_preview') or {}
        if isinstance(pv, list):
            flat, pv = pv, {}
            for x in flat:
                pv.setdefault(PREVIEW_TABS.get(x.split('_')[0], 'skill'), []).append(x)
        ev['preview'] = {cat: rewards(ids) for cat, ids in pv.items()}
        # Easter has two training lists (training_kirin, training_bewitch): one list here
        trainings = [t for k, v in h.items() if k == 'training' or k.startswith('training_') for t in (v or [])]
        ev['training'] = [{'id': reward(t['id']), 'name': t.get('name', ''), 'price': [int(p) for p in t['price']][:2]}
                          for t in trainings if reward(t['id']) and len(t['price']) and int(t['price'][0]) < 100000]
        if h.get('gacha'):
            g = h['gacha']
            ev['gacha'] = {'top': rewards(g.get('top', [])), 'mid': rewards(g.get('mid', [])),
                           'common': rewards(g.get('common', [])), 'milestone': milestones(g.get('milestone'))}
        # Christmas's New Year gift (NewYear2026.claim): claimed once, for free
        if h.get('new_year'):
            ev['new_year'] = rewards(h['new_year'])
        # its minigame (Christmas: Pet Frenzy, ChristmasEvent2025.startMinigame; the Anniversary's and
        # the World Master Games' own minigames are in no file we have: they play Pet Frenzy too)
        if h.get('minigame') or h.get('minigame_rewards'):
            ev['minigame'] = True
        # the Anniversary's lucky bags for the Lucky Gods' treasures (App\Game\Ui\Panels\Fukubukuro)
        if h.get('fukubukuro'):
            ev['fukubukuro'] = fukubukuro(h['fukubukuro'])
        # Ramadhan: rewards by the damage of a 7-turn battle, and a free outfit and pet
        tiers = damage_tiers(h['bosses'])
        if tiers:
            ev['damage'] = {'turns': DAMAGE_TURNS, 'tiers': tiers}
        gift = rewards(h.get('free_outfit') or []) + ([reward(h['free_pet'])] if h.get('free_pet') and reward(h['free_pet']) else [])
        if gift:
            ev['gift'] = gift
        if h.get('paket'):
            p = h['paket']
            ev['package'] = {'name': p.get('name', ''), 'price': [int(x) for x in p['price']][:2], 'rewards': rewards(p['rewards'])}
        if h.get('spending'):
            # IndependenceSpending: a reward for every so many tokens spent during the event
            ev['spending'] = milestones(h['spending'])
        out[key] = ev
        print(f"{key:16} {name:22} bosses {len(ev['bosses'])}  milestones {len(ev['milestones'])}  "
              f"preview {sum(len(v) for v in ev['preview'].values())}  training {len(ev['training'])}"
              + (f"  gacha {len(ev['gacha']['top'])}/{len(ev['gacha']['mid'])}/{len(ev['gacha']['common'])}" if 'gacha' in ev else ''))
    with open(OUT, 'w', encoding='utf-8') as f:
        json.dump(out, f, indent=1)
    print('->', OUT)


if __name__ == '__main__':
    main()
