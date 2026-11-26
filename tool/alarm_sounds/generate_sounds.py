"""Generates the two bundled Fajr alarm tones from scratch, so they carry no third-party rights.

Usage: python3 -I tool/alarm_sounds/generate_sounds.py <output dir>
Writes fajr_gentle.wav (soft rising chimes) and fajr_classic.wav (alternating beeps), each 28 seconds,
16 kHz mono. Convert to .caf for iOS with: afconvert -f caff -d ima4 in.wav out.caf
"""
import math
import struct
import sys
import wave

RATE = 16000
SECONDS = 28


def write(path, samples):
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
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


if __name__ == '__main__':
    target = sys.argv[1]
    write(f'{target}/fajr_gentle.wav', gentle())
    write(f'{target}/fajr_classic.wav', classic())
