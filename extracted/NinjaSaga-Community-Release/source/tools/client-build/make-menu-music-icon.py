# The map menu's Music button (client/gj/icons/menu_music.png) in the style of our other menu
# icons: menu_chat.png's ring and disc, its glyph painted over, and a cream music note on it.
#   python tools/client-build/make-menu-music-icon.py
import math
import os

from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ICONS = os.path.join(HERE, '..', '..', 'client', 'gj', 'icons')
SRC = os.path.join(ICONS, 'menu_chat.png')
OUT = os.path.join(ICONS, 'menu_music.png')

S = 4                     # drawn 4x, then scaled down (smooth edges)
CREAM = (237, 228, 197, 255)
OUTLINE = (58, 12, 0, 255)


def disc(size, cx, cy, r):
    """The inner disc without the glyph: a soft radial gradient, lighter at the upper left."""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    px = img.load()
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - cx, y - cy)
            if d > r:
                continue
            t = d / r
            light = max(0.0, 1 - math.hypot(x - (cx - r * 0.35), y - (cy - r * 0.35)) / (r * 1.6))
            base = (150 - 70 * t, 30 - 15 * t, 1)
            px[x, y] = (int(min(255, base[0] + 40 * light)), int(min(255, base[1] + 8 * light)), 1, 255)
    return img


def note(size):
    """Two beamed eighth notes (cream, dark outline), drawn at size x size."""
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    u = size / 104.0

    def head(x, y):
        # a tilted oval note head as a polygon
        pts = []
        for i in range(36):
            a = 2 * math.pi * i / 36
            ex, ey = 10.5 * math.cos(a), 7.5 * math.sin(a)
            rot = math.radians(-22)
            pts.append(((x + ex * math.cos(rot) - ey * math.sin(rot)) * u, (y + ex * math.sin(rot) + ey * math.cos(rot)) * u))
        return pts

    heads = [(38, 70), (64, 64)]
    stems = [(47, 69, 47, 31), (73, 63, 73, 25)]
    beam = [(45.5 * u, 27 * u), (74.5 * u, 20 * u), (74.5 * u, 30 * u), (45.5 * u, 37 * u)]
    for (x0, y0, x1, y1) in stems:
        d.line([(x0 * u, y0 * u), (x1 * u, y1 * u)], fill=CREAM, width=int(3.4 * u))
    d.polygon(beam, fill=CREAM)
    for hx, hy in heads:
        d.polygon(head(hx, hy), fill=CREAM)
    # the dark outline of our other icons' glyphs: the note's shape grown by ~2.5 px, under it
    from PIL import ImageFilter
    grown = img.split()[3].filter(ImageFilter.MaxFilter(int(5 * u) | 1))
    outline = Image.new('RGBA', img.size, OUTLINE)
    outline.putalpha(grown)
    outline.alpha_composite(img)
    img = outline
    return img


def main():
    base = Image.open(SRC).convert('RGBA')
    w, h = base.size
    big = base.resize((w * S, h * S), Image.LANCZOS)
    cx, cy = big.size[0] / 2, big.size[1] / 2
    inner = disc(big.size[0], cx, cy, 38 * S * w / 104)
    big.alpha_composite(inner)
    big.alpha_composite(note(big.size[0]))
    out = big.resize((w, h), Image.LANCZOS)
    out.save(OUT)
    print(OUT, out.size)


if __name__ == '__main__':
    main()
