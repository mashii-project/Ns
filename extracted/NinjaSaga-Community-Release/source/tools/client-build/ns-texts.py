# New words for static texts of a Ninja Sage screen ("Shadow War Leagues" -> "PvP Leagues"):
# FFDec exports the texts (formatted), the chosen ones get the new words and FFDec imports them
# back, kept centred where the old ones were (by the width of their glyphs). Only characters the
# screen's embedded font has can be used.
#   python ns-texts.py in.swf out.swf '{"6": "PvP Leagues", "614": "0-100"}'
# A text field (DefineEditText) can also be made wider for longer words:
#   '{"81": {"text": "Win Rate Quick Match", "width": 420}}'   (width in pixels, from its left edge)
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

FFDEC = os.environ.get('FFDEC', r'C:/Program Files (x86)/FFDec/ffdec-cli.exe')


def tags(path):
    b = open(path, 'rb').read()
    if b[:3] == b'CWS':
        b = b[:8] + zlib.decompress(b[8:])
    q = 8 + (5 + (b[8] >> 3) * 4 + 7) // 8 + 4
    while q + 2 <= len(b):
        h = struct.unpack_from('<H', b, q)[0]; q += 2
        code, ln = h >> 6, h & 63
        if ln == 63:
            ln = struct.unpack_from('<I', b, q)[0]; q += 4
        yield code, b[q:q + ln]
        q += ln
        if code == 0:
            break


class Bits:
    def __init__(self, d, p):
        self.d, self.bit = d, p * 8

    def u(self, n):
        v = 0
        for _ in range(n):
            v = (v << 1) | ((self.d[self.bit // 8] >> (7 - self.bit % 8)) & 1)
            self.bit += 1
        return v

    def s(self, n):
        v = self.u(n)
        return v - (1 << n) if n and v >> (n - 1) else v

    def pos(self):
        return (self.bit + 7) // 8


def widths(path):
    """text id -> width in twips of its glyphs (the sum of their advances), DefineText / DefineText2."""
    out = {}
    for code, d in tags(path):
        if code not in (11, 33):
            continue
        b = Bits(d, 2)
        nb = b.u(5)
        b.u(nb * 4)                                 # bounds
        p = b.pos()
        b = Bits(d, p)
        if b.u(1):                                  # matrix: scale, rotate, translate
            n = b.u(5); b.u(2 * n)
        if b.u(1):
            n = b.u(5); b.u(2 * n)
        n = b.u(5); b.u(2 * n)
        p = b.pos()
        gbits, abits = d[p], d[p + 1]
        p += 2
        total = 0
        while d[p]:
            flags = d[p]; p += 1
            if flags & 8:
                p += 2                              # font
            if flags & 4:
                p += 4 if code == 33 else 3         # colour
            if flags & 1:
                p += 2                              # x
            if flags & 2:
                p += 2                              # y
            if flags & 8:
                p += 2                              # height
            count = d[p]; p += 1
            b = Bits(d, p)
            for _ in range(count):
                b.u(gbits)
                total += b.s(abits)
            p = b.pos()
        out[struct.unpack_from('<H', d, 0)[0]] = total
    return out


def main():
    src, dst, words = sys.argv[1], sys.argv[2], json.loads(sys.argv[3])
    tmp = tempfile.mkdtemp(prefix='gj-texts-')
    try:
        subprocess.run([FFDEC, '-format', 'text:formatted', '-export', 'text', tmp, src], check=True, capture_output=True)
        old_widths = widths(src)
        parts = {}
        fields = {}
        for tid, new in words.items():
            text = open(os.path.join(tmp, f'{tid}.txt'), encoding='utf-8').read()
            width = new.get('width') if isinstance(new, dict) else None
            new = new['text'] if isinstance(new, dict) else new
            m = re.match(r'(?s)(\[.*?\]\[)(.*?)\](.*)$', text)
            if m is None:
                # a text field (DefineEditText, "[properties]words"): it aligns its words itself
                head = re.match(r'(?s)(\[.*?\])', text).group(1)
                if width:
                    xmin = int(re.search(r'^xmin (-?\d+)', head, re.M).group(1))
                    head = re.sub(r'^xmax -?\d+', f'xmax {xmin + int(width) * 20}', head, count=1, flags=re.M)
                fields[tid] = (head, new)
                continue
            style = m.group(2)
            x = re.search(r'^x (-?\d+)', style, re.M)
            # the old words' letter spacing does not fit the new ones
            style = re.sub(r'^(spacing|spacingpair|x) .*\n', '', style, flags=re.M)
            parts[tid] = (m.group(1), style, int(x.group(1)) if x else 0, new)

        def write(shift):
            todo = os.path.join(tmp, 'in')   # FFDec reads <dir>/texts/<id>.txt
            shutil.rmtree(todo, ignore_errors=True)
            os.makedirs(os.path.join(todo, 'texts'))
            for tid, (head, style, x, new) in parts.items():
                style = style.replace('\ny ', f'\nx {x + shift.get(tid, 0)}\ny ', 1)
                open(os.path.join(todo, 'texts', f'{tid}.txt'), 'w', encoding='utf-8').write(f'{head}{style}]{new}')
            for tid, (head, new) in fields.items():
                open(os.path.join(todo, 'texts', f'{tid}.txt'), 'w', encoding='utf-8').write(f'{head}{new}')
            r = subprocess.run([FFDEC, '-importText', src, dst, todo], capture_output=True, text=True)
            if r.returncode != 0 or not os.path.exists(dst):
                raise SystemExit(f'importText failed: {r.stdout}{r.stderr}')

        # first the new words where the old ones started, then moved by half the width they lost
        write({})
        new_widths = widths(dst)
        write({tid: round((old_widths[int(tid)] - new_widths[int(tid)]) / 2) for tid in parts})
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


if __name__ == '__main__':
    main()
