# Ports the Ninja Sage pets to 3.3.
#
# A Ninja Sage pet SWF already has 3.3's shape: on its root timeline the pet clip (labels standby,
# attack_01..06, dodge, hit, dead), Skill_0..5 icons, icon and PetStaticFullBody. Ninja Sage adds the
# frame scripts at run time from its data ("anims": hit frames); 3.3 expects a class Pet_<id>
# extending ninjasaga.base.PetBase with them compiled in, which then reads its jutsu from the pet data
# (PetBase.setPetAttributes, the way 107 of 3.3's own pets work). So the converter generates
#     class Pet_<id> extends PetBase { addFrameScript(...); petDataId = <id>; setPetAttributes(); }
# links the icons, and carries the compiled PetBase of a 3.3 pet SWF (pet_109.swf) so it never
# depends on load order. The data: 3.3 pet entries with a "skill" list (level, damageBonus,
# cooldown, target, action, animation, posType, hasDamage, one effect); the Ninja Sage effects ride in
# gj_effects and run with Ninja Sage's rules. Ids from 20001, kept in pet_ids.json so a pet keeps its id.
#   python tools/ninjasage/port_pets.py
import json
import os
import re
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(__file__))
from abc_builder import Abc, NS_PACKAGE, NS_PROTECTED, push_int, push_string, u30  # noqa: E402
from art_prints import body  # noqa: E402
from effects import ns_skill_effects  # noqa: E402
from swf_convert import header_len, tag  # noqa: E402
from swf_parts import root_names, tags  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
NS_DATA = os.environ.get('NS_DATA', 'C:/Genjutsu/sources/ninja-sage/game_data/56')
NS_PETS = os.environ.get('NS_PETS', 'C:/Genjutsu/sources/ninja-sage/client/pets')
DONOR = os.path.join(ROOT, 'client', 'source', '3.3.00810', 'swf', 'pets', 'pet_109.swf')
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
OUT_SWF = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'pets')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
OUT_SERVER = os.path.join(OURS, 'ns')
IDS = os.path.join(HERE, 'pet_ids.json')
BASE = 20000
CONVERTER = '2'   # bump to reconvert every file

POS = {'melee_1': 'melee1', 'melee_2': 'melee2', 'melee_3': 'melee3', 'melee_4': 'melee4', 'melee_5': 'melee4',
       'range_1': 'range1', 'range_2': 'range2', 'range_3': 'range3', 'startpos': 'range2'}


def values(x):
    return list(x.values()) if isinstance(x, dict) else list(x)


def pet_skill(a, n):
    """One entry of the 3.3 pet "skill" list from a Ninja Sage attack. Its effects run with Ninja
    Sage's rules (gj_effects, effects.ns_effect); the 3.3 effect only says which jutsu it is
    ({type "gj_pet", amount n}: BattleProcessor.setPetCommand reads gj_effects from the pet data)."""
    dmg = float(a.get('dmg') or 0)
    fx = ns_skill_effects(a.get('effects', []))
    targets = {e['target'] for e in fx}
    # a support jutsu (no damage, only effects on the master / the pet) aims at them
    target = ''
    if dmg <= 0 and fx and targets <= {'master', 'self'}:
        target = 'master' if 'master' in targets else 'self'
    name = str(a.get('name') or f'Jutsu {n + 1}')
    out = {
        'level': int(a.get('level') or 1),
        'damageBonus': round(max(0.0, dmg - 1), 2),
        'cooldown': int(a.get('cooldown') or 0),
        'target': target,
        'name': name,
        'description': f"<b>{name}</b><br>{a.get('description', '')}",
        'action': 'attack' if dmg > 0 else 'special',
        'animation': str(a.get('animation') or f'attack_0{n + 1}'),
        'posType': POS.get(a.get('posType'), 'melee1'),
        'hasDamage': dmg > 0,
        'skill_cp': 0,
        'effect': [{'type': 'gj_pet', 'amount': n} if fx else {'type': 'no effect'}],
    }
    if fx:
        out['gj_effects'] = fx
    return out


# ---- SWF ------------------------------------------------------------------------------------
def sprite_info(b, cid):
    """(frame count, [(frame, label)]) of a DefineSprite."""
    for code, data in tags(b):
        if code == 39 and struct.unpack('<H', data[:2])[0] == cid:
            frames = struct.unpack('<H', data[2:4])[0]
            labels, q, fr = [], 4, 0
            while q + 2 <= len(data):
                h = struct.unpack('<H', data[q:q + 2])[0]
                q += 2
                c, ln = h >> 6, h & 0x3f
                if ln == 0x3f:
                    ln = struct.unpack('<I', data[q:q + 4])[0]
                    q += 4
                if c == 43:
                    labels.append((fr, data[q:q + ln].split(b'\0')[0].decode('utf-8', 'replace')))
                elif c == 1:
                    fr += 1
                elif c == 0:
                    break
                q += ln
            return frames, labels
    return 0, []


def frame_actions(frames, labels, attacks):
    """frame -> [actions]: standby loops, attacks hit on their frames and finish at their end."""
    acts = {}
    starts = sorted(labels)
    hits = {}
    for a in attacks:
        for f in (a.get('anims') or {}).get('hit', []):
            hits.setdefault(str(a.get('animation')), []).append(int(f))
    for i, (start, label) in enumerate(starts):
        end = (starts[i + 1][0] if i + 1 < len(starts) else frames) - 1
        if label == 'standby':
            acts.setdefault(end, []).append(('standby',))
            continue
        for f in hits.get(label, []):
            if start <= f < end:
                acts.setdefault(f, []).append(('hit',))
        if label == 'dead':
            acts.setdefault(end, []).append(('stop',))
        acts.setdefault(end, []).append(('finish',))
    return acts


def pet_abc(class_name, pet_id, acts):
    abc = Abc()
    pub = abc.ns(NS_PACKAGE, '')
    access = abc.ns_set(pub, abc.ns(NS_PROTECTED, 'ninjasaga.base:PetBase'), abc.ns(NS_PROTECTED, 'ninjasaga.base:ActionController'))
    mn = lambda n: abc.multiname(n, access)   # noqa: E731
    base = abc.qname('ninjasaga.base', 'PetBase')
    frame_methods = []
    for i in sorted(acts):
        code = bytearray(b'\xd0\x30')
        for a in acts[i]:
            if a[0] == 'standby':
                code += b'\xd0' + push_string(abc, 'standby') + b'\x4f' + u30(mn('gotoAndPlay')) + b'\x01'
            elif a[0] == 'hit':
                code += b'\xd0\x4f' + u30(mn('onAttackHit')) + b'\x00'
            elif a[0] == 'stop':
                code += b'\xd0\x4f' + u30(mn('stop')) + b'\x00'
            elif a[0] == 'finish':
                code += b'\xd0\x4f' + u30(mn('onActionFinish')) + b'\x00'
        code += b'\x47'
        frame_methods.append((abc.qname('', f'frame{i + 1}'), abc.method(bytes(code), 3), i))
    ctor = bytearray(b'\xd0\x30\xd0\x49\x00')                     # super()
    if frame_methods:
        ctor += b'\xd0'
        for name_mn, _, i in frame_methods:
            ctor += push_int(i) + b'\xd0\x66' + u30(name_mn)
        ctor += b'\x4f' + u30(mn('addFrameScript')) + u30(len(frame_methods) * 2)
    ctor += b'\xd0' + push_int(pet_id) + b'\x61' + u30(mn('petDataId'))   # this.petDataId = id
    ctor += b'\xd0\x4f' + u30(mn('setPetAttributes')) + b'\x00' + b'\x47'
    m = abc.method(bytes(ctor), 2 + len(frame_methods) * 2)
    cname = abc.qname('', class_name)
    ci = abc.add_class(cname, base, m, [(n, mm) for n, mm, _ in frame_methods])
    return abc.build([(ci, cname, base)])


def donor_abc_tags():
    b = body(open(DONOR, 'rb').read())
    return [(code, data) for code, data in tags(b) if code in (72, 82)]


def convert_pet(src, dst, ns_id, pet_id, attacks):
    b = body(open(src, 'rb').read())
    names = root_names(b)
    if ns_id not in names:
        raise ValueError(f'{ns_id}: no pet clip on the root timeline')
    clip = names[ns_id]
    frames, labels = sprite_info(b, clip)
    if not frames or not labels:
        raise ValueError(f'{ns_id}: pet clip has no labels')
    class_name = f'Pet_{pet_id}'
    acts = frame_actions(frames, labels, attacks)
    our_abc = pet_abc(class_name, pet_id, acts)
    links = [(clip, class_name)]
    for n, cid in names.items():
        if re.fullmatch(r'Skill_\d+|icon', n):
            links.append((cid, n))
        elif n == 'PetStaticFullBody':
            links.append((cid, 'StaticFullBody'))
    out = bytearray(b[:header_len(b)])
    inserted = False
    for code, data in tags(b):
        if code in (72, 76, 82):
            continue
        if code == 69:
            data = bytes([data[0] | 0x08]) + data[1:]
        if code == 1 and not inserted:
            for dcode, ddata in donor_abc_tags():
                out += tag(dcode, ddata)
            out += tag(82, struct.pack('<I', 1) + b'gj_pet\x00' + our_abc)
            sc = struct.pack('<H', len(links)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in links)
            out += tag(76, sc)
            inserted = True
        if code == 0:
            out += tag(0, b'')
            break
        out += tag(code, data)
    raw = open(src, 'rb').read()
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    with open(dst, 'wb') as f:
        f.write(b'CWS' + bytes([max(raw[3], 10)]) + struct.pack('<I', 8 + len(out)) + zlib.compress(bytes(out), 9))
    return {'frames': frames, 'labels': labels, 'scripts': len(acts)}


# ---- main -----------------------------------------------------------------------------------
def main():
    ns = [p for p in json.load(open(os.path.join(NS_DATA, 'pet.json'), encoding='utf-8')) if p.get('attacks')]
    ours = values(json.load(open(os.path.join(OURS, 'pets.json'), encoding='utf-8')))
    have = {str(p['name']).strip().lower() for p in ours}
    templates = {len(p['skill']): p for p in ours if p.get('skill') and len(p.get('trainskill_token') or []) == len(p['skill'])}
    ids = json.load(open(IDS, encoding='utf-8')) if os.path.exists(IDS) else {}
    nxt = max([BASE] + list(ids.values())) + 1
    client, server, levels, skipped, failed = {}, {}, {}, [], []
    for p in sorted(ns, key=lambda x: x['id']):
        if str(p['name']).strip().lower() in have:
            skipped.append(p['id'])
            continue
        src = os.path.join(NS_PETS, p['id'] + '.swf')
        if not os.path.exists(src):
            failed.append((p['id'], 'no swf'))
            continue
        if p['id'] not in ids:
            ids[p['id']] = nxt
            nxt += 1
        pid = ids[p['id']]
        dst = os.path.join(OUT_SWF, f'pet_{pid}.swf')
        stamp = dst + '.v'
        try:
            if not (os.path.exists(dst) and os.path.exists(stamp) and open(stamp).read() == CONVERTER):
                convert_pet(src, dst, p['id'], pid, p['attacks'])
                open(stamp, 'w').write(CONVERTER)
        except Exception as e:   # noqa: BLE001
            failed.append((p['id'], str(e)))
            continue
        skills = [pet_skill(a, i) for i, a in enumerate(p['attacks'][:6])]
        tpl = templates.get(len(skills)) or templates[6]
        n = len(skills)
        support = sum(1 for s in skills if s['target'] in ('master', 'self'))
        kind = 3 if support >= 3 else (2 if any(e['type'] in ('ns_guard', 'ns_protection', 'ns_pet_protection') for s in skills for e in s.get('gj_effects', [])) and support >= 2 else 1)
        entry = {
            'id': str(pid), 'name': str(p['name']).strip(), 'description': str(p.get('description') or p['name']),
            'swfName': f'pet_{pid}', 'clsName': f'Pet_{pid}', 'type': kind,
            'attack_rate': max(1, min(3, n - support - 1)), 'defend_rate': 2 if kind == 2 else 1, 'support_rate': max(1, min(3, support)),
            'gold': 0, 'token': 0, 'premium': bool(p.get('emblem')), 'vendor': False, 'ep_max': 0, 'attribute_type': 'null',
            'trainskill_token': (tpl['trainskill_token'] + [200] * 6)[:n], 'trainskill_gold': (tpl['trainskill_gold'] + [50000] * 6)[:n],
            'trainskill_material': (tpl['trainskill_material'] * 2)[:n], 'trainskill_magatama': (tpl['trainskill_magatama'] * 2)[:n],
            'forge_material': {'material': ''}, 'forge_base': 0, 'forge_group_id': 0, 'expiry_hour': 0, 'expiry_group_id': 0,
            'expiry_token': 0, 'update_group': '', 'update_token': 0, 'update_gold': 0, 'update_material': {'material': ''},
            'skill': skills,
        }
        client[f'pet{pid}'] = entry
        server[f'pet{pid}'] = entry
        levels[str(pid)] = [s['level'] for s in skills]
    json.dump(ids, open(IDS, 'w', encoding='utf-8'), indent=1, sort_keys=True)
    data = json.load(open(OUT_DATA, encoding='utf-8')) if os.path.exists(OUT_DATA) else {}
    data['pet'] = client
    json.dump(data, open(OUT_DATA, 'w', encoding='utf-8'), ensure_ascii=False)
    json.dump(server, open(os.path.join(OUT_SERVER, 'pets.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    json.dump(levels, open(os.path.join(OUT_SERVER, 'pet_skills.json'), 'w', encoding='utf-8'), indent=1)
    print(f'ported {len(server)} pets, skipped {len(skipped)} (3.3 has them), failed {len(failed)}')
    for f in failed:
        print('  failed', f)


if __name__ == '__main__':
    main()
