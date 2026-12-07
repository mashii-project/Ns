# Scenes of the event stories. 3.3 played an event's story (data library StoryDataEN: lines with a
# background index "bg" and the speakers' portraits) on story_panel.swf, a file no archive kept; the
# client's story screen (Panel.gjStory) shows each background index as client/gj/story/bg_<n>.jpg,
# cut here from the event's own art at the game's stage size.
#   python tools/ninjasage/story_art.py            -> client/gj/story/bg_<n>.jpg (960 x 565)
# bg 21 (HalloWeen2013Story_1, HalloWeen2016Story_1): the Halloween village of Halloween_battle_2016
# (bitmap 190, 1230 x 851). The artist's 1 px guide frame (960 x 550 at 127,157) is left out by
# cutting inside it, and a guide dot in the sky is painted over.
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'news-art'))
import swfart  # noqa: E402
from PIL import Image  # noqa: E402

OUT = os.path.join(ROOT, 'client', 'gj', 'story')
STAGE = (960, 565)
PANELS = [os.path.join(ROOT, 'client', 'source', '3.3.00810', 'swf', 'panels'),
          os.path.join(ROOT, 'client', 'extra', 'shenjai47', 'web', 'cdn', 'swf', 'latest', 'swf', 'panels')]

# background index -> panel SWF, bitmap id, cut box (left, top, right, bottom; the stage's
# 960:565 shape), boxes painted over with the colours above and below them
SCENES = {
    21: {'panel': 'Halloween_battle_2016.swf', 'bitmap': 190, 'box': (144, 159, 1072, 705),
         'retouch': [(160, 284, 177, 302)]},
}


def panel(name):
    for d in PANELS:
        f = os.path.join(d, name)
        if os.path.exists(f):
            return f
    raise FileNotFoundError(name)


def retouch(im, box):
    """Fills a box column by column from the row above it to the row below it."""
    left, top, right, bottom = box
    px = im.load()
    for x in range(left, right):
        a, b = px[x, top - 1], px[x, bottom]
        for y in range(top, bottom):
            t = (y - top + 1) / (bottom - top + 1)
            px[x, y] = tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))


def main():
    os.makedirs(OUT, exist_ok=True)
    for n, s in SCENES.items():
        tmp = os.path.join(tempfile.mkdtemp(prefix='gj-story-'), 'art.png')
        swfart.image(panel(s['panel']), s['bitmap'], tmp)
        im = Image.open(tmp).convert('RGB')
        for box in s.get('retouch', []):
            retouch(im, box)
        im = im.crop(s['box']).resize(STAGE, Image.LANCZOS)
        out = os.path.join(OUT, f'bg_{n}.jpg')
        im.save(out, quality=88)
        print(out, os.path.getsize(out))


if __name__ == '__main__':
    main()
