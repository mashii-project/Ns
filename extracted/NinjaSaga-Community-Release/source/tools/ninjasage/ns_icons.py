# Icons made from Ninja Sage's material art (client/materials/material_<n>.swf, sprite 4 = the
# item without its yellow card) for the client:
# - the gacha coins of the season gachas, shown by the season menus ("Chance to get")
#   -> client/gj/icons/ns_coin_<gacha>.png
# - the energy of the season events that borrow the Feast of Gratitude menu (its rice stalks)
#   -> client/gj/icons/ns_energy_<event>.png
#   python tools/ninjasage/ns_icons.py
import os
import shutil
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
from PIL import Image  # noqa: E402

MATERIALS = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'materials')
OUT = os.path.join(ROOT, 'client', 'gj', 'icons')

# gacha key -> Ninja Sage gacha coin (its MATERIAL_GACHA)
COINS = {'gacha': 874, 'gacha_halloween': 2215, 'gacha_christmas': 2231, 'gacha_summer': 2195, 'gacha_independence': 2197,
         'gacha_easter': 2186, 'gacha_anniversary': 2165}

# season event -> the Ninja Sage material its energy is drawn with
ENERGY = {'ev_kaiju': 2193, 'ev_yinyang': 2205, 'ev_independence': 2026, 'ev_valentine': 2092,
          'ev_newyear': 2089, 'ev_summer': 2115, 'ev_easter': 2180, 'ev_anniversary': 2169, 'ev_wmg': 2190,
          'ev_ramadhan': 2177}


def main(only=None):
    tmp = tempfile.mkdtemp(prefix='gjicon_')
    jobs = [(f'ns_coin_{k}', n) for k, n in COINS.items()] + [(f'ns_energy_{k}', n) for k, n in ENERGY.items()]
    for name, n in jobs:
        key = name
        if only and name not in only:
            continue
        src = os.path.join(MATERIALS, f'material_{n}.swf')
        if not os.path.exists(src):
            print(key, 'no art for material', n)
            continue
        fws = os.path.join(tmp, f'm{n}.swf')
        if open(src, 'rb').read(3) == b'FWS':   # not compressed: FFDec's -decompress refuses it
            shutil.copyfile(src, fws)
        else:
            subprocess.run([swfart.FFDEC, '-decompress', src, fws], capture_output=True)
        png = os.path.join(tmp, f'm{n}.png')
        # the item's own sprite: the first one that is not the 400 x 400 yellow card
        try:
            sprites = [struct.unpack_from('<H', d, 0)[0] for code, d in swfart._tags(fws) if code == 39]
        except (IndexError, ValueError, OSError):
            print(key, 'unreadable material', n)
            continue
        im = None
        for sid in sprites:
            try:
                size = swfart.sprite(fws, f'#{sid}', png, zoom=3, timeout=60)
            except RuntimeError:
                continue
            if abs(size[0] - size[1]) > 2 or size[0] < 1100:
                im = Image.open(png).convert('RGBA')
                break
        if im is None:
            print(key, 'no drawable sprite in material', n)
            continue
        im.thumbnail((128, 128), Image.LANCZOS)
        out = os.path.join(OUT, f'{name}.png')
        im.save(out)
        print(key, im.size, '->', out)


if __name__ == '__main__':
    main(sys.argv[1:])
