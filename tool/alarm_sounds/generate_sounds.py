"""Generates the two bundled Fajr alarm tones from scratch, so they carry no third-party rights.

Usage: python3 -I tool/alarm_sounds/generate_sounds.py <output dir>
Writes fajr_gentle.wav (soft rising chimes) and fajr_classic.wav (alternating beeps), each 28 seconds,
all 16 kHz mono, and sunrise_birds.wav, 4.5 seconds of synthesized birdsong for the sunrise notification, 44.1 kHz mono.
Convert to .caf for iOS with: afconvert -f caff -d ima4 in.wav out.caf
and to .m4a for Android with: afconvert -f m4af -d aac in.wav out.m4a
"""
import math
import struct
import sys
import wave

RATE = 16000
SECONDS = 28


def write(path, samples, rate=RATE):
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(rate)
        w.writeframes(b''.join(struct.pack('<h', max(-32767, min(32767, int(s * 32767)))) for s in samples))


def gentle():
    notes = [523.25, 659.25, 783.99, 1046.5]
    out = []
    for i in range(RATE * SECONDS):
        t = i / RATE
        cycle = t % 4.0
        index = min(int(cycle / 0.6), len(notes) - 1)
        start = index * 0.6
        local = cycle - start
        volume = min(1.0, 0.25 + t / 20)
        env = math.exp(-3 * local) if cycle < 2.4 + 0.6 else 0.0
        f = notes[index]
        out.append(volume * 0.45 * env * (math.sin(2 * math.pi * f * t) + 0.3 * math.sin(4 * math.pi * f * t)))
    return out


def classic():
    out = []
    for i in range(RATE * SECONDS):
        t = i / RATE
        cycle = t % 1.0
        on = cycle < 0.18 or 0.3 < cycle < 0.48
        volume = min(1.0, 0.35 + t / 15)
        f = 880 if cycle < 0.25 else 988
        fade = 1.0 if not on else min(1.0, (cycle % 0.3) * 60)
        out.append(volume * 0.4 * fade * math.sin(2 * math.pi * f * t) if on else 0.0)
    return out


def sunrise_birds():
    # Early-morning birds for the sunrise notification: a quick trill, a two-note whistle and faint far tweets over a breeze.
    import random
    rate = 44100
    seconds = 4.5

    def chirp(f0, f1, dur, curve=1.0):
        n = int(rate * dur)
        out, phase = [], 0.0
        for i in range(n):
            x = i / n
            phase += 2 * math.pi * (f0 + (f1 - f0) * (x ** curve)) / rate
            out.append(math.sin(math.pi * x) ** 1.5 * (math.sin(phase) + 0.15 * math.sin(2 * phase)))
        return out

    def add(out, t, sig, g):
        j = int(t * rate)
        for i, v in enumerate(sig):
            if j + i < len(out):
                out[j + i] += g * v

    rnd = random.Random(11)
    out = [0.0] * int(rate * seconds)
    for k in range(3):
        t0 = 0.2 + k * 1.3
        for j in range(rnd.randint(3, 5)):
            add(out, t0 + j * 0.09, chirp(3800, 5200, 0.06, 0.6), 0.5)
    for t0 in (0.75, 2.4, 3.6):
        add(out, t0, chirp(3200, 2500, 0.14), 0.45)
        add(out, t0 + 0.2, chirp(2600, 3600, 0.16, 1.4), 0.45)
    for _ in range(10):
        add(out, rnd.uniform(0.1, 4.0), chirp(rnd.uniform(5500, 6500), rnd.uniform(6500, 7500), rnd.uniform(0.03, 0.05)), 0.18)
    prev = 0.0
    for i in range(len(out)):
        prev += 0.02 * (rnd.uniform(-1, 1) - prev)
        out[i] += 0.6 * prev
    peak = max(abs(v) for v in out)
    fade = int(rate * 0.6)
    return rate, [v / peak * 0.6 * min(1, i / (rate * 0.3), (len(out) - i) / fade) for i, v in enumerate(out)]


if __name__ == '__main__':
    target = sys.argv[1]
    write(f'{target}/fajr_gentle.wav', gentle())
    write(f'{target}/fajr_classic.wav', classic())
    rate, birds = sunrise_birds()
    write(f'{target}/sunrise_birds.wav', birds, rate)
