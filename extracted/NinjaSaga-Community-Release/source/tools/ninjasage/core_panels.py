# Ninja Sage screens that live in its main client (NinjaSage.swf, Panels.*), each as a screen file of
# its own, the way fame_art.py cut the Wall of Fame: FFDec exports the panel sprite as a standalone
# SWF whose root timeline holds the panel's parts; the file is marked AS3 so that root loads as a
# MovieClip (the client opens it with gjNsScreenOpen(name, fn, true)).
#   python tools/ninjasage/core_panels.py PetVilla [Blacksmith ...]   -> client/gj/ns/<Name>.swf
# A 3.3 panel's art the same way (its class's sprite, without the class):
#   python tools/ninjasage/core_panels.py --from client/source/3.3.00810/swf/panels/shop_new.swf \
#       --class ninjasaga.linkage.ShopPanel MarketShop            -> client/gj/ns/MarketShop.swf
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
from fame_art import as3  # noqa: E402

SRC = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'NinjaSage.swf')
OUT_DIR = os.path.join(ROOT, 'client', 'gj', 'ns')


def art_only(fws):
    """A panel whose class is the file's own timeline (a 3.3 panel SWF): the file without its code
    (DoABC) and class links (SymbolClass), so its timeline loads as a plain MovieClip."""
    from fame_art import header_len, swf_tags, tag
    b = open(fws, 'rb').read()
    out = bytearray(b[:header_len(b)])
    for code, data in swf_tags(b):
        if code not in (72, 82, 76):
            out += tag(code, data)
    struct.pack_into('<I', out, 4, len(out))
    return bytes(out)


def export(fws, name, tmp, cls=None):
    panel = swfart.class_id(fws, cls or 'Panels.' + name)
    if panel == 0:
        write(art_only(fws), name)
        return
    exp = os.path.join(tmp, name)
    subprocess.run([swfart.FFDEC, '-selectid', str(panel), '-format', 'sprite:swf', '-export', 'sprite', exp, fws],
                   check=True, capture_output=True)
    one = next(os.path.join(r, f) for r, _, fs in os.walk(exp) for f in fs if f == '1.swf')
    b = open(one, 'rb').read()
    if b[:3] == b'CWS':
        b = b[:8] + zlib.decompress(b[8:])
    write(b, name)


def write(b, name):
    b = as3(b)
    head = bytearray(b[:8])
    head[0:3] = b'CWS'
    out = os.path.join(OUT_DIR, name + '.swf')
    open(out, 'wb').write(bytes(head) + zlib.compress(b[8:], 9))
    print(out, os.path.getsize(out))


def main(names, src=SRC, cls=None):
    tmp = tempfile.mkdtemp(prefix='gj-core-')
    try:
        fws = os.path.join(tmp, 'src.swf')
        subprocess.run([swfart.FFDEC, '-decompress', src, fws], check=True, capture_output=True)
        for name in names:
            export(fws, name, tmp, cls)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    args = sys.argv[1:]
    src, cls = SRC, None
    if '--from' in args:
        i = args.index('--from')
        src = os.path.join(ROOT, args[i + 1]) if not os.path.isabs(args[i + 1]) else args[i + 1]
        del args[i:i + 2]
    if '--class' in args:
        i = args.index('--class')
        cls = args[i + 1]
        del args[i:i + 2]
    main(args or ['PetVilla'], src, cls)
