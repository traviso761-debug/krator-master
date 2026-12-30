"""THE DECREE, AS IT IS PLAYED (make_sound.py). They have it by its sounds, and so they play it: a phrase for every one of its fifty-four lines, on a dulcimer. How a phrase goes is taken from
the line and not from anybody's head:
  - its beats are the line's own, the strong ones and the weak (METRE, written down syllable by syllable);
  - where two lines rhyme, two phrases close alike (RHYME);
  - the first part (the river and the garden, 1 to 11) is in a scale that stands between light and dark, with a third that is neither; the second (the chasm, 12 to 30) in one that has a step
    too large in it; the dome's own lines (31 to 36) in the first again; and what the poem only wishes for (the damsel, 37 to 54) in five tones, as they sing in the mountains;
  - five miles have five strokes, "Beware! Beware!" has the same three notes twice, and the last line comes to rest where the first began.
Two hammers, courses of four strings. It is slow music: one is meant to be able to talk over it."""
import numpy as np
from snd_kit import *

# S a strong syllable, w a weak one, L a strong one that is held (the line's last, mostly)
METRE = ['wSwSwSwL', 'wSwSwSwL', 'wLwSwSwL', 'wSwSwswL', 'SwwLwL', 'wSSSwSwL', 'wSwSwSwL', 'wSwSwSwSwL', 'wSwSwwSwSwL', 'wSwSwSwSwL', 'wSwSwSwSwL',
         'wLwSwSwSwSw', 'SwSSwSwSwSw', 'wSwLwSwSwSw', 'wSwSwSwSwSw', 'wSwSwSwSwSw', 'wSwSwSwSwSw', 'wSwSwSSSwSw', 'wSwSwSwSwL', 'wSwSSSwSwL', 'SSwSwSwSwL', 'wSwSwSwSwL',
         'wSwSwSwSwSw', 'wSwSwSwSwSw', 'SSwSwwSwSwSw', 'wSwSwSwSwL', 'wSwSwSwSwL', 'wSwSwSwSwSw', 'wSwSwSwSwL', 'wSwSwSwSwL',
         'wSwSwSwSw', 'SwSwSwL', 'SwSwSwSw', 'SwSwSwL', 'wSwSwSwSwL', 'wSwSwSwSwL',
         'wSwSwSwL', 'wwSwSwL', 'wSwSwSwL', 'wSwSwSwL', 'SwwSwSw', 'wSwSwSw', 'wSwSwL', 'wSwSwSwSw', 'SwSwSwL', 'SwSwSwL', 'wSwSwSwL', 'wSwSwSwL', 'wSwLwSwL', 'wSwSwSwL',
         'SwSwSwL', 'wSwSwSwL', 'wSwSwSwL', 'wSwSwswL']
#        Khan decree ran man sea ground round rills tree hills greenery
RHYME = list('abaabccdbdb') + ['e', 'f', 'e', 'e', 'f', 'g', 'g', 'h', 'h', 'i', 'i', 'j', 'j', 'k', 'a', 'a', 'k', 'l', 'l'] + ['m', 'n', 'm', 'n', 'o', 'o'] \
    + ['p', 'q', 'r', 'r', 'q', 's', 't', 's', 't', 'u', 'o', 'v', 'v', 'v', 'o', 'w', 'w', 'o']
SCALES = {'between': [0, 204, 355, 498, 702, 906, 1049], 'chasm': [0, 112, 386, 498, 702, 814, 1018], 'five': [0, 316, 498, 702, 1018]}
ROOT = 146.83


def scale_of(i):
    return 'between' if i < 11 or 30 <= i < 36 else ('chasm' if i < 30 else 'five')


def pitch(sc, d):
    s = SCALES[sc]
    return ROOT * 2 ** ((s[d % len(s)] + 1200 * (d // len(s))) / 1200)


def cadence(sc, rh):
    """how lines that rhyme close: the last two strong beats and what is between, as steps of the scale"""
    n = len(SCALES[sc])
    a = {'a': (n + 2, n + 1, n), 'b': (n + 4, n + 3, n + 1), 'c': (n + 1, n + 2, n + 3), 'd': (n + 5, n + 4, n + 2), 'e': (n + 3, n + 1, n + 2), 'f': (n + 1, n - 1, n), 'g': (n + 5, n + 6, n + 4),
         'h': (n + 4, n + 5, n + 7), 'i': (n + 7, n + 4, n + 5), 'j': (n + 2, n, n + 1), 'k': (n + 3, n + 1, n - 1), 'l': (n + 1, n, n - 3), 'm': (n + 2, n + 3, n + 1), 'n': (n, n + 1, n - 1), 'o': (n + 2, n + 1, n),
         'p': (n + 4, n + 2, n + 3), 'q': (n + 3, n + 2, n + 1), 'r': (n + 5, n + 4, n + 3), 's': (n + 3, n + 4, n + 2), 't': (n + 2, n - 1, n), 'u': (n + 5, n + 3, n + 4), 'v': (n + 4, n + 5, n + 3), 'w': (n + 1, n + 2, n - 1)}
    return a[rh]


def phrase(i, r, beat=.60, wrong=0.0):
    """[(when, step, how hard, how long it may ring)…] and how long the whole is"""
    sc = scale_of(i)
    n = len(SCALES[sc])
    m = METRE[i]
    out = []
    t = .10
    strong = [j for j, c in enumerate(m) if c in 'SL']
    close = cadence(sc, RHYME[i])
    at = close[0] + int(r.integers(-1, 3))
    path = {}
    for q, j in enumerate(strong):      # the strong beats walk to the cadence
        left = len(strong) - 1 - q
        if left == 0:
            path[j] = close[2]
        elif left == 1:
            path[j] = close[0]
        else:
            at += int(r.choice([-2, -1, -1, 1, 1, 2, 3 if q == 0 else 1]))
            at = min(max(at, n - 2), n + 7)
            path[j] = at
    if i == 48:      # Beware! Beware!
        a = n + 4
        for q, j in enumerate(strong):
            path[j] = (a, a + 1, a, a + 1)[q % 4]
    if i == 53:
        path[strong[-1]] = n
    slow_ = 1.0
    for j, c in enumerate(m):
        if j > len(m) - 4:
            slow_ *= 1.055      # (it is let down at the end)
        nxt = [k for k in strong if k > j]
        if c in 'SL':
            d = path[j]
            k = .92 if j == strong[0] or c == 'L' else .78
            if r.random() < .28 and j != strong[-1]:      # a little one before it, from above
                out.append((t - .062, d + 1, .30, .3))
            out.append((t, d, k, 1.0))
            if j in (strong[0], strong[len(strong) // 2]):      # and the low strings under it
                out.append((t + .004, 0 if d % n in (0, 2, 4) or sc != 'chasm' else n - 3, .52, 1.6))
            if c == 'L':      # what is held is held with both hammers, by turns: loud, soft, and swelling once
                p = t + beat * slow_ * .52
                z = 0
                e = r.uniform(1.35, 1.9) * beat
                while p < t + beat * slow_ * .52 + e:
                    s = (p - t - beat * slow_ * .52) / e
                    out.append((p, d if z % 2 == 0 else d - (2 if sc == 'five' else 2), .17 + .24 * max(0.0, np.sin(np.pi * s)) ** 1.5, .5))
                    p += .078 + .016 * s
                    z += 1
                t += beat * slow_ * .5 + e * .7
            t += beat * slow_ * (.56 if nxt else .5)
        else:
            near = path[nxt[0]] if nxt else close[2]
            d = near + int(r.choice([-1, 1, 1, 2]) if nxt else r.choice([1, -1]))
            if len(strong) > 1 and nxt and nxt[0] == strong[-1]:
                d = close[1]
            out.append((t, d, .46 if c == 'w' else .55, .7))
            if r.random() < .16:
                out.append((t + beat * slow_ * .21, d + 1, .30, .4))
            t += beat * slow_ * .44
    # (a hand is not a clock)
    out = [(max(.02, a + r.normal() * .006), b, c * r.uniform(.90, 1.08), e) for a, b, c, e in out]
    if wrong > 0:
        out = [(a, b + (int(r.choice([-1, 1])) if r.random() < wrong else 0), c, e) for a, b, c, e in out]
    return sc, out, t + 1.9


_cache = {}


def struck(f, k):
    """a course of strings, once for each pitch and three times as hard"""
    q = (round(f, 2), 0 if k < .35 else (1 if k < .65 else 2))
    if q not in _cache:
        from make_sound import string
        dull = (2600, 4000, 5600)[q[1]]
        _cache[q] = string(rng('course %.2f' % q[0]), f, 3.7 * (293.66 / f) ** .42, .115, dull, 4, .00007, (.35, .55, .75)[q[1]])
    return _cache[q]


def board(y, sc):
    """all the strings that nobody has struck sound a little too"""
    n = int(2.6 * SR)
    t = np.arange(n) / SR
    h = np.zeros(n)
    r = rng('board ' + sc)
    for d in range(3 * len(SCALES[sc])):
        f = pitch(sc, d) * 2 ** (r.normal() * 1.5 / 1200)
        for q, a in ((1, 1), (2, .5), (3, .25)):
            h += a * r.uniform(.5, 1) * np.sin(TAU * f * q * t + r.random() * 6) * np.exp(-6.9 * t / (2.4 / (1 + f * q / 1800)))
    h /= np.sqrt(np.sum(h * h))
    from scipy import signal
    w = signal.fftconvolve(y, h)[:len(y)]
    return y + w * (np.std(y) / (np.std(w) + 1e-9)) * .16


def play(name, i, beat=.60, wrong=0.0):
    r = rng(name)
    sc, L, sec = phrase(i, r, beat, wrong)
    y = np.zeros(int((sec + .6) * SR))
    for t, d, k, e in L:
        x = struck(pitch(sc, d), k)
        n = min(len(x), int(4.0 * SR))
        x = x[:n]
        if e < 1:      # (the next stroke on the same strings stops them)
            m = int((.35 + e * 1.3) * SR)
            if m < n:
                x = x[:m] * np.concatenate([np.ones(m - m // 3), np.linspace(1, 0, m // 3) ** 1.5])
        add(y, x, t, k)
    y = board(y, sc)
    m = int(.7 * SR)
    y[-m:] *= np.linspace(1, 0, m) ** 1.4
    save(name, y, 3, 'song')


def made():
    out = []
    for i in range(54):
        out.append(('song', 'song.%02d' % (i + 1), lambda n, r, i=i: play(n, i)))
    # somebody in the music school has line thirty-seven to learn, and does not have it yet
    for j in range(4):
        out.append(('song', 'school.%d' % j, lambda n, r, j=j: play(n, 36, (.86, .80, .74, .70)[j], (.22, .16, .10, .05)[j])))
    return out
