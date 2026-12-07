# Ninja Sage's Encyclopedia data for its six screens (Panels.Encyclopedia*): the buff and debuff list
# of the Effects screen, the battle backgrounds of the Enemies screen's practice battle and the NPCs.
#   python tools/ninjasage/port_encyclopedia.py
#     -> server/storage/app/gamedata/ns/encyclopedia.json
#     -> client/gj/ns/npc/npc_<n>.swf (Ninja Sage's own NPCs that 3.3 has no file for)
# The backgrounds become client/gj/ns/bg/mission_<n>.swf through tools/client-build/ns-panels.mjs,
# which reads this file's "background" list.
import json
import os
import shutil
import subprocess
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402

NS = os.path.join(ROOT, 'sources', 'ninja-sage')
NS_DATA = os.path.join(NS, 'game_data', '56')
OURS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
OUT = os.path.join(OURS, 'ns', 'encyclopedia.json')
NPC_OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'npc')

# 3.3's own NPC files (swf/npc/npc_<n>.swf, class Npc_<n>): the names 3.3 gives them (Main.as,
# NPCData), the levels of its Mission Room hires (npcs.json); where they fight at the player's side
NPCS_33 = [
    ('npc_1', 'Shin', 70, 'Fights at your side in the Jounin exams.'),
    ('npc_2', 'Genzu', 70, 'Fights at your side in the Jounin exams.'),
    ('npc_11', 'Cupid', 60, 'An ally of the Valentine event.'),
    ('npc_12', 'Venus', 60, 'An ally of the Valentine event.'),
    ('npc_13', 'Rose Knight', 60, 'An ally of the Valentine event.'),
]
HIRE = 'A ninja to hire for missions in the Mission Room.'
NS_ALLY = 'An ally of the Ninja Sage events.'


def gamedata(key):
    for x in json.load(open(os.path.join(NS_DATA, 'gamedata.json'), encoding='utf-8')):
        if isinstance(x, dict) and x.get('id') == key:
            return x['data']
    raise SystemExit(f'no {key} in gamedata.json')


def zlib_swf(src, dst, tmp):
    """A Ninja Sage SWF (LZMA "ZWS") as a zlib SWF, the way the client loads the others."""
    raw = open(src, 'rb').read()
    if raw[:3] != b'FWS':
        fws = os.path.join(tmp, os.path.basename(src))
        subprocess.run([swfart.FFDEC, '-decompress', src, fws], check=True, capture_output=True)
        raw = open(fws, 'rb').read()
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    with open(dst, 'wb') as f:
        f.write(b'CWS' + raw[3:8] + zlib.compress(raw[8:], 9))


def main():
    ency = gamedata('encyclopedia')
    missions = os.path.join(NS, 'client', 'mission')
    backgrounds = [b for b in ency['background'] if os.path.exists(os.path.join(missions, b + '.swf'))]

    ours = json.load(open(os.path.join(OURS, 'npcs.json'), encoding='utf-8'))
    hires = {o['swfName']: o for o in (ours.values() if isinstance(ours, dict) else ours)}
    npcs = []
    for swf, name, level, text in NPCS_33[:2]:
        npcs.append({'id': swf, 'name': name, 'level': level, 'text': text, 'swf': f'swf/npc/{swf}.swf', 'cls': 'Npc_' + swf[4:]})
    for swf, o in sorted(hires.items(), key=lambda kv: int(kv[0][4:])):
        npcs.append({'id': swf, 'name': o['name'], 'level': int(o['level']), 'text': HIRE, 'swf': f'swf/npc/{swf}.swf', 'cls': o['clsName']})
    for swf, name, level, text in NPCS_33[2:]:
        npcs.append({'id': swf, 'name': name, 'level': level, 'text': text, 'swf': f'swf/npc/{swf}.swf', 'cls': 'Npc_' + swf[4:]})

    # Ninja Sage's own NPCs (its events' allies): their files as they are (the clip is the root's child
    # named after the NPC, labels standby / attack_NN / dodge / hit / dead, like Ninja Sage plays them)
    have = {n['name'].lower() for n in npcs}
    tmp = tempfile.mkdtemp(prefix='gj-ency-')
    try:
        seen = set()
        for n in json.load(open(os.path.join(NS_DATA, 'npc.json'), encoding='utf-8')):
            if n['id'] in seen or n['name'].lower() in have:
                continue
            seen.add(n['id'])
            src = os.path.join(NS, 'client', 'npcs', n['id'] + '.swf')
            if not os.path.exists(src):
                print('no file for', n['id'])
                continue
            zlib_swf(src, os.path.join(NPC_OUT, n['id'] + '.swf'), tmp)
            name = 'Cheshire Cat' if n['name'] == 'Chesire Cat' else n['name']
            npcs.append({'id': n['id'], 'name': name, 'level': int(n['level']), 'text': NS_ALLY,
                         'swf': f"gj/ns/npc/{n['id']}.swf", 'cls': ''})
    finally:
        shutil.rmtree(tmp, ignore_errors=True)

    out = {'background': backgrounds, 'npcs': npcs,
           'effects': {'buffs': ency['effect']['buffs'], 'debuffs': ency['effect']['debuffs']}}
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    json.dump(out, open(OUT, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
    print(f'{len(backgrounds)} backgrounds, {len(npcs)} NPCs, {len(out["effects"]["buffs"])} buffs, '
          f'{len(out["effects"]["debuffs"])} debuffs -> {OUT}')


if __name__ == '__main__':
    main()
