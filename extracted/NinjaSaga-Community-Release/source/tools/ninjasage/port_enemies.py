# Ports the Ninja Sage enemies 3.3 does not have (art ids not among 3.3's enemy SWFs).
#
# A Ninja Sage enemy SWF has the enemy clip on its root timeline (labels standby, attack_01..,
# dodge, hit, dead), StaticFullBody, StatichuntingHouse, icon. 3.3's data-driven enemies (236 of
# them) are a class Ene_<n> extending EnemyBase that reads its stats and jutsu from ENEMY_DATA
# (setEnemyAttribute) and carries the battle AI (priorities, cooldowns, targets). The converter:
#   1. links the clip to Ene_<id> (a placeholder class) and the other parts to plain classes,
#      with the compiled EnemyBase of a 3.3 enemy (ene_341.swf) in the file;
#   2. compiles templates/Enemy.as (the AI of Ene_341) over the placeholder with FFDec, with the
#      frame scripts of this clip (hit frames from "anims", finish at each animation's end);
#   3. writes the data: 3.3's level-scaled stat formulas (x + y*L^2 + z*L, L = the player's level),
#      a jutsu list from the Ninja Sage attacks (effects with Ninja Sage's rules) and gj_ai: in battle
#      code_library Enemy.gjNsAction picks the attack with Ninja Sage's AI (random or its priority
#      sets, a cooldown per attack); the class's 3.3 AI (priorities by cooldown) is only the fallback.
# Ids from 20001 (enemy_ids.json, kept). Output: client/ns-port/swf/enemies, items.json "enemy",
# server gamedata/ns/enemies.json.
#   python tools/ninjasage/port_enemies.py
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
import zlib
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(__file__))
from abc_builder import Abc  # noqa: E402
from art_prints import body  # noqa: E402
from effects import ns_skill_effects  # noqa: E402
from port_pets import sprite_info  # noqa: E402
from swf_convert import header_len, tag  # noqa: E402
from swf_parts import root_names, tags  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
NS_ENEMIES = os.environ.get('NS_ENEMIES', 'C:/Genjutsu/sources/ninja-sage/client/enemy')
FFDEC = os.environ.get('FFDEC', 'C:/Program Files (x86)/FFDec/ffdec-cli.exe')
SOURCE = os.path.join(ROOT, 'client', 'source', '3.3.00810', 'swf', 'enemies')
DONOR = os.path.join(SOURCE, 'ene_341.swf')
TEMPLATE = os.path.join(HERE, 'templates', 'Enemy.as')
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
OUT_SWF = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'enemies')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
OUT_SERVER = os.path.join(OURS, 'ns', 'enemies.json')
IDS = os.path.join(HERE, 'enemy_ids.json')
BASE = 20000
CONVERTER = '3'   # bump to reconvert every file (3: actions carry gj_effects)

POS = {'melee_1': 'melee1', 'melee_2': 'melee2', 'melee_3': 'melee3', 'melee_4': 'melee4', 'melee_5': 'melee4',
       'range_1': 'range1', 'range_2': 'range2', 'range_3': 'range3', 'startpos': 'range2'}
# 3.3 formulas (Thunder Triple Dragon, a Hunting House boss); bosses get more HP and damage
HP = {'x': 300, 'y': 3.5, 'z': 10}
# Hunting House drops: the material lists of 3.3's top-zone bosses (Soul General Mutoh, Battle
# Turtle, Kyunoki, Tootetsu, Kyotaro), so their forge recipes get more sources.
MATERIALS = ['624,625,626,627,628,629,630', '622,623,604,605,606,607', '641', '643', '644']
DMG = {'x': 20, 'y': 0.03, 'z': 1.4}


# Ninja Sage enemies without attacks in its data that a ported event fights (Ninja Sage ran them from
# special code): Ramadhan's Ghost Spectre only takes the hits of the 7-turn damage battle and phases
# (its dodge clip) in its own turn; 'hp' replaces the boss formula so it outlasts the 7 turns.
OWN = {
    # (its one action never runs, see 'speed'; no hit frame: its dodge clip also plays when it dodges)
    'ene_2086': {'attacks': [{'animation': 'dodge', 'dmg': 0, 'posType': 'startpos', 'cooldown': 0,
                              'is_self_skill': True, 'effects': []}],
                 'hp': {'x': 5000, 'y': 30, 'z': 50},
                 # so slow (3.3's turn bar: 300 * 48 / (48 - agility / 10)) that the ninja's 7 turns
                 # are over before its first one: Ninja Sage's spectre never acts
                 'speed': {'x': -5000, 'y': 0, 'z': 0}},
}


def enemy_skills(attacks, boss):
    """3.3 jutsu list: the basic attack last in priority, the rest by cooldown (longest first; used
    only by the fallback 3.3 AI, see gj_ai). The Ninja Sage effects ride in gj_effects and run with
    Ninja Sage's rules (effects.ns_effect)."""
    out = []
    for n, a in enumerate(attacks):
        dmg = float(a.get('dmg') or 0)
        fx = ns_skill_effects(a.get('effects', []))
        on_self = bool(fx) and all(e['target'] in ('self', 'master') for e in fx)
        self_skill = bool(a.get('is_self_skill')) or (on_self and dmg <= 0)
        k = (1.2 if boss else 1.0) * max(dmg, 0)
        skill = {
            'lock': False, 'priority': 0, 'cooldown': int(a.get('cooldown') or 0),
            'target': 'self' if self_skill else '', 'description': '',
            'action': 'special' if self_skill or dmg <= 0 else 'attack',
            'animation': str(a.get('animation') or f'attack_0{n + 1}'),
            'posType': 'range2' if self_skill else POS.get(a.get('posType'), 'melee1'),
            'damage': [{'x': 0, 'y': 0, 'z': 0} if self_skill or dmg <= 0 else
                       {'x': round(DMG['x'] * k, 2), 'y': round(DMG['y'] * k, 4), 'z': round(DMG['z'] * k, 3)}],
        }
        if fx:
            skill['gj_effects'] = fx
        out.append(skill)
    order = sorted(range(len(out)), key=lambda i: (out[i]['cooldown'] == 0, -out[i]['cooldown'], i))
    for p, i in enumerate(order):
        out[i]['priority'] = p + 1
    return out


def ns_priority_sets(e, count):
    """Ninja Sage's enemy 'priority' ({"1": [9, 4, 3], "2": [...]}, 1-based attack numbers) as
    0-based lists in set order; [] = Ninja Sage picks a random attack (EnemyModel.getAttack)."""
    sets = e.get('priority') or {}
    out = []
    for key in sorted(sets, key=lambda k: int(k)):
        row = [int(n) - 1 for n in sets[key] if 0 < int(n) <= count]
        if row:
            out.append(row)
    return out


# ---- SWF ------------------------------------------------------------------------------------
def frame_actions(frames, labels, attacks):
    acts = {}
    starts = sorted(labels)
    hits = {}
    for a in attacks:
        for f in (a.get('anims') or {}).get('hit', []):
            hits.setdefault(str(a.get('animation')), []).append(int(f))
    for i, (start, label) in enumerate(starts):
        end = (starts[i + 1][0] if i + 1 < len(starts) else frames) - 1
        if label == 'standby':
            acts.setdefault(end, []).append('gotoAndPlay("standby");')
            continue
        for f in sorted(set(hits.get(label, []))):
            if start <= f < end:
                acts.setdefault(f, []).append('this.onAttackHit();')
        if label == 'dead':
            acts.setdefault(end, []).append('this.stop();')
        acts.setdefault(end, []).append('this.onActionFinish();')
    return acts


def placeholder_abc(class_name, others):
    abc = Abc()
    base = abc.qname('', 'EnemyBase')
    movieclip = abc.qname('flash.display', 'MovieClip')
    defs = []
    cname = abc.qname('', class_name)
    defs.append((abc.add_class(cname, base, abc.method(b'\xd0\x30\xd0\x49\x00\x47', 1)), cname, base))
    for n in others:
        q = abc.qname('', n)
        defs.append((abc.add_class(q, movieclip, abc.method(b'\xd0\x30\xd0\x49\x00\x47', 1)), q, movieclip))
    return abc.build(defs)


def donor_abc_tags():
    b = body(open(DONOR, 'rb').read())
    return [(code, data) for code, data in tags(b) if code in (72, 82)]


DONOR_CLASSES = {'StaticFullBody', 'StatichuntingHouse', 'icon'}   # defined by the donor's code already


def convert_enemy(src, dst, ns_id, num, attacks, work):
    b = body(open(src, 'rb').read())
    names = root_names(b)
    if ns_id not in names:
        raise ValueError(f'{ns_id}: no enemy clip on the root timeline')
    clip = names[ns_id]
    frames, labels = sprite_info(b, clip)
    if not frames or not labels:
        raise ValueError(f'{ns_id}: clip without labels')
    class_name = f'Ene_{num}'
    links = [(clip, class_name)] + [(cid, n) for n, cid in names.items() if n != ns_id and re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*', n)]
    # the Hunting House shows the boss by its "icon"; files without one get a clip of their
    # hunting picture (or head) under that name
    extra_sprite = b''
    if 'icon' not in names:
        art = next((names[n] for n in ('StatichuntingHouse', 'enemy_head', 'StaticFullBody') if n in names), None)
        if art is not None:
            max_id = max(struct.unpack('<H', d[:2])[0] for c, d in tags(b) if c in (2, 22, 32, 83, 39, 6, 21, 35, 20, 36, 37, 11, 33, 46, 84, 10, 48, 75, 7, 34, 14) and len(d) >= 2)
            icon_id = max_id + 1
            inner = tag(26, struct.pack('<BHH', 0x02, 1, art)) + tag(1, b'') + tag(0, b'')
            extra_sprite = tag(39, struct.pack('<HH', icon_id, 1) + inner)
            links.append((icon_id, 'icon'))
    others = [n for _, n in links[1:] if n not in DONOR_CLASSES]
    out = bytearray(b[:header_len(b)])
    inserted = False
    for code, data in tags(b):
        if code in (72, 76, 82):
            continue
        if code == 69:
            data = bytes([data[0] | 0x08]) + data[1:]
        if code == 1 and not inserted:
            out += extra_sprite
            for dcode, ddata in donor_abc_tags():
                out += tag(dcode, ddata)
            out += tag(82, struct.pack('<I', 1) + b'gj_enemy\x00' + placeholder_abc(class_name, others))
            sc = struct.pack('<H', len(links)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in links)
            out += tag(76, sc)
            inserted = True
        if code == 0:
            out += tag(0, b'')
            break
        out += tag(code, data)
    raw = open(src, 'rb').read()
    tmp_swf = os.path.join(work, f'{class_name}.in.swf')
    with open(tmp_swf, 'wb') as f:
        f.write(b'CWS' + bytes([max(raw[3], 10)]) + struct.pack('<I', 8 + len(out)) + zlib.compress(bytes(out), 9))
    # the class: the 3.3 enemy AI with this clip's frame scripts
    acts = frame_actions(frames, labels, attacks)
    src_as = open(TEMPLATE, encoding='utf-8').read()
    args = ','.join(f'{f},this.frame{f + 1}' for f in sorted(acts))
    funcs = ''.join(f'      internal function frame{f + 1}() : *\n      {{\n         {" ".join(acts[f])}\n      }}\n\n' for f in sorted(acts))
    src_as = (src_as.replace('{CLASS}', class_name).replace('{ENEMY_ID}', f'enemy{num}')
              .replace('{FRAME_SCRIPTS}', f'addFrameScript({args});' if args else '').replace('{FRAME_FUNCS}', funcs))
    as_file = os.path.join(work, f'{class_name}.as')
    open(as_file, 'w', encoding='utf-8').write(src_as)
    args_file = os.path.join(work, f'{class_name}.args')
    open(args_file, 'w', encoding='utf-8').write(f'{class_name}\n{as_file}\n')
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    r = subprocess.run([FFDEC, '-replace', tmp_swf, dst, args_file], capture_output=True, text=True)
    text = (r.stdout + r.stderr).replace('EXPERIMENTAL', '')
    if r.returncode != 0 or not os.path.exists(dst) or re.search(r'(^|\s)(error|exception|SEVERE)', text, re.I):
        raise ValueError(f'{ns_id}: FFDec: {text.strip()[-400:]}')
    return {'frames': frames, 'scripts': len(acts)}


# ---- main -----------------------------------------------------------------------------------
def main():
    ns = json.load(open(os.path.join(NS_DATA, 'enemy.json'), encoding='utf-8'))
    ns = [dict(e, attacks=OWN[e['id']]['attacks']) if e['id'] in OWN else e for e in ns]
    have = {os.path.splitext(f)[0] for f in os.listdir(SOURCE)}
    ours = json.load(open(os.path.join(OURS, 'enemies.json'), encoding='utf-8'))
    have |= {x['swfName'] for x in ours.values()}
    todo = [e for e in ns if e['id'] not in have and e.get('attacks')]
    ids = json.load(open(IDS, encoding='utf-8')) if os.path.exists(IDS) else {}
    nxt = max([BASE] + list(ids.values())) + 1
    for e in sorted(todo, key=lambda x: x['id']):
        if e['id'] not in ids:
            ids[e['id']] = nxt
            nxt += 1
    json.dump(ids, open(IDS, 'w', encoding='utf-8'), indent=1, sort_keys=True)
    work = tempfile.mkdtemp(prefix='gj-enemies-')
    failed, client, server = [], {}, {}

    def one(e):
        num = ids[e['id']]
        src = os.path.join(NS_ENEMIES, e['id'] + '.swf')
        dst = os.path.join(OUT_SWF, f'ene_{num}.swf')
        stamp = dst + '.v'
        if not os.path.exists(src):
            return e, 'no swf'
        if os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == CONVERTER:
            return e, None
        try:
            convert_enemy(src, dst, e['id'], num, e['attacks'], work)
            open(stamp, 'w').write(CONVERTER)
            return e, None
        except Exception as err:   # noqa: BLE001
            if os.path.exists(dst):
                os.remove(dst)
            return e, str(err)

    with ThreadPoolExecutor(4) as pool:
        for e, err in pool.map(one, todo):
            if err:
                failed.append((e['id'], err))
                continue
            num = ids[e['id']]
            boss = int(e.get('hp') or 0) >= 9999
            hp = OWN.get(e['id'], {}).get('hp') or {k: round(v * (2 if boss else 1), 3) for k, v in HP.items()}
            entry = {
                'id': f'enemy{num}', 'name': str(e['name']).strip(), 'description': str(e['name']).strip(),
                'swfName': f'ene_{num}', 'clsName': f'Ene_{num}', 'level': 1, 'level_lock': False,
                'minLevel': 1, 'maxLevel': 99, 'randomBattle': False, 'gold': 400, 'xp': 550, 'type': 1,
                'material': MATERIALS[num % len(MATERIALS)], 'limb': 0, 'max_hp': [hp], 'max_cp': [dict(HP)],
                'speed': [OWN.get(e['id'], {}).get('speed') or {'x': 10, 'y': 1.2, 'z': 0}],
                'fire': [{'x': 0, 'y': 0, 'z': 0}], 'water': [{'x': 0, 'y': 0.5, 'z': 0}], 'wind': [{'x': 0, 'y': 0.5, 'z': 0}],
                'earth': [{'x': 0, 'y': 0.5, 'z': 0}], 'lightning': [{'x': 0, 'y': 0.5, 'z': 0}],
                'skill': enemy_skills(e['attacks'], boss),
                # Ninja Sage's AI (code_library Enemy.gjNsAction): a random ready attack each turn, or
                # its priority sets (0-based attack numbers, first set with a ready attack wins)
                'gj_ai': {'sets': ns_priority_sets(e, len(e['attacks']))},
                'gj_boss': boss,
                'gj_hunting': 'StatichuntingHouse' in root_names(body(open(os.path.join(NS_ENEMIES, e['id'] + '.swf'), 'rb').read())),
            }
            client[f'enemy{num}'] = entry
            server[f'enemy{num}'] = entry
    data = json.load(open(OUT_DATA, encoding='utf-8')) if os.path.exists(OUT_DATA) else {}
    data['enemy'] = client
    json.dump(data, open(OUT_DATA, 'w', encoding='utf-8'), ensure_ascii=False)
    json.dump(server, open(OUT_SERVER, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(f'ported {len(server)} enemies, failed {len(failed)}')
    for f in failed[:20]:
        print('  failed', f)


if __name__ == '__main__':
    main()
