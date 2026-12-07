# Ports Ninja Sage materials (sources/ninja-sage/client/materials/material_<n>.swf, game_data
# library.json) that features need as 3.3 items: item<20000 + n>, animation "material".
# 3.3 draws an item icon with Item.getItemIcon: swf/library/item_icons/item_icon_<A>-<B>.swf (ids
# in fifties, B = the next multiple of 50, A = B - 49) and an instance of the class "item_<id>".
# Ninja Sage draws a material icon the same way, in a 100 x 100 box at (-50, -100); it is drawn
# once by FFDec into client/ns-port/material-icons/<n>.png (kept; delete one to draw it again) and
# each class is that picture in that box. Data: client/ns-port/data/items.json "item" and
# server gamedata ns/items.json.
#   python tools/ninjasage/port_materials.py [material_2110 ...]   (default: MATERIALS)
import hashlib
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import skill_icons as si  # noqa: E402
import swfart  # noqa: E402
from abc_builder import Abc  # noqa: E402
from art_prints import body  # noqa: E402
from swf_parts import root_names  # noqa: E402
from PIL import Image  # noqa: E402

NS_DATA = os.environ.get('NS_DATA', os.path.join(ROOT, 'sources', 'ninja-sage', 'game_data', '56'))
NS_MATERIALS = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'materials')
PNGS = os.path.join(ROOT, 'client', 'ns-port', 'material-icons')
OUT_LIB = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'library', 'item_icons')
OUT_DATA = os.path.join(ROOT, 'client', 'ns-port', 'data', 'items.json')
OUT_SERVER = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'items.json')
BASE = 20000
BOX = (-1000, -2000, 2000, 2000)   # the icon box in twips: x, y, w, h
SIZE = 200                          # drawn at 2x

# the materials features use (Justice Badge, Monster Hunter; Moyai Coin = a Daily Gacha draw;
# the Anniversary's Seven Lucky Gods treasures its bosses drop for the Fukubukuro bags)
MATERIALS = ['material_2110', 'material_2076', 'material_2077', 'material_2078', 'material_874',
             'material_2166', 'material_2167', 'material_2168', 'material_2169', 'material_2170', 'material_2171', 'material_2172']


def our_id(ns_id):
    return BASE + int(ns_id.split('_')[1])


def draw(ns_id):
    """The icon of a material SWF ("icon" on its root), 200 x 200 for its 100 x 100 box."""
    n = ns_id.split('_')[1]
    src, out = os.path.join(NS_MATERIALS, ns_id + '.swf'), os.path.join(PNGS, n + '.png')
    tmp = tempfile.mkdtemp(prefix='gj-mat-')
    try:
        fws = os.path.join(tmp, 'm.swf')
        # some are not compressed at all (FWS): FFDec's -decompress writes an empty file for those
        if open(src, 'rb').read(3) == b'FWS':
            shutil.copyfile(src, fws)
        else:
            subprocess.run([swfart.FFDEC, '-decompress', src, fws], capture_output=True, timeout=120)
        cid = root_names(body(open(src, 'rb').read())).get('icon')
        if cid is None:
            return f'{ns_id}: no icon'
        exp = os.path.join(tmp, 'out')
        subprocess.run([swfart.FFDEC, '-zoom', '2', '-selectid', str(cid), '-format', 'sprite:png', '-export', 'sprite', exp, fws],
                       capture_output=True, timeout=300)
        png = None
        for _ in range(60):
            found = [os.path.join(r, f) for r, _, fs in os.walk(exp) for f in fs if f == '1.png']
            if found and os.path.getsize(found[0]) > 0:
                png = found[0]
                break
            time.sleep(0.5)
        if not png:
            return f'{ns_id}: FFDec drew nothing'
        time.sleep(0.2)
        im = Image.open(png).convert('RGBA')
        im = im.crop(im.getbbox())
        canvas = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
        im.thumbnail((SIZE, SIZE), Image.LANCZOS)
        canvas.paste(im, ((SIZE - im.width) // 2, SIZE - im.height))
        os.makedirs(PNGS, exist_ok=True)
        canvas.save(out)
        return None
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def picture_tags(pid, png):
    """DefineBitsLossless2 + DefineShape (the picture in the icon box) + DefineSprite."""
    saved = si.MASK
    si.MASK = BOX
    try:
        return si.picture_tags(pid, png)
    finally:
        si.MASK = saved


def library_swf(ids, pictures):
    body = bytearray(si.rect(0, 19200, 0, 12000) + struct.pack('<HH', 24 << 8, 1))
    body += si.tag(69, struct.pack('<I', 0x08))
    abc = Abc()
    movieclip = abc.qname('flash.display', 'MovieClip')
    defs, symbols = [], []
    for k, i in enumerate(ids):
        body += picture_tags(1 + 3 * k, pictures[i])
        symbols.append((3 + 3 * k, f'item_{i}'))
        name = abc.qname('', f'item_{i}')
        defs.append((abc.add_class(name, movieclip, abc.method(b'\xd0\x30\xd0\x49\x00\x47', 1)), name, movieclip))
    body += si.tag(82, struct.pack('<I', 1) + b'gj\x00' + abc.build(defs))
    body += si.tag(76, struct.pack('<H', len(symbols)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in symbols))
    body += si.tag(1, b'') + si.tag(0, b'')
    return b'CWS' + bytes([10]) + struct.pack('<I', 8 + len(body)) + zlib.compress(bytes(body), 9)


def item_entry(ns, i):
    d = {
        'id': f'item{i}', 'name': str(ns.get('name') or f'Material {i}'), 'gold': 0, 'crystal': 0, 'prestige': 0,
        'pvp_point': 0, 'merit': 0, 'sellable': False, 'rarity': 5, 'swfName': f'item_{i}',
        'description': str(ns.get('description') or ''), 'level': 1, 'premium': False, 'vendor': False,
        'animation': 'material', 'effect': '', 'amount': 0, 'extra_effect': None, 'expiry_day': 0, 'group_id': 0,
        'duration': 0, 'target': 0, 'effect_nature': 0, 'forge_material': {'material': ''}, 'forge_base': 0,
        'forge_group_id': 0,
    }
    d['hash'] = hashlib.sha1((d['id'] + d['name'] + d['swfName']).encode('utf-8')).hexdigest()
    return d


def main():
    wanted = sys.argv[1:] or MATERIALS
    lib = {x['id']: x for x in json.load(open(os.path.join(NS_DATA, 'library.json'), encoding='utf-8')) if isinstance(x, dict)}
    data = json.load(open(OUT_DATA, encoding='utf-8')) if os.path.exists(OUT_DATA) else {}
    items = data.get('item', {})
    for ns_id in MATERIALS + [w for w in wanted if w not in MATERIALS]:
        if not os.path.exists(os.path.join(PNGS, ns_id.split('_')[1] + '.png')):
            err = draw(ns_id)
            if err:
                print('icon', err)
                continue
        i = our_id(ns_id)
        items[f'item{i}'] = item_entry(lib.get(ns_id, {}), i)
    data['item'] = items
    with open(OUT_DATA, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, separators=(',', ':'))
    with open(OUT_SERVER, 'w', encoding='utf-8') as f:
        json.dump(items, f, ensure_ascii=False, indent=1)
    # the icon libraries: every ported material, in its fifty
    ids = sorted(int(k[4:]) for k in items)
    pictures = {i: os.path.join(PNGS, f'{i - BASE}.png') for i in ids}
    groups = {}
    for i in ids:
        groups.setdefault((i - 1) // 50, []).append(i)
    os.makedirs(OUT_LIB, exist_ok=True)
    for g, members in groups.items():
        lo, hi = g * 50 + 1, g * 50 + 50
        with open(os.path.join(OUT_LIB, f'item_icon_{lo}-{hi}.swf'), 'wb') as f:
            f.write(library_swf(members, pictures))
    print(f'{len(ids)} materials as 3.3 items in {len(groups)} icon libraries:',
          ', '.join(f"{k} {v['name']}" for k, v in items.items()))


if __name__ == '__main__':
    main()
