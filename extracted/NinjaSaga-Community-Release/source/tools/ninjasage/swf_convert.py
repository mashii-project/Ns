# Turns a Ninja Sage item SWF into the shape the 3.3 client loads. Ninja Sage files place their
# parts (upper_body, weapon, hair, icon...) as named instances on the root timeline; 3.3 asks the
# file's application domain for classes with those names. The converter adds an ActionScript 3
# block that defines one dynamic MovieClip subclass per part and links it to the part's sprite
# (SymbolClass). Parts 3.3 expects but the file lacks get an empty sprite, so nothing is null.
#   python tools/ninjasage/swf_convert.py <in.swf> <out.swf> [part ...]
import os
import struct
import sys
import zlib

sys.path.insert(0, os.path.dirname(__file__))
from art_prints import body  # noqa: E402
from swf_parts import root_names, tags  # noqa: E402

DEFINE_SPRITE = 39
DEFINERS = {2, 22, 32, 83, 39, 46, 84, 37, 7, 34, 10, 48, 75, 11, 33, 6, 21, 35, 90, 20, 36, 14, 87, 60, 91, 88, 13, 62, 73}


# ---------------------------------------------------------------------------------------------
# ABC (ActionScript bytecode) writer: just enough for `public dynamic class X extends MovieClip {}`

def u30(v):
    out = bytearray()
    while True:
        b = v & 0x7f
        v >>= 7
        if v:
            out.append(b | 0x80)
        else:
            out.append(b)
            return bytes(out)


def pool(entries):
    """Constant pools store count + 1 (entry 0 is implicit); an empty pool is written as 0."""
    return u30(len(entries) + 1 if entries else 0) + b''.join(entries)


def abc_for(classes, base_pkg='flash.display', base_name='MovieClip'):
    strings = ['', base_pkg, base_name] + list(classes)
    sidx = {s: i + 1 for i, s in enumerate(strings)}
    ns_public, ns_base = 1, 2   # namespace pool indexes
    namespaces = [b'\x16' + u30(sidx['']), b'\x16' + u30(sidx[base_pkg])]
    multinames = [b'\x07' + u30(ns_base) + u30(sidx[base_name])]
    mn_base = 1
    mn_class = {}
    for c in classes:
        multinames.append(b'\x07' + u30(ns_public) + u30(sidx[c]))
        mn_class[c] = len(multinames)

    cpool = (pool([]) + pool([]) + pool([])
             + pool([u30(len(s.encode('utf-8'))) + s.encode('utf-8') for s in strings])
             + pool(namespaces) + pool([]) + pool(multinames))

    n = len(classes)
    method = u30(0) + u30(0) + u30(0) + b'\x00'          # no params, any return, no name, no flags
    methods = [method] * (1 + 2 * n)                      # 0 = script init, then iinit/cinit pairs
    out = bytearray(struct.pack('<HH', 16, 46)) + cpool
    out += u30(len(methods)) + b''.join(methods)
    out += u30(0)                                         # metadata
    out += u30(n)
    for i, c in enumerate(classes):                       # instance_info: dynamic (flags 0)
        out += u30(mn_class[c]) + u30(mn_base) + b'\x00' + u30(0) + u30(1 + 2 * i) + u30(0)
    for i, c in enumerate(classes):                       # class_info
        out += u30(2 + 2 * i) + u30(0)
    # script: one class trait per class
    out += u30(1) + u30(0) + u30(n)
    for i, c in enumerate(classes):
        out += u30(mn_class[c]) + b'\x04' + u30(i + 1) + u30(i)

    bodies = []
    init = bytearray(b'\xd0\x30')                         # getlocal0, pushscope
    for i, c in enumerate(classes):
        init += b'\x65\x00'                               # getscopeobject 0
        init += b'\x60' + u30(mn_base)                    # getlex MovieClip
        init += b'\x58' + u30(i)                          # newclass i
        init += b'\x68' + u30(mn_class[c])                # initproperty X
    init += b'\x47'                                       # returnvoid
    bodies.append(u30(0) + u30(2) + u30(1) + u30(0) + u30(1) + u30(len(init)) + bytes(init) + u30(0) + u30(0))
    iinit = b'\xd0\x30\xd0\x49\x00\x47'                   # getlocal0 pushscope getlocal0 constructsuper 0 returnvoid
    cinit = b'\xd0\x30\x47'
    for i in range(n):
        bodies.append(u30(1 + 2 * i) + u30(1) + u30(1) + u30(1) + u30(2) + u30(len(iinit)) + iinit + u30(0) + u30(0))
        bodies.append(u30(2 + 2 * i) + u30(1) + u30(1) + u30(1) + u30(2) + u30(len(cinit)) + cinit + u30(0) + u30(0))
    out += u30(len(bodies)) + b''.join(bodies)
    return bytes(out)


# ---------------------------------------------------------------------------------------------
# SWF writing

def tag(code, data):
    if len(data) < 0x3f:
        return struct.pack('<H', (code << 6) | len(data)) + data
    return struct.pack('<HI', (code << 6) | 0x3f, len(data)) + data


def empty_sprite(cid):
    return tag(DEFINE_SPRITE, struct.pack('<HH', cid, 1) + tag(1, b'') + tag(0, b''))


def header_len(b):
    nb = b[0] >> 3
    return (5 + nb * 4 + 7) // 8 + 4


def convert_bytes(raw, parts=(), version=None):
    """Returns (CWS bytes, info) for a Ninja Sage item SWF."""
    b = body(raw)
    if b is None:
        raise ValueError('not a SWF')
    names = root_names(b)
    kinds = {}
    max_id = 0
    for code, data in tags(b):
        if code in DEFINERS and len(data) >= 2:
            cid = struct.unpack('<H', data[:2])[0]
            kinds[cid] = code
            max_id = max(max_id, cid)
    links = {}
    for name, cid in names.items():
        if kinds.get(cid) != DEFINE_SPRITE:
            raise ValueError(f'part {name} is not a sprite (tag {kinds.get(cid)})')
        links[name] = cid
    added = []
    for p in parts:
        if p not in links:
            # a part saved under another name (Grimoire: "accessories", Sakura Pink Lantern:
            # "back_item"): the one other drawing of the file stands in for it
            others = [n for n in names if n not in parts and n != 'icon' and '.' not in n]
            if len(others) == 1 and kinds.get(names[others[0]]) == DEFINE_SPRITE:
                links[p] = names[others[0]]
                continue
            max_id += 1
            links[p] = max_id
            added.append(p)
    classes = sorted(links)

    out = bytearray(b[:header_len(b)])
    inserted = False
    for code, data in tags(b):
        if code in (72, 76, 82):          # an earlier ABC / SymbolClass would clash with ours
            continue
        if code == 69:                    # FileAttributes: ActionScript 3
            data = bytes([data[0] | 0x08]) + data[1:]
        if code == 1 and not inserted:
            for p in added:
                out += empty_sprite(links[p])
            out += tag(82, struct.pack('<I', 1) + b'gj\x00' + abc_for(classes))
            sc = struct.pack('<H', len(classes))
            for c in classes:
                sc += struct.pack('<H', links[c]) + c.encode('utf-8') + b'\x00'
            out += tag(76, sc)
            inserted = True
        if code == 0:
            out += tag(0, b'')
            break
        out += tag(code, data)
    if not inserted:
        raise ValueError('no frame in the file')
    ver = version or max(raw[3], 10)
    total = 8 + len(out)
    cws = b'CWS' + bytes([ver]) + struct.pack('<I', total) + zlib.compress(bytes(out), 9)
    return cws, {'parts': classes, 'added': added}


def convert(src, dst, parts=()):
    cws, info = convert_bytes(open(src, 'rb').read(), parts)
    os.makedirs(os.path.dirname(dst) or '.', exist_ok=True)
    with open(dst, 'wb') as f:
        f.write(cws)
    return info


if __name__ == '__main__':
    print(convert(sys.argv[1], sys.argv[2], sys.argv[3:]))
