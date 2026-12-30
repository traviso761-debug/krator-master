"""The wings of the butterflies in the grounds (cd_life.gd): six kinds, the right-hand pair of each, drawn after real ones: a morpho, a swallowtail, a fritillary, a white, a
heliconian and a birdwing. No eye-spots: nothing here has a face (PLAN.md section 2a).

A tile is 256 px: x from the body to the wing's tip, y from the front edge to the hind one. Three across, two down, in data/art/fly.png with the outline as alpha.
Run: cd tools && python make_wings.py   (numpy, scipy, pillow)
"""
import os
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data', 'art', 'fly.png')
T, K = 256, 4      # the tile, and how much finer it is drawn
N = T * K


def curve(pts, per=14):
    """a closed smooth line through the points"""
    p = np.array(pts, float)
    n = len(p)
    out = []
    for i in range(n):
        a, b, c, d = p[i - 1], p[i], p[(i + 1) % n], p[(i + 2) % n]
        for t in np.linspace(0, 1, per, endpoint=False):
            out.append(0.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.array(out)


def fill(pts):
    im = Image.new('L', (N, N), 0)
    ImageDraw.Draw(im).polygon([tuple(q) for q in curve(pts) * N], fill=255)
    return np.asarray(im) > 127


def strokes(lines, w):
    im = Image.new('L', (N, N), 0)
    d = ImageDraw.Draw(im)
    for ln in lines:
        d.line([tuple(q) for q in np.array(ln) * N], fill=255, width=max(1, int(w * N)), joint='curve')
    return ndimage.gaussian_filter(np.asarray(im).astype(float) / 255.0, K * 0.6)


def fan(root, ends, bend=0.05):
    """veins from the root to the outer edge, each a little bowed"""
    out = []
    for e in ends:
        r, e = np.array(root), np.array(e)
        s = np.array([-(e - r)[1], (e - r)[0]])
        out.append([r + (e - r) * t + s * bend * np.sin(np.pi * t) for t in np.linspace(0, 1, 14)])
    return out


X, Y = np.meshgrid((np.arange(N) + 0.5) / N, (np.arange(N) + 0.5) / N)
rng = np.random.default_rng(6)


def grain(a, b):
    g = ndimage.gaussian_filter(rng.standard_normal((N // 4, N // 4)), (a, b))
    return np.kron(g / g.std(), np.ones((4, 4)))


def mix(a, b, t):
    return a * (1 - t[..., None]) + b * t[..., None]


def rgb(*c):
    return np.array(c, float) * np.ones((N, N, 1))


def ramp(d, a, b):
    return np.clip((d - a) / (b - a), 0, 1)


def kind(j):
    slim = [0.0, 0.0, 0.0, 0.02, 0.05, 0.07][j]      # (the last two have long narrow fore wings)
    fore = [(0.0, 0.45), (0.28, 0.26 + slim), (0.62, 0.10 + slim), (0.90, 0.05), (0.975, 0.10), (0.93, 0.24), (0.84, 0.38 - slim), (0.72, 0.50 - slim), (0.36, 0.52), (0.0, 0.52)]
    hind = [(0.0, 0.46), (0.24, 0.43), (0.50, 0.46), (0.66, 0.56), (0.67, 0.70), (0.58, 0.83), (0.42, 0.93), (0.25, 0.94), (0.10, 0.86), (0.0, 0.66)]
    if j == 1:      # the swallow's tail
        hind = hind[:5] + [(0.60, 0.79), (0.545, 0.84), (0.535, 0.93), (0.525, 0.985), (0.485, 0.985), (0.475, 0.92), (0.44, 0.875)] + [(0.34, 0.90), (0.22, 0.86), (0.08, 0.78), (0.0, 0.62)]
    out, alpha = np.zeros((N, N, 3)), np.zeros((N, N))
    for which, line, root, ends in [
        ('hind', hind, (0.02, 0.52), [(0.60, 0.48), (0.68, 0.60), (0.64, 0.74), (0.52, 0.86), (0.38, 0.93), (0.22, 0.92), (0.08, 0.84)]),
        ('fore', fore, (0.0, 0.48), [(0.80, 0.055), (0.96, 0.09), (0.93, 0.20), (0.88, 0.31), (0.80, 0.42), (0.70, 0.49), (0.45, 0.52)])]:
        m = fill(line)
        d = ndimage.distance_transform_edt(m) / N      # how far in from the edge
        far = np.hypot(X - root[0], Y - root[1])
        outer = d + 0.16 * (1.0 - ramp(far, 0.30, 0.62))      # (the border is broad along the outside and gone toward the body)
        vein = strokes(fan(root, ends), 0.0065)
        thick = strokes(fan(root, ends), 0.016)
        silk = 1.0 + 0.05 * grain(1, 9) * 0.6 + 0.04 * grain(6, 6)
        if j == 0:
            c = mix(rgb(16, 74, 168), rgb(74, 158, 226), ramp(far, 0.12, 0.62))
            c = mix(c, rgb(30, 26, 30), 1.0 - ramp(outer, 0.055, 0.085 if which == 'hind' else 0.115))
            c = mix(c, rgb(24, 46, 92), vein * 0.75)
            c = mix(c, rgb(50, 38, 32), (1.0 - ramp(far, 0.02, 0.16)) * 0.85)
        elif j == 1:
            c = mix(rgb(232, 212, 134), rgb(244, 230, 170), ramp(far, 0.1, 0.6))
            if which == 'fore':
                for a in (0.24, 0.42, 0.58):
                    c = mix(c, rgb(24, 20, 20), (1 - ramp(abs(X - 0.35 * Y - a + 0.05), 0.022, 0.030)) * (1 - ramp(Y - (0.48 - 0.40 * a), 0.06, 0.09)))
            c = mix(c, rgb(24, 20, 20), 1.0 - ramp(outer, 0.075, 0.090))
            c = mix(c, rgb(226, 206, 130), (ramp(outer, 0.018, 0.026) * (1 - ramp(outer, 0.036, 0.044)) * (1 - ramp(thick, 0.10, 0.5))))
            if which == 'hind':
                c = mix(c, rgb(58, 98, 168), ramp(outer, 0.052, 0.058) * (1 - ramp(outer, 0.078, 0.086)) * (1 - ramp(thick, 0.1, 0.5)))
                c = mix(c, rgb(176, 54, 28), 1 - ramp(np.hypot(X - 0.30, Y - 0.83), 0.034, 0.042))
            c = mix(c, rgb(30, 24, 22), vein * 0.9)
        elif j == 2:
            c = mix(rgb(158, 70, 22), rgb(214, 112, 34), ramp(far, 0.08, 0.5))
            c = mix(c, rgb(30, 20, 16), 1.0 - ramp(outer, 0.022, 0.034))
            for i, e in enumerate(ends[:6]):      # rows of dark spots, one between every two veins
                for f, w in ((0.84, 0.017), (0.70, 0.024), (0.48, 0.018)):
                    a = np.array(root) + (np.array(e) * 0.5 + np.array(ends[i + 1]) * 0.5 - np.array(root)) * f
                    c = mix(c, rgb(34, 22, 18), 1 - ramp(np.hypot((X - a[0]) * 0.8, Y - a[1]), w * 0.7, w))
            c = mix(c, rgb(48, 26, 18), vein * 0.85)
        elif j == 3:
            c = mix(rgb(214, 210, 192), rgb(238, 235, 222), ramp(far, 0.05, 0.4))
            if which == 'fore':
                c = mix(c, rgb(52, 50, 54), ramp(X - 0.55 * Y, 0.77, 0.86))
                c = mix(c, rgb(62, 60, 62), 1 - ramp(np.hypot(X - 0.60, Y - 0.32), 0.030, 0.040))
            c = mix(c, rgb(150, 146, 132), vein * 0.55)
        elif j == 4:
            c = rgb(24, 18, 18)
            if which == 'fore':
                band = np.abs((X - 0.60) + 0.95 * (Y - 0.28)) + 0.012 * grain(5, 5)
                c = mix(c, rgb(176, 30, 28), (1 - ramp(band, 0.075, 0.095)) * ramp(d, 0.020, 0.034))
            else:
                band = np.abs(Y - 0.60 - 0.10 * X) + 0.006 * grain(4, 4)
                c = mix(c, rgb(222, 206, 146), (1 - ramp(band, 0.028, 0.040)) * ramp(d, 0.03, 0.05) * ramp(X, 0.04, 0.10))
            c = mix(c, rgb(14, 11, 12), vein * 0.9)
        else:
            c = rgb(20, 20, 20)
            streak = (1 - ramp(thick, 0.02, 0.35)) * ramp(d, 0.030, 0.050)
            green = mix(rgb(20, 96, 62), rgb(74, 158, 88), ramp(far, 0.15, 0.6))
            if which == 'fore':
                c = mix(c, green, streak * (1 - ramp(np.abs(Y - 0.10 - 0.58 * (1 - X)), 0.05, 0.07)))
            else:
                c = mix(c, mix(green, rgb(196, 164, 58), ramp(far, 0.30, 0.5)), streak)
        if which == 'fore':      # (the shade the fore wing throws on the hind one)
            s = ndimage.gaussian_filter(m.astype(float), K * 3.0)
            out *= (1 - 0.35 * s)[..., None]
        out = np.where(m[..., None], np.clip(c * silk[..., None], 0, 255), out)
        alpha = np.maximum(alpha, m.astype(float))
    # (the colour is carried on past the edge, so that no dark line comes in with the smaller pictures)
    near = ndimage.distance_transform_edt(alpha < 0.5, return_distances=False, return_indices=True)
    out = out[near[0], near[1]]
    a = np.dstack([out, alpha * 255.0]).reshape(T, K, T, K, 4).mean((1, 3))
    return a


sheet = np.zeros((2 * T, 3 * T, 4))
for j in range(6):
    sheet[(j // 3) * T:(j // 3 + 1) * T, (j % 3) * T:(j % 3 + 1) * T] = kind(j)
Image.fromarray(np.clip(sheet, 0, 255).astype(np.uint8), 'RGBA').save(OUT, optimize=True)
print(OUT, os.path.getsize(OUT) // 1024, 'KB')
