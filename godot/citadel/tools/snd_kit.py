"""What all the sounds of the citadel are made with (make_sound.py): noise, filters that move, things that ring, bubbles. No recording is used anywhere: a sound here is what a struck
string, a bubble or a boot is said to do in the books, worked out. Everything is a numpy array of floats at SR; a stereo one has two rows."""
import json, os, subprocess, tempfile, wave
import numpy as np
from scipy import signal

SR = 44100
TAU = 2 * np.pi
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', 'data', 'sound')
LIST = {}


def rng(name):
    """each sound has its own lot, drawn from its name: one can make a single one again and get the same"""
    h = 2166136261
    for c in name.encode('utf-8'):
        h = ((h ^ c) * 16777619) & 0xffffffff
    return np.random.default_rng(h)


def T(sec):
    return np.arange(int(sec * SR)) / SR


def band(x, lo, hi, order=2):
    """noise between two pitches (0 or None: open on that side)"""
    ny = SR * .5
    if lo and hi:
        s = signal.butter(order, [lo / ny, min(.99, hi / ny)], 'band', output='sos')
    elif hi:
        s = signal.butter(order, min(.99, hi / ny), 'low', output='sos')
    else:
        s = signal.butter(order, lo / ny, 'high', output='sos')
    return signal.sosfilt(s, x)


def slow(r, n, hz, lo=0.0, hi=1.0, shape=1.0):
    """a line that wanders between two values, about `hz` times a second, and is smooth"""
    m = max(4, int(n / SR * hz) + 5)
    p = r.random(m) ** shape
    x = np.linspace(1, m - 3, n)
    i = np.floor(x).astype(int)
    f = x - i
    a, b, c, d = p[i - 1], p[i], p[i + 1], p[np.minimum(i + 2, m - 1)]
    y = b + .5 * f * (c - a + f * (2 * a - 5 * b + 4 * c - d + f * (3 * (b - c) + d - a)))
    return lo + (hi - lo) * np.clip(y, 0, 1)


def pink(r, n):
    """noise that has as much in every octave"""
    f = np.fft.rfftfreq(n, 1 / SR)
    s = (r.standard_normal(len(f)) + 1j * r.standard_normal(len(f))) / np.sqrt(np.maximum(f, 20.0))
    s[f < 18] = 0
    y = np.fft.irfft(s, n)
    return y / (np.std(y) + 1e-9)


def moving(x, line, q=1.2, steps=10):
    """noise through a band whose middle goes up and down: `line` in Hz. (a row of fixed bands, faded one into the next)"""
    lo, hi = np.log(line.min() * .97), np.log(line.max() * 1.03)
    c = np.exp(np.linspace(lo, hi, steps))
    y = np.zeros_like(x)
    w = np.log(line)
    d = (hi - lo) / (steps - 1)
    for k, f in enumerate(c):
        g = np.clip(1 - np.abs(w - np.log(f)) / d, 0, 1)
        if g.max() > 0:
            y += band(x, f / (1 + .5 / q), min(f * (1 + .5 / q), SR * .47)) * np.sin(g * np.pi / 2)
    return y


def ring(modes, sec, soft=0.0):
    """a thing that is struck: [[pitch, how loud, how long until it is a thousandth], …]"""
    t = T(sec)
    y = np.zeros(len(t))
    for i, (f, a, d) in enumerate(modes):
        if f < SR * .47:
            y += a * np.exp(-6.9078 * t / d) * np.sin(TAU * f * t + i * 1.7)
    if soft > 0:
        n = int(soft * SR)
        y[:n] *= np.linspace(0, 1, n) ** .7
    return y


def add(y, x, at, k=1.0):
    """lays x into y at a moment, in seconds"""
    i = int(at * SR)
    if i < 0:
        x = x[-i:]
        i = 0
    n = min(len(x), len(y) - i)
    if n > 0:
        y[i:i + n] += x[:n] * k
    return y


def bubble(r, f, a, rise=.0):
    """one bubble in water (Minnaert): it sings at three over its radius, and dies the sooner the smaller it is"""
    rad = 3.0 / f
    d = .13 / rad + .0072 * rad ** -1.5
    n = min(int(6.0 / d * SR) + 8, SR // 2)
    t = np.arange(n) / SR
    y = a * np.exp(-d * t) * np.sin(TAU * f * (t + .5 * rise * d * t * t))
    m = min(n, 24)
    y[:m] *= np.linspace(0, 1, m)
    return y


def water(r, sec, rate, lo, hi, tilt=1.0, loud=.8, rise=.12):
    """so many bubbles a second, from pitch to pitch; tilt: how many more small ones than large; loud: how unequal they are"""
    y = np.zeros(int(sec * SR) + SR)
    n = r.poisson(rate * sec)
    u = r.random(n)
    f = lo * (hi / lo) ** (u ** (1 / tilt))
    a = r.pareto(2.2, n) ** loud * (lo / f) ** .35
    a = np.minimum(a, 6.0)
    for i in range(n):
        add(y, bubble(r, f[i], a[i], rise * r.random() if r.random() < .5 else 0.0), r.random() * sec)
    y[:SR] += y[-SR:]
    return y[:-SR]


def tail(x, sec, dull=3500.0, wet=.5, pre=.012, seed='tail'):
    """a room round a sound, for what is to be heard from afar whatever room one is in"""
    r = rng(seed)
    n = int(sec * 1.2 * SR)
    t = np.arange(n) / SR
    h = np.zeros(n)
    for f0, f1, k in ((60, 400, 1.0), (400, 1600, .9), (1600, 6000, .55)):
        d = sec / (1 + (f0 / dull) ** 1.2)
        h += band(r.standard_normal(n), f0, f1) * np.exp(-6.9 * t / d) * k
    h /= np.sqrt(np.sum(h * h))
    y = signal.fftconvolve(np.concatenate([x, np.zeros(n)]), np.concatenate([np.zeros(int(pre * SR)), h]))[:len(x) + n]
    z = np.concatenate([x, np.zeros(n)])
    return z * (1 - wet) + y * wet


def loop(x, sec=1.0):
    """its end runs into its beginning"""
    n = int(sec * SR)
    t = np.linspace(0, 1, n)
    y = x[..., :-n].copy()
    y[..., :n] = y[..., :n] * np.sin(t * np.pi / 2) + x[..., -n:] * np.cos(t * np.pi / 2)
    return y


def wide(a, b, k=.35):
    """two that were made alike but apart, as a left and a right ear have them"""
    n = min(len(a), len(b))
    return np.stack([a[:n] + b[:n] * k, b[:n] + a[:n] * k])


def loud(x):
    """how loud a thing is, in dB, weighed roughly as an ear does (nothing below 80, more between 1 and 5 kHz)"""
    y = x if x.ndim == 1 else x.mean(0)
    y = band(y, 90, None, 1)
    y = y + .6 * band(y, 1500, 6000, 1)
    # what counts is the loud tenths of a second
    m = max(1, int(.1 * SR))
    k = len(y) // m
    e = np.mean(y[:max(1, k) * m].reshape(max(1, k), -1) ** 2, 1) if k else np.array([np.mean(y ** 2)])
    e = np.sort(e)[int(len(e) * .5):]
    return 10 * np.log10(e.mean() + 1e-12)


def save(name, x, q=3, what='cue'):
    """as loud as it will go: how loud it is heard is said where it is played (cd_audio.gd), in decibels one metre off"""
    x = np.asarray(x, float)
    x = x - x.mean(-1, keepdims=True)
    x = x * (.84 / (np.abs(x).max() + 1e-9))
    a = x if x.ndim == 2 else x[None, :]
    os.makedirs(OUT, exist_ok=True)
    tmp = tempfile.NamedTemporaryFile(suffix='.wav', delete=False).name
    with wave.open(tmp, 'wb') as w:
        w.setnchannels(a.shape[0])
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((a.T * 32767).astype('<i2').tobytes())
    f = os.path.join(OUT, name + '.ogg')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', tmp, '-c:a', 'libvorbis', '-q:a', str(q), '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', f], check=True)
    os.unlink(tmp)
    LIST[name] = {'what': what, 'sec': round(a.shape[1] / SR, 2), 'dB': round(float(loud(x)), 1), 'kB': round(os.path.getsize(f) / 1024, 1)}
    print('%-16s %6.2f s  %6.1f dB  %5.0f kB' % (name, LIST[name]['sec'], LIST[name]['dB'], LIST[name]['kB']), flush=True)
