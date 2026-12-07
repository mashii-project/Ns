# Item icons the 3.3 icon libraries lack. 3.3 draws an item's icon with Item.getItemIcon (and
# getMaterialIcon / getEssenceIcon / getCurrencyIcon): the class <swfName> of
# swf/library/item_icons/item_icon_before_801.swf (ids from 801 on: item_icon_<A>-<B>.swf, in
# fifties). Some items of the data library have their picture only in swf/library/library.swf
# (the Halloween dolls, the snowflakes, the letter lights, Rare Ninja Essence...) or under another
# class name (the Bijuu Stamps), so every screen that shows them (inventory, rewards, the
# Encyclopedia) drew an empty box. The build copies those pictures into the icon library:
#   - a class of library.swf: its sprite with everything it is made of, under new character ids
#   - a class of the icon library itself under another name (ALIAS): a sprite holding it
# and adds the classes (plain MovieClips, as the game's own). Items with no picture in any file
# are listed and left alone.
#
#   python tools/client-build/item_icons.py <built folder>      rewrites the icon libraries in
#                                                                <built folder>/swf/library/item_icons
#   python tools/client-build/item_icons.py <built folder> --check   only says what it would do
import json
import os
import struct
import sys
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'ninjasage'))
from abc_builder import Abc  # noqa: E402

ITEMS = os.path.join(ROOT, 'server', 'storage', 'app', 'gamedata', 'items.json')
# the picture's class in the icon library when it is not the item's swfName
ALIAS = {'item_715': 'stampBlue', 'item_716': 'stampYellow'}

DEFINES = {2, 22, 32, 83, 46, 84, 6, 21, 35, 90, 20, 36, 10, 48, 75, 91, 11, 33, 37, 39, 7, 34, 14, 87, 60}
COMPANIONS = {73, 74, 78, 88}        # font zones, text settings, scaling grid, font name: of the id at 0
SHAPE_VER = {2: 1, 22: 2, 32: 3, 83: 4}


# ---------------------------------------------------------------------------------- SWF reading
def read_swf(path):
    b = open(path, 'rb').read()
    if b[:3] == b'CWS':
        b = b'FWS' + b[3:8] + zlib.decompress(b[8:])
    elif b[:3] != b'FWS':
        raise ValueError(f'{path}: not a SWF this tool reads ({b[:3]!r})')
    return b


def header_len(b):
    return 8 + (5 + 4 * (b[8] >> 3) + 7) // 8 + 4


def tags(b, pos, end):
    """(code, data start, data length, tag start) of the tags from pos"""
    while pos + 2 <= end:
        at = pos
        h = struct.unpack_from('<H', b, pos)[0]
        pos += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack_from('<I', b, pos)[0]
            pos += 4
        yield code, pos, ln, at
        if code == 0:
            return
        pos += ln


def tag(code, data):
    if len(data) < 0x3f and code not in (2, 22, 32, 83, 20, 36, 21, 35):
        return struct.pack('<H', (code << 6) | len(data)) + data
    return struct.pack('<HI', (code << 6) | 0x3f, len(data)) + data


def u16(d, p):
    return struct.unpack_from('<H', d, p)[0]


class Bits:
    def __init__(self, d, pos):
        self.d, self.p = d, pos * 8

    def u(self, n):
        if n == 0:
            return 0
        end = self.p + n
        b0, b1 = self.p >> 3, (end + 7) >> 3
        v = int.from_bytes(self.d[b0:b1], 'big') >> (b1 * 8 - end)
        self.p = end
        return v & ((1 << n) - 1)

    @property
    def byte(self):
        return (self.p + 7) >> 3


def skip_rect(d, p):
    return p + (5 + 4 * (d[p] >> 3) + 7) // 8


def skip_matrix(d, p):
    b = Bits(d, p)
    for _ in range(2):                       # scale, rotate
        if b.u(1):
            n = b.u(5)
            b.u(2 * n)
    n = b.u(5)
    b.u(2 * n)
    return b.byte


def skip_cxform_alpha(d, p):
    b = Bits(d, p)
    add, mul = b.u(1), b.u(1)
    n = b.u(4)
    b.u(4 * n * (add + mul))
    return b.byte


# ---- shapes: the bitmaps of their fill styles ----
def fill_style(d, p, ver, refs):
    t = d[p]
    p += 1
    if t == 0x00:
        return p + (4 if ver >= 3 else 3)
    if t in (0x10, 0x12, 0x13):
        p = skip_matrix(d, p)
        n = d[p] & 0x0f
        p += 1 + n * (1 + (4 if ver >= 3 else 3))
        return p + (2 if t == 0x13 else 0)
    if t in (0x40, 0x41, 0x42, 0x43):
        if u16(d, p) != 0xffff:              # 65535: no bitmap
            refs.append(p)
        return skip_matrix(d, p + 2)
    raise ValueError(f'fill style {t:#x}')


def style_arrays(d, p, ver, refs):
    n = d[p]
    p += 1
    if n == 0xff:
        n = u16(d, p)
        p += 2
    for _ in range(n):
        p = fill_style(d, p, ver, refs)
    n = d[p]
    p += 1
    if n == 0xff:
        n = u16(d, p)
        p += 2
    for _ in range(n):
        if ver < 4:
            p += 2 + (4 if ver == 3 else 3)
        else:
            join, has_fill = (d[p + 2] >> 4) & 3, (d[p + 2] >> 3) & 1
            p += 4
            if join == 2:
                p += 2
            p = fill_style(d, p, 4, refs) if has_fill else p + 4
    return p


def shape_refs(code, d):
    ver = SHAPE_VER[code]
    refs = []
    p = skip_rect(d, 2)
    if ver == 4:
        p = skip_rect(d, p) + 1
    p = style_arrays(d, p, ver, refs)
    b = Bits(d, p)
    fb, lb = b.u(4), b.u(4)
    while True:
        if b.u(1) == 0:
            f = b.u(5)
            if f == 0:
                break
            if f & 1:
                n = b.u(5)
                b.u(2 * n)
            if f & 2:
                b.u(fb)
            if f & 4:
                b.u(fb)
            if f & 8:
                b.u(lb)
            if f & 16:
                p = style_arrays(d, b.byte, ver, refs)
                b = Bits(d, p)
                fb, lb = b.u(4), b.u(4)
        elif b.u(1):                         # straight edge
            n = b.u(4) + 2
            if b.u(1):
                b.u(2 * n)
            else:
                b.u(1 + n)
        else:                                # curved edge
            n = b.u(4) + 2
            b.u(4 * n)
    return refs


def place_ref(code, d, p):
    """where a display-list tag at p names a character (or None)"""
    if code in (4, 5, 15):                   # PlaceObject, RemoveObject, StartSound
        return p
    if code == 26:
        return p + 3 if d[p] & 0x02 else None
    if code == 70:
        f, f2 = d[p], d[p + 1]
        q = p + 4
        if f2 & 0x08 or (f2 & 0x10 and f & 0x02):
            q = d.index(b'\0', q) + 1
        return q if f & 0x02 else None
    return None


def refs_of(code, d):
    """byte offsets in a definition's data of the character ids it uses"""
    if code in SHAPE_VER:
        return shape_refs(code, d)
    if code == 39:
        out = []
        for c, p, ln, _ in tags(d, 4, len(d)):
            r = place_ref(c, d, p)
            if r is not None:
                out.append(r)
        return out
    if code in (11, 33):
        out = []
        p = skip_matrix(d, skip_rect(d, 2))
        gb, ab = d[p], d[p + 1]
        p += 2
        while d[p]:
            f = d[p]
            p += 1
            if f & 8:
                out.append(p)
                p += 2
            if f & 4:
                p += 4 if code == 33 else 3
            p += 2 * bool(f & 1) + 2 * bool(f & 2) + 2 * bool(f & 8)
            n = d[p]
            p += 1 + (n * (gb + ab) + 7) // 8
        return out
    if code == 37:
        p = skip_rect(d, 2)
        return [p + 2] if d[p] & 0x01 else []
    if code == 34:
        out = []
        p = 5
        while d[p]:
            f = d[p]
            if f & 0x10:
                raise ValueError('button with filters')
            out.append(p + 1)
            p = skip_cxform_alpha(d, skip_matrix(d, p + 5))
            p += bool(f & 0x20)
        return out
    if code in (46, 84, 7):
        raise ValueError(f'tag {code} (morph shape / old button) is not copied by this tool')
    return []                                # bitmaps, fonts, sounds, binary data


class Swf:
    def __init__(self, path):
        self.path = path
        self.b = read_swf(path)
        self.start = header_len(self.b)
        self.root = list(tags(self.b, self.start, len(self.b)))
        self.defs = {}                       # id -> (code, data start, length)
        self.names = {}                      # class -> id
        self.tables = None                   # JPEGTables
        for code, p, ln, _ in self.root:
            if code in DEFINES:
                self.defs[u16(self.b, p)] = (code, p, ln)
            elif code in (76, 56):
                q = p + 2
                for _ in range(u16(self.b, p)):
                    e = self.b.index(b'\0', q + 2)
                    self.names[self.b[q + 2:e].decode('utf-8', 'replace')] = u16(self.b, q)
                    q = e + 1
            elif code == 8:
                self.tables = self.b[p:p + ln]

    def data(self, cid):
        code, p, ln = self.defs[cid]
        return code, self.b[p:p + ln]

    def closure(self, cid, seen):
        """cid and every character it is made of, into seen"""
        if cid in seen:
            return
        if cid not in self.defs:
            raise ValueError(f'{os.path.basename(self.path)}: character {cid} is not defined')
        seen.add(cid)
        code, d = self.data(cid)
        for r in refs_of(code, d):
            self.closure(u16(d, r), seen)


# ---------------------------------------------------------------------------------- the classes
def classes_abc(names):
    abc = Abc()
    movieclip = abc.qname('flash.display', 'MovieClip')
    defs = []
    for n in names:
        ctor = abc.method(b'\xd0\x30\xd0\x49\x00\x47', 2)       # getlocal0 pushscope; super(); return
        mn = abc.qname('', n)
        defs.append((abc.add_class(mn, movieclip, ctor), mn, movieclip))
    return abc.build(defs)


# ---------------------------------------------------------------------------------- one library
def complete(target, lib, wanted):
    """target with the wanted classes added -> (bytes or None, {class: how}, [classes without art])"""
    how, none = {}, []
    copy = {}                                # class -> library character
    wrap = {}                                # class -> target character
    for cls in wanted:
        if cls in target.names:
            continue
        if ALIAS.get(cls) in target.names:
            wrap[cls] = target.names[ALIAS[cls]]
            how[cls] = 'as ' + ALIAS[cls]
        elif cls in lib.names:
            copy[cls] = lib.names[cls]
            how[cls] = 'from library.swf'
        else:
            none.append(cls)
    if not copy and not wrap:
        return None, how, none
    need = set()
    for cid in copy.values():
        lib.closure(cid, need)
    next_id = max(target.defs) + 1
    remap = {}
    out = bytearray()
    for code, p, ln, _ in lib.root:          # in the library's own order: parts before wholes
        if code == 6 and u16(lib.b, p) in need:
            if target.tables is None:
                target.tables = lib.tables
                out += tag(8, lib.tables)
            elif target.tables != lib.tables:
                raise ValueError('DefineBits pictures with different JPEG tables')
        if code in DEFINES and u16(lib.b, p) in need:
            d = bytearray(lib.b[p:p + ln])
            for r in refs_of(code, d):
                struct.pack_into('<H', d, r, remap[u16(d, r)])
            remap[u16(d, 0)] = next_id
            struct.pack_into('<H', d, 0, next_id)
            next_id += 1
            out += tag(code, bytes(d))
        elif code in COMPANIONS and u16(lib.b, p) in remap:
            d = bytearray(lib.b[p:p + ln])
            struct.pack_into('<H', d, 0, remap[u16(d, 0)])
            out += tag(code, bytes(d))
    symbols = [(remap[cid], cls) for cls, cid in copy.items()]
    for cls, cid in wrap.items():
        place = tag(26, bytes([0x02]) + struct.pack('<HH', 1, cid))
        out += tag(39, struct.pack('<HH', next_id, 1) + place + tag(1, b'') + tag(0, b''))
        symbols.append((next_id, cls))
        next_id += 1
    if next_id > 0xfffe:
        raise ValueError('out of character ids')
    out += tag(82, struct.pack('<I', 1) + b'gj_item_icons\x00' + classes_abc([c for _, c in symbols]))
    out += tag(76, struct.pack('<H', len(symbols)) + b''.join(struct.pack('<H', c) + n.encode() + b'\x00' for c, n in symbols))
    frame = next(at for code, _, _, at in target.root if code == 1)   # before the first ShowFrame
    b = bytearray(target.b[:frame] + out + target.b[frame:])
    struct.pack_into('<I', b, 4, len(b))
    return bytes(b), how, none


def icon_file(n):
    if n < 801:
        return 'item_icon_before_801.swf'
    hi = n if n % 50 == 0 else (n // 50 + 1) * 50
    return f'item_icon_{hi - 49}-{hi}.swf'


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    check = '--check' in sys.argv
    if len(args) != 1:
        sys.exit(__doc__ or 'usage: item_icons.py <built folder> [--check]')
    folder = os.path.join(args[0], 'swf', 'library')
    rows = json.load(open(ITEMS, encoding='utf-8'))
    rows = rows.values() if isinstance(rows, dict) else rows
    by_file, name_of = {}, {}
    for r in rows:
        digits = ''.join(c for c in str(r.get('id', '')) if c.isdigit())
        if not digits or not r.get('swfName'):
            continue
        by_file.setdefault(icon_file(int(digits)), []).append(r['swfName'])
        name_of[r['swfName']] = f"{r['id']} {str(r.get('name', '')).strip()}"
    lib = Swf(os.path.join(folder, 'library.swf'))
    added, none = 0, []
    for f, wanted in sorted(by_file.items()):
        path = os.path.join(folder, 'item_icons', f)
        if not os.path.exists(path):
            continue                         # Ninja Sage's libraries come whole from their own tool
        out, how, lacking = complete(Swf(path), lib, sorted(set(wanted)))
        none += lacking
        added += len(how)
        if out and not check:
            os.remove(path)                  # the build's file is a hard link to the source: never write through it
            open(path, 'wb').write(b'CWS' + out[3:8] + zlib.compress(out[8:], 9))
        if how and check:
            print(f + ': ' + ', '.join(f'{c} {h}' for c, h in sorted(how.items())))
    print(f"{added} item icons {'to add' if check else 'added'}"
          + (f"; no picture in any file: {', '.join(name_of[c] for c in none)}" if none else ''))


if __name__ == '__main__':
    main()
