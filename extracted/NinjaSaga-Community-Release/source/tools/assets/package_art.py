"""Pictures of the monthly packages for the Store's package picker.

For every package of App\\Game\\Support\\MonthlyPackage::PACKAGES this cuts the pet (its
StaticFullBody) and the icons of the weapon, back item and skill out of the game's own SWFs
(FFDec sprite export) and writes them as WebP files:

    server/public/img/packages/<key>.webp          the pet
    server/public/img/packages/<key>-wpn.webp      weapon icon
    server/public/img/packages/<key>-back.webp     back item icon
    server/public/img/packages/<key>-skill.webp    skill icon

Run:  python tools/assets/package_art.py [key ...]
"""
import json
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
FFDEC = 'C:/Program Files (x86)/FFDec/ffdec-cli.exe'
# (the built client last: it also holds the files the build makes, e.g. ported skills)
SWF_ROOTS = [ROOT / 'client/source/3.3.00810/swf', ROOT / 'client/build/cdn/swf/3.3.00810/swf']
PETS = json.loads((ROOT / 'server/storage/app/gamedata/pets.json').read_text(encoding='utf-8'))
OUT = ROOT / 'server/public/img/packages'
# what to cut: reward prefix -> (folder, file prefix, sprite class, zoom, longest side in px, name)
PARTS = {
    'pet': ('pets', 'pet_', 'StaticFullBody', 2, 300, ''),
    'wpn': ('items', 'wpn_', 'icon', 3, 112, '-wpn'),
    'back': ('items', 'back_', 'icon', 3, 112, '-back'),
    'skill': ('skills', 'skill_', 'icon', 2, 112, '-skill'),
}


def packages():
    src = (ROOT / 'server/app/Game/Support/MonthlyPackage.php').read_text(encoding='utf-8')
    out = {}
    for key, male in re.findall(r"'(\w+)' => \['claim\w+', '[\w]+', '[^']+',\s*\[([^\]]+)\]", src):
        out[key] = re.findall(r"'([a-z]+)(\d+)'", male)
    return out


def find(folder, name):
    for root in SWF_ROOTS:
        if (root / folder / name).exists():
            return root / folder / name
    return None


def cut(key, kind, num):
    folder, prefix, cls, zoom, side, suffix = PARTS[kind]
    # a pet's file has its own name in the game data (pet 92 = panda_1.swf)
    # (the game data's keys are 'pet92', not '92': with the bare number seven pets had no picture)
    name = (PETS.get(f'pet{num}', {}).get('swfName') or f'{prefix}{num}') if kind == 'pet' else f'{prefix}{num}'
    swf = find(folder, name + '.swf')
    if swf is None:
        return f'{key}: {name}.swf not found'
    tmp = Path(tempfile.mkdtemp(prefix='gjpk_'))
    try:
        subprocess.run([FFDEC, '-zoom', str(zoom), '-format', 'sprite:png', '-export', 'sprite', str(tmp), str(swf)],
                       capture_output=True, timeout=1800)
        dirs = [d for d in tmp.rglob('*') if d.is_dir() and d.name.endswith('_' + cls)]
        if not dirs or not (dirs[0] / '1.png').exists():
            return f'{key}: no "{cls}" in {swf.name}'
        im = Image.open(dirs[0] / '1.png').convert('RGBA')
        box = im.getbbox()
        if box is None:
            return f'{key}: empty "{cls}" in {swf.name}'
        im = im.crop(box)
        scale = side / max(im.size)
        if scale < 1:
            im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
        OUT.mkdir(parents=True, exist_ok=True)
        im.save(OUT / f'{key}{suffix}.webp', 'WEBP', quality=90, method=6)
        return f'{key}{suffix}.webp {im.size[0]}x{im.size[1]}'
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def main():
    want = set(sys.argv[1:])
    jobs = [(key, kind, num) for key, rewards in packages().items() if not want or key in want
            for kind, num in rewards if kind in PARTS]
    with ThreadPoolExecutor(max_workers=4) as pool:
        for line in pool.map(lambda j: cut(*j), jobs):
            print(line, flush=True)


if __name__ == '__main__':
    main()
