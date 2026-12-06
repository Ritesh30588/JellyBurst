#!/usr/bin/env python3
"""Generate original JellyBurst sound effects and a looping music bed.

Pure Python standard library only (wave + math + array). No external assets.
"""
import array
import math
import os
import random
import wave

SR = 22050
AUDIO_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "audio")


def clamp(x):
    if x > 32767:
        return 32767
    if x < -32767:
        return -32767
    return int(x)


def save(name, samples):
    path = os.path.join(AUDIO_DIR, name + ".wav")
    data = array.array("h", (clamp(s * 32767.0) for s in samples))
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())
    print("  %-12s %6d samples" % (name, len(samples)))


def silence(dur):
    return [0.0] * int(SR * dur)


def pad(parts):
    n = max(len(p) for p in parts) if parts else 0
    out = [0.0] * n
    for p in parts:
        for i, v in enumerate(p):
            out[i] += v
    return out


def sine(freq, dur, vol=0.4, decay=True):
    n = int(SR * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        env = (1.0 - i / n) if decay else 1.0
        out[i] = math.sin(2 * math.pi * freq * t) * vol * env
    return out


def square(freq, dur, vol=0.3, decay=True):
    n = int(SR * dur)
    out = [0.0] * n
    for i in range(n):
        t = i / SR
        env = (1.0 - i / n) if decay else 1.0
        out[i] = (1.0 if math.sin(2 * math.pi * freq * t) >= 0 else -1.0) * vol * env
    return out


def sweep(f0, f1, dur, vol=0.35):
    n = int(SR * dur)
    out = [0.0] * n
    phase = 0.0
    for i in range(n):
        f = f0 + (f1 - f0) * (i / n)
        phase += 2 * math.pi * f / SR
        env = 1.0 - i / n
        out[i] = math.sin(phase) * vol * env
    return out


def noise(dur, vol=0.35, decay=True, seed=1):
    rng = random.Random(seed)
    n = int(SR * dur)
    out = [0.0] * n
    prev = 0.0
    for i in range(n):
        env = (1.0 - i / n) if decay else 1.0
        raw = rng.uniform(-1, 1)
        prev = prev * 0.6 + raw * 0.4
        out[i] = prev * vol * env
    return out


def chord(freqs, dur, vol=0.22):
    return pad([sine(f, dur, vol, decay=False) for f in freqs])


def arp(freqs, step=0.09, vol=0.3):
    parts = []
    for i, f in enumerate(freqs):
        parts.append(sine(f, step * 1.6, vol))
    out = pad(parts)
    return out


def music(dur=12.0):
    n = int(SR * dur)
    out = [0.0] * n
    scale = [523.25, 587.33, 659.25, 783.99, 880.0, 1046.5]
    rng = random.Random(7)
    t = 0.0
    while t < dur:
        f = rng.choice(scale)
        start = int(t * SR)
        ln = int(0.22 * SR)
        for i in range(ln):
            idx = start + i
            if idx >= n:
                break
            env = min(1.0, i / (0.02 * SR)) * (1.0 - i / ln)
            out[idx] += math.sin(2 * math.pi * f * i / SR) * 0.16 * env
        t += 0.25
    bass = [130.81, 146.83, 174.61, 196.0]
    t = 0.0
    k = 0
    while t < dur:
        f = bass[k % len(bass)]
        start = int(t * SR)
        ln = int(0.45 * SR)
        for i in range(ln):
            idx = start + i
            if idx >= n:
                break
            env = 1.0 - i / ln
            out[idx] += math.sin(2 * math.pi * f * i / SR) * 0.12 * env
        t += 0.5
        k += 1
    peak = max(1e-6, max(abs(x) for x in out))
    out = [x / peak * 0.55 for x in out]
    # soften loop edges
    edge = int(0.05 * SR)
    for i in range(edge):
        out[i] *= i / edge
        out[n - 1 - i] *= i / edge
    return out


def main():
    os.makedirs(AUDIO_DIR, exist_ok=True)
    print("Generating JellyBurst audio ->", AUDIO_DIR)
    save("click", pad([square(880, 0.06, 0.25), sine(1320, 0.05, 0.12)]))
    save("swap", pad([sweep(520, 900, 0.11, 0.28), noise(0.08, 0.12, True, 3)]))
    save("match", pad([sine(660, 0.12, 0.3), sine(990, 0.14, 0.22)]))
    save("combo", arp([523.25, 659.25, 783.99, 1046.5], 0.07, 0.28))
    save("explosion", pad([noise(0.5, 0.5, True, 11), sine(70, 0.5, 0.35)]))
    save("lightning", pad([square(1400, 0.22, 0.2), noise(0.18, 0.2, True, 5)]))
    save("fire", pad([noise(0.4, 0.35, True, 21), sweep(300, 120, 0.35, 0.18)]))
    save("star", arp([1046.5, 1318.5, 1568.0, 2093.0], 0.06, 0.24))
    save("win", pad([arp([523.25, 659.25, 783.99, 1046.5], 0.14, 0.3), chord([523.25, 659.25, 783.99], 0.7, 0.12)]))
    save("lose", pad([sine(440, 0.2, 0.3), sine(349.23, 0.22, 0.3), sine(261.63, 0.4, 0.3)]))
    save("blocker", pad([sine(160, 0.18, 0.4), noise(0.1, 0.2, True, 8)]))
    save("bomb", pad([sine(60, 0.6, 0.5), noise(0.5, 0.4, True, 13)]))
    save("music", music(12.0))
    print("Done.")


if __name__ == "__main__":
    main()
