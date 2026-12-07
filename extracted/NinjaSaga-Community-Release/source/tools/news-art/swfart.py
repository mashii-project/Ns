# Pulls single pictures out of the game's SWFs with FFDec, for the news covers and banners:
#   sprite(swf, 'Ene_20101', out)   frame 1 of a class (or '#323' for a character id), cropped
#   image(swf, 76, out)             one bitmap as it is stored
# FFDec renders every frame of a sprite; we stop it as soon as the first frame is written.
import os, re, shutil, struct, subprocess, tempfile, time, zlib
from PIL import Image

FFDEC = os.environ.get('FFDEC', r'C:\Program Files (x86)\FFDec\ffdec-cli.exe')


def _tags(path):
    b = open(path, 'rb').read()
    if b[:3] == b'CWS':
        b = b[:8] + zlib.decompress(b[8:])
    elif b[:3] != b'FWS':
        raise ValueError(path + ': not an uncompressed or zlib SWF')
    nb = b[8] >> 3
    q = 8 + (5 + nb * 4 + 7) // 8 + 4
    while q + 2 <= len(b):
        h = struct.unpack_from('<H', b, q)[0]; q += 2
        code, ln = h >> 6, h & 63
        if ln == 63:
            ln = struct.unpack_from('<I', b, q)[0]; q += 4
        yield code, b[q:q + ln]
        q += ln
        if code == 0:
            break


def class_id(swf, cls):
    """Character id a SymbolClass entry gives the class name."""
    for code, d in _tags(swf):
        if code != 76:
            continue
        n = struct.unpack_from('<H', d, 0)[0]; p = 2
        for _ in range(n):
            cid = struct.unpack_from('<H', d, p)[0]; p += 2
            e = d.index(b'\0', p)
            if d[p:e].decode('latin1') == cls:
                return cid
            p = e + 1
    raise KeyError(f'{cls} not in {swf}')


def drop_hitbox(im):
    """Enemy clips carry a hit box the game never shows (red or black at 1-3% alpha); FFDec
    draws it, so pixels that faint go."""
    a = im.getchannel('A').point(lambda v: 0 if v <= 10 else v)
    im.putalpha(a)
    return im


def _kill(proc):
    subprocess.run(['taskkill', '/PID', str(proc.pid), '/T', '/F'], capture_output=True)


def sprite(swf, sel, out, zoom=2.0, frame=1, timeout=600):
    cid = int(sel[1:]) if sel.startswith('#') else class_id(swf, sel)
    tmp = tempfile.mkdtemp(prefix='gjart_')
    try:
        proc = subprocess.Popen([FFDEC, '-zoom', str(zoom), '-selectid', str(cid), '-format', 'sprite:png',
                                 '-export', 'sprite', tmp, swf], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        want, nxt, t0 = f'{frame}.png', f'{frame + 1}.png', time.time()
        done = None
        while time.time() - t0 < timeout:
            dirs = [d for d in os.listdir(tmp) if re.match(rf'DefineSprite_{cid}(_|$)', d)]
            if dirs:
                d = os.path.join(tmp, dirs[0])
                # the next frame on disk (or FFDec gone) means ours is complete
                if os.path.exists(os.path.join(d, nxt)) or (proc.poll() is not None and os.path.exists(os.path.join(d, want))):
                    done = os.path.join(d, want)
                    break
            if proc.poll() is not None and not dirs:
                break
            time.sleep(0.5)
        _kill(proc)
        if not done:
            raise RuntimeError(f'{swf} {sel}: FFDec wrote no frame {frame}')
        im = Image.open(done).convert('RGBA')
        im = drop_hitbox(im.crop(im.getbbox()))
        im = im.crop(im.getbbox())
        os.makedirs(os.path.dirname(out), exist_ok=True)
        im.save(out)
        return im.size
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def image(swf, cid, out):
    tmp = tempfile.mkdtemp(prefix='gjart_')
    try:
        subprocess.run([FFDEC, '-selectid', str(cid), '-export', 'image', tmp, swf], capture_output=True, timeout=300)
        files = [f for f in os.listdir(tmp) if re.match(rf'{cid}\.(png|jpg)$', f)]
        if not files:
            raise RuntimeError(f'{swf} #{cid}: FFDec wrote no image')
        im = Image.open(os.path.join(tmp, files[0]))
        os.makedirs(os.path.dirname(out), exist_ok=True)
        im.save(out)
        return im.size
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def round_cut(path):
    """Keeps the centred round object of a picture drawn on white (soft edge)."""
    from PIL import ImageDraw, ImageFilter
    im = Image.open(path).convert('RGBA')
    W, H = im.size
    m = Image.new('L', (W * 4, H * 4), 0)
    r = min(W, H) * 4 * 0.47
    ImageDraw.Draw(m).ellipse((W * 2 - r, H * 2 - r, W * 2 + r, H * 2 + r), fill=255)
    im.putalpha(m.resize((W, H), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1)))
    im.crop(im.getbbox()).save(path)
