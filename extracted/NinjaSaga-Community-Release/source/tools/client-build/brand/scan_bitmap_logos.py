# Finds the "NINJA SAGA" logo (3.3's art) and the "NINJA SAGE" logo (the ported screens' art) baked
# into pictures (bitmaps) of the client: the logos find-logos.mjs cannot find (it knows the Saga
# logo's vector shape only). Every bitmap of every SWF is compared with each logo's picture at
# many sizes (masked, normalised correlation: only the logo's own pixels count, so the picture
# behind it and decorations on it do not matter). On the first runs the pictures found scored
# 0.65 to 0.98 and nothing else scored over 0.5.
#
#   python tools/client-build/brand/scan_bitmap_logos.py
#       reads the client sources (in the build's order) and writes brand/bitmap-logos.json:
#       every (swf, bitmap) with the logo and every logo in it ("logos": where it is and how
#       wide; a picture can hold several). Then run bitmap_logos.py, which paints the Genjutsu
#       logo over each and names the pictures for build.mjs.
#   python tools/client-build/brand/scan_bitmap_logos.py --live <folder>
#       reads the built client instead and only reports: what is left (crops go to the folder, to
#       be looked at). Run it only while no client build is running.
#   --min 0.55    the lowest score that counts (0.55: the faintest logo found scored 0.59, a white
#                 one on a yellow card; the best thing that is no logo 0.50)
import hashlib
import io
import json
import os
import struct
import subprocess
import sys
import tempfile
import zlib
from multiprocessing import Pool

import numpy as np
from PIL import Image
from scipy.signal import fftconvolve

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
BUILD = '3.3.00810'
LIVE = os.path.join(ROOT, 'client', 'build', 'cdn', 'swf', BUILD)
OUT = os.path.join(HERE, 'bitmap-logos.json')
FFDEC = os.environ.get('FFDEC', r'C:\Program Files (x86)\FFDec\ffdec-cli.exe')
# the logos looked for: Ninja Saga's (its vector shape, drawn by FFDec) and Ninja Sage's (the
# picture some of its screens carry whole; ns-panels.mjs LOGOS swaps those)
SAGA_SWF, SAGA_SHAPE = os.path.join(ROOT, 'client', 'source', BUILD, 'ninja_saga.swf'), 97
SAGE_SWF, SAGE_BITMAP = os.path.join(ROOT, 'sources', 'ninja-sage', 'client', 'swfpanels', 'HalloweenMenu.swf'), 76
KINDS = ('saga', 'sage')
TEMPLATES = {k: os.path.join(tempfile.gettempdir(), f'gj-ninja-{k}-logo.png') for k in KINDS}

BASE = 44                                   # the logo's width the comparison is made at (pixels)
SIZES = [round(30 * 1.09 ** i) for i in range(35)]   # logo widths looked for: 30 .. 560 px
BITMAPS = {6, 21, 35, 90, 20, 36}
MAX_LOGOS = 16                              # logos looked for in one picture
# pictures the build replaces whole (build.mjs replacements: our own loading screen): not looked at
REPLACED = {('ninja_saga.swf', 19)}


# ---------------------------------------------------------------------------------- the files
def asset_root(folder):
    """the folder under it that holds swf/<library|panels|items> (build.mjs findAssetRoot)"""
    stack = [folder] if os.path.isdir(folder) else []
    while stack:
        d = stack.pop()
        if any(os.path.isdir(os.path.join(d, 'swf', c)) for c in ('library', 'panels', 'items')):
            return d
        stack += [os.path.join(d, e) for e in os.listdir(d) if e != '.git' and os.path.isdir(os.path.join(d, e))]
    return None


def source_files():
    """{path in the build: source file}: the first source that has a file gives it, as in build.mjs"""
    roots = [os.path.join(ROOT, 'client', 'source', BUILD)]
    roots += [r for r in (asset_root(os.path.join(ROOT, 'client', 'extra', n)) for n in ('ninjasaga-cc', 'shenjai47')) if r]
    roots.append(os.path.join(ROOT, 'client', 'ns-port'))
    out = {}
    for n in os.listdir(roots[0]):
        if n.endswith('.swf'):
            out[n] = os.path.join(roots[0], n)
    for root in roots:
        for d, _, names in os.walk(os.path.join(root, 'swf')):
            for n in names:
                p = os.path.join(d, n)
                rel = os.path.relpath(p, root).replace('\\', '/')
                if n.endswith('.swf') and rel not in out and os.path.getsize(p) > 0:
                    out[rel] = p
    gj = os.path.join(ROOT, 'client', 'gj')
    for d, _, names in os.walk(gj):
        for n in names:
            if n.endswith('.swf'):
                out['gj/' + os.path.relpath(os.path.join(d, n), gj).replace('\\', '/')] = os.path.join(d, n)
    return out


def live_files():
    out = {}
    for d, _, names in os.walk(LIVE):
        for n in names:
            if n.endswith('.swf'):
                out[os.path.relpath(os.path.join(d, n), LIVE).replace('\\', '/')] = os.path.join(d, n)
    return out


# ---------------------------------------------------------------------------------- SWF bitmaps
def fws(path):
    b = open(path, 'rb').read()
    if b[:3] == b'CWS':
        return b[:8] + zlib.decompress(b[8:])
    return b if b[:3] == b'FWS' else None


def tags(b):
    pos = 8 + (5 + 4 * (b[8] >> 3) + 7) // 8 + 4
    while pos + 2 <= len(b):
        h = struct.unpack_from('<H', b, pos)[0]
        pos += 2
        code, ln = h >> 6, h & 0x3f
        if ln == 0x3f:
            ln = struct.unpack_from('<I', b, pos)[0]
            pos += 4
        if code == 0:
            return
        yield code, pos, ln
        pos += ln


def jpeg(data, tables=None):
    if data[:4] == b'\xff\xd9\xff\xd8':      # the stray header of old SWFs
        data = data[4:]
    if tables:
        data = tables[:-2] + data[2:]
    return Image.open(io.BytesIO(data))


def decode(code, d, tables):
    """the picture of a bitmap tag as grey floats 0..1 (transparent parts mid grey), or None"""
    if code == 6:
        im = jpeg(d[2:], tables)
    elif code == 21:
        im = jpeg(d[2:])
    elif code == 35:
        im = jpeg(d[6:6 + struct.unpack_from('<I', d, 2)[0]])
    elif code == 90:
        im = jpeg(d[8:8 + struct.unpack_from('<I', d, 2)[0]])
    else:
        fmt, w, h = d[2], struct.unpack_from('<H', d, 3)[0], struct.unpack_from('<H', d, 5)[0]
        if fmt == 3:
            n = d[7] + 1
            raw = zlib.decompress(d[8:])
            ch = 4 if code == 36 else 3
            table = np.frombuffer(raw[:n * ch], np.uint8).reshape(n, ch)
            row = (w + 3) & ~3
            idx = np.frombuffer(raw[n * ch:n * ch + row * h], np.uint8).reshape(h, row)[:, :w]
            px = table[np.minimum(idx, n - 1)]
            rgb, alpha = px[..., :3].astype(float), (px[..., 3].astype(float) / 255 if ch == 4 else None)
        elif fmt == 5:
            px = np.frombuffer(zlib.decompress(d[7:])[:w * h * 4], np.uint8).reshape(h, w, 4)
            rgb, alpha = px[..., 1:].astype(float), (px[..., 0].astype(float) / 255 if code == 36 else None)
        else:
            return None
        grey = rgb @ np.array([0.299, 0.587, 0.114]) / 255
        if alpha is not None:                # premultiplied: over mid grey
            grey = grey + (1 - alpha) * 0.5
        return grey
    if im.mode in ('RGBA', 'LA', 'P'):
        im = im.convert('RGBA')
        a = np.asarray(im).astype(float) / 255
        return (a[..., :3] @ np.array([0.299, 0.587, 0.114])) * a[..., 3] + (1 - a[..., 3]) * 0.5
    return np.asarray(im.convert('L')).astype(float) / 255


def grey_of(path, cid):
    b = fws(path)
    tables = None
    for code, p, ln in tags(b):
        if code == 8:
            tables = b[p:p + ln]
        if code in BITMAPS and struct.unpack_from('<H', b, p)[0] == cid:
            return decode(code, b[p:p + ln], tables)
    return None


# ---------------------------------------------------------------------------------- the comparison
def make_template():
    """the two logos' pictures (with transparency), in the temp folder"""
    tmp = tempfile.mkdtemp(prefix='gj-logo-')
    subprocess.run([FFDEC, '-selectid', str(SAGA_SHAPE), '-zoom', '4', '-format', 'shape:png', '-export', 'shape', tmp, SAGA_SWF],
                   capture_output=True, timeout=300, check=True)
    Image.open(os.path.join(tmp, f'{SAGA_SHAPE}.png')).save(TEMPLATES['saga'])
    out = os.path.join(tmp, 'sage')
    subprocess.run([FFDEC, '-selectid', str(SAGE_BITMAP), '-export', 'image', out, SAGE_SWF], capture_output=True, timeout=300, check=True)
    Image.open(os.path.join(out, os.listdir(out)[0])).convert('RGBA').save(TEMPLATES['sage'])


_cache = {}


def aspect(kind='saga'):
    """a logo's height / width: 0.72 for Ninja Saga's, 0.44 for Ninja Sage's"""
    if kind not in _cache:
        im = Image.open(TEMPLATES[kind])
        _cache[kind] = im.height / im.width
    return _cache[kind]


def logo_mask(width, kind='saga'):
    """the logo's own pixels at a width: (grey 0..1, mask 0/1)"""
    im = Image.open(TEMPLATES[kind]).convert('RGBA')
    h = max(8, round(im.height * width / im.width))
    a = np.asarray(im.resize((width, h), Image.LANCZOS)).astype(float) / 255
    return a[..., :3] @ np.array([0.299, 0.587, 0.114]), (a[..., 3] > 0.5).astype(float)


def template(width, kind):
    """(logo minus its mean inside the mask, mask, norm) at a width"""
    if (kind, width) not in _cache:
        grey, mask = logo_mask(width, kind)
        t = (grey - (grey * mask).sum() / mask.sum()) * mask
        _cache[kind, width] = (t, mask, np.sqrt((t * t).sum()))
    return _cache[kind, width]


def scores(img, width, kind):
    """the score of the logo at a width at every place of a picture (None when it does not fit)"""
    t, mask, norm = template(width, kind)
    if img.shape[1] < t.shape[1] or img.shape[0] < t.shape[0]:
        return None
    n = mask.sum()
    num = fftconvolve(img, t[::-1, ::-1], mode='valid')
    s1 = fftconvolve(img, mask[::-1, ::-1], mode='valid')
    s2 = fftconvolve(img * img, mask[::-1, ::-1], mode='valid')
    var = np.maximum(s2 - s1 * s1 / n, 1e-6)
    out = num / (norm * np.sqrt(var))
    out[var < 0.02 * n] = 0                  # flat areas: no logo, and the division is noise
    return out


def whole(grey, kind):
    """the score of a picture that is the logo and nothing else (0 when its shape is another)"""
    t, mask, norm = template(BASE, kind)
    H, W = grey.shape
    if abs(H / W - aspect(kind)) > 0.1 * aspect(kind):
        return 0.0
    img = np.asarray(Image.fromarray((grey * 255).astype(np.uint8)).resize(t.shape[::-1], Image.BILINEAR)).astype(float) / 255
    n, s1 = mask.sum(), (img * mask).sum()
    var = (img * img * mask).sum() - s1 * s1 / n
    return float((img * t).sum() / (norm * np.sqrt(var))) if var >= 0.02 * n else 0.0


def best_match(grey, kind):
    """(score, logo width, x, y) of the best place and size of the logo in a picture"""
    best = (0.0, 0, 0, 0)
    H, W = grey.shape
    for size in SIZES:
        f = min(1.0, BASE / size)            # big logos: shrink the picture, compare at BASE
        img = grey
        if f < 1:
            w2, h2 = round(W * f), round(H * f)
            if w2 < 8 or h2 < 8:
                break
            img = np.asarray(Image.fromarray((grey * 255).astype(np.uint8)).resize((w2, h2), Image.BILINEAR)).astype(float) / 255
        s = scores(img, round(size * f), kind)
        if s is None:
            break
        y, x = np.unravel_index(np.argmax(s), s.shape)
        if s[y, x] > best[0]:
            best = (float(s[y, x]), size, int(x / f), int(y / f))
    return best


def refine(grey, kind, size, x, y):
    """the same place at full size, the width to the pixel: (score, width, x, y)"""
    pad = int(4 * max(1.0, size / BASE)) + 4
    H, W = grey.shape
    x0, y0 = max(0, x - pad), max(0, y - pad)
    crop = grey[y0:min(H, y + round(size * 1.08 * aspect(kind)) + pad), x0:min(W, x + round(size * 1.08) + pad)]
    best = (0.0, size, x, y)
    for w in range(int(size * 0.93), int(size * 1.08) + 1, max(1, size // 120)):
        s = scores(crop, w, kind)
        if s is None:
            continue
        yy, xx = np.unravel_index(np.argmax(s), s.shape)
        if s[yy, xx] > best[0]:
            best = (float(s[yy, xx]), w, x0 + int(xx), y0 + int(yy))
    return best


def find_all(grey, low):
    """every logo of a picture, the clearest first: [(score, kind, width, x, y)]"""
    out = []
    for kind in KINDS:
        score = whole(grey, kind)
        if score >= low:
            return [(score, kind, grey.shape[1], 0, 0)]
        left = grey.copy()
        for _ in range(MAX_LOGOS):
            found = best_match(left, kind)
            if found[0] < low:
                break
            score, w, x, y = refine(left, kind, *found[1:])
            out.append((score, kind, w, x, y))
            box = left[y:y + round(w * aspect(kind)), x:x + w]     # not found again: its box goes flat
            box[:] = box.mean()
    return sorted(out, reverse=True)


def scan(job):
    path, ids, low = job
    out = []
    try:
        b = fws(path)
        tables = None
        for code, p, ln in tags(b):
            if code == 8:
                tables = b[p:p + ln]
            if code in BITMAPS and struct.unpack_from('<H', b, p)[0] in ids:
                cid = struct.unpack_from('<H', b, p)[0]
                try:
                    grey = decode(code, b[p:p + ln], tables)
                except Exception:
                    continue
                if grey is None or grey.shape[1] < SIZES[0] or grey.shape[0] < 22:
                    continue
                found = find_all(grey, low)
                if found:
                    out.append((path, cid, found, grey.shape[1], grey.shape[0]))
    except Exception as e:
        out.append((path, 0, None, 0, str(e)))
    return out


def main():
    opt = {sys.argv[i][2:]: sys.argv[i + 1] for i in range(1, len(sys.argv) - 1) if sys.argv[i].startswith('--')}
    low, live = float(opt.get('min', 0.55)), opt.get('live')
    make_template()
    files = live_files() if live else source_files()
    # every different picture once (the same one sits in many files)
    where, first = {}, {}                    # picture -> [(rel, id)]; picture -> (path, id)
    for rel, path in sorted(files.items()):
        try:
            b = fws(path)
        except Exception:
            continue
        if not b:
            continue
        for code, p, ln in tags(b):
            if code in BITMAPS and ln > 600:
                key = hashlib.md5(b[p + 2:p + ln]).hexdigest()[:16]
                cid = struct.unpack_from('<H', b, p)[0]
                if (rel, cid) in REPLACED:
                    continue
                where.setdefault(key, []).append((rel, cid))
                first.setdefault(key, (path, cid))
    jobs = {}
    for key, (path, cid) in first.items():
        jobs.setdefault(path, {})[cid] = key
    print(f'{len(files)} files, {len(first)} different pictures in {len(jobs)} files', flush=True)
    found, errors = {}, 0
    with Pool(max(1, (os.cpu_count() or 4) - 2)) as pool:
        for res in pool.imap_unordered(scan, [(p, set(ids), low) for p, ids in jobs.items()], chunksize=4):
            for path, cid, logos, w, h in res:
                if logos is None:
                    errors += 1
                else:
                    found[jobs[path][cid]] = (logos, w, h)
    rows = []
    for key, (logos, w, h) in sorted(found.items(), key=lambda kv: -kv[1][0][0][0]):
        for rel, cid in where[key]:
            rows.append({'swf': rel, 'bitmap': cid, 'picture': key, 'size': [w, h],
                         'logos': [{'logo': kind, 'x': x, 'y': y, 'width': width, 'score': round(score, 3)}
                                   for score, kind, width, x, y in logos]})
    print(f'{len(found)} pictures with the logo ({sum(len(v[0]) for v in found.values())} logos; {len(rows)} places in '
          f'{len({r["swf"] for r in rows})} files), score {low} or more; {errors} files not read')
    if live:
        os.makedirs(live, exist_ok=True)
        for i, (key, (logos, w, h)) in enumerate(sorted(found.items(), key=lambda kv: -kv[1][0][0][0])):
            path, cid = first[key]
            grey = grey_of(path, cid)
            rel = where[key][0][0].replace('/', '_')
            for k, (score, kind, width, x, y) in enumerate(logos):
                m = round(width * 0.35)
                crop = grey[max(0, y - m):y + round(width * aspect(kind)) + m, max(0, x - m):x + width + m]
                Image.fromarray((crop * 255).astype(np.uint8)).save(os.path.join(live, f'{i:03d}_{k}_{score:.2f}_{rel}_{cid}.png'))
        for r in rows[:60]:
            print(f"  {r['swf']}  bitmap {r['bitmap']}  ({r['size'][0]}x{r['size'][1]}): " +
                  ', '.join(f"{g['logo']} {g['score']:.2f} {g['width']}px at {g['x']},{g['y']}" for g in r['logos']))
        return
    # a picture painted before keeps its file, unless its logos are not the ones painted then
    def spots(r):
        return sorted((g['logo'], g['x'], g['y'], g['width']) for g in r['logos'])
    old = {r['picture']: r for r in (json.load(open(OUT)) if os.path.exists(OUT) else []) if r.get('file')}
    for r in rows:
        if r['picture'] in old and spots(old[r['picture']]) == spots(r):
            r['file'] = old[r['picture']]['file']
    rows.sort(key=lambda r: (r['swf'], r['bitmap']))
    json.dump(rows, open(OUT, 'w', newline='\n'), indent=1)
    print('->', OUT, '(now run bitmap_logos.py)')


if __name__ == '__main__':
    main()
