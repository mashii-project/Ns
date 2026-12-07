# The bosses of the season events (gamedata ns/events.json) drawn for the season menus that
# borrow Ninja Sage's Feast of Gratitude menu, Dragon Hunt's dragons (ns/dragon.json) and Monster
# Hunter's bosses (MONSTER_HUNTER): frame 1
# of each enemy's battle clip, cropped
# -> client/gj/ns/bosses/<enemy id>.png (kept; delete one to draw it again)
#   python tools/ninjasage/boss_art.py
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
from PIL import Image  # noqa: E402

EVENTS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'events.json')
DRAGONS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'dragon.json')   # Dragon Hunt's boss page
ENEMIES = os.path.join(ROOT, 'client', 'build', 'cdn', 'swf', '3.3.00810', 'swf', 'enemies')
OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'bosses')
# Monster Hunter's mysterious bosses (config events.php play 'gj.monster_hunter' bosses)
MONSTER_HUNTER = ['enemy20075', 'enemy20076', 'enemy20086']


def main():
    os.makedirs(OUT, exist_ok=True)
    ids = sorted({e for ev in json.load(open(EVENTS, encoding='utf-8')).values() for b in ev['bosses'] for e in b['enemies']}
                 | {b['enemy'] for b in json.load(open(DRAGONS, encoding='utf-8'))['bosses']} | set(MONSTER_HUNTER))
    for eid in ids:
        out = os.path.join(OUT, eid + '.png')
        if os.path.exists(out):
            continue
        n = eid.replace('enemy', '')
        try:
            swfart.sprite(os.path.join(ENEMIES, f'ene_{n}.swf'), f'Ene_{n}', out, zoom=2)
        except Exception as e:  # noqa: BLE001
            print(eid, 'FAILED', e)
            continue
        im = Image.open(out)
        im.thumbnail((520, 520), Image.LANCZOS)
        im.save(out)
        print(eid, im.size)


if __name__ == '__main__':
    main()
