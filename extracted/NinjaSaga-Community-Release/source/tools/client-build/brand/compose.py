# Builds the brand pictures that replace Ninja Saga art inside the client SWFs
# (tools/client-build/build.mjs "replace" list), from client/gj/brand/logo.png (render.mjs):
#   logo-92x66.png  the logo padded to the old "NINJA SAGA" logo's 92:66 box (shape 97)
#   loading.jpg     the first loading screen (image 19: logo, store badges, phones)
#   python tools/client-build/brand/compose.py
import os
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance

here = os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, '..', '..', '..', 'client', 'gj', 'brand')
logo = Image.open(os.path.join(out, 'logo.png')).convert('RGBA')

# 1. the logo in the old logo's box (FFDec stretches a picture into a shape's bounds)
W, H = logo.size
th = int(round(W * 66 / 92))
box = Image.new('RGBA', (W, th), (0, 0, 0, 0))
box.alpha_composite(logo, (0, (th - H) // 2))
box.save(os.path.join(out, 'logo-92x66.png'))

# 1b. the logo in the "NINJA SAGE" logo pictures of Ninja Sage's screens (512 x 226, ns-panels.mjs)
ns = Image.new('RGBA', (512, 226), (0, 0, 0, 0))
fit = logo.copy()
fit.thumbnail((512, 226), Image.LANCZOS)
ns.alpha_composite(fit, ((512 - fit.size[0]) // 2, (226 - fit.size[1]) // 2))
ns.save(os.path.join(out, 'logo-512x226.png'))

# 2. loading screen, 1925 x 1564 like the original (the game shows it at half size; the
#    top 1130 px are on screen with the 565 high stage)
LW, LH = 1925, 1564
scene = Image.open(os.path.join(here, 'scenery.jpg')).convert('RGB').resize((LW, LH), Image.LANCZOS)
scene = ImageEnhance.Color(scene).enhance(0.9)
img = scene.convert('RGBA')
# dusk: a purple veil, darker at the top where the logo sits
veil = Image.new('RGBA', (LW, LH), (0, 0, 0, 0))
d = ImageDraw.Draw(veil)
for y in range(LH):
    t = max(0.0, 1 - y / 900)
    d.line([(0, y), (LW, y)], fill=(38, 12, 66, int(40 + 150 * t)))
img.alpha_composite(veil)
# The game shows this picture at about 0.49 scale, 60 px lower (stage = 0.49 * x + 6,
# 0.49 * y + 60), and the stage is 565 high: the visible part is y -123..1028. The loading
# text and bar sit at stage x 545-890, y 95-215 (right, top), so the logo goes left, centred
# in the visible height, and the bar gets a soft dark backing.
def stage_to_img(x, y):
    return (x - 5.6) / 0.4906, (y - 60.4) / 0.4906
lx0, ly0 = stage_to_img(40, 0)
lx1, _ = stage_to_img(500, 0)
lw = int(lx1 - lx0)
big = logo.resize((lw, int(lw * H / W)), Image.LANCZOS)
_, cy = stage_to_img(0, 300)
glow = Image.new('RGBA', (LW, LH), (0, 0, 0, 0))
ImageDraw.Draw(glow).ellipse((lx0 - 60, cy - big.size[1] * 0.75, lx0 + lw + 60, cy + big.size[1] * 0.75), fill=(170, 90, 230, 110))
img.alpha_composite(glow.filter(ImageFilter.GaussianBlur(90)))
img.alpha_composite(big, (int(lx0), int(cy - big.size[1] / 2)))
bx0, by0 = stage_to_img(520, 80)
bx1, by1 = stage_to_img(915, 235)
back = Image.new('RGBA', (LW, LH), (0, 0, 0, 0))
ImageDraw.Draw(back).rounded_rectangle((bx0, by0, bx1, by1), radius=60, fill=(20, 8, 36, 120))
img.alpha_composite(back.filter(ImageFilter.GaussianBlur(28)))
img.convert('RGB').save(os.path.join(out, 'loading.jpg'), quality=86)
img.convert('RGB').resize((LW // 4, LH // 4)).save(os.path.join(here, 'loading-preview.jpg'), quality=80)
print('brand/logo-92x66.png, brand/loading.jpg')
