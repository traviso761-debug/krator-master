"""The house's grade (../sn_grade.gd) on pictures already taken, beside them: to choose its numbers without a render.
python3 godot/sanctum/tools/grade_preview.py out.png a.png b.png ...   (needs numpy and Pillow)"""
import sys

import numpy as np
from PIL import Image

T0, T1, DARK, LIGHT, COOL = 0.37, 0.56, 0.80, 0.97, 0.006      # keep them the same as sn_grade.gd's


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def grade(c):
    r, g, b = (c[..., i].copy() for i in range(3))
    l0 = 0.2126 * r + 0.7152 * g + 0.0722 * b
    red, lo = (r > g) & (r > b), np.minimum(g, b)
    d = np.maximum(r - lo, 1e-6)
    t = (g - b) / d
    ga = b + d * np.where(t < T1, T0 + (T1 - T0) * np.clip(t, 0, T1) / T1, t)
    w = 1 - ss(0, 0.6, (b - g) / d)
    gb, bb = g + d * T0 * w, b + (lo - b) * w
    g2, b2 = np.where(red, np.where(g >= b, ga, gb), g), np.where(red & (g < b), bb, b)
    l1 = 0.2126 * r + 0.7152 * g2 + 0.0722 * b2
    k = np.where(red, np.power(np.clip(l0 / np.maximum(l1, 1e-5), 0, 1), 0.6), 1.0)
    r, g, b = r * k, g2 * k, b2 * k
    v = np.maximum(np.maximum(r, g), b)
    s = (v - np.minimum(np.minimum(r, g), b)) / np.maximum(v, 1e-5)
    cap = DARK + (LIGHT - DARK) * ss(0.10, 0.65, v)
    q = np.where(s > cap * 0.8, cap * 0.8 + cap * 0.2 * (1 - np.exp(-(s - cap * 0.8) / (cap * 0.2))), s) / np.maximum(s, 1e-5)
    r, g, b = (v - (v - x) * q for x in (r, g, b))
    sh = np.power(1 - v, 4) * COOL
    return np.clip(np.stack([r, g + sh * 0.35, b + sh], -1), 0, 1)


if __name__ == '__main__':
    rows = []
    for f in sys.argv[2:]:
        a = np.asarray(Image.open(f).convert('RGB').resize((800, 450), Image.LANCZOS)) / 255.0
        rows.append(np.concatenate([a, grade(a)], 1))
    Image.fromarray((np.concatenate(rows, 0) * 255 + 0.5).astype('uint8')).save(sys.argv[1])
    print('%s: %d pictures, as they were (left) and graded (right)' % (sys.argv[1], len(rows)))
