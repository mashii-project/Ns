# Token Spending screen (Ninja Sage's IndependenceSpending has no art in our sources): Ninja Sage's
# own Welcome board (client/gj/ns/WelcomeLogin.swf) with its day card placed 13 times, 5-5-3,
# instead of 7. Title, speech text and card labels are text fields the client fills.
#   python tools/ninjasage/spending_art.py   -> client/gj/ns/TokenSpending.swf
import os
import struct
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(ROOT, 'client', 'gj', 'ns', 'WelcomeLogin.swf')
OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'TokenSpending.swf')

PANEL = 58          # panelMC
CARD = 51           # a day card (dayTxt, iconMc, claimBtn, lock, tick)
SCALE = 0.82
COLUMNS = [1093.3, 1266.4, 1439.5, 1612.6, 1785.7]   # card origins in px (the art sits left of it)
ROWS = [189.0, 436.0, 683.0]
LAYOUT = [(c, 0) for c in range(5)] + [(c, 1) for c in range(5)] + [(c, 2) for c in (1, 2, 3)]
FIRST_DEPTH = 19


class Bits:
    def __init__(self):
        self.out, self.acc, self.n = bytearray(), 0, 0

    def put(self, value, width):
        for i in range(width - 1, -1, -1):
            self.acc = (self.acc << 1) | ((value >> i) & 1)
            self.n += 1
            if self.n == 8:
                self.out.append(self.acc)
                self.acc, self.n = 0, 0

    def signed(self, value, width):
        self.put(value & ((1 << width) - 1), width)

    def done(self):
        if self.n:
            self.out.append(self.acc << (8 - self.n))
            self.acc, self.n = 0, 0
        return bytes(self.out)


def width(*values):
    return max(max(abs(v).bit_length() + 1 for v in values), 1)


def matrix(scale, tx, ty):
    b = Bits()
    s = round(scale * 65536)
    n = width(s)
    b.put(1, 1)
    b.put(n, 5)
    b.signed(s, n)
    b.signed(s, n)
    b.put(0, 1)                      # no rotation
    t = width(tx, ty)
    b.put(t, 5)
    b.signed(tx, t)
    b.signed(ty, t)
    return b.done()


def tag(code, body):
    if len(body) < 0x3f:
        return struct.pack('<H', (code << 6) | len(body)) + body
    return struct.pack('<HI', (code << 6) | 0x3f, len(body)) + body


def tags(data, pos):
    while pos < len(data):
        h = struct.unpack_from('<H', data, pos)[0]
        code, ln, start = h >> 6, h & 0x3f, pos + 2
        if ln == 0x3f:
            ln = struct.unpack_from('<I', data, start)[0]
            start += 4
        yield code, data[start:start + ln], data[pos:start + ln]
        pos = start + ln
        if code == 0:
            return


def place_name(body):
    """The instance name of a PlaceObject2 (26), or None."""
    flags = body[0]
    if not flags & 0x20:
        return None
    p = 3 + (2 if flags & 0x02 else 0)
    if flags & 0x04:                  # skip MATRIX
        b0 = body[p]
        bit = 0

        def read(nbits):
            nonlocal bit
            v = 0
            for _ in range(nbits):
                byte = body[p + (bit >> 3)]
                v = (v << 1) | ((byte >> (7 - (bit & 7))) & 1)
                bit += 1
            return v
        if read(1):
            ns = read(5)
            read(ns * 2)
        if read(1):
            nr = read(5)
            read(nr * 2)
        nt = read(5)
        read(nt * 2)
        p += (bit + 7) >> 3
        del b0
    if flags & 0x08:                  # skip CXFORM: not used by the cards
        raise ValueError('colour transform before the name')
    if flags & 0x10:
        p += 2
    end = body.index(b'\0', p)
    return body[p:end].decode('utf-8')


def card(depth, name, col, row):
    body = bytes([0x26]) + struct.pack('<HH', depth, CARD) + matrix(SCALE, round(COLUMNS[col] * 20), round(ROWS[row] * 20)) + name.encode() + b'\0'
    return tag(26, body)


def main():
    raw = open(SRC, 'rb').read()
    if raw[:3] == b'CWS':
        data = raw[:8] + zlib.decompress(raw[8:])
    elif raw[:3] == b'FWS':
        data = raw
    else:
        raise SystemExit('not a SWF')
    nbits = data[8] >> 3
    head_end = 8 + (5 + nbits * 4 + 7) // 8 + 4
    out = bytearray(data[:head_end])
    done = False
    for code, body, whole in tags(data, head_end):
        if code == 39 and struct.unpack_from('<H', body, 0)[0] == PANEL:
            sub = bytearray(body[:4])
            placed = False
            for c, b, w in tags(body, 4):
                if c == 26 and (place_name(b) or '').startswith('day_'):
                    if not placed:
                        for i, (col, row) in enumerate(LAYOUT):
                            sub += card(FIRST_DEPTH + i, f'day_{i}', col, row)
                        placed = True
                    continue
                sub += w
            if not placed:
                raise SystemExit('no day cards found')
            out += tag(39, bytes(sub))
            done = True
        else:
            out += whole
    if not done:
        raise SystemExit('panelMC not found')
    out[4:8] = struct.pack('<I', len(out))
    with open(OUT, 'wb') as f:
        f.write(bytes(out[:8]) + zlib.compress(bytes(out[8:]), 9) if raw[:3] == b'CWS' else bytes(out))
    print('->', OUT, len(out), 'bytes,', len(LAYOUT), 'cards')


if __name__ == '__main__':
    main()
