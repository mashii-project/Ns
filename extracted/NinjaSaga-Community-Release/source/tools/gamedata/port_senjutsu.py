# The sage trees have ten jutsu each (Panel_2015_Sage_Profile skillTreeToad / skillTreeSnake,
# server SenjutsuService::TREES), but the data library of our 3.3 build (3.3.00810) lists only the
# first seven of each, and the Upgrade screen stops with an error on the missing ones. A later 3.3
# data library (client/extra/shenjai47) has all ten, and the battle code of our build already runs
# their effects (damage_bonus_by_sp, loss_hp_dmg_bonus, drain_max_sp, weapon_only, divide_chaos,
# senjutsu_absorb_hptosp). This copies the tree jutsu our data lacks, as they are there:
#   - server: storage/app/gamedata/ns/senjutsu_skills.json (GameData and the PvP engine merge it)
#   - client: client/ns-port/data/items.json key "senjutsu_skill" (Panel.gjMergeItems)
# Their SWFs and icon libraries come from the same dump (build.mjs takes client/extra).
# The "development" flag is left out: the client stops with error 106 on a jutsu whose flag is
# not 0 (Main.dataFilter), and our own data has no such flag.
#   python tools/gamedata/port_senjutsu.py [--swf <later data_library_en.swf>]
import argparse
import json
import os
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..'))
LATER = os.path.join(ROOT, 'client', 'extra', 'shenjai47', 'web', 'cdn', 'swf', 'latest', 'swf', 'language')
GAMEDATA = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
OUT_SERVER = os.path.join(GAMEDATA, 'ns', 'senjutsu_skills.json')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
TREES = list(range(3001, 3011)) + list(range(3101, 3111))   # Toad, Snake
LEVELS = 10


def later_skills(swf, lang):
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(['node', os.path.join(HERE, 'extract.mjs'), '--swf', swf, '--lang', lang, '--out', tmp],
                       check=True, stdout=subprocess.DEVNULL)
        return json.load(open(os.path.join(tmp, 'senjutsu_skills.json'), encoding='utf-8'))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--swf', default=os.path.join(LATER, 'data_library_en.swf'))
    ap.add_argument('--lang', default=os.path.join(LATER, 'en.swf'))
    a = ap.parse_args()

    ours = json.load(open(os.path.join(GAMEDATA, 'senjutsu_skills.json'), encoding='utf-8'))
    later = later_skills(a.swf, a.lang)
    ported = {}
    for i in TREES:
        key = f'senjutsu_skill{i}'
        if key in ours:
            continue
        s = later.get(key)
        if not s or len(s.get('effect') or []) != LEVELS:
            raise SystemExit(f'{key}: not in the later data with {LEVELS} levels')
        ported[key] = {k: v for k, v in s.items() if k != 'development'}

    os.makedirs(os.path.dirname(OUT_SERVER), exist_ok=True)
    with open(OUT_SERVER, 'w', encoding='utf-8') as f:
        json.dump(ported, f, ensure_ascii=False, indent=1)
    data = json.load(open(OUT_DATA, encoding='utf-8')) if os.path.exists(OUT_DATA) else {}
    data['senjutsu_skill'] = ported
    with open(OUT_DATA, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    print(f'{len(ported)} sage jutsu: ' + ', '.join(f"{k[14:]} {v['name']}" for k, v in ported.items()))


if __name__ == '__main__':
    main()
