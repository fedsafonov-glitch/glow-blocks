import math
import os
import random
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sounds")
os.makedirs(OUT, exist_ok=True)


def write(name, samples, gain=0.8):
    path = os.path.join(OUT, name + ".wav")
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * gain))
            frames += struct.pack("<h", int(v * 32767))
        w.writeframes(bytes(frames))
    print("wrote", path)


def silence(sec):
    return [0.0] * int(RATE * sec)


def tone(freq, sec, vol=0.5, attack=0.005, decay=3.0, wave_kind="sine"):
    n = int(RATE * sec)
    out = []
    for i in range(n):
        t = i / RATE
        env = min(1.0, t / attack) * math.exp(-decay * t)
        ph = 2 * math.pi * freq * t
        if wave_kind == "triangle":
            s = 2 / math.pi * math.asin(math.sin(ph))
        elif wave_kind == "soft":
            s = math.sin(ph) * 0.7 + math.sin(ph * 2) * 0.2
        else:
            s = math.sin(ph)
        out.append(s * env * vol)
    return out


def mix(target, src, at_sec, vol=1.0):
    start = int(RATE * at_sec)
    need = start + len(src)
    while len(target) < need:
        target.append(0.0)
    for i, s in enumerate(src):
        target[start + i] += s * vol


def sweep(f0, f1, sec, vol=0.5, decay=5.0):
    n = int(RATE * sec)
    out = []
    ph = 0.0
    for i in range(n):
        t = i / RATE
        f = f0 + (f1 - f0) * (t / sec)
        ph += 2 * math.pi * f / RATE
        out.append(math.sin(ph) * math.exp(-decay * t) * vol)
    return out


def noise(sec, vol=0.4, decay=22.0):
    rnd = random.Random(7)
    n = int(RATE * sec)
    out = []
    for i in range(n):
        t = i / RATE
        out.append((rnd.random() * 2 - 1) * math.exp(-decay * t) * vol)
    return out


def make_pick():
    s = tone(1040, 0.09, 0.35, decay=18)
    mix(s, tone(1560, 0.07, 0.18, decay=22), 0.01)
    return s


def make_place():
    s = sweep(220, 110, 0.16, 0.55, 10)
    mix(s, noise(0.05, 0.3, 40), 0.0)
    mix(s, tone(660, 0.08, 0.15, decay=25), 0.0)
    return s


def make_clear():
    s = silence(0.5)
    for i, f in enumerate([523.25, 659.25, 783.99, 1046.5]):
        mix(s, tone(f, 0.4, 0.35, decay=5), i * 0.055)
    mix(s, noise(0.06, 0.12, 30), 0.0)
    return s


def make_combo():
    s = silence(0.42)
    for i, f in enumerate([783.99, 987.77, 1318.5, 1568.0]):
        mix(s, tone(f, 0.3, 0.3, decay=6, wave_kind="soft"), i * 0.045)
    return s


def make_gameover():
    s = silence(0.9)
    for i, f in enumerate([392.0, 329.63, 261.63, 174.61]):
        mix(s, tone(f, 0.5, 0.4, decay=3, wave_kind="triangle"), i * 0.16)
    return s


def make_revive():
    s = silence(0.85)
    for i, f in enumerate([329.63, 440.0, 554.37, 659.25, 880.0]):
        mix(s, tone(f, 0.5, 0.32, decay=3.5, wave_kind="soft"), i * 0.085)
    mix(s, noise(0.35, 0.06, 7), 0.0)
    return s


def make_boss_enter():
    s = silence(1.9)
    # Low rumbling build-up.
    for i, f in enumerate([42.0, 55.0, 73.0, 92.0]):
        mix(s, sweep(f, f * 0.70, 0.45, 0.28, 3.0), i * 0.15)
    for i in range(7):
        mix(s, noise(0.22, 0.18, 11), 0.10 + i * 0.14)
    # Giant slam.
    mix(s, sweep(115.0, 32.0, 0.75, 0.95, 2.2), 1.10)
    mix(s, noise(0.55, 0.62, 7.0), 1.10)
    mix(s, tone(82.0, 0.65, 0.38, attack=0.01, decay=3.0, wave_kind="triangle"), 1.12)
    return s


def make_boss_slam():
    s = silence(0.65)
    mix(s, sweep(120.0, 30.0, 0.55, 0.95, 3.0), 0.0)
    mix(s, noise(0.35, 0.60, 10.0), 0.0)
    mix(s, tone(60.0, 0.45, 0.32, attack=0.01, decay=4.0, wave_kind="triangle"), 0.0)
    return s


def make_boss_throw():
    s = sweep(190.0, 75.0, 0.25, 0.55, 8.0)
    mix(s, noise(0.16, 0.28, 24.0), 0.0)
    return s


def make_boss_hit():
    s = silence(0.42)
    mix(s, sweep(640.0, 110.0, 0.28, 0.55, 7.0), 0.0)
    mix(s, noise(0.18, 0.34, 24.0), 0.0)
    return s


def make_cannon_fire():
    s = silence(1.05)
    mix(s, sweep(150.0, 28.0, 0.85, 1.0, 2.6), 0.0)
    mix(s, noise(0.70, 0.72, 5.0), 0.0)
    mix(s, tone(48.0, 0.65, 0.38, attack=0.01, decay=3.1, wave_kind="triangle"), 0.02)
    return s


def make_music():
    beat = 0.5
    total = 8.0
    s = silence(total)
    chords = [
        [261.63, 329.63, 392.0, 523.25],
        [220.0, 261.63, 329.63, 440.0],
        [174.61, 220.0, 261.63, 349.23],
        [196.0, 246.94, 293.66, 392.0],
    ]
    for bar, chord in enumerate(chords):
        base_t = bar * 2.0
        mix(s, tone(chord[0] / 2, 1.9, 0.16, attack=0.05, decay=1.2), base_t)
        for step in range(8):
            f = chord[(step * 3 + bar) % len(chord)]
            vol = 0.10 if step % 2 else 0.14
            mix(s, tone(f, 0.34, vol, attack=0.008, decay=9, wave_kind="soft"), base_t + step * beat * 0.5)
    return s


if __name__ == "__main__":
    write("pick", make_pick(), 0.8)
    write("place", make_place(), 0.9)
    write("clear", make_clear(), 0.9)
    write("combo", make_combo(), 0.9)
    write("gameover", make_gameover(), 0.9)
    write("revive", make_revive(), 0.9)
    write("boss_enter", make_boss_enter(), 0.95)
    write("boss_slam", make_boss_slam(), 0.95)
    write("boss_throw", make_boss_throw(), 0.85)
    write("boss_hit", make_boss_hit(), 0.85)
    write("cannon_fire", make_cannon_fire(), 0.95)
    write("music", make_music(), 0.7)
