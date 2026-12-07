# Lists the part names of item SWFs: for Ninja Sage files the instances named on the root
# timeline, for 3.3 files the classes of their SymbolClass table.
#   python tools/ninjasage/swf_parts.py <file.swf> [...]
import struct
import sys
import os

sys.path.insert(0, os.path.dirname(__file__))
from art_prints import body  # noqa: E402


def tags(b):
    nb = b[0] >> 3
    q = (5 + nb * 4 + 7) // 8 + 4
    while q + 2 <= len(b):
        h = struct.unpack('<H', b[q:q + 2])[0]
        q += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack('<I', b[q:q + 4])[0]
            q += 4
        yield code, b[q:q + ln]
        if code == 0:
            return
        q += ln


def cstr(data, i):
    j = data.index(b'\0', i)
    return data[i:j].decode('utf-8', 'replace'), j + 1


def root_names(b):
    """{name: character id} of PlaceObject2/3 with a name on the root timeline."""
    out = {}
    for code, data in tags(b):
        if code == 26:   # PlaceObject2
            flags = data[0]
            i = 3
            cid = None
            if flags & 0x02:
                cid = struct.unpack('<H', data[i:i + 2])[0]
                i += 2
            if flags & 0x20 and cid is not None:
                # matrix / colour transform / ratio come before the name
                i = skip_po2(data, flags, i)
                name, _ = cstr(data, i)
                out[name] = cid
    return out


class Bits:
    def __init__(self, data, i):
        self.d, self.p = data, i * 8

    def u(self, n):
        v = 0
        for _ in range(n):
            v = (v << 1) | ((self.d[self.p >> 3] >> (7 - (self.p & 7))) & 1)
            self.p += 1
        return v

    def byte(self):
        return (self.p + 7) // 8


def skip_matrix(data, i):
    b = Bits(data, i)
    if b.u(1):
        n = b.u(5); b.u(n); b.u(n)
    if b.u(1):
        n = b.u(5); b.u(n); b.u(n)
    n = b.u(5); b.u(n); b.u(n)
    return b.byte()


def skip_cxform(data, i):
    b = Bits(data, i)
    add, mul = b.u(1), b.u(1)
    n = b.u(4)
    if mul:
        for _ in range(4): b.u(n)
    if add:
        for _ in range(4): b.u(n)
    return b.byte()


def skip_po2(data, flags, i):
    if flags & 0x04:
        i = skip_matrix(data, i)
    if flags & 0x08:
        i = skip_cxform(data, i)
    if flags & 0x10:
        i += 2
    return i


def symbol_classes(b):
    out = {}
    for code, data in tags(b):
        if code == 76:
            n = struct.unpack('<H', data[:2])[0]
            i = 2
            for _ in range(n):
                cid = struct.unpack('<H', data[i:i + 2])[0]
                name, i = cstr(data, i + 2)
                out[name] = cid
    return out


if __name__ == '__main__':
    for f in sys.argv[1:]:
        b = body(open(f, 'rb').read())
        print(os.path.basename(f), 'root:', sorted(root_names(b)), 'classes:', sorted(symbol_classes(b)))
