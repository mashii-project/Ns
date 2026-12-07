# The village music (library.swf "MainMusic", sound 5) is 60 s long, but its music ends at ~31 s:
# the rest is near silence, so on the map the music seemed to die away for half a minute and come
# back. This cuts the silent tail off at an MP3 frame boundary (no re-encoding) and writes
# client/gj/sounds/main-music.mp3, which the build puts back into library.swf.
#   python tools/client-build/music-fix.py
import os
import shutil
import subprocess
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..'))
FFDEC = os.environ.get('FFDEC', r'C:/Program Files (x86)/FFDec/ffdec-cli.exe')
SRC = os.path.join(ROOT, 'client', 'extra', 'ninjasaga-cc', 'swf', 'library', 'library.swf')   # the build's source
OUT = os.path.join(ROOT, 'client', 'gj', 'sounds', 'main-music.mp3')
SOUND_ID = 5
KEEP_SECONDS = 31.4

BITRATES = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0]   # MPEG-1 layer III
RATES = [44100, 48000, 32000, 0]


def frames(data):
    """(offset, length, sample rate) of each MPEG-1 layer III frame."""
    p = 0
    if data[:3] == b'ID3':
        p = 10 + ((data[6] << 21) | (data[7] << 14) | (data[8] << 7) | data[9])
    while p + 4 <= len(data):
        h = int.from_bytes(data[p:p + 4], 'big')
        if (h >> 21) & 0x7FF != 0x7FF or (h >> 19) & 3 != 3 or (h >> 17) & 3 != 1:
            raise ValueError(f'not an MPEG-1 layer III frame at {p}')
        rate = RATES[(h >> 10) & 3]
        length = 144000 * BITRATES[(h >> 12) & 15] // rate + ((h >> 9) & 1)
        yield p, length, rate
        p += length


def main():
    tmp = tempfile.mkdtemp(prefix='gj-music-')
    try:
        subprocess.run([FFDEC, '-format', 'sound:mp3_wav', '-export', 'sound', tmp, SRC],
                       check=True, capture_output=True)
        mp3 = next(os.path.join(tmp, f) for f in os.listdir(tmp) if f.startswith(f'{SOUND_ID}_') and f.endswith('.mp3'))
        data = open(mp3, 'rb').read()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    all_frames = list(frames(data))
    keep = int(KEEP_SECONDS * all_frames[0][2] / 1152)
    end = all_frames[keep - 1][0] + all_frames[keep - 1][1]
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, 'wb').write(data[:end])
    print(f'{OUT}: {keep} of {len(all_frames)} frames ({keep * 1152 / all_frames[0][2]:.1f} s)')


if __name__ == '__main__':
    main()
