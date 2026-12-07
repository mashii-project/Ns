# Ninja Sage's Wall of Fame (Panels.WallOfFame) as a screen of its own: its art is in Ninja Sage's
# main client (NinjaSage.swf). FFDec exports the panel sprite as a standalone SWF whose root timeline
# holds the panel's parts (the client opens it with its root as the panel; the file is marked AS3 so
# that root loads as a MovieClip). The Fame button of Ninja Sage's clan village (Panels.ClanVillage
# btn_fame) becomes the Event Menu picture.
#   python tools/ninjasage/fame_art.py   -> client/gj/ns/WallOfFame.swf, client/gj/icons/ns_wall_of_fame.png
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
import hud_icons  # noqa: E402
from minigame_art import header_len, swf_tags, tag  # noqa: E402

SRC = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'NinjaSage.swf')
OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'WallOfFame.swf')
ICON = os.path.join(ROOT, 'client', 'gj', 'icons', 'ns_wall_of_fame.png')


def as3(b):
    """The FWS file marked as an AS3 movie (FileAttributes), so its root loads as a MovieClip."""
    out = bytearray(b[:header_len(b)])
    for code, data in swf_tags(b):
        if code == 69:
            data = struct.pack('<I', struct.unpack_from('<I', data, 0)[0] | 0x08)
        out += tag(code, data)
    struct.pack_into('<I', out, 4, len(out))
    return bytes(out)


def main():
    tmp = tempfile.mkdtemp(prefix='gj-fame-')
    try:
        fws = os.path.join(tmp, 'ns.swf')
        subprocess.run([swfart.FFDEC, '-decompress', SRC, fws], check=True, capture_output=True)
        panel = swfart.class_id(fws, 'Panels.WallOfFame')
        exp = os.path.join(tmp, 'out')
        subprocess.run([swfart.FFDEC, '-selectid', str(panel), '-format', 'sprite:swf', '-export', 'sprite', exp, fws],
                       check=True, capture_output=True)
        one = next(os.path.join(r, f) for r, _, fs in os.walk(exp) for f in fs if f == '1.swf')
        b = open(one, 'rb').read()
        if b[:3] == b'CWS':
            b = b[:8] + zlib.decompress(b[8:])
        b = as3(b)
        head = bytearray(b[:8])
        head[0:3] = b'CWS'
        open(OUT, 'wb').write(bytes(head) + zlib.compress(b[8:], 9))
        print(OUT, os.path.getsize(OUT))
        village = swfart.class_id(fws, 'Panels.ClanVillage')
        fame = hud_icons.placed(fws, village)['btn_fame']
        print(ICON, hud_icons.render(fws, fame, ICON, tmp))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
