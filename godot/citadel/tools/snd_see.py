"""What a sound looks like (make_sound.py --see): I that make them cannot hear them. Time to the right, a second a line; pitch upward, 50 Hz to 16 kHz, a line at every tenfold; how loud: how light."""
import os, subprocess
import numpy as np
from scipy import signal
from PIL import Image, ImageDraw
from snd_kit import *


def read(name):
    f = os.path.join(OUT, name + '.ogg')
    b = subprocess.run(['ffmpeg', '-v', 'error', '-i', f, '-f', 'f32le', '-ac', '1', '-ar', str(SR), '-'], check=True, capture_output=True).stdout
    return np.frombuffer(b, '<f4')


def one(name, w, h):
    x = read(name)
    n = 2048
    hop = max(32, len(x) // w)
    f, t, z = signal.stft(np.pad(x, (0, n)), SR, nperseg=n, noverlap=max(0, n - hop) if hop < n else 0, boundary='zeros')
    p = 20 * np.log10(np.abs(z) + 1e-7)
    ys = np.exp(np.linspace(np.log(16000), np.log(50), h))
    i = np.clip(np.searchsorted(f, ys), 0, len(f) - 1)
    xs = np.clip((np.arange(w) * p.shape[1] / w * (len(x) / (len(x) + n))).astype(int), 0, p.shape[1] - 1)
    g = p[i][:, xs]
    top = np.percentile(p, 99.9) + 3
    g = np.clip((g - (top - 66)) / 66, 0, 1)
    im = np.stack([np.clip(g * 1.7, 0, 1), np.clip(g * 1.7 - .55, 0, 1), np.clip(.25 * g + np.clip(g * 3 - 2, 0, 1), 0, 1)], -1)
    im = Image.fromarray((im * 255).astype('uint8'))
    d = ImageDraw.Draw(im)
    sec = len(x) / SR
    for s in range(1, int(sec) + 1):
        d.line([(w * s / sec, h - 5), (w * s / sec, h)], fill=(120, 160, 220))
    for q in (100, 1000, 10000):
        y = np.log(16000 / q) / np.log(320) * h
        d.line([(0, y), (5, y)], fill=(120, 220, 160))
    # the wave itself, along the foot
    k = max(1, len(x) // w)
    e = np.abs(x[:k * w]).reshape(-1, k).max(1) if len(x) >= w else np.abs(x)
    for a, v in enumerate(e[:w]):
        d.line([(a, h - 1), (a, h - 1 - v * 26)], fill=(90, 130, 90))
    d.text((4, 2), '%s  %.1f s' % (name, sec), fill=(255, 255, 200))
    return im


def sheet(out, names, cols=4, w=390, h=200):
    rows = (len(names) + cols - 1) // cols
    im = Image.new('RGB', (cols * (w + 6), rows * (h + 6)), (30, 30, 34))
    for j, n in enumerate(names):
        im.paste(one(n, w, h), ((j % cols) * (w + 6), (j // cols) * (h + 6)))
    im.save(out)
    print(out, im.size)
