# Seasonal Pass screen (App\Game\Pass\SeasonPass; Ninja Sage has no pass): Ninja Sage's Dragon Hunt
# "Reward List" board (client/gj/ns/DragonHuntReward.swf) with its coloured rows as the pass tracks.
# Its reward slots are placed again: ten a row, in columns, so a column is one tier of the page:
#   fire row (dec0Txt)  Emblem+   IconMc4_0..9
#   gold row (dec1Txt)  Emblem    IconMc3_0..9
#   pink row (dec2Txt)  Free      IconMc2_0..9
#   blue row (dec3Txt)  no slots: the client puts the progress, the weekly challenges and the buttons there
# Title and row labels are text fields the client fills (Verdana Bold, every ASCII glyph embedded).
#   python tools/ninjasage/pass_art.py   -> client/gj/ns/SeasonPass.swf
import os
import struct
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
from spending_art import matrix, place_name, tag, tags  # noqa: E402

SRC = os.path.join(ROOT, 'client', 'gj', 'ns', 'DragonHuntReward.swf')
OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'SeasonPass.swf')

PANEL = 70          # panelMC
SLOT = 53           # a reward slot (skillIcon, rewardIcon); its origin is its middle
SCALE = 1.10
FIRST_X = 492.0     # px, the first column's middle (where the art's widest row starts)
STEP = 103.0        # px between columns
ROWS = {4: 278.0, 3: 507.0, 2: 723.0}   # row number -> the middle of its slots, px
FIRST_DEPTH = 600   # above the art, below nothing that overlaps the rows


def po_name(code, body):
    """Instance name of a PlaceObject2 (26) or PlaceObject3 (70), or None."""
    if code == 26:
        try:
            return place_name(body)
        except (ValueError, UnicodeDecodeError, IndexError):
            return None
    flags, flags2 = body[0], body[1]
    if not flags & 0x20:
        return None
    p = 4
    if flags2 & 0x08 or (flags2 & 0x10 and flags & 0x02):   # class name
        p = body.index(0, p) + 1
    rest = bytes([flags & 0xF7]) + body[2:4] + body[p:]          # as a PlaceObject2 without a colour transform
    if flags & 0x08:
        return None
    try:
        return place_name(rest)
    except (ValueError, UnicodeDecodeError, IndexError):
        return None


def slot(depth, name, x, y):
    body = bytes([0x26]) + struct.pack('<HH', depth, SLOT) + matrix(SCALE, round(x * 20), round(y * 20)) + name.encode() + b'\0'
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
            dropped = 0
            for c, b, w in tags(body, 4):
                if c in (26, 70) and (po_name(c, b) or '').startswith('IconMc'):
                    dropped += 1
                    continue
                if c == 1 and not done:   # the first ShowFrame: place the slots before it
                    depth = FIRST_DEPTH
                    for row, y in ROWS.items():
                        for k in range(10):
                            sub += slot(depth, f'IconMc{row}_{k}', FIRST_X + k * STEP, y)
                            depth += 1
                    done = True
                sub += w
            if dropped == 0:
                raise SystemExit('no reward slots found')
            out += tag(39, bytes(sub))
        else:
            out += whole
    if not done:
        raise SystemExit('panelMC not found')
    out[4:8] = struct.pack('<I', len(out))
    with open(OUT, 'wb') as f:
        f.write(bytes(out[:8]) + zlib.compress(bytes(out[8:]), 9) if raw[:3] == b'CWS' else bytes(out))
    print('->', OUT, len(out), 'bytes,', len(ROWS) * 10, 'slots')


if __name__ == '__main__':
    main()
