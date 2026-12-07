# The "NINJA SAGA" and "NINJA SAGE" logos baked into pictures (bitmaps) of the client, which
# find-logos.mjs cannot find (it looks for the Saga logo's vector shape): scan_bitmap_logos.py lists them in
# bitmap-logos.json (swf, bitmap, every logo in the picture: where it is and how wide). Each
# picture is cut out of its SWF; the logo (its shape at that place and size, grown for its soft
# edge and its drop shadow) is taken out, that area takes the colours around it, smoothly, and the
# Genjutsu logo goes on the spot. The pictures go to client/gj/brand/baked/<picture>.jpg (.png for
# a picture saved without loss, e.g. one with transparency) and their names into
# bitmap-logos.json ("file"); build.mjs puts them in the pictures' places (replacements).
#   python tools/client-build/brand/bitmap_logos.py [--force]     (--force: make them all again)
import json
import os
import shutil
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image
from scipy import sparse
from scipy.ndimage import binary_closing, binary_dilation, binary_erosion, binary_fill_holes, binary_opening, gaussian_filter
from scipy.sparse.linalg import splu

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
import scan_bitmap_logos as scan  # noqa: E402

FFDEC = scan.FFDEC
BRAND = os.path.join(ROOT, 'client', 'gj', 'brand')
BAKED = os.path.join(BRAND, 'baked')
# the Genjutsu logo in the Ninja Saga logo's box and in the Ninja Sage logo's (brand/compose.py)
LOGOS = {'saga': os.path.join(BRAND, 'logo-92x66.png'), 'sage': os.path.join(BRAND, 'logo-512x226.png')}
LIST = scan.OUT
# Pictures of the same card several times, each with the logo, where something stands in front of
# one (the examiner before the third card of the exam board): what is in front stays as it is and
# the new logo is cut the same way.
BEHIND = {'f9e0759b1db594ca'}


def bitmap(swf, cid, tmp):
    """the picture as FFDec saves it: (image, 'jpg' | 'png')"""
    out = os.path.join(tmp, f'{abs(hash(swf))}_{cid}')
    subprocess.run([FFDEC, '-selectid', str(cid), '-export', 'image', out, swf], capture_output=True, timeout=300)
    files = [os.path.join(out, f) for f in os.listdir(out)] if os.path.isdir(out) else []
    if not files:
        raise RuntimeError(f'{swf}: FFDec wrote no image {cid}')
    return Image.open(files[0]).convert('RGBA'), ('png' if files[0].lower().endswith('.png') else 'jpg')


def covered(a, g, twin):
    """Where a logo is behind something of the picture (H x W, True = behind): where its card
    differs from the same card with the picture's clearest logo (twin), over an area and not just
    in a few pixels of grain."""
    H, W = a.shape[:2]
    w, h = g['width'], round(g['width'] * scan.aspect(g['logo']))
    m = round(w * 0.2)                           # the erased area's margin is compared too
    x0, y0 = max(-m, -g['x'], -twin['x']), max(-m, -g['y'], -twin['y'])
    x1, y1 = min(w + m, W - g['x'], W - twin['x']), min(h + m, H - g['y'], H - twin['y'])
    one = a[g['y'] + y0:g['y'] + y1, g['x'] + x0:g['x'] + x1, :3]
    two = a[twin['y'] + y0:twin['y'] + y1, twin['x'] + x0:twin['x'] + x1, :3]
    differs = np.abs(gaussian_filter(one, (1, 1, 0)) - gaussian_filter(two, (1, 1, 0))).max(-1) > 0.1
    differs = binary_fill_holes(binary_closing(binary_opening(differs, iterations=2), iterations=2))
    out = np.zeros((H, W), bool)
    out[g['y'] + y0:g['y'] + y1, g['x'] + x0:g['x'] + x1] = differs
    return out


def region(g, H, W, behind=None):
    """The pixels of a logo (at x, y, that wide): its shape, swept to the lower right (the soft
    drop shadow most of these pictures give it), grown a little (soft edges, a placing a pixel
    off), without islands. Not what stands in front of it (behind: covered())."""
    x, y, width = g['x'], g['y'], g['width']
    _, shape = scan.logo_mask(width, g['logo'])
    pad = round(width * 0.2) + 4
    big = np.zeros((H + 2 * pad, W + 2 * pad), bool)
    h, w = min(shape.shape[0], H + pad - y), min(shape.shape[1], W + pad - x)
    big[pad + y:pad + y + h, pad + x:pad + x + w] = shape[:h, :w] > 0
    if behind is not None:
        behind = binary_erosion(behind, iterations=2)     # rather a little too much taken out than a rim left
        big[pad:pad + H, pad:pad + W] &= ~behind
    sweep = big.copy()
    for k in range(1, round(width * 0.08) + 1):
        sweep[k:, k:] |= big[:-k, :-k]
    big = binary_fill_holes(binary_dilation(sweep, iterations=max(2, round(width * 0.045))))[pad:pad + H, pad:pad + W]
    return big if behind is None else big & ~behind


def fill(part, unknown):
    """The unknown pixels of part (h x w x channels) take the smoothest surface through the known
    ones around them (each the mean of its four neighbours): no streaks, no edges."""
    h, w = unknown.shape
    ys, xs = np.where(unknown)
    n = len(ys)
    index = -np.ones((h, w), int)
    index[ys, xs] = np.arange(n)
    rows, cols = [], []
    diag = np.full(n, 1e-9)
    rhs = np.zeros((n, part.shape[2]))
    for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        yy, xx = ys + dy, xs + dx
        k = np.where((yy >= 0) & (yy < h) & (xx >= 0) & (xx < w))[0]     # the picture's edge: no neighbour
        diag[k] += 1
        j = index[yy[k], xx[k]]
        rows.append(k[j >= 0])
        cols.append(j[j >= 0])
        kn = k[j < 0]
        np.add.at(rhs, kn, part[yy[kn], xx[kn]])
    r = np.concatenate(rows + [np.arange(n)])
    c = np.concatenate(cols + [np.arange(n)])
    v = np.concatenate([-np.ones(len(r) - n), diag])
    part[ys, xs] = splu(sparse.csc_matrix((v, (r, c)), shape=(n, n))).solve(rhs)


def clean(im, logos, behind):
    """the picture without its logos; behind: for each logo, what stands in front of it or None"""
    a = np.asarray(im).astype(float) / 255
    a[..., :3] *= a[..., 3:4]                    # premultiplied, so see-through pixels pull nothing
    H, W = a.shape[:2]
    for g, front in zip(logos, behind):
        mask = region(g, H, W, front)
        ys, xs = np.where(mask)
        y0, y1, x0, x1 = max(0, ys.min() - 2), min(H, ys.max() + 3), max(0, xs.min() - 2), min(W, xs.max() + 3)
        fill(a[y0:y1, x0:x1], mask[y0:y1, x0:x1])
    alpha = np.maximum(a[..., 3:4], 1e-6)
    a[..., :3] = np.where(a[..., 3:4] > 0, a[..., :3] / alpha, 0)
    return Image.fromarray((a.clip(0, 1) * 255).round().astype(np.uint8), 'RGBA')


def repaint(im, logos, ours, key=''):
    """ours: the Genjutsu logo for each kind of logo"""
    a = np.asarray(im).astype(float) / 255
    twin = logos[0]                              # the clearest one
    behind = [covered(a, g, twin) if key in BEHIND and g is not twin and (g['logo'], g['width']) == (twin['logo'], twin['width'])
              else None for g in logos]
    out = clean(im, logos, behind)
    layer = Image.new('RGBA', out.size, (0, 0, 0, 0))
    for g, front in zip(logos, behind):
        width, logo = g['width'], ours[g['logo']]
        fit = logo.resize((width, max(1, round(width * logo.height / logo.width))), Image.LANCZOS)
        one = Image.new('RGBA', out.size, (0, 0, 0, 0))
        one.alpha_composite(fit, (g['x'], g['y'] + max(0, (round(width * scan.aspect(g['logo'])) - fit.height) // 2)))
        if front is not None and front.any():    # the new logo goes behind it too (a soft cut)
            show = 1 - gaussian_filter(front.astype(float), 0.8)
            one.putalpha(Image.fromarray((np.asarray(one)[..., 3] * show).round().astype(np.uint8)))
        layer = Image.alpha_composite(layer, one)
    return Image.alpha_composite(out, layer)


def main():
    force = '--force' in sys.argv
    rows = json.load(open(LIST))
    files = scan.source_files()
    ours = {k: Image.open(f).convert('RGBA') for k, f in LOGOS.items()}
    os.makedirs(BAKED, exist_ok=True)
    scan.make_template()
    tmp = tempfile.mkdtemp(prefix='gj-brand-')
    made, names = 0, {}
    try:
        for r in rows:
            key = r['picture']
            if key not in names:
                have = r.get('file')
                if have and not force and os.path.exists(os.path.join(BRAND, have)):
                    names[key] = have
                else:
                    im, ext = bitmap(files[r['swf']], r['bitmap'], tmp)
                    out = repaint(im, r['logos'], ours, key)
                    names[key] = f'baked/{key}.{ext}'
                    if ext == 'png':
                        out.save(os.path.join(BRAND, names[key]), optimize=True)
                    else:
                        out.convert('RGB').save(os.path.join(BRAND, names[key]), quality=92)
                    made += 1
            r['file'] = names[key]
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    json.dump(rows, open(LIST, 'w', newline='\n'), indent=1)
    used = {os.path.basename(n) for n in names.values()}
    for f in os.listdir(BAKED):
        if f not in used:
            os.remove(os.path.join(BAKED, f))
    print(f'{len(names)} pictures ({made} made now) for {len(rows)} places -> {BAKED}')


if __name__ == '__main__':
    main()
