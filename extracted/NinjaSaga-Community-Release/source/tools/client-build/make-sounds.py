# Genjutsu's own UI sounds (client/gj/sounds/*.mp3), synthesised so they carry no third-party
# rights. Run again after changing a recipe:   python tools/client-build/make-sounds.py
import os
import numpy as np
import lameenc

RATE = 44100
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'client', 'gj', 'sounds')


def t(sec):
    return np.arange(int(RATE * sec)) / RATE


def env(n, attack=0.005, decay=0.25):
    x = np.arange(n) / RATE
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    return a * np.exp(-x / decay)


def tone(freq, sec, decay=0.25, harmonics=((1, 1.0), (2, 0.35), (3, 0.12)), attack=0.004):
    x = t(sec)
    s = sum(a * np.sin(2 * np.pi * freq * h * x) for h, a in harmonics)
    return s * env(len(x), attack, decay)


def bell(freq, sec, decay=0.5):
    # inharmonic partials: a soft metallic chime
    return tone(freq, sec, decay, ((1, 1.0), (2.76, 0.32), (5.4, 0.12), (8.93, 0.05)), 0.002)


def noise(sec, decay=0.04, lowpass=0.15, seed=1):
    rng = np.random.default_rng(seed)
    n = rng.standard_normal(int(RATE * sec))
    # one-pole low-pass: a soft thud instead of hiss
    y = np.zeros_like(n)
    acc = 0.0
    for i, v in enumerate(n):
        acc += lowpass * (v - acc)
        y[i] = acc
    return y * env(len(y), 0.002, decay)


def mix(parts, sec):
    out = np.zeros(int(RATE * sec))
    for start, sig in parts:
        i = int(start * RATE)
        j = min(len(out), i + len(sig))
        out[i:j] += sig[: j - i]
    return out


def save(name, sig, gain=0.8):
    sig = sig / (np.max(np.abs(sig)) + 1e-9) * gain
    pcm = (sig * 32767).astype('<i2').tobytes()
    enc = lameenc.Encoder()
    enc.set_bit_rate(96)
    enc.set_in_sample_rate(RATE)
    enc.set_channels(1)
    enc.set_quality(2)
    data = enc.encode(pcm) + enc.flush()
    with open(os.path.join(OUT, name), 'wb') as f:
        f.write(data)
    print(f'{name}: {len(sig) / RATE:.2f}s {len(data)} bytes')


N = {'C5': 523.25, 'D5': 587.33, 'E5': 659.25, 'G5': 783.99, 'A5': 880.0, 'C6': 1046.5, 'E6': 1318.5,
     'G6': 1568.0, 'C4': 261.63, 'G4': 392.0, 'E4': 329.63, 'A4': 440.0, 'B5': 987.77, 'D6': 1174.7}

os.makedirs(OUT, exist_ok=True)

# a running ninja's step on packed earth: low thud + a little grit
step = noise(0.12, 0.035, 0.08, 3) * 1.0 + noise(0.12, 0.012, 0.6, 4) * 0.25
save('step.mp3', step, 0.55)

# "click to continue" in NPC dialogues: a soft paper/wood tick
tick = noise(0.06, 0.01, 0.5, 7) * 0.6 + tone(1800, 0.06, 0.012, ((1, 1.0),), 0.001) * 0.4
save('dialog.mp3', tick, 0.5)

# mission success: rising major arpeggio ending on a held chord
succ = mix([(0.00, tone(N['C5'], 0.5, 0.18)), (0.09, tone(N['E5'], 0.5, 0.18)),
            (0.18, tone(N['G5'], 0.5, 0.18)), (0.27, tone(N['C6'], 1.1, 0.45)),
            (0.27, tone(N['E5'], 1.1, 0.45) * 0.5), (0.27, tone(N['G5'], 1.1, 0.45) * 0.5),
            (0.27, bell(N['C6'] * 2, 0.9, 0.35) * 0.25)], 1.4)
save('success.mp3', succ, 0.8)

# level up: fast fanfare run with sparkles
lvl = mix([(0.00, tone(N['G4'], 0.35, 0.12)), (0.07, tone(N['C5'], 0.35, 0.12)),
           (0.14, tone(N['E5'], 0.35, 0.12)), (0.21, tone(N['G5'], 0.35, 0.12)),
           (0.30, tone(N['C6'], 1.3, 0.55)), (0.30, tone(N['G5'], 1.3, 0.55) * 0.6),
           (0.30, tone(N['E5'], 1.3, 0.55) * 0.5)]
          + [(0.32 + i * 0.06, bell(f, 0.6, 0.25) * 0.22) for i, f in enumerate([N['E6'], N['G6'], N['C6'] * 2, N['E6'] * 2])], 1.7)
save('levelup.mp3', lvl, 0.85)

# achievement / reward unlocked: two-note chime
ach = mix([(0.0, bell(N['G5'], 1.0, 0.45)), (0.12, bell(N['D6'], 1.2, 0.55))], 1.4)
save('achievement.mp3', ach, 0.75)

# coins / items received
coin = mix([(0.0, bell(N['B5'] * 2, 0.35, 0.12)), (0.07, bell(N['E6'] * 2, 0.5, 0.2))], 0.6)
save('reward.mp3', coin, 0.6)

# defeat: falling minor line
lose = mix([(0.0, tone(N['E5'], 0.4, 0.2)), (0.16, tone(N['D5'] * 0.944, 0.4, 0.2)),
            (0.32, tone(N['C5'], 0.4, 0.2)), (0.48, tone(N['A4'], 1.0, 0.4))], 1.5)
save('defeat.mp3', lose, 0.7)
