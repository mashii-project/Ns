# Preview of the Christmas roof snow (Panel.gjRoofDraw / gjRoofRun) on a village screenshot, so its
# look can be tuned without a client build. The roof lines and the buildings' places come from the
# client itself: a local game with GJ_SEASON_SCAN=true logs them (Panel.gjRoofStep, "[gj] themeroof").
#   1. server/.env: GJ_SEASON_THEME=christmas, GJ_SEASON_SCAN=true; build the client
#   2. node tools/e2e/run.mjs tools/e2e/scen-xmas.json   (console log + xmas-village-1.png)
#   3. python -I tools/client-build/season/roofs_preview.py tools/e2e/out/console.log tools/e2e/out/xmas-village-1.png out.png
# The drawing below must stay the same as Panel.gjRoofRun; the parameters live in P.
import re
import sys
import math
from PIL import Image, ImageDraw

STAGE_Y = 107        # the e2e viewport shows the stage 107 pixels down
SKIP = set()         # map child indexes left out (clouds...), from the labels picture
SS = 4               # supersampling of the preview

P = {
    'step_gap': 5.0,       # stage pixels between two points of one run at most
    'steep': 1.6,          # a jump steeper than this (dy/dx) ends a run
    'min_run': 4,          # points a run needs
    'lift': 0.8,           # the layer starts this far above the roof line
    'base': 1.8,           # thickness at the ends
    'body': 4.4,           # extra thickness in the middle
    'wave': 1.3,           # wave of the thickness
    'taper': 3,            # points it takes to grow from the ends
    'ink': (0x52, 0x63, 0x78),
    'ink_alpha': 0.6,
    'ink_w': 1.0,
    'shade': (0xCF, 0xE6, 0xF7),
    'icicle_every': 7,
    'icicle_len': 2,
}


def parse(log):
    out = []
    for line in open(log, encoding='utf-8', errors='replace'):
        m = re.search(r'\[gj\] themeroof (?:#(\d+) )?(\S+) ms=\d+ m=([-\d.,e]+) pts=(.*)$', line.strip())
        if not m:
            continue
        a, b, c, d, tx, ty = (float(v) for v in m.group(3).split(','))
        pts = [tuple(float(v) for v in p.split(',')) for p in m.group(4).split() if ',' in p]
        idx = int(m.group(1)) if m.group(1) else -1
        if idx in SKIP:
            continue
        out.append((m.group(2), (a, b, c, d, tx, ty), pts))
    return out


def to_stage(mat, x, y):
    a, b, c, d, tx, ty = mat
    return a * x + c * y + tx, b * x + d * y + ty + STAGE_Y


def runs(pts, scale):
    out, cur = [], []
    for i, p in enumerate(pts):
        q = pts[i - 1] if i else None
        if q and (abs(p[0] - q[0]) > P['step_gap'] * scale or abs(p[1] - q[1]) > P['steep'] * abs(p[0] - q[0])):
            if len(cur) >= P['min_run']:
                out.append(cur)
            cur = []
        cur.append(p)
    if len(cur) >= P['min_run']:
        out.append(cur)
    return out


def draw_run(dr, mat, run, scale):
    n = len(run)
    th = []
    for i in range(n):
        k = min(1, min(i, n - 1 - i) / P['taper'])
        th.append((P['base'] + k * (P['body'] + math.sin(i * 1.7) * P['wave'])) * scale)
    S = lambda x, y: tuple(v * SS for v in to_stage(mat, x, y))
    top = [S(x, y - P['lift'] * scale) for x, y in run]
    bot = [S(run[i][0], run[i][1] + th[i]) for i in reversed(range(n))]
    ink = P['ink'] + (int(255 * P['ink_alpha']),)
    dr.polygon(top + bot, fill=(255, 255, 255, 255))
    shade_top = [S(run[i][0], run[i][1] + th[i] * 0.55) for i in range(n)]
    shade_bot = [S(run[i][0], run[i][1] + th[i] - P['lift'] * scale) for i in reversed(range(n))]
    dr.polygon(shade_top + shade_bot, fill=P['shade'] + (255,))
    dr.line(top + bot + [top[0]], fill=ink, width=max(1, round(P['ink_w'] * SS)))
    i = 2
    while i < n - 2:
        x, y = run[i]
        ln = (P['icicle_len'] + (i * 7 % 5)) * scale
        tri = [S(x - 1.4 * scale, y + th[i] - 0.3 * scale), S(x + 1.4 * scale, y + th[i] - 0.3 * scale), S(x, y + th[i] + ln)]
        dr.polygon(tri, fill=(0xEA, 0xF6, 0xFF, 255))
        dr.line(tri + [tri[0]], fill=ink, width=max(1, round(0.8 * SS)))
        i += P['icicle_every'] + i % 2


def labels(log, shot, out):
    """The map's children (index, bounds) over the screenshot, to tell which index is what."""
    im = Image.open(shot).convert('RGBA')
    dr = ImageDraw.Draw(im)
    for line in open(log, encoding='utf-8', errors='replace'):
        m = re.search(r'\[gj\] themechild (\d+) (\S+) \S+ at (-?\d+),(-?\d+) (\d+)x(\d+)', line)
        if not m:
            continue
        i, x, y, w, h = int(m.group(1)), int(m.group(3)), int(m.group(4)) + STAGE_Y, int(m.group(5)), int(m.group(6))
        if w > 600 or w < 12 or h < 12:
            continue
        dr.rectangle([x, y, x + w, y + h], outline=(255, 0, 255, 255))
        dr.text((x + 2, y + 2), str(i), fill=(255, 255, 0, 255))
    im.save(out)
    print('wrote', out)


def thin_children(log):
    """Map children narrower than 24 pixels (walkers): Panel.gjRoofTargets leaves them out too."""
    out = set()
    for line in open(log, encoding='utf-8', errors='replace'):
        m = re.search(r'themechild (\d+) \S+ \S+ at (-?\d+),(-?\d+) (\d+)x(\d+)', line)
        if m and int(m.group(4)) < 24:
            out.add(int(m.group(1)))
    return out


def main(log, shot, out):
    SKIP.update(thin_children(log))
    base = Image.open(shot).convert('RGBA')
    layer = Image.new('RGBA', (base.width * SS, base.height * SS), (0, 0, 0, 0))
    dr = ImageDraw.Draw(layer)
    for name, mat, pts in parse(log):
        scale = 1 / abs(mat[0]) if mat[0] else 1
        for r in runs(pts, scale):
            draw_run(dr, mat, r, scale)
    layer = layer.resize(base.size, Image.LANCZOS)
    Image.alpha_composite(base, layer).save(out)
    print('wrote', out)


if __name__ == '__main__':
    if sys.argv[1] == 'labels':
        labels(*sys.argv[2:5])
    else:
        if len(sys.argv) > 4:
            SKIP.update(int(v) for v in sys.argv[4].split(',') if v)
        main(*sys.argv[1:4])
