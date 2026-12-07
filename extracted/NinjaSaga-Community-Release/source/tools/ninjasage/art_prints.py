# Art fingerprints of every SWF in a folder (FWS, CWS or LZMA "ZWS"): hashes of shape and
# bitmap tag bodies without their character ids, so the same drawing matches across games.
#   python tools/ninjasage/art_prints.py <folder> <out.json>
import hashlib
import json
import lzma
import os
import struct
import sys
import zlib

ART = {2, 22, 32, 83, 6, 20, 21, 35, 36, 90}
SHAPES = {2, 22, 32, 83}


def body(buf):
    sig = buf[:3]
    if sig == b'FWS':
        return buf[8:]
    if sig == b'CWS':
        return zlib.decompress(buf[8:])
    if sig == b'ZWS':
        size = struct.unpack('<I', buf[4:8])[0] - 8
        props = buf[12:17]
        data = props + struct.pack('<q', -1) + buf[17:]   # unknown size: end marker
        return lzma.LZMADecompressor(format=lzma.FORMAT_ALONE).decompress(data)
    return None


def prints(path):
    try:
        b = body(open(path, 'rb').read())
    except Exception:
        return []
    if not b:
        return []
    nb = b[0] >> 3
    q = (5 + nb * 4 + 7) // 8 + 4
    out = set()
    n = len(b)
    while q + 2 <= n:
        h = struct.unpack('<H', b[q:q + 2])[0]
        q += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack('<I', b[q:q + 4])[0]
            q += 4
        if code == 0:
            break
        if code in ART and ln > 40:
            start = q + 2
            if code in SHAPES:
                rb = b[start] >> 3
                start += (5 + rb * 4 + 7) // 8
            out.add(hashlib.sha1(b[start:q + ln]).hexdigest()[:16])
        q += ln
    return sorted(out)


def main():
    folder, target = sys.argv[1], sys.argv[2]
    res = {}
    for f in sorted(os.listdir(folder)):
        if f.endswith('.swf'):
            res[f] = prints(os.path.join(folder, f))
    json.dump(res, open(target, 'w'))
    print(len(res), 'files ->', target)


if __name__ == '__main__':
    main()
