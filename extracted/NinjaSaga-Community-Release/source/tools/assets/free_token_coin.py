# The Free Token coin of the HUD as an animated SWF: the game's own token coin (menu.swf, class
# menu_fla.Token_Animation_285: the 55 frame pulse, the shine sweeping over the coin, the two
# sparkles) with our coin picture in place of the T coin's face. So the F coin has the size and
# the animation of the G, T and M coins beside it.
#   python tools/assets/free_token_coin.py   -> client/gj/icons/free_token.swf
# Source picture: client/gj/icons/free_token.png (also the website's icon).
import os
import struct
import zlib

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
MENU = os.path.join(ROOT, 'client', 'source', '3.3.00810', 'swf', 'library', 'menu.swf')
PNG = os.path.join(ROOT, 'client', 'gj', 'icons', 'free_token.png')
OUT = os.path.join(ROOT, 'client', 'gj', 'icons', 'free_token.swf')

COIN = 932          # Token_Animation_285: the pulse
FACE = 925          # the T coin's picture inside it (replaced)
BITMAP = 1          # our picture's id (free in menu.swf's coin parts)
PIXELS = 192        # the picture is stored at this size (shown about 37 stage px wide)

DEFINERS = {2, 22, 32, 83, 46, 84, 39}


def load(path):
    b = open(path, 'rb').read()
    if b[:3] == b'CWS':
        b = b'FWS' + b[3:8] + zlib.decompress(b[8:])
    return b


def body_start(b):
    return 8 + (5 + (b[8] >> 3) * 4 + 7) // 8 + 4


def tags(b, q):
    """(code, data, whole tag bytes) of every tag from q on."""
    while q + 2 <= len(b):
        start = q
        h = struct.unpack_from('<H', b, q)[0]
        q += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack_from('<I', b, q)[0]
            q += 4
        yield code, b[q:q + ln], b[start:q + ln]
        if code == 0:
            return
        q += ln


def tag(code, data):
    return struct.pack('<HI', (code << 6) | 63, len(data)) + data


class Bits:
    def __init__(self):
        self.bits = []

    def u(self, value, n):
        for i in range(n - 1, -1, -1):
            self.bits.append((value >> i) & 1)
        return self

    def s(self, value, n):
        return self.u(value & ((1 << n) - 1), n)

    def bytes(self):
        bits = self.bits + [0] * (-len(self.bits) % 8)
        return bytes(int(''.join(map(str, bits[i:i + 8])), 2) for i in range(0, len(bits), 8))


def need(*values):
    """Bits a signed field needs for these values."""
    return max(max(abs(int(v)) for v in values).bit_length() + 1, 2)


def rect_bits(out, x0, x1, y0, y1):
    n = need(x0, x1, y0, y1)
    out.u(n, 5).s(x0, n).s(x1, n).s(y0, n).s(y1, n)


def read_rect(d, i):
    """(x0, x1, y0, y1) in twips of a RECT at byte i."""
    n = d[i] >> 3
    value = int.from_bytes(d[i:i + (5 + 4 * n + 7) // 8], 'big')
    total = ((5 + 4 * n + 7) // 8) * 8
    out = []
    for k in range(4):
        v = (value >> (total - 5 - n * (k + 1))) & ((1 << n) - 1)
        out.append(v - (1 << n) if v >> (n - 1) else v)
    return out


def placed(sprite):
    """Character ids a sprite's timeline places."""
    out = set()
    for code, d, _ in tags(sprite, 4):
        if code in (26, 70):
            flags = d[0]
            i = 3 if code == 26 else 4
            if code == 70 and (d[1] & 8 or (d[1] & 16 and flags & 2)):
                i = d.index(b'\x00', i) + 1
            if flags & 2:
                out.add(struct.unpack_from('<H', d, i)[0])
    return out


def bitmap_tag(im):
    """DefineBitsLossless2: ARGB with the colours multiplied by alpha."""
    im = im.convert('RGBA')
    raw = bytearray()
    for r, g, b, a in im.getdata():
        raw += bytes((a, r * a // 255, g * a // 255, b * a // 255))
    return tag(36, struct.pack('<HBHH', BITMAP, 5, im.width, im.height) + zlib.compress(bytes(raw), 9))


def face_tag(x0, x1, y0, y1, pixels):
    """DefineShape3: a rectangle (twips) filled with the picture."""
    w, h = x1 - x0, y1 - y0
    out = Bits()
    rect_bits(out, x0, x1, y0, y1)
    head = struct.pack('<H', FACE) + out.bytes()
    fill = Bits()
    sx = round(w / pixels * 65536)
    sy = round(h / pixels * 65536)
    n = need(sx, sy)
    fill.u(1, 1).u(n, 5).s(sx, n).s(sy, n).u(0, 1)
    n = need(x0, y0)
    fill.u(n, 5).s(x0, n).s(y0, n)
    styles = bytes((1, 0x41)) + struct.pack('<H', BITMAP) + fill.bytes() + bytes((0,))   # one smoothed clipped bitmap fill, no lines
    sh = Bits().u(1, 4).u(0, 4)                                  # fill bits, line bits
    n = need(x0, y0)
    sh.u(0, 1).u(0, 1).u(0, 1).u(1, 1).u(0, 1).u(1, 1).u(n, 5).s(x0, n).s(y0, n).u(1, 1)   # move to the corner, fill style 1
    for dx, dy in ((w, 0), (0, h), (-w, 0), (0, -h)):
        n = need(dx, dy)
        sh.u(1, 1).u(1, 1).u(n - 2, 4).u(1, 1).s(dx, n).s(dy, n)
    sh.u(0, 6)

    return tag(32, head + styles + sh.bytes())


def main():
    menu = load(MENU)
    defs = {}
    for code, d, whole in tags(menu, body_start(menu)):
        if code in DEFINERS:
            defs[struct.unpack_from('<H', d, 0)[0]] = (code, d, whole)
    wanted = []

    def collect(cid):
        code, d, _ = defs[cid]
        if code == 39:
            for child in sorted(placed(d)):
                if child not in wanted:
                    collect(child)
        wanted.append(cid)

    collect(COIN)
    # the T coin's picture: its box holds the coin (a square) with its shadow under it
    x0, x1, y0, y1 = read_rect(defs[FACE][1], 2)
    side = x1 - x0
    out = bytearray()
    out += tag(69, bytes((0x08, 0, 0, 0)))                       # ActionScript 3 file: the loader gets a MovieClip
    im = Image.open(PNG).convert('RGBA').resize((PIXELS, PIXELS), Image.LANCZOS)
    out += bitmap_tag(im)
    for cid in wanted:
        out += face_tag(x0, x0 + side, y0, y0 + side, PIXELS) if cid == FACE else defs[cid][2]
    out += tag(26, bytes((0x06,)) + struct.pack('<HH', 1, COIN) + bytes((0,)))   # the coin at the origin
    out += tag(1, b'') + tag(0, b'')
    box = Bits()
    rect_bits(box, 0, 2000, 0, 2000)
    head = box.bytes() + struct.pack('<HH', 24 << 8, 1)
    swf = b'FWS' + bytes((10,)) + struct.pack('<I', 8 + len(head) + len(out)) + head + bytes(out)
    open(OUT, 'wb').write(swf)
    print('free_token.swf:', len(swf), 'bytes, parts', wanted, 'face box (twips)', (x0, y0, x0 + side, y0 + side))


if __name__ == '__main__':
    main()
