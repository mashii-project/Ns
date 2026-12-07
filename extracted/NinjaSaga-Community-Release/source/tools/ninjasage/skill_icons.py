# Icon libraries for the jutsu ported from Ninja Sage. 3.3 draws a jutsu icon with
# Item.getSkillIcon: it loads swf/library/icons/skill_icon_<A>-<B>.swf (ids in tens, A = x1,
# B = x0) and makes an instance of the class "skill_<id>". Ninja Sage keeps each icon in the
# jutsu's own SWF (class "icon", masked to 40 x 40.65 at (5.6, 5.15)), 150-250 KB each, so the
# icons are drawn once by FFDec into client/ns-port/skill-icons/<id>.png (kept; delete one to
# draw it again) and each class is that picture, in the same place. A jutsu without a picture
# gets a class that asks the game to put the icon of its own SWF into itself:
#     DynamicLoader.load(Data.genSwfFilePath("skills", "skill_<id>"), this, "icon", null, true)
# (classes looked up by name, so the file needs nothing of the game at build time).
# 3.3's own jutsu whose ten have no icon library in any client source (the S-weapon jutsu
# 5001-5046, Sage Mode 3000, Super Charges 3500: empty boxes before) get one the same way.
#   python tools/ninjasage/skill_icons.py
import json
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import time
import zlib
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(__file__))
from abc_builder import Abc, NS_PACKAGE, push_string, u30  # noqa: E402

ROOT = os.path.normpath(os.path.join(os.path.dirname(__file__), '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
from PIL import Image  # noqa: E402

SKILLS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'ns', 'skills.json')
SWFS = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'skills')
PNGS = os.path.join(ROOT, 'client', 'ns-port', 'skill-icons')
OUT = os.path.join(ROOT, 'client', 'ns-port', 'swf', 'library', 'icons')

# where Ninja Sage's icon mask sits in the "icon" clip (twips), and the pictures' size (2x)
MASK = (112, 103, 800, 813)
SIZE = (80, 81)


def tag(code, data):
    if len(data) < 0x3f:
        return struct.pack('<H', (code << 6) | len(data)) + data
    return struct.pack('<HI', (code << 6) | 0x3f, len(data)) + data


class Bits:
    def __init__(self):
        self.bits = []

    def u(self, v, n):
        self.bits += [(v >> (n - 1 - i)) & 1 for i in range(n)]

    def s(self, v, n):
        self.u(v & ((1 << n) - 1), n)

    def bytes(self):
        b = self.bits + [0] * (-len(self.bits) % 8)
        return bytes(int(''.join(map(str, b[i:i + 8])), 2) for i in range(0, len(b), 8))


def sbits(*vals):
    return max(max(abs(v) for v in vals).bit_length() + 1, 2)


def rect(x0, x1, y0, y1):
    b = Bits()
    n = sbits(x0, x1, y0, y1)
    b.u(n, 5)
    for v in (x0, x1, y0, y1):
        b.s(v, n)
    return b.bytes()


def picture_tags(pid, png):
    """DefineBitsLossless2 + DefineShape (the picture over the mask) + DefineSprite: ids pid..pid+2."""
    im = Image.open(png).convert('RGBA')
    w, h = im.size
    argb = bytearray()
    for r, g, b, a in im.getdata():
        argb += bytes((a, r * a // 255, g * a // 255, b * a // 255))
    out = tag(36, struct.pack('<HBHH', pid, 5, w, h) + zlib.compress(bytes(argb), 9))
    x, y, mw, mh = MASK
    sx, sy = round(mw / w * 65536), round(mh / h * 65536)
    shape = Bits()
    shape.u(1, 8)                                  # one fill style
    shape.u(0x41, 8)                               # clipped bitmap
    shape.u(pid, 8)
    shape.u(pid >> 8, 8)
    shape.u(1, 1)                                  # matrix: scale
    n = sbits(sx, sy)
    shape.u(n, 5)
    shape.s(sx, n)
    shape.s(sy, n)
    shape.u(0, 1)                                  # no rotation
    n = sbits(x, y)
    shape.u(n, 5)
    shape.s(x, n)
    shape.s(y, n)
    pad = len(shape.bits) % 8
    shape.u(0, (8 - pad) % 8)
    shape.u(0, 8)                                  # no line styles
    shape.u(1, 4)                                  # fill bits
    shape.u(0, 4)                                  # line bits
    shape.u(0, 1)                                  # style change: move to (x, y), fill style 1
    shape.u(0b00101, 5)
    n = sbits(x, y)
    shape.u(n, 5)
    shape.s(x, n)
    shape.s(y, n)
    shape.u(1, 1)
    for dx, dy in ((mw, 0), (0, mh), (-mw, 0), (0, -mh)):   # clockwise edges
        n = sbits(dx, dy)
        shape.u(1, 1)
        shape.u(1, 1)
        shape.u(n - 2, 4)
        shape.u(1, 1)                              # general line
        shape.s(dx, n)
        shape.s(dy, n)
    shape.u(0, 6)                                  # end
    out += tag(2, struct.pack('<H', pid + 1) + rect(x, x + mw, y, y + mh) + shape.bytes())
    place = tag(26, bytes([0x02]) + struct.pack('<HH', 1, pid + 1))
    out += tag(39, struct.pack('<HH', pid + 2, 1) + place + tag(1, b'') + tag(0, b''))
    return out


def library_abc(ids, pictures):
    abc = Abc()
    movieclip = abc.qname('flash.display', 'MovieClip')
    by_name = abc.qname('flash.utils', 'getDefinitionByName')
    gen_path = abc.qname('', 'genSwfFilePath')
    load = abc.qname('', 'load')
    defs = []
    for i in ids:
        code = bytearray(b'\xd0\x30\xd0\x49\x00')                       # getlocal0 pushscope; super()
        if i not in pictures:
            code += b'\x5d' + u30(by_name) + push_string(abc, 'bitemycode.loader.DynamicLoader') + b'\x46' + u30(by_name) + b'\x01'
            code += b'\x5d' + u30(by_name) + push_string(abc, 'ninjasaga.data.Data') + b'\x46' + u30(by_name) + b'\x01'
            code += push_string(abc, 'skills') + push_string(abc, f'skill_{i}') + b'\x46' + u30(gen_path) + b'\x02'
            code += b'\xd0' + push_string(abc, 'icon') + b'\x20' + b'\x26'      # this, "icon", null, true
            code += b'\x4f' + u30(load) + b'\x05'                              # DynamicLoader.load(...)
        code += b'\x47'                                                     # return
        ctor = abc.method(bytes(code), 6)
        name = abc.qname('', f'skill_{i}')
        defs.append((abc.add_class(name, movieclip, ctor), name, movieclip))
    return abc.build(defs)


def library_swf(ids, pictures):
    # frame size 0..19200 x 0..12000 twips, 24 fps, 1 frame
    body = bytearray(rect(0, 19200, 0, 12000) + struct.pack('<HH', 24 << 8, 1))
    body += tag(69, struct.pack('<I', 0x08))                              # FileAttributes: AS3
    symbols = []
    for k, i in enumerate(ids):
        if i in pictures:
            body += picture_tags(1 + 3 * k, pictures[i])
            symbols.append((3 + 3 * k, f'skill_{i}'))
    body += tag(82, struct.pack('<I', 1) + b'gj\x00' + library_abc(ids, pictures))
    if symbols:
        body += tag(76, struct.pack('<H', len(symbols)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in symbols))
    body += tag(1, b'') + tag(0, b'')
    return b'CWS' + bytes([10]) + struct.pack('<I', 8 + len(body)) + zlib.compress(bytes(body), 9)


def draw(i):
    """The icon of a jutsu SWF, cut to its mask (FFDec draws the clip at 2x over its whole bounds)."""
    swf, out = os.path.join(SWFS, f'skill_{i}.swf'), os.path.join(PNGS, f'{i}.png')
    cid = swfart.class_id(swf, 'icon')
    tmp = tempfile.mkdtemp(prefix='gj-icon-')
    try:
        subprocess.run([swfart.FFDEC, '-zoom', '2', '-selectid', str(cid), '-format', 'sprite:png', '-export', 'sprite', tmp, swf],
                       capture_output=True, timeout=300)
        png = None
        for _ in range(60):   # the CLI may return before the file is written
            found = [os.path.join(r, f) for r, _, fs in os.walk(tmp) for f in fs if f == '1.png']
            if found and os.path.getsize(found[0]) > 0:
                png = found[0]
                break
            time.sleep(0.5)
        if not png:
            return f'{i}: FFDec drew nothing'
        time.sleep(0.2)
        im = Image.open(png).convert('RGBA')
        box = im.getbbox()
        if not box:
            return f'{i}: empty icon'
        im = im.crop(box)
        if abs(im.width - SIZE[0]) <= 3 and abs(im.height - SIZE[1]) <= 3:
            im = im.resize(SIZE, Image.LANCZOS)
        else:   # smaller than its mask: centred, as it was
            canvas = Image.new('RGBA', SIZE, (0, 0, 0, 0))
            im.thumbnail(SIZE, Image.LANCZOS)
            canvas.paste(im, ((SIZE[0] - im.width) // 2, (SIZE[1] - im.height) // 2))
            im = canvas
        im.save(out)
        return None
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    skills = json.load(open(SKILLS, encoding='utf-8'))
    ids = sorted(int(s['dbid']) for s in skills.values() if os.path.exists(os.path.join(SWFS, f"skill_{int(s['dbid'])}.swf")))
    os.makedirs(PNGS, exist_ok=True)
    todo = [i for i in ids if not os.path.exists(os.path.join(PNGS, f'{i}.png'))]
    if todo:
        with ThreadPoolExecutor(6) as pool:
            for err in pool.map(draw, todo):
                if err:
                    print('icon', err)
    pictures = {i: os.path.join(PNGS, f'{i}.png') for i in ids if os.path.exists(os.path.join(PNGS, f'{i}.png'))}
    groups = {}
    for i in ids:
        groups.setdefault((i - 1) // 10, []).append(i)
    os.makedirs(OUT, exist_ok=True)
    for g, members in groups.items():
        lo, hi = g * 10 + 1, g * 10 + 10
        with open(os.path.join(OUT, f'skill_icon_{lo}-{hi}.swf'), 'wb') as f:
            f.write(library_swf(members, pictures))
    own = own_jutsu_without_library()
    for g, members in own.items():
        lo, hi = g * 10 + 1, g * 10 + 10
        with open(os.path.join(OUT, f'skill_icon_{lo}-{hi}.swf'), 'wb') as f:
            f.write(library_swf(members, {}))
    print(f'{len(ids)} jutsu icons ({len(pictures)} as pictures, {len(todo)} drawn now) in {len(groups)} libraries'
          f' + {sum(len(m) for m in own.values())} of 3.3\'s own in {len(own)} -> {OUT}')


def own_jutsu_without_library():
    """3.3's jutsu (gamedata skills, bloodline and senjutsu jutsu) whose icon library no client
    source has, by ten; their class loads the icon of their own SWF."""
    data = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata')
    names = []
    for f, key in (('skills', 'swfName'), ('bloodline_skills', 'swf_name'), ('senjutsu_skills', 'swf_name')):
        path = os.path.join(data, f + '.json')
        if os.path.exists(path):
            rows = json.load(open(path, encoding='utf-8'))
            names += [r.get(key) for r in (rows.values() if isinstance(rows, dict) else rows)]
    libraries = set()
    for base in (os.path.join(ROOT, 'client', 'source'), os.path.join(ROOT, 'client', 'extra')):
        for d, _, files in os.walk(base):
            if d.replace('\\', '/').endswith('swf/library/icons'):
                libraries.update(f for f in files if os.path.getsize(os.path.join(d, f)) > 0)
    skills = set()
    for base in (os.path.join(ROOT, 'client', 'source'), os.path.join(ROOT, 'client', 'extra')):
        for d, _, files in os.walk(base):
            if d.replace('\\', '/').endswith('swf/skills'):
                skills.update(files)
    groups = {}
    for n in names:
        if not n or not str(n).startswith('skill_') or not str(n)[6:].isdigit() or str(n)[6] == '0':
            continue   # "skill_01".."skill_09" live in the first library of the original client
        i = int(str(n)[6:])
        if i >= 20000 or f'{n}.swf' not in skills:
            continue   # Ninja Sage's (above) / a jutsu without a file draws nothing anyway
        g = (i - 1) // 10
        if f'skill_icon_{g * 10 + 1}-{g * 10 + 10}.swf' not in libraries:
            groups.setdefault(g, []).append(i)
    return {g: sorted(set(m)) for g, m in groups.items()}


if __name__ == '__main__':
    main()
