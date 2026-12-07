# Christmas's minigame (Ninja Sage's Panels.PetFrenzy) as a screen of its own: its art is in Ninja
# Sage's main client (NinjaSage.swf, sprite 8634; the slimes it adds while playing are class Slimes,
# sprite 8480). FFDec exports a sprite as a standalone SWF (its first frame, with every part it
# uses); a slime is placed into that frame first so its whole timeline comes along, then class
# "Slimes" is linked to it again, so the client can make new ones.
#   python tools/ninjasage/minigame_art.py   -> client/gj/ns/PetFrenzy.swf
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
from abc_builder import Abc  # noqa: E402

FFDEC = os.environ.get('FFDEC', r'C:/Program Files (x86)/FFDec/ffdec-cli.exe')
SRC = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'NinjaSage.swf')
OUT = os.path.join(ROOT, 'client', 'gj', 'ns', 'PetFrenzy.swf')
PANEL, SLIME = 8634, 8480


def tag(code, data):
    if len(data) < 0x3f:
        return struct.pack('<H', (code << 6) | len(data)) + data
    return struct.pack('<HI', (code << 6) | 0x3f, len(data)) + data


def header_len(b):
    return 8 + (5 + (b[8] >> 3) * 4 + 7) // 8 + 4


def swf_tags(b):
    """(code, data) of an uncompressed SWF file's tags."""
    q = header_len(b)
    while q + 2 <= len(b):
        h = struct.unpack_from('<H', b, q)[0]
        q += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack_from('<I', b, q)[0]
            q += 4
        yield code, b[q:q + ln]
        q += ln
        if code == 0:
            return


def with_slime(b):
    """The FWS file with a slime ("gjSlime") placed in the panel sprite's first frame."""
    out = bytearray(b[:header_len(b)])
    place = tag(26, bytes([0x22]) + struct.pack('<HH', 9000, SLIME) + b'gjSlime\x00')   # name + character
    for code, data in swf_tags(b):
        if code == 39 and struct.unpack_from('<H', data, 0)[0] == PANEL:
            data = data[:4] + place + data[4:]
        out += tag(code, data)
    struct.pack_into('<I', out, 4, len(out))
    return bytes(out)


def slime_class():
    abc = Abc()
    mc = abc.qname('flash.display', 'MovieClip')
    name = abc.qname('', 'Slimes')
    ctor = abc.method(b'\xd0\x30\xd0\x49\x00\x47', 1)          # super(); return
    return abc.build([(abc.add_class(name, mc, ctor), name, mc)])


def link_slime(b):
    """Class Slimes on the slime sprite again (its id in the exported file is the one placed as gjSlime)."""
    sid = None
    for code, data in swf_tags(b):
        if code in (26, 70) and b'gjSlime\x00' in data:
            p = 1 if code == 26 else 2
            sid = struct.unpack_from('<H', data, p + 2)[0]
    if sid is None:
        raise SystemExit('the slime did not come along')
    out = bytearray(b[:header_len(b)])
    for code, data in swf_tags(b):
        if code == 1 and sid is not None:                       # before the first frame ends
            out += tag(82, struct.pack('<I', 1) + b'gj\x00' + slime_class())
            out += tag(76, struct.pack('<H', 1) + struct.pack('<H', sid) + b'Slimes\x00')
            sid = None
        if code == 69:
            data = struct.pack('<I', struct.unpack_from('<I', data, 0)[0] | 0x08)   # AS3
        out += tag(code, data)
    struct.pack_into('<I', out, 4, len(out))
    return bytes(out)


def main():
    tmp = tempfile.mkdtemp(prefix='gj-minigame-')
    try:
        fws = os.path.join(tmp, 'ns.swf')
        subprocess.run([FFDEC, '-decompress', SRC, fws], check=True, capture_output=True)
        b = open(fws, 'rb').read()
        if b[:3] != b'FWS':
            raise SystemExit('NinjaSage.swf did not decompress')
        open(fws, 'wb').write(with_slime(b))
        exp = os.path.join(tmp, 'out')
        subprocess.run([FFDEC, '-selectid', str(PANEL), '-format', 'sprite:swf', '-export', 'sprite', exp, fws],
                       check=True, capture_output=True)
        one = next(os.path.join(r, f) for r, _, fs in os.walk(exp) for f in fs if f == '1.swf')
        b = open(one, 'rb').read()
        if b[:3] == b'CWS':
            b = b[:8] + zlib.decompress(b[8:])
        b = link_slime(b)
        head = bytearray(b[:8])
        head[0:3] = b'CWS'
        open(OUT, 'wb').write(bytes(head) + zlib.compress(b[8:], 9))
        print(OUT, os.path.getsize(OUT))
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
