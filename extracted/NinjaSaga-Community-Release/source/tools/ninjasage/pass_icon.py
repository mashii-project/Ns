# Side bar icon of the Seasonal Pass: Ninja Sage's clan war Leaderboard button (rank chevrons over a
# podium, tools/ninjasage/hud_icons.py "ns_pass_art") with its label written again as "Pass" in the
# button labels' look (pale pink, black outline).
#   python -I tools/ninjasage/hud_icons.py ns_pass_art && python -I tools/ninjasage/pass_icon.py
#   -> client/gj/icons/ns_pass.png
import os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
SRC = os.path.join(ROOT, 'client', 'gj', 'icons', 'ns_pass_art.png')
OUT = os.path.join(ROOT, 'client', 'gj', 'icons', 'ns_pass.png')
FONT = 'C:/Windows/Fonts/ARLRDBD.TTF'   # Arial Rounded MT Bold, close to Ninja Sage's button labels
LABEL_TOP = 103                         # where the old label starts
FILL = (250, 156, 156, 255)
INK = (0, 0, 0, 255)


def main():
    im = Image.open(SRC).convert('RGBA')
    w, h = im.size
    px = im.load()
    # the old label: everything below its top that is not the dark red button disc
    cx, r = w / 2, 31.5
    cy = 82
    for y in range(LABEL_TOP, h):
        for x in range(w):
            inside = (x - cx) ** 2 + (y - cy) ** 2 <= r * r
            if not inside:
                px[x, y] = (0, 0, 0, 0)
    font = ImageFont.truetype(FONT, 27)
    d = ImageDraw.Draw(im)
    text = 'Pass'
    box = d.textbbox((0, 0), text, font=font, stroke_width=3)
    x = (w - (box[2] - box[0])) / 2 - box[0]
    y = h - (box[3] - box[1]) - box[1] - 1
    d.text((x, y), text, font=font, fill=FILL, stroke_width=3, stroke_fill=INK)
    im.save(OUT)
    print('->', OUT, im.size)


if __name__ == '__main__':
    main()
