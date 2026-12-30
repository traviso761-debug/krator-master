#!/usr/bin/env python3
"""THE SOUND OF THE CITADEL (2026-12-27): all that cd_audio.gd plays, made here and nowhere recorded. What lies under everything (beds, two ears), what sounds without end at a place (loops:
water, fire), what is struck once (cues), the birds, and the dulcimer (snd_song.py: a phrase for every line of the Decree).
    python3 make_sound.py                       everything (four minutes)
    python3 make_sound.py door birds song       only what begins so, or is of that kind
    python3 make_sound.py --see out.png door…   a picture of what is there: time to the right, pitch upward
Writes data/sound/*.ogg and data/sound/sound.json (how long, how loud)."""
import json, os, sys
import numpy as np
from scipy import signal
from snd_kit import *
import snd_kit as K

MADE = []


def makes(kind, *names):
    def deco(f):
        for n in names:
            MADE.append((kind, n, f))
        return f
    return deco


# ------------------------------------------------------------------------------------------------ beds
@makes('bed', 'wind')
def wind(n, r):
    sec = 27
    out = []
    g = slow(r, int(sec * SR), .22, .10, 1.0, 1.4) * slow(r, int(sec * SR), .9, .75, 1.0)
    for e in range(2):
        x = pink(r, int(sec * SR))
        y = moving(x, 190 + 520 * g ** 1.3 * slow(r, len(x), .5, .8, 1.2), 1.0) * (.15 + g ** 1.5)
        y += .30 * moving(r.standard_normal(len(x)), 900 + 1500 * g, .8, 6) * g ** 2.4
        out.append(y)
    save(n, loop(wide(*out), 2.0), 1, 'bed')


@makes('bed', 'air')
def air(n, r):
    out = []
    for e in range(2):
        x = pink(r, 16 * SR)
        out.append(band(x, 45, 210, 1) * slow(r, len(x), .3, .7, 1.0) + .10 * band(x, 500, 1100, 1) * slow(r, len(x), .2, .3, 1.0))
    save(n, loop(wide(*out), 2.0), 0, 'bed')


@makes('bed', 'leaves')
def leaves(n, r):
    sec = 20
    N = int(sec * SR)
    g = slow(r, N, .35, .05, 1.0, 1.6)
    out = []
    for e in range(2):
        y = np.zeros(N)
        # a great many leaves, each touching another for a hundredth of a second
        m = 2600
        at = np.sort(r.random(m) * (sec - .1))
        for t in at:
            q = g[int(t * SR)]
            if r.random() < q:
                d = int(r.uniform(.004, .028) * SR)
                add(y, r.standard_normal(d) * np.hanning(d) * r.random() ** 2, t, q)
        y = band(y, 1700, 8200, 1) + .30 * band(r.standard_normal(N), 2300, 7000, 1) * g ** 2 * .25
        out.append(y)
    save(n, loop(wide(*out, .25), 1.5), 1, 'bed')


VOWELS = [(730, 1090, 2440), (290, 2190, 2900), (320, 870, 2240), (530, 1780, 2480), (560, 860, 2410), (440, 1020, 2240), (640, 1190, 2390), (400, 1950, 2550)]


def voice(r, sec, f0, pace=4.4, talk=.62):
    """somebody who is speaking, too far off to be understood: a throat, and a mouth that takes another shape four times a second"""
    N = int(sec * SR)
    f = f0 * (1 + .20 * (slow(r, N, .5) - .5) + .16 * (slow(r, N, 2.3) - .5))
    ph = np.cumsum(f) / SR
    p = ph % 1.0
    src = np.where(p < .62, .5 * (1 - np.cos(np.pi * p / .62)), np.maximum(0, np.cos(np.pi * (p - .62) / .32)) * (p < .78))
    src = np.diff(src, prepend=0) * 40 + .02 * r.standard_normal(N)
    y = np.zeros(N + SR)
    t = r.random() * 1.5
    while t < sec - .4:
        k = r.integers(4, 15)      # a sentence
        fall = np.linspace(1.0, .62, k)
        for i in range(k):
            d = r.uniform(.6, 1.45) / pace
            if t + d > sec - .2:
                break
            a = int(t * SR)
            m = int(d * SR)
            seg = src[a:a + m].copy()
            out = np.zeros(m)
            v = VOWELS[r.integers(len(VOWELS))]
            for fo, w, amp in zip(v, (70, 95, 140), (1.0, .55, .24)):
                fo = fo * r.uniform(.93, 1.10) * (1.12 if f0 > 160 else 1.0)
                q = fo / w
                b, aa = signal.iirpeak(min(fo, 5000) / (SR * .5), q)
                out += amp * signal.lfilter(b, aa, seg)
            env = np.minimum(1, np.minimum(np.linspace(0, 6, m), np.linspace(5, 0, m))) ** .7
            add(y, out * env, t, fall[i] * r.uniform(.6, 1.0))
            if r.random() < .45:      # and what is between two of them
                c = int(r.uniform(.02, .07) * SR)
                add(y, band(r.standard_normal(c + 200), 2200, 6500, 1)[200:] * np.hanning(c), t - .02, .05 * r.random())
            t += d * r.uniform(.86, 1.02)
        t += r.exponential(1.0 / talk) * .9 + .15
    return y[:N]


@makes('bed', 'murmur')
def murmur(n, r):
    sec = 30
    out = [np.zeros(sec * SR) for _ in range(2)]
    for v in range(17):
        f0 = r.uniform(92, 138) if v % 2 else r.uniform(165, 232)
        y = voice(r, sec, f0, r.uniform(3.8, 5.2))
        y = y / (np.std(y) + 1e-9) * r.uniform(.25, 1.0)
        pan = r.random()
        y = band(y, 130, r.uniform(1100, 3400), 1)
        out[0] += y * np.cos(pan * np.pi / 2)
        out[1] += y * np.sin(pan * np.pi / 2)
    y = [tail(o, 1.1, 2600, .55, .02, n + str(i))[:sec * SR] for i, o in enumerate(out)]
    save(n, loop(np.stack(y), 2.0), 1, 'bed')


@makes('bed', 'town')
def town(n, r):
    """what comes up from the town by the lake on a still day: people as a warmth, a hammer, now and then a dog"""
    sec = 32
    N = sec * SR
    out = []
    for e in range(2):
        y = np.zeros(N)
        for v in range(9):
            q = voice(r, sec, r.uniform(100, 230), r.uniform(3.6, 5.0))
            y += band(q / (np.std(q) + 1e-9), 150, 620, 2) * .5
        out.append(y + 1.2 * band(pink(r, N), 60, 330, 1))
    hit = band(ring([[620, 1, .16], [1410, .6, .11], [2230, .34, .07], [3350, .2, .05]], .3), None, 1500, 1)
    for t0 in (3.1, 11.6, 23.0):
        t = t0
        for i in range(r.integers(5, 9)):
            for e in range(2):
                add(out[e], hit, t, (.95 if e else .5) * r.uniform(.7, 1.1))
            t += r.uniform(.44, .52)
    for t0 in (8.4, 19.2, 19.62):
        d = T(.17)
        bark = np.sin(TAU * np.cumsum(430 - 190 * (d / .17) ** 1.4) / SR) * np.hanning(len(d)) ** .6
        bark = band(np.sign(bark) * np.abs(bark) ** .5, 300, 1300, 1)
        for e in range(2):
            add(out[e], bark, t0, (.9, 1.6)[1 - e])
    y = [tail(o, 1.8, 1500, .6, .05, n + str(i))[:N] for i, o in enumerate(out)]
    save(n, loop(np.stack(y), 2.5), 0, 'bed')


@makes('bed', 'night')
def night(n, r):
    """in the garden, after dark: three crickets that do not keep time with one another, and the air"""
    sec = 26
    N = sec * SR
    out = [band(pink(r, N), 70, 260, 1) * .06 for _ in range(2)]
    for f, per, pan, k, m in ((4150, .92, .22, .8, 3), (3720, 1.31, .78, 1.0, 4), (4680, .66, .5, .40, 2)):
        t = r.random()
        while t < sec - .4:
            for j in range(m):
                d = T(.034)
                c = np.sin(TAU * f * d * (1 + .004 * np.sin(j))) * np.hanning(len(d)) ** .8 * (1 + .3 * np.sin(TAU * f * 2 * d))
                add(out[0], c, t + j * .046, k * np.cos(pan * np.pi / 2) * (.55 + .45 * j / m))
                add(out[1], c, t + j * .046, k * np.sin(pan * np.pi / 2) * (.55 + .45 * j / m))
            t += per * r.uniform(.96, 1.05)
            if r.random() < .05:
                t += r.uniform(1.5, 4)
    save(n, loop(np.stack(out), 1.0), 1, 'bed')


@makes('bed', 'under')
def under(n, r):
    """below the house: water going through old lead somewhere behind the wall, and once in a while the pipe says something"""
    sec = 26
    N = sec * SR
    out = []
    knock = ring([[172, 1, .5], [263, .7, .4], [498, .5, .22], [911, .22, .12]], .7)
    ks = [(4.2, .4), (4.55, .25), (13.8, .5), (21.0, .3), (21.6, .2)]
    for e in range(2):
        x = pink(r, N)
        y = band(x, 48, 120, 2) * slow(r, N, .25, .5, 1.0)
        y += .35 * band(x, 240, 330, 2) * slow(r, N, .6, .1, 1.0, 1.5) + .16 * band(x, 560, 760, 2) * slow(r, N, .8, .0, 1.0, 2.0)
        for t, k in ks:
            add(y, knock, t + e * .0007, k * (1.4, .9)[e])
        out.append(y)
    save(n, loop(wide(*out), 2.0), 1, 'bed')


@makes('bed', 'ice')
def ice(n, r):
    """the caves of ice: long tones that nobody plays, two and two so close that they beat, each coming up out of the cold and going again; and a crack that runs"""
    sec = 46
    N = sec * SR
    t = np.arange(N) / SR
    out = [np.zeros(N), np.zeros(N)]
    for f, k in ((311.1, 1.0), (415.3, .7), (466.2, .8), (622.3, .6), (932.3, .30), (1244.5, .22), (1661.2, .10)):
        for e in range(2):
            d = r.uniform(.15, .55)
            env = np.zeros(N)
            for q in range(3):      # (three times in the while, some seconds each, and never two at once in step)
                c, w = r.uniform(0, sec), r.uniform(3.0, 6.5)
                u = (np.abs((t - c + sec / 2) % sec - sec / 2)) / w
                env += np.where(u < 1, np.cos(np.minimum(u, 1) * np.pi / 2) ** 2, 0) * r.uniform(.4, 1.0)
            out[e] += .55 * k * env * (np.sin(TAU * f * t + 2.2 * np.sin(TAU * .05 * t)) + .8 * np.sin(TAU * (f + d) * t + 1.0))
    for e in range(2):      # (the cold itself: a breath through the mouths, high and thin, and something very low)
        out[e] += 1.6 * band(pink(r, N), 40, 95, 2) * slow(r, N, .2, .3, 1.0) + .9 * band(pink(r, N), 900, 3200, 1) * slow(r, N, .15, .2, 1.0)
    for t0, f in ((6.2, 2100), (17.5, 1500), (27.3, 2700)):      # a crack: the high of it comes first (in ice it does)
        d = T(.55)
        c = np.sin(TAU * np.cumsum(f * np.exp(-d * 9) + 170) / SR) * np.exp(-d * 9) * (1 - np.exp(-d * 900))
        p = r.random()
        add(out[0], c, t0, 2.6 * (1 - p))
        add(out[1], c, t0, 2.6 * p)
    save(n, loop(np.stack([tail(o, 3.4, 4200, .6, .03, n + str(i))[:N] for i, o in enumerate(out)]), 3.0), 1, 'bed')


@makes('bed', 'cave')
def cave(n, r):
    """the water under the house: drops, each a long way off, and each answered"""
    sec = 30
    N = sec * SR
    out = [np.zeros(N) for _ in range(2)]
    t = .4
    while t < sec - 1.0:
        f = r.choice([620, 740, 880, 990, 1180, 1320]) * r.uniform(.96, 1.04)
        p = r.random()
        b = bubble(r, f, 1.0, .10)
        b2 = bubble(r, f * 1.62, .4, .2)
        k = r.uniform(.25, 1.0)
        for e in range(2):
            q = (np.cos(p * np.pi / 2), np.sin(p * np.pi / 2))[e] * k
            add(out[e], b, t, q)
            add(out[e], b2, t + .062, q)
        t += r.exponential(.85) + .12
    y = [tail(o, 5.0, 3000, .72, .045, n + str(i))[:N] for i, o in enumerate(out)]
    for e in range(2):
        y[e] += 1.2 * np.std(y[e]) * band(pink(r, N), 40, 130, 2) * slow(r, N, .15, .4, 1.0)
    save(n, loop(np.stack(y), 3.0), 1, 'bed')


# ------------------------------------------------------------------------------------------------ what goes on at a place
@makes('loop', 'rill')
def rill(n, r):
    """a hand's breadth of water in a stone channel"""
    y = water(r, 13, 105, 420, 3600, 1.25, .75)
    y += .05 * np.std(y) * band(r.standard_normal(len(y)), 1200, 5200, 1) * slow(r, len(y), 2, .4, 1)
    save(n, loop(y * slow(r, len(y), 1.2, .72, 1.0), 1.0), 2, 'loop')


@makes('loop', 'jet')
def jet(n, r):
    """a fountain: it goes up, comes apart, and falls into its own basin"""
    y = water(r, 12, 620, 700, 6500, 1.5, .55)
    y /= np.std(y)
    y += .62 * band(r.standard_normal(len(y)), 1500, 9000, 1) * slow(r, len(y), 3, .7, 1.0) + .25 * band(r.standard_normal(len(y)), 320, 900, 1) * slow(r, len(y), 4, .5, 1.0)
    save(n, loop(y, 1.0), 2, 'loop')


@makes('loop', 'fall')
def fall(n, r):
    """a river that goes over an edge"""
    N = 15 * SR
    y = water(r, 15, 900, 160, 2600, .8, .6)
    y /= np.std(y)
    p = pink(r, N)
    y = .55 * y + 1.5 * band(p, 55, 420, 1) * slow(r, N, 1.1, .6, 1.0) + 1.0 * band(p, 420, 2600, 1) * slow(r, N, 2.0, .7, 1.0) + .32 * band(r.standard_normal(N), 2600, 8500, 1) * slow(r, N, 1.4, .6, 1.0)
    save(n, loop(y, 1.5), 2, 'loop')


@makes('loop', 'sheet')
def sheet(n, r):
    """water that comes down a wall and does not leave it"""
    N = 12 * SR
    y = .8 * band(r.standard_normal(N), 900, 6200, 1) * slow(r, N, 5, .7, 1.0)
    w = water(r, 12, 260, 900, 5200, 1.4, .5)
    y += .55 * w / np.std(w)
    save(n, loop(y, 1.0), 2, 'loop')


@makes('loop', 'lap')
def lap(n, r):
    """a basin that somebody has got into a while ago"""
    sec = 17
    N = sec * SR
    y = np.zeros(N)
    t = .3
    while t < sec - 1.4:
        d = r.uniform(.45, .95)
        w = water(r, d + .3, 70, 240, 1300, .9, .7)[:int(d * SR)]
        y = add(y, w * np.hanning(len(w)) ** 1.3, t, r.uniform(.5, 1.0))
        t += r.uniform(.65, 1.9)
    y += .10 * np.std(y) * band(pink(r, N), 200, 900, 1)
    save(n, loop(y, 1.0), 2, 'loop')


@makes('loop', 'fire')
def fire(n, r):
    """a hearth: it breathes, and it cracks nuts"""
    sec = 17
    N = sec * SR
    y = 1.0 * band(pink(r, N), 40, 240, 1) * slow(r, N, 5.5, .25, 1.0, 1.4) * slow(r, N, .6, .6, 1.0)
    y += .10 * band(r.standard_normal(N), 1800, 7500, 1) * slow(r, N, 3, .3, 1.0)
    m = r.poisson(15 * sec)
    for i in range(m):
        a = min(5.0, .18 * (r.pareto(1.25) + .3))
        d = int(r.uniform(.0012, .007) * SR)
        c = r.standard_normal(d + 60) * np.exp(-np.arange(d + 60) / (d * .3))
        c = band(np.concatenate([c, np.zeros(300)]), r.uniform(700, 2600), r.uniform(3500, 9000), 1)
        add(y, c, r.random() * (sec - .1), a * 1.6)
        if a > 1.4:      # (a large one knocks on the wood it comes out of)
            add(y, ring([[r.uniform(240, 420), 1, .05], [r.uniform(600, 900), .6, .03]], .08), r.random() * (sec - .2), .35 * a)
    save(n, loop(y, 1.0), 2, 'loop')


@makes('loop', 'pot')
def pot(n, r):
    """something large that is just on the boil"""
    y = water(r, 11, 46, 130, 620, .8, .6, .35)
    y = y / np.std(y) + .14 * band(r.standard_normal(len(y)), 1500, 6000, 1) * slow(r, len(y), 2, .4, 1)
    save(n, loop(y, 1.0), 2, 'loop')


@makes('loop', 'mill')
def mill(n, r):
    """a wheel as high as a house, going round slowly: the wood carries it, and says where it does so"""
    sec = 16.0
    N = int(sec * SR)
    y = .55 * band(pink(r, N), 38, 110, 2) * slow(r, N, 1.0, .6, 1.0)
    for i in range(8):
        t = .3 + i * (sec - 1.0) / 8 + r.uniform(-.08, .08)
        c = creak(r, r.uniform(.5, .9), r.uniform(26, 38), r.uniform(48, 70), (210, 345, 530, 880), .7)
        add(y, c / (np.std(c) + 1e-9), t, r.uniform(.12, .32))
        add(y, ring([[64, 1, .5], [103, .7, .35], [187, .4, .18]], .6, .004), t + .8, .9)
    save(n, loop(y, .8), 2, 'loop')


SUNG = (('i', 'a', 'a', 'u', 'i', 'u', 'a', 'a'), ('a', 'e', 'i', 'e', 'a', 'o', 'i', 'i'), ('e', 'a', 'a', 'e', 'i', 'i', 'a', 'a'), ('u', 'a', 'a', 'e', 'a', 'e', 'u', 'a'), ('a', 'u', 'a', 'a', 'e', 'i'))
MOUTH = {'i': (290, 2150, 2900), 'e': (510, 1780, 2480), 'a': (710, 1120, 2440), 'o': (540, 880, 2410), 'u': (320, 850, 2240)}


@makes('loop', 'chant')
def chant(n, r):
    """the monks: seven of them on one note, and it is a very low one. They sing the first five lines, and take breath after each; the last syllable falls"""
    from snd_song import METRE
    beat = .60
    t = .25
    syl = []      # (when, how long, which mouth, the last?)
    for i, line in enumerate(SUNG):
        for j, v in enumerate(line):
            d = beat * (1.0 if METRE[i][j] in 'SL' else .62)
            if j == len(line) - 1:
                d = beat * 2.6
            syl.append((t, d, v, j == len(line) - 1))
            t += d
        t += .95
    sec = t + .2
    N = int(sec * SR)
    y = np.zeros(N)
    for q in range(7):
        f0 = 82.4 * 2 ** (r.normal() * 9 / 1200) * (2.0 if q == 6 else 1.0)
        f = np.full(N, f0) * (1 + .006 * (slow(r, N, 1.3) - .5) + .0035 * np.sin(TAU * r.uniform(4.4, 5.4) * np.arange(N) / SR + q))
        env = np.zeros(N)
        for a, d, v, last in syl:
            a0 = int((a + r.normal() * .018) * SR)
            m = int(d * SR)
            a0 = max(0, a0)
            m = min(m, N - a0)
            x = np.linspace(0, 1, m)
            env[a0:a0 + m] = np.maximum(env[a0:a0 + m], np.minimum(1, np.minimum(x * d / .07, (1 - x) * d / (.42 if last else .05))) * (1.0 if d > .5 else .82))
            if last:
                f[a0 + m // 3:a0 + m] *= 2 ** (-1.8 * np.clip((x[m // 3:] - .33) / .22, 0, 1) / 12)
        p = (np.cumsum(f) / SR) % 1.0
        src = np.where(p < .56, .5 * (1 - np.cos(np.pi * p / .56)), np.maximum(0, np.cos(np.pi * (p - .56) / .26)) * (p < .69))
        src = np.diff(src, prepend=0) * 40 + .012 * r.standard_normal(N)
        out = np.zeros(N)
        # each mouth once along the whole, opened only for its own syllables (each person's a little larger or smaller than the next)
        size = r.uniform(.93, 1.05)
        for v, F in MOUTH.items():
            gate = np.zeros(N)
            for a, d, w, last in syl:
                if w == v:
                    i0, i1 = int(a * SR), min(N, int((a + d) * SR))
                    gate[i0:i1] = 1
            if gate.max() == 0:
                continue
            k = int(.045 * SR)
            gate = np.convolve(gate, np.ones(k) / k, 'same')
            z = np.zeros(N)
            for fo, bw, amp in zip(F, (60, 85, 130), (1.0, .50, .22)):
                b, aa = signal.iirpeak(fo * size / (SR * .5), fo / bw)
                z += amp * signal.lfilter(b, aa, src)
            out += z * gate
        y += out * env * r.uniform(.7, 1.0) * (.5 if q == 6 else 1.0)
    save(n, y, 2, 'loop')


@makes('cue', 'clap.0', 'clap.1', 'clap.2')
def clap(n, r):
    """several pairs of hands that mean the same moment"""
    y = np.zeros(int(.35 * SR))
    for i in range(3):
        m = int(.06 * SR)
        x = band(r.standard_normal(m), r.uniform(650, 900), r.uniform(2200, 3600), 1) * np.exp(-np.arange(m) / r.uniform(150, 260))
        add(y, x, .004 + abs(r.normal() * .010), r.uniform(.6, 1.0))
    save(n, y, 2)


@makes('cue', 'anvil.0', 'anvil.1')
def anvil(n, r):
    """a heavy hammer on hot iron, and the light one that says where"""
    y = np.zeros(int(1.5 * SR))
    f = 690 if n[-1] == '0' else 655
    for t, k in ((.01, 1.0), (.46, .32)):
        add(y, ring([[f, .5, .7], [f * 2.76, .8, .55], [f * 5.4, .55, .30], [f * 8.1, .25, .16]], .9), t, k)
        add(y, ring([[190, 1, .07], [410, .6, .05]], .1, .001), t, .8 * k)
        add(y, band(r.standard_normal(300), 1200, 9000, 1) * np.exp(-np.arange(300) / 45), t, .5 * k)
    save(n, y)


@makes('loop', 'pipes')
def pipes(n, r):
    """an organ that the wind has got into, not enough to call it a note"""
    sec = 21
    N = sec * SR
    t = np.arange(N) / SR
    y = np.zeros(N)
    for f in (55.0, 73.4, 82.4, 110.0, 146.8, 164.8):
        env = slow(r, N, .17, 0, 1, 2.6)
        x = band(r.standard_normal(N), f * .985, f * 1.015, 1)
        y += env * (x / np.std(x) * .55 + .5 * np.sin(TAU * f * t + 1.5 * np.sin(TAU * .3 * t + f))) * (110 / f) ** .3
        y += .16 * env * np.sin(TAU * 2 * f * t + f)
    y += .20 * band(pink(r, N), 300, 1400, 1) * slow(r, N, .3, .2, 1.0)
    save(n, loop(y, 2.0), 2, 'loop')


# ------------------------------------------------------------------------------------------------ what is struck once
def creak(r, sec, lo, hi, modes, dry=.6):
    """wood on wood or iron in iron: it sticks, gives, sticks: a row of small knocks, faster and slower, in whatever is large enough to sound with it"""
    N = int(sec * SR)
    f = slow(r, N, 5.0, lo, hi) * (1 + .10 * np.sin(np.linspace(0, 9, N)))
    p = np.cumsum(f) / SR
    x = np.zeros(N)
    k = np.flatnonzero(np.diff(np.floor(p)) > 0)
    x[k] = r.uniform(.5, 1.0, len(k))
    y = np.zeros(N)
    for i, m in enumerate(modes):
        m = m * r.uniform(.95, 1.05)
        b, a = signal.iirpeak(m / (SR * .5), 14 + 5 * i)
        y += signal.lfilter(b, a, x) * (.9 ** i)
    env = np.sin(np.linspace(0, np.pi, N)) ** .6 * slow(r, N, 7, 1 - dry, 1)
    return y * env


@makes('cue', 'door.0', 'door.1', 'door.2')
def door_open(n, r):
    y = np.zeros(int(1.25 * SR))
    lift = ring([[1180, 1, .05], [1960, .7, .035], [3120, .5, .03]], .08)
    add(y, lift, .02, .30)
    add(y, band(r.standard_normal(700), 900, 4000, 1) * np.exp(-np.arange(700) / 120), .03, .10)
    c = creak(r, r.uniform(.45, .75), r.uniform(38, 55), r.uniform(85, 130), (290, 470, 760, 1220, 1850))
    add(y, c / np.abs(c).max(), .14, .42)
    s = band(r.standard_normal(int(.7 * SR)), 120, 900, 1) * np.sin(np.linspace(0, np.pi, int(.7 * SR))) ** 2
    add(y, s / np.abs(s).max(), .12, .16)      # the air it moves
    save(n, y)


@makes('cue', 'shut.0', 'shut.1')
def door_shut(n, r):
    y = np.zeros(int(1.1 * SR))
    c = creak(r, .30, 60, 120, (300, 480, 800, 1300))
    add(y, c / np.abs(c).max(), .0, .14)
    at = .33
    add(y, ring([[88, 1, .28], [141, .8, .22], [236, .55, .15], [392, .35, .10], [655, .2, .06]], .5, .002), at, .85)
    add(y, band(r.standard_normal(1600), 200, 2600, 1) * np.exp(-np.arange(1600) / 260), at, .35)
    add(y, ring([[1240, 1, .06], [2080, .6, .04], [3300, .4, .03]], .1), at + .045, .22)
    save(n, y)


@makes('cue', 'drip.0', 'drip.1', 'drip.2')
def drip(n, r):
    f = {'0': 1240, '1': 960, '2': 1610}[n[-1]]
    y = np.zeros(int(.5 * SR))
    add(y, band(r.standard_normal(260), 2500, 9000, 1) * np.exp(-np.arange(260) / 40), .004, .10)
    add(y, bubble(r, f, 1.0, .16), .020)
    add(y, bubble(r, f * 1.55, .35, .25), .066)
    save(n, y)


def bell(f, sec, parts, beat=.7, soft=.0):
    m = []
    for i, (q, a, d) in enumerate(parts):
        m += [[f * q, a, d], [f * q + beat * (1 + .3 * i), a * .7, d * .92]]
    return ring(m, sec, soft)


@makes('cue', 'bell_small.0', 'bell_small.1')
def bell_small(n, r):
    f = 1567.98 if n[-1] == '0' else 1318.5
    y = bell(f, 2.6, [(1, 1, 2.2), (2.76, .5, 1.1), (5.40, .28, .5), (8.93, .12, .22)], 1.3)
    add(y, band(r.standard_normal(300), 4000, 12000, 1) * np.exp(-np.arange(300) / 40), 0, .25)
    save(n, y)


@makes('cue', 'bell_yard')
def bell_yard(n, r):
    """the bell of the loads: no larger than a bucket, cast at home, and struck with an iron pin"""
    y = bell(466.2, 5.5, [(.5, .30, 4.6), (1, 1, 3.6), (1.21, .42, 2.4), (1.53, .34, 1.8), (2.03, .60, 1.9), (2.71, .34, 1.1), (3.06, .26, .9), (4.23, .22, .55), (5.5, .15, .35)], .7, .002)
    add(y, band(r.standard_normal(420), 2500, 9000, 1) * np.exp(-np.arange(420) / 50), 0, .22)
    save(n, y, 2)


@makes('cue', 'staff')
def staff(n, r):
    """an usher's staff, shod with bronze, brought down three times on black marble"""
    y = np.zeros(int(2.4 * SR))
    for at, k in ((.01, 1.0), (.62, .85), (1.24, 1.0)):
        add(y, ring([[96, 1, .10], [205, .6, .07], [430, .35, .05]], .3, .0015), at, k)
        add(y, ring([[1480, .30, .16], [2310, .18, .10], [3900, .10, .06]], .3, .0006), at, k)
        add(y, band(r.standard_normal(500), 700, 6000, 1) * np.exp(-np.arange(500) / 60), at, .35 * k)
    save(n, y)


@makes('cue', 'gong')
def gong(n, r):
    N = int(7.5 * SR)
    t = np.arange(N) / SR
    y = np.zeros(N)
    for i in range(90):      # the low of it is there at once; the rest wakes up after, and is gone before
        f = 62 * (1 + i * .42 + r.uniform(-.15, .15)) if i < 14 else np.exp(r.uniform(np.log(380), np.log(4200)))
        w = .010 + .36 * (min(f, 3000) / 3000) ** .8
        d = 7.0 / (1 + (f / 420) ** .9)
        y += (300 / (300 + f)) ** .55 * r.uniform(.4, 1) * (1 - np.exp(-t / w)) * np.exp(-6.9 * t / (d + .4)) * np.sin(TAU * f * (1 + .0035 * np.exp(-t * 2.2)) * t + r.random() * 6)
    add(y, ring([[58, 1, .4], [121, .6, .2]], .5, .003), 0, 3.0)
    save(n, y, 2)


@makes('cue', 'drum_low')
def drum_low(n, r):
    t = T(1.9)
    f = 66 * (1 + .30 * np.exp(-t * 26))
    ph = TAU * np.cumsum(f) / SR
    y = sum(a * np.sin(ph * q + i) * np.exp(-6.9 * t / d) for i, (q, a, d) in enumerate([(1, 1, 1.5), (1.504, .5, .9), (1.742, .28, .6), (2.0, .24, .6), (2.44, .16, .4), (2.89, .10, .3)]))
    add(y, band(r.standard_normal(1500), 150, 1800, 1) * np.exp(-np.arange(1500) / 220), 0, .45)
    save(n, y)


@makes('cue', 'horn_low')
def horn_low(n, r):
    """two horns, each as long as four people are high, and so never quite the same note"""
    N = int(6.4 * SR)
    t = np.arange(N) / SR
    y = np.zeros(N)
    for i, f0 in enumerate((55.4, 55.95)):
        on = .12 * i
        env = np.clip((t - on) / .55, 0, 1) ** 1.4 * np.clip((6.2 - t) / .9, 0, 1)
        f = f0 * (1 - .10 * np.exp(-np.maximum(0, t - on) * 5.5)) * (1 + .004 * slow(r, N, 3))
        ph = TAU * np.cumsum(f) / SR
        for h in range(1, 26):
            fh = f0 * h
            form = np.exp(-((fh - 330) / 260) ** 2) + .55 * np.exp(-((fh - 830) / 300) ** 2) + .25
            y += env ** (1 + h * .06) * form / h ** .75 * np.sin(ph * h + h * 1.3 + i)
        y += .10 * env * band(r.standard_normal(N), 200, 900, 1)
    save(n, y, 2)


@makes('cue', 'harp')
def harp(n, r):
    """a finger along seventy-two threads"""
    y = np.zeros(int(3.4 * SR))
    deg = [0, 204, 355, 498, 702, 906, 1049]
    m = 34
    for i in range(m):
        f = 146.83 * 2 ** ((deg[i % 7] + 1200 * (i // 7)) / 1200) * (1 + r.normal() * .0015)
        y = add(y, string(r, f, 1.5 * (220 / f) ** .3, .28, 5200, 1), .02 + 1.25 * (i / m) ** 1.12, .42 * (150 / f) ** .15 * r.uniform(.7, 1.0))
    save(n, y)


def string(r, f, sec, where=.2, dull=6000.0, strings=3, stiff=.00009, hit=.0):
    """a course of strings that is struck, or plucked: `where` along it, how dull the hammer's nose is; they are never tuned quite alike, and so it sings after"""
    N = int((sec + .2) * SR)
    t = np.arange(N) / SR
    y = np.zeros(N)
    for s in range(strings):
        q = f * 2 ** (r.normal() * 1.3 / 1200) if strings > 1 else f
        k = 1
        while True:
            fk = q * k * np.sqrt(1 + stiff * k * k)
            if fk > min(14000, dull * 2.6) or k > 48:
                break
            a = np.sin(np.pi * k * where) / k ** .85 * np.exp(-(fk / dull) ** 1.15)
            if abs(a) > 4e-4:
                d = sec / (1 + (fk / 1500) ** .85) * (1.15 if k % 2 else .95)
                fast = np.exp(-6.9 * t / (d * .33))
                long_ = np.exp(-6.9 * t / d)
                y += a * (.62 * fast + .38 * long_) * np.sin(TAU * fk * t + s * .9 * k)
            k += 1
    y /= strings ** .5
    m = int(.0012 * SR)
    y[:m] *= np.linspace(0, 1, m)
    if hit > 0:      # the nose of the hammer on the strings, and the board under them
        h = band(r.standard_normal(2600), 220, 4200, 1) * np.exp(-np.arange(2600) / 130.0)
        b = ring([[196, 1, .10], [311, .8, .08], [452, .6, .06], [705, .4, .045], [1130, .25, .03]], .16)
        add(y, h, 0, hit * .30)
        add(y, b, 0, hit * .26)
    return y


@makes('cue', 'dulcimer.0', 'dulcimer.1', 'dulcimer.2')
def dulcimer(n, r):
    j = int(n[-1])
    y = np.zeros(int(4.2 * SR))
    for i, c in enumerate(([0, 702, 1200], [355, 702, 1049], [498, 906, 1200])[j]):
        add(y, string(r, 293.66 * 2 ** (c / 1200), 3.4, .13, 5200, 4, hit=.8), i * .105, .8 + .1 * i)
    save(n, y)


@makes('cue', 'wood_click')
def wood_click(n, r):
    y = np.zeros(int(.22 * SR))
    add(y, ring([[910, 1, .05], [1660, .7, .035], [2630, .5, .022], [420, .5, .05]], .1), .004)
    add(y, band(r.standard_normal(260), 1500, 8000, 1) * np.exp(-np.arange(260) / 35), .002, .4)
    save(n, y)


@makes('cue', 'wood_creak.0', 'wood_creak.1')
def wood_creak(n, r):
    y = np.zeros(int(1.3 * SR))
    c = creak(r, r.uniform(.8, 1.1), 30, r.uniform(70, 110), (240, 410, 690, 1080, 1700), .8)
    add(y, c / np.abs(c).max(), .03)
    save(n, y)


@makes('cue', 'wood')
def drawer(n, r):
    y = np.zeros(int(.85 * SR))
    s = band(r.standard_normal(int(.42 * SR)), 160, 1300, 1)
    m = len(s)
    s *= np.sin(np.linspace(0, np.pi, m)) ** .5 * (.72 + .28 * np.sin(np.linspace(0, 80, m) + 2 * np.sin(np.linspace(0, 11, m))))
    add(y, s / np.abs(s).max(), .02, .5)
    add(y, ring([[150, 1, .12], [262, .7, .09], [480, .45, .05], [890, .25, .03]], .25, .001), .43, .9)
    save(n, y)


@makes('cue', 'brass_turn')
def brass_turn(n, r):
    """a wheel of brass that has teeth"""
    y = np.zeros(int(1.5 * SR))
    t = .03
    i = 0
    while t < .92:
        add(y, ring([[2380 * r.uniform(.98, 1.02), 1, .06], [3710, .7, .05], [5930, .4, .03], [1240, .5, .05]], .12), t, r.uniform(.5, .9) * (.7 if i % 2 else 1.0))
        t += .046 + .05 * (t / .92) ** 2 * r.uniform(.8, 1.2)
        i += 1
    add(y, creak(r, .8, 90, 170, (1450, 2200, 3300)), .05, .16)
    add(y, ring([[1210, 1, .5], [2940, .5, .3], [4870, .3, .2]], .6), .95, .35)
    save(n, y)


@makes('cue', 'stone_drag')
def stone_drag(n, r):
    N = int(1.7 * SR)
    x = band(pink(r, N), 55, 950, 1) * (.45 + .55 * slow(r, N, 19, 0, 1, 1.5)) * np.sin(np.linspace(0, np.pi, N)) ** .35
    x += .22 * band(r.standard_normal(N), 1200, 4200, 1) * slow(r, N, 27, 0, 1, 3) * np.sin(np.linspace(0, np.pi, N))
    y = np.zeros(N + SR // 2)
    add(y, x / np.std(x), 0, .25)
    add(y, ring([[71, 1, .22], [118, .8, .16], [205, .4, .09]], .4, .002), 1.62, 1.6)
    save(n, y)


@makes('cue', 'dice')
def dice(n, r):
    y = np.zeros(int(1.3 * SR))
    t = .02
    gap = .115
    for i in range(9):
        for q in range(2):
            u = t + q * r.uniform(.006, .030)
            add(y, ring([[r.uniform(2300, 3900), 1, .018], [r.uniform(4300, 6200), .6, .012]], .04), u, .8 * .82 ** i)
            add(y, ring([[310, 1, .05], [540, .7, .035], [870, .4, .02]], .09), u, .55 * .82 ** i)
        t += gap * r.uniform(.7, 1.2)
        gap *= .84
    save(n, y)


@makes('cue', 'paper.0', 'paper.1')
def paper(n, r):
    N = int(.75 * SR)
    t = np.arange(N) / SR
    e = np.exp(-((t - .10) / .055) ** 2) + .65 * np.exp(-((t - r.uniform(.30, .40)) / .09) ** 2)
    y = band(r.standard_normal(N), 1500, 9500, 1) * e * .5
    for i in range(70):
        u = r.choice([r.normal(.10, .05), r.normal(.35, .08)])
        d = int(r.uniform(.0006, .003) * SR)
        add(y, r.standard_normal(d) * np.hanning(d), max(0, u), 1.4 * r.random() ** 2)
    save(n, band(y, 700, None, 1))


@makes('cue', 'cloth.0', 'cloth.1', 'cloth.2')
def cloth(n, r):
    N = int(.62 * SR)
    t = np.arange(N) / SR
    e = np.exp(-((t - .13) / .07) ** 2) + .8 * np.exp(-((t - r.uniform(.29, .38)) / .10) ** 2)
    y = moving(r.standard_normal(N), 700 + 1900 * slow(r, N, 5), .7, 7) * e * slow(r, N, 40, .5, 1)
    save(n, y)


@makes('cue', 'take')
def take(n, r):
    y = np.zeros(int(.42 * SR))
    c = band(r.standard_normal(int(.2 * SR)), 600, 4200, 1)
    add(y, c * np.hanning(len(c)) / np.abs(c).max(), .06, .4)
    add(y, ring([[720, 1, .05], [1420, .5, .035], [2500, .3, .02]], .1, .001), .02, .45)
    save(n, y)


@makes('cue', 'breath')
def breath(n, r):
    """wind in something hollow"""
    N = int(2.3 * SR)
    t = np.arange(N) / SR
    e = np.sin(np.clip(t / 2.2, 0, 1) * np.pi) ** 1.6
    x = r.standard_normal(N)
    y = sum(k * band(x, f * .96, f * 1.04, 1) for f, k in ((176, 3.2), (352, 1.4), (531, 1.6), (890, .7), (1260, .35))) + .16 * band(x, 700, 4000, 1)
    save(n, y * e)


@makes('cue', 'swish.0', 'swish.1', 'swish.2')
def swish(n, r):
    """one stroke of a broom of twigs"""
    N = int(.62 * SR)
    t = np.linspace(0, 1, N)
    e = np.clip(t / .18, 0, 1) * np.clip((1 - t) / .55, 0, 1) ** 1.3
    y = band(r.standard_normal(N), 1500, 8000, 1) * e * (.45 + .55 * slow(r, N, 55, 0, 1))
    for i in range(60):
        d = int(r.uniform(.001, .004) * SR)
        add(y, r.standard_normal(d) * np.hanning(d), .62 * r.beta(2, 3), .9 * r.random() ** 2)
    save(n, y)


@makes('cue', 'thump.0', 'thump.1')
def thump(n, r):
    """a bat on wet cloth on stone"""
    y = np.zeros(int(.5 * SR))
    add(y, ring([[118, 1, .12], [205, .6, .08], [420, .3, .04]], .2, .002), .01, 1.0)
    add(y, band(r.standard_normal(2400), 300, 3600, 1) * np.exp(-np.arange(2400) / 330), .008, .8)
    add(y, water(r, .3, 90, 500, 2400)[:int(.3 * SR)] * np.exp(-T(.3) * 12), .03, .12)
    save(n, y)


@makes('cue', 'slap.0', 'slap.1', 'slap.2')
def slap(n, r):
    """dough on a board: it lands, it is folded and pressed, and now and then it lands again"""
    y = np.zeros(int(1.5 * SR))
    f = r.uniform(.86, 1.12)
    for at, k in ([(.006, 1.0)], [(.006, .8), (.62, 1.0)], [(.006, 1.0), (.44, .45), (.82, .7)])[int(n[-1])]:
        add(y, band(r.standard_normal(1500), 220 * f, 1900 * f, 1) * np.exp(-np.arange(1500) / 230), at, k)
        add(y, ring([[128 * f, 1, .09], [214 * f, .45, .06]], .14, .001), at, .9 * k)
        m = int(.22 * SR)      # (and the hands go on over it)
        add(y, band(r.standard_normal(m), 300, 1500, 1) * np.hanning(m), at + .10, .10 * k)
    save(n, y)


@makes('cue', 'chop.0', 'chop.1', 'chop.2')
def chop(n, r):
    """a knife on a board, six to ten strokes, no two on the same spot: hardly any note in it (twenty cooks with a note each make a hum)"""
    y = np.zeros(int(1.4 * SR))
    t = .02
    b = (235, 330, 445)[int(n[-1])]
    for i in range(6 + int(n[-1]) * 2):
        f = b * r.uniform(.82, 1.22)
        k = r.uniform(.45, 1.0)
        add(y, ring([[f, 1, .016], [f * 2.3, .8, .011], [f * 4.1, .5, .007]], .06, .0004), t, k)
        add(y, band(r.standard_normal(700), 900, 5200, 1) * np.exp(-np.arange(700) / 55), t, .55 * k)
        t += r.uniform(.095, .165) * (1.5 if r.random() < .12 else 1)
    save(n, y)


@makes('cue', 'clink.0', 'clink.1', 'clink.2')
def clink(n, r):
    """a cup on a dish"""
    f = {'0': 2870, '1': 3440, '2': 2330}[n[-1]]
    y = np.zeros(int(.9 * SR))
    for t, k in ((.01, 1.0), (.01 + r.uniform(.05, .12), .35)):
        add(y, ring([[f, 1, .30], [f * 1.51, .6, .22], [f * 2.33, .5, .14], [f * 3.4, .25, .08]], .5), t, k)
        add(y, band(r.standard_normal(160), 3000, 12000, 1) * np.exp(-np.arange(160) / 22), t, .3 * k)
    save(n, y)


@makes('cue', 'pour')
def pour(n, r):
    """tea into a cup, from high up; the fuller, the higher"""
    sec = 2.0
    y = np.zeros(int((sec + .3) * SR))
    for i in range(210):
        t = r.random() * sec
        add(y, bubble(r, (520 + 900 * (t / sec) ** 1.5) * r.uniform(.8, 1.9), r.random() ** 1.5, .1), t + .05)
    y[:int(.08 * SR)] *= np.linspace(0, 1, int(.08 * SR))
    save(n, y)


@makes('cue', 'pen.0', 'pen.1')
def pen(n, r):
    """a reed on paper: down is louder than up"""
    y = np.zeros(int(1.5 * SR))
    t = .03
    while t < 1.3:
        d = r.uniform(.05, .17)
        N = int(d * SR)
        add(y, band(r.standard_normal(N + 300), 2300, 8800, 1)[300:] * np.hanning(N) ** .6 * (.5 + .5 * slow(r, N, 90)), t, r.uniform(.3, 1.0))
        t += d + r.uniform(.02, .11)
    save(n, y)


@makes('cue', 'hammer.0', 'hammer.1')
def hammer(n, r):
    """a small hammer on something of brass"""
    y = np.zeros(int(.8 * SR))
    f = 1130 if n[-1] == '0' else 1390
    add(y, ring([[f, 1, .20], [f * 1.63, .8, .15], [f * 2.71, .6, .10], [f * 4.2, .35, .06]], .4), .01)
    add(y, band(r.standard_normal(300), 2000, 10000, 1) * np.exp(-np.arange(300) / 40), .008, .5)
    save(n, y)


@makes('cue', 'press')
def press(n, r):
    """the Mint: a screw comes down on a coin"""
    y = np.zeros(int(1.6 * SR))
    c = creak(r, .5, 70, 140, (520, 910, 1500))
    add(y, c / np.abs(c).max(), 0, .16)
    add(y, ring([[52, 1, .35], [91, .8, .25], [163, .5, .15], [402, .3, .1]], .7, .002), .52, 1.3)
    add(y, ring([[1870, 1, .34], [3130, .7, .25], [4960, .4, .16]], .6), .53, .28)
    save(n, y)


@makes('cue', 'sticks.0', 'sticks.1')
def sticks(n, r):
    """two swords of oak"""
    y = np.zeros(int(.6 * SR))
    f = 760 if n[-1] == '0' else 880
    for t, k in ((.01, 1.0), (.01 + r.uniform(.12, .2), .5)):
        add(y, ring([[f, 1, .06], [f * 1.87, .7, .04], [f * 3.1, .4, .025], [f * .5, .5, .06]], .14), t, k)
        add(y, band(r.standard_normal(300), 1500, 7000, 1) * np.exp(-np.arange(300) / 45), t, .5 * k)
    save(n, y)


# ------------------------------------------------------------------------------------------------ feet
def foot(r, kind):
    y = np.zeros(int(.45 * SR))
    roll = r.uniform(.085, .115)
    if kind == 'stone':
        for t, k, lo, hi, d in ((.004, 1.0, 260, 2600, 9), (.004 + roll, .55, 420, 3400, 7)):
            m = int(.10 * SR)
            add(y, band(r.standard_normal(m), lo, hi, 1) * np.exp(-T(.10)[:m] * 1000 / d), t, k)
        add(y, ring([[92 * r.uniform(.93, 1.07), 1, .07], [171, .5, .04]], .12, .002), .004, .85)
    elif kind == 'wood':
        for t, k in ((.004, 1.0), (.004 + roll, .5)):
            add(y, ring([[118 * r.uniform(.95, 1.05), 1, .13], [214, .8, .10], [347, .55, .07], [610, .3, .04]], .22, .0015), t, k)
            add(y, band(r.standard_normal(1200), 300, 2400, 1) * np.exp(-np.arange(1200) / 230), t, .35 * k)
    elif kind == 'soft':
        m = int(.2 * SR)
        add(y, band(r.standard_normal(m), 90, 620, 1) * np.exp(-T(.2)[:m] * 1000 / 26), .004, 1.0)
        add(y, band(r.standard_normal(m), 1200, 4500, 1) * np.hanning(m), .03, .10)
        add(y, ring([[78, 1, .08]], .12, .004), .004, .6)
    elif kind == 'gravel':
        for i in range(110):
            t = abs(r.normal(.03, .03)) if i < 60 else r.normal(.05 + roll, .035)
            d = int(r.uniform(.0015, .008) * SR)
            g = r.standard_normal(d + 40) * np.exp(-np.arange(d + 40) / (d * .35))
            add(y, band(np.concatenate([g, np.zeros(120)]), r.uniform(900, 2200), r.uniform(3500, 7500), 1), max(0, t), r.random() ** 1.5)
        add(y, ring([[84, 1, .06]], .1, .003), .01, .5)
    elif kind == 'grass':
        m = int(.24 * SR)
        add(y, band(r.standard_normal(m), 900, 5600, 1) * np.sin(np.linspace(0, np.pi, m)) ** 1.4 * slow(r, m, 60, .3, 1), .0, .5)
        add(y, band(r.standard_normal(m), 80, 420, 1) * np.exp(-T(.24)[:m] * 1000 / 24), .012, 1.0)
    elif kind == 'water':
        w = water(r, .42, 190, 380, 2600, 1.0, .7)[:int(.42 * SR)]
        add(y, w / np.std(w) * np.exp(-T(.42)[:len(w)] * 7) * np.clip(T(.42)[:len(w)] / .01, 0, 1), .0, .4)
        m = int(.2 * SR)
        add(y, band(r.standard_normal(m), 700, 5000, 1) * np.exp(-T(.2)[:m] * 1000 / 45), .0, .5)
    return y


for _k in ('stone', 'wood', 'soft', 'gravel', 'grass', 'water'):
    for _j in range(4):
        def _f(n, r, kind=_k):
            save(n, foot(r, kind), 2)
        MADE.append(('step', 'step.%s.%d' % (_k, _j), _f))


# ------------------------------------------------------------------------------------------------ birds
def whistle(r, pts, sec, over=(.22, .06), trill=0.0, deep=0.0, breathy=.0):
    """a bird's note: a pure one that goes where it is told [(share of its time, pitch, loudness)…]"""
    N = max(8, int(sec * SR))
    x = np.linspace(0, 1, N)
    P = np.array(pts, float)
    f = np.exp(np.interp(x, P[:, 0], np.log(P[:, 1])))
    k = max(3, int(.004 * SR))
    f = np.convolve(np.pad(f, k, 'edge'), np.ones(2 * k + 1) / (2 * k + 1), 'valid')
    a = np.interp(x, P[:, 0], P[:, 2])
    if trill > 0:
        f = f * (1 + deep * np.sin(TAU * trill * x * sec))
        a = a * (.72 + .28 * np.cos(TAU * trill * x * sec))
    ph = TAU * np.cumsum(f) / SR
    y = np.sin(ph) + over[0] * np.sin(2 * ph + .4) + over[1] * np.sin(3 * ph)
    if breathy:
        y += breathy * band(r.standard_normal(N), 1500, 8000, 1)
    m = min(N // 3, int(.006 * SR))
    e = np.ones(N)
    e[:m] = np.linspace(0, 1, m)
    e[-m:] = np.linspace(1, 0, m)
    return y * a * e


def sung(n, notes, end=.3):
    """[(when, what, how loud)…]"""
    sec = max(t + len(x) / SR for t, x, _ in notes) + end
    y = np.zeros(int(sec * SR))
    for t, x, k in notes:
        add(y, x, t, k)
    save(n, y, 2, 'bird')


@makes('birds', 'thrush.0', 'thrush.1', 'thrush.2')
def thrush(n, r):
    """says everything twice"""
    L = []
    t = .02
    for g in range(3):
        m = []
        for i in range(r.integers(2, 5)):
            a = r.uniform(2100, 3600)
            b = a * 2 ** r.uniform(-.35, .35)
            d = r.uniform(.07, .22)
            m.append((d, [(0, a, .3), (.3, (a * b) ** .5 * r.uniform(.95, 1.1), 1), (1, b, .5)], r.choice([0, 0, 26.0]), r.uniform(.0, .05)))
        for again in range(r.integers(2, 4)):
            for d, p, tr, dp in m:
                L.append((t, whistle(r, p, d, trill=tr, deep=dp), r.uniform(.8, 1)))
                t += d + r.uniform(.015, .05)
            t += r.uniform(.05, .10)
        t += r.uniform(.30, .60)
    sung(n, L)


@makes('birds', 'finch.0', 'finch.1')
def finch(n, r):
    """a run down the stairs, and a jump at the foot"""
    L = []
    t = .02
    f = r.uniform(4600, 5200)
    for i in range(r.integers(11, 16)):
        d = .055 + .0022 * i
        L.append((t, whistle(r, [(0, f * 1.18, .2), (.35, f, 1), (1, f * .80, .3)], d), .55 + .03 * i))
        t += d + .022
        f *= .955
    L.append((t + .02, whistle(r, [(0, 2600, .5), (.4, 4400, 1), (.7, 3900, .9), (1, 2500, .2)], .20), 1.0))
    sung(n, L)


@makes('birds', 'warbler.0', 'warbler.1')
def warbler(n, r):
    L = []
    t = .02
    for i in range(26):
        a = r.uniform(3000, 6200)
        d = r.uniform(.03, .085)
        L.append((t, whistle(r, [(0, a, .3), (.5, a * 2 ** r.uniform(-.5, .5), 1), (1, a * 2 ** r.uniform(-.5, .5), .3)], d), r.uniform(.4, 1)))
        t += d + r.uniform(.008, .035) + (r.uniform(.08, .2) if r.random() < .12 else 0)
    sung(n, L)


@makes('birds', 'dove.0', 'dove.1')
def dove(n, r):
    L = []
    t = .05
    for g in range(2 + int(n[-1])):
        for d, f0, f1, k in ((.24, 400, 430, .55), (.62, 505, 440, 1.0), (.30, 415, 400, .6), (.34, 420, 395, .5)):
            f0 *= r.uniform(.99, 1.01)
            L.append((t, whistle(r, [(0, f0 * .96, .1), (.2, f0, .9), (.6, f1, 1), (1, f1 * .97, .05)], d, (.16, .05), 0, 0, .012), k))
            t += d + .07
        t += .35
    sung(n, L)


@makes('birds', 'hoopoe')
def hoopoe(n, r):
    L = [(.03 + i * .235, whistle(r, [(0, 520, .1), (.25, 545, 1), (.7, 525, .9), (1, 505, .05)], .125, (.10, .03)), 1.0) for i in range(3)]
    sung(n, L)


@makes('birds', 'swallow.0', 'swallow.1', 'swallow.2')
def swallow(n, r):
    L = []
    t = .02
    for i in range(r.integers(5, 11)):
        a = r.uniform(4200, 6400)
        d = r.uniform(.025, .07)
        L.append((t, whistle(r, [(0, a * 1.25, .2), (.3, a, 1), (1, a * .72, .2)], d, (.30, .12)), r.uniform(.5, 1)))
        t += d + r.uniform(.03, .11)
    if r.random() < .5:
        L.append((t, whistle(r, [(0, 3600, .3), (.5, 4200, .8), (1, 3300, .1)], .26, (.35, .2), 62, .06), .5))
    sung(n, L)


@makes('birds', 'lark')
def lark(n, r):
    """high up, and it does not stop for breath"""
    L = []
    t = .05
    while t < 8.4:
        a = r.uniform(2700, 5400)
        d = r.uniform(.03, .09)
        k = r.integers(3, 9)
        b = a * 2 ** r.uniform(-.3, .3)
        for i in range(k):
            L.append((t, whistle(r, [(0, a, .3), (.5, b, 1), (1, a * .95, .3)], d), r.uniform(.6, .9) * min(1, t / 1.2) * min(1, (8.8 - t) / 1.2)))
            t += d + .022
        t += r.uniform(.0, .06)
    sung(n, L)


@makes('birds', 'bulbul.0', 'bulbul.1', 'bulbul.2')
def bulbul(n, r):
    """what sings in the Night Garden: it begins with one note, said again and again, a little louder each time; then everything at once"""
    L = []
    t = .05
    f = r.uniform(2050, 2500)
    for i in range(r.integers(6, 10)):
        d = .24 - .008 * i
        L.append((t, whistle(r, [(0, f * .97, .1), (.4, f, .8), (1, f * 1.01, 1.0)], d, (.10, .02)), .10 + .085 * i))
        t += d + .085
    t += .06
    for g in range(3):
        kind = r.integers(3)
        a = r.uniform(1700, 3300)
        if kind == 0:      # a rattle
            for i in range(r.integers(12, 22)):
                L.append((t, whistle(r, [(0, a * 1.3, .4), (.4, a, 1), (1, a * .7, .2)], .028, (.4, .2)), .75))
                t += .046
        elif kind == 1:      # pipes
            for i in range(r.integers(3, 6)):
                L.append((t, whistle(r, [(0, a * 1.4, .3), (.3, a, 1), (.8, a * .98, .9), (1, a * .9, .1)], .17), .95))
                t += .235
        else:      # bubbles
            for i in range(r.integers(6, 11)):
                L.append((t, whistle(r, [(0, a * .6, .2), (.6, a * 1.15, 1), (1, a * 1.5, .1)], .062), .85))
                t += .088
        t += r.uniform(.10, .28)
    sung(n, L, .4)


@makes('birds', 'owl')
def owl(n, r):
    L = [(.05, whistle(r, [(0, 330, .1), (.3, 352, 1), (1, 338, .1)], .42, (.14, .05), 0, 0, .01), .8), (1.15, whistle(r, [(0, 325, .1), (.2, 356, 1), (.6, 350, .9), (1, 318, .05)], .95, (.14, .05), 7.2, .012, .01), 1.0)]
    sung(n, L, .5)


@makes('birds', 'stork')
def stork(n, r):
    """it has no voice, and so it claps with its bill"""
    y = np.zeros(int(3.6 * SR))
    t = .03
    while t < 3.2:
        k = .4 + .6 * np.sin(np.pi * t / 3.3)
        f = 880 + 500 * np.sin(np.pi * t / 3.3)
        add(y, ring([[f, 1, .030], [f * 1.9, .7, .02], [f * 3.05, .45, .012]], .06), t, k * r.uniform(.8, 1.0))
        add(y, band(r.standard_normal(220), 1500, 7000, 1) * np.exp(-np.arange(220) / 30), t, .35 * k)
        t += 1.0 / (8.5 + 5.5 * np.sin(np.pi * t / 3.3))
    save(n, y, 2, 'bird')


@makes('birds', 'wings')
def wings(n, r):
    """pigeons, off all at once"""
    y = np.zeros(int(2.4 * SR))
    for b in range(9):
        t = r.uniform(0, .35)
        p = r.uniform(.085, .115)
        k = r.uniform(.4, 1.0)
        for i in range(16):
            m = int(.05 * SR)
            add(y, band(r.standard_normal(m), 240, 2600, 1) * np.hanning(m) ** 1.5, t, k * np.exp(-t * 1.3))
            t += p * r.uniform(.94, 1.06) * (1 + .012 * i)
    save(n, y, 2, 'bird')


@makes('birds', 'glass.0', 'glass.1')
def glass_bird(n, r):
    """the one from the Opal Valley: it has two throats and does not make up its mind"""
    L = []
    t = .05
    for i in range(4 + int(n[-1])):
        d = r.uniform(.32, .72)
        a = r.choice([1244.5, 1480, 1661, 1865]) * r.uniform(.99, 1.01)
        b = a * r.choice([1.2, 1.335, 1.5])
        L.append((t, whistle(r, [(0, a, .05), (.3, a * 1.01, .8), (.7, b, .8), (1, b * 1.02, .02)], d, (.04, .01)), .9))
        L.append((t + .02, whistle(r, [(0, b * 1.006, .05), (.4, b, .7), (1, a * 1.006, .02)], d, (.04, .01)), .7))
        t += d * r.uniform(.6, 1.1)
    sung(n, L, .5)


def main():
    a = sys.argv[1:]
    see = None
    if '--see' in a:
        i = a.index('--see')
        see = a[i + 1]
        del a[i:i + 2]
    f = os.path.join(K.OUT, 'sound.json')
    if os.path.exists(f):
        K.LIST.update(json.load(open(f, encoding='utf-8')))
    import snd_song
    todo = MADE + snd_song.made()
    if a:
        todo = [q for q in todo if q[0] in a or any(q[1] == x or q[1].startswith(x + '.') for x in a)]
    if see:
        import snd_see
        snd_see.sheet(see, [q[1] for q in todo])
        return
    for kind, n, g in todo:
        g(n, rng(n))
    have = {q[1] for q in MADE + snd_song.made()}
    for q in os.listdir(K.OUT):      # (what is no longer made is no longer there)
        if q.endswith('.ogg') and q[:-4] not in have:
            os.remove(os.path.join(K.OUT, q))
    out = {k: K.LIST[k] for k in sorted(K.LIST) if k in have}
    with open(f, 'w', encoding='utf-8', newline='\n') as h:
        h.write('{\n' + ',\n'.join('"%s": %s' % (k, json.dumps(v)) for k, v in out.items()) + '\n}\n')
    print(len(out), 'sounds,', round(sum(v['kB'] for v in out.values()) / 1024, 2), 'MB')


if __name__ == '__main__':
    main()
