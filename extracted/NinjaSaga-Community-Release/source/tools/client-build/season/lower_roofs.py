# Snow for the lower roofs of the village (eaves under a wall, the tiers of a pagoda): Panel.gjRoofLine
# only finds the first solid point from above, and a lower roof has a wall above it, not air. The
# village art is one shape per building, so the client cannot tell a roof from a wall when it runs
# (and BitmapData.draw is off limits on phones). These lines were traced by hand on a picture of the
# village (stage pixels), and go into the client in each building's own coordinates (Panel.GJ_ROOF_EXTRA).
#   1. server/.env: GJ_SEASON_THEME=christmas, GJ_SEASON_SCAN=true (no snow drawn, roof lines logged)
#   2. node tools/e2e/run.mjs tools/e2e/scen-xmas.json
#   3. python -I tools/client-build/season/lower_roofs.py tools/e2e/out/console.log tools/e2e/out/xmas-village-1.png out.png
#      out.png: the village with the client's own roof snow, these lines and the lights; the AS3 table
#      (Panel.GJ_ROOF_EXTRA) is printed
import math
import re
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, __file__.rsplit('/', 1)[0].rsplit('\\', 1)[0])
import roofs_preview as rp   # noqa: E402  (the same drawing as Panel.gjRoofRun)

# building key (Panel.gjRoofKey: "<button>" or "<button>/buildingMC") => runs of stage points
LINES = {
    'btnMission': [
        [(78, 284), (100, 281), (160, 281), (200, 270), (245, 253)],     # middle tier
        [(100, 339), (178, 338), (236, 314)],                             # bottom tier
    ],
    'btnNs': [
        [(241, 187), (300, 206), (343, 186)],                             # first balcony
        [(242, 228), (275, 243)],                                         # second balcony
    ],
    'btnAcademy': [
        [(340, 229), (380, 221), (440, 209), (485, 200)],                 # front eave
    ],
    'btnShop': [
        [(488, 207), (500, 203), (585, 203), (595, 208)],                 # red roof
        [(482, 258), (495, 253), (518, 253)],                             # lower roof, left of the sign
        [(562, 253), (580, 253), (592, 258)],                             # and right of it
    ],
    'btnTussaud': [
        [(628, 238), (640, 232), (686, 232)],                             # green eave
    ],
    'huntingHouseBtn/buildingMC': [
        [(246, 361), (300, 382)],
    ],
    'btnRecruitFriends/buildingMC': [
        [(125, 418), (150, 413), (235, 412)],
    ],
}

STEP = 3.0   # stage pixels between two points, as Panel.gjRoofLine measures

# Christmas lights under the longer snow runs (Panel.gjRoofLights): a wire that sags between hooks
# every LIGHT_EVERY points and a bulb on it every other point, red, green and gold in turn
LIGHT_MIN = 12
LIGHT_EVERY = 6
BULBS = [(0xE8, 0x34, 0x3A), (0x3B, 0xAF, 0x4A), (0xF6, 0xC7, 0x44)]


def lights(dr, mat, run, scale):
    n = len(run)
    if n < LIGHT_MIN:
        return
    length = sum(math.hypot(run[i][0] - run[i - 1][0], run[i][1] - run[i - 1][1]) for i in range(1, n))
    if math.hypot(run[-1][0] - run[0][0], run[-1][1] - run[0][1]) < length * 0.92:
        return   # a statue's curve, not an eave
    S = lambda x, y: tuple(v * rp.SS for v in rp.to_stage(mat, x, y))
    th = lambda i: (rp.P['base'] + min(1, min(i, n - 1 - i) / rp.P['taper']) * (rp.P['body'] + rp.P['wave'])) * scale
    ink = rp.P['ink'] + (200,)
    wire = []
    for i in range(1, n - 1):
        k = (i - 1) % LIGHT_EVERY / LIGHT_EVERY
        sag = math.sin(k * math.pi) * 3.2 * scale
        wire.append((run[i][0], run[i][1] + th(i) + 1.2 * scale + sag))
    dr.line([S(x, y) for x, y in wire], fill=(0x2A, 0x33, 0x2E, 230), width=max(1, round(0.7 * rp.SS)))
    for j in range(1, len(wire) - 1, 2):
        x, y = wire[j]
        r = 1.7 * scale
        a, b = S(x - r, y + 0.4 * scale), S(x + r, y + 0.4 * scale + 2 * r)
        a, b = (min(a[0], b[0]), min(a[1], b[1])), (max(a[0], b[0]), max(a[1], b[1]))
        dr.ellipse([a, b], fill=BULBS[(j // 2) % 3] + (255,), outline=ink, width=max(1, round(0.6 * rp.SS)))


def key_of(path):
    """Panel.gjRoofKey: a building's own name, or "<button>/buildingMC" for a button's art."""
    parent, name = path.split('/')
    return parent + '/' + name if name == 'buildingMC' and not parent.startswith('instance') else name


def dense(run):
    out = []
    for (x0, y0), (x1, y1) in zip(run, run[1:]):
        n = max(1, int(math.hypot(x1 - x0, y1 - y0) / STEP))
        for i in range(n):
            out.append((x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n))
    out.append(run[-1])
    return out


def to_local(m, p):
    a, b, c, d, tx, ty = m
    det = a * d - b * c
    x, y = p[0] - tx, p[1] - ty
    return (d * x - c * y) / det, (-b * x + a * y) / det


def main():
    log, shot, out = sys.argv[1], sys.argv[2], sys.argv[3]
    roofs = {}
    for path, mat, pts in rp.parse(log):
        roofs[key_of(path)] = (mat, pts)
    im = Image.open(shot).convert('RGBA')
    W, H = im.size
    layer = Image.new('RGBA', (W * rp.SS, H * rp.SS), (0, 0, 0, 0))
    dr = ImageDraw.Draw(layer)
    table = []
    for key, (mat, pts) in roofs.items():
        scale = 1 / abs(mat[0]) if mat[0] else 1
        for run in rp.runs(pts, scale):
            rp.draw_run(dr, mat, run, scale)
            lights(dr, mat, run, scale)
    for key, runs in LINES.items():
        if key not in roofs:
            print('no such building in the log:', key)
            continue
        mat = roofs[key][0]
        scale = 1 / abs(mat[0]) if mat[0] else 1
        texts = []
        for run in runs:
            local = [to_local(mat, p) for p in dense(run)]
            local = [(round(x * 2) / 2, round(y * 2) / 2) for x, y in local]
            rp.draw_run(dr, mat, local, scale)
            lights(dr, mat, local, scale)
            texts.append(' '.join(f'{x:g},{y:g}' for x, y in local))
        table.append(f'"{key}":"' + '|'.join(texts) + '"')
    im = Image.alpha_composite(im, layer.resize((W, H), Image.LANCZOS))
    im.save(out)
    print('{' + ','.join(table) + '}')


if __name__ == '__main__':
    main()
