# Side bar icons drawn from Ninja Sage's own HUD buttons (NinjaSage.swf, class Panels.HUD: the
# button placed under the instance name) for the map side bar (server SideButtons "icon"), and
# Event Menu pictures from the buttons of its village (Panels.Village) and parts of its screens:
#   python tools/ninjasage/hud_icons.py [ns_<name> ...]   -> client/gj/icons/ns_<name>.png
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
from PIL import Image  # noqa: E402

SRC = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'NinjaSage.swf')
OUT = os.path.join(ROOT, 'client', 'gj', 'icons')

# (class, instance name) -> our icon name
ICONS = {('Panels.HUD', 'btn_ContestShop'): 'ns_contest_shop', ('Panels.HUD', 'btn_ChuninPackages'): 'ns_chunin_packages',
         ('Panels.HUD', 'btn_MekkorvathPackage'): 'ns_elemental_package',
         # the Seasonal Pass (Ninja Sage has none): its clan war Leaderboard button, relabelled by pass_icon.py
         ('Panels.ClanVillage', 'btn_ClanWarLeaderboard'): 'ns_pass_art',
         # the Encyclopedia building of its village (Event Menu > Main Features here)
         ('Panels.Village', 'btn_Encyclopedia'): 'ns_encyclopedia'}

# pictures from our own copies of its screens (client/gj/ns/<screen>.swf, logos already Genjutsu's:
# tools/client-build/ns-panels.mjs LOGOS): (screen, sprite id, depths kept) -> our icon name.
# Redeem Ticket (Event Menu > Main Features here): the gift box (depth 6) and ticket (depth 7) of
# its panel 206 (its Recharge screen's button is a wide "Exchange" label, too small on a card).
SCREEN_ICONS = {('RedeemTicket', 206, (6, 7)): 'ns_redeem_ticket'}

# buttons of its screens we do not use whole (client/swfpanels/<screen>.swf): (screen, instance
# name) -> our icon name. Its Arena village's menu: Profile opens ArenaStatistic, Preset ArenaPreset
# (Event Menu > Main Features here).
PANEL_ICONS = {('ArenaVillage', 'btn_card'): 'ns_arena_profile', ('ArenaVillage', 'btn_hint'): 'ns_arena_preset'}


def panel_part(fws, name):
    """The character id an instance name places in any sprite of a screen."""
    for code, d in swfart._tags(fws):
        if code == 39:
            found = placed(fws, struct.unpack_from('<H', d, 0)[0]).get(name)
            if found is not None:
                return found
    return None


def screen_layers(screen, sprite_id, depths, out_swf):
    """A copy of a screen whose sprite keeps only the objects at the given depths (uncompressed)."""
    b = open(os.path.join(ROOT, 'client', 'gj', 'ns', screen + '.swf'), 'rb').read()
    if b[:3] == b'CWS':
        b = b'FWS' + b[3:8] + zlib.decompress(b[8:])
    nb = b[8] >> 3
    q = 8 + (5 + nb * 4 + 7) // 8 + 4
    out = bytearray(b[:q])

    def put(code, data):
        out.extend(struct.pack('<HI', (code << 6) | 63, len(data)))
        out.extend(data)

    for code, d in _raw_tags(b, q):
        if code == 39 and struct.unpack_from('<H', d, 0)[0] == sprite_id:
            kept = bytearray(d[:4])
            for c, s in _raw_tags(d, 4):
                depth = struct.unpack_from('<H', s, 1 if c == 26 else 2)[0] if c in (26, 70) else None
                if depth is None or depth in depths:
                    kept.extend(struct.pack('<HI', (c << 6) | 63, len(s)))
                    kept.extend(s)
            d = bytes(kept)
        put(code, d)
    struct.pack_into('<I', out, 4, len(out))
    with open(out_swf, 'wb') as f:
        f.write(out)


def _raw_tags(b, q):
    while q + 2 <= len(b):
        h = struct.unpack_from('<H', b, q)[0]
        q += 2
        code, ln = h >> 6, h & 63
        if ln == 63:
            ln = struct.unpack_from('<I', b, q)[0]
            q += 4
        yield code, b[q:q + ln]
        q += ln
        if code == 0:
            break


def placed(fws, sprite_id):
    """{instance name: character id} of the objects a sprite places."""
    out = {}
    for code, d in swfart._tags(fws):
        if code != 39 or struct.unpack_from('<H', d, 0)[0] != sprite_id:
            continue
        q = 4
        while q + 2 <= len(d):
            h = struct.unpack_from('<H', d, q)[0]
            q += 2
            c, ln = h >> 6, h & 63
            if ln == 63:
                ln = struct.unpack_from('<I', d, q)[0]
                q += 4
            body = d[q:q + ln]
            q += ln
            if c in (26, 70):          # PlaceObject2 / PlaceObject3
                flags = body[0]
                p = 1
                flags2 = 0
                if c == 70:
                    flags2 = body[1]
                    p = 2
                p += 2                  # depth
                if c == 70 and (flags2 & 0x08 or (flags2 & 0x10 and flags & 0x02)):
                    e = body.index(b'\0', p)   # class name
                    p = e + 1
                cid = None
                if flags & 0x02:
                    cid = struct.unpack_from('<H', body, p)[0]
                    p += 2
                if flags & 0x04:        # matrix
                    p += _matrix_len(body, p)
                if flags & 0x08:        # color transform
                    p += _cxform_len(body, p)
                if flags & 0x10:        # ratio
                    p += 2
                if flags & 0x20 and cid is not None:
                    e = body.index(b'\0', p)
                    out[body[p:e].decode('latin1')] = cid
            if c == 0:
                break
    return out


def _bits(b, p):
    class R:
        def __init__(self):
            self.pos = p * 8

        def read(self, n):
            v = 0
            for _ in range(n):
                v = (v << 1) | ((b[self.pos >> 3] >> (7 - (self.pos & 7))) & 1)
                self.pos += 1
            return v
    return R()


def _matrix_len(b, p):
    r = _bits(b, p)
    if r.read(1):
        n = r.read(5)
        r.read(n * 2)
    if r.read(1):
        n = r.read(5)
        r.read(n * 2)
    n = r.read(5)
    r.read(n * 2)
    return (r.pos - p * 8 + 7) // 8


def _cxform_len(b, p):
    r = _bits(b, p)
    add, mult = r.read(1), r.read(1)
    n = r.read(4)
    r.read(n * 4 * (add + mult))
    return (r.pos - p * 8 + 7) // 8


def render(fws, cid, out, tmp):
    """A button's up state (or a sprite's first frame), cropped, as a 128 px picture."""
    png = os.path.join(tmp, f'{cid}.png')
    try:
        swfart.sprite(fws, f'#{cid}', png, zoom=3, timeout=120)
    except RuntimeError:
        exp = os.path.join(tmp, f'b{cid}')
        subprocess.run([swfart.FFDEC, '-zoom', '3', '-selectid', str(cid), '-format', 'button:png', '-export', 'button', exp, fws],
                       capture_output=True, timeout=300)
        files = [os.path.join(r, f) for r, _, fs in os.walk(exp) for f in fs if f.endswith('.png')]
        if not files:
            raise RuntimeError(f'#{cid}: FFDec drew nothing')
        im = swfart.drop_hitbox(Image.open(sorted(files)[0]).convert('RGBA'))
        im.crop(im.getbbox()).save(png)
    im = Image.open(png).convert('RGBA')
    im.thumbnail((128, 128), Image.LANCZOS)
    im = swfart.drop_hitbox(im)
    im.crop(im.getbbox()).save(out)
    return im.size


def main(only):
    tmp = tempfile.mkdtemp(prefix='gj-hud-')
    try:
        fws = os.path.join(tmp, 'ns.swf')
        parts = {}
        for (cls, name), icon in ICONS.items():
            if only and icon not in only:
                continue
            if not os.path.exists(fws):
                subprocess.run([swfart.FFDEC, '-decompress', SRC, fws], check=True, capture_output=True)
            if cls not in parts:
                parts[cls] = placed(fws, swfart.class_id(fws, cls))
            if name not in parts[cls]:
                print('MISSING', cls, name)
                continue
            out = os.path.join(OUT, icon + '.png')
            print(name, '#' + str(parts[cls][name]), render(fws, parts[cls][name], out, tmp), '->', out)
        for (screen, sprite_id, depths), icon in SCREEN_ICONS.items():
            if only and icon not in only:
                continue
            path = os.path.join(tmp, screen + '-layers.swf')
            screen_layers(screen, sprite_id, depths, path)
            out = os.path.join(OUT, icon + '.png')
            print(screen, '#' + str(sprite_id), depths, render(path, sprite_id, out, tmp), '->', out)
        for (screen, name), icon in PANEL_ICONS.items():
            if only and icon not in only:
                continue
            path = os.path.join(tmp, screen + '.swf')
            if not os.path.exists(path):
                src = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'swfpanels', screen + '.swf')
                subprocess.run([swfart.FFDEC, '-decompress', src, path], check=True, capture_output=True)
            cid = panel_part(path, name)
            if cid is None:
                print('MISSING', screen, name)
                continue
            out = os.path.join(OUT, icon + '.png')
            print(screen, name, '#' + str(cid), render(path, cid, out, tmp), '->', out)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main(set(sys.argv[1:]))
