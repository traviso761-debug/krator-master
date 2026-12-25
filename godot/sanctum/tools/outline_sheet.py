#!/usr/bin/env python3
"""A contact sheet of the shapes tools/outline_boxes.gd has found (run it with --dump=<dir>): one small picture a thing, seen from where one
stands to use it. Gold: its own triangles. Blue boxes: parts, statues, furniture taken whole. Grey: what else is there.
    python3 godot/sanctum/tools/outline_sheet.py <dump dir> <out dir> [zone[,zone]]      -> <out dir>/<zone>.png"""
import glob, math, os, sys
import numpy as np
from PIL import Image, ImageDraw

W, H, COLS = 380, 285, 5
SUN = np.array([0.45, 0.80, 0.40]) / np.linalg.norm([0.45, 0.80, 0.40])


def picture(path):
    d = np.fromfile(path, dtype='<f4')
    p = d[:3].astype(float)
    r = d[3:].reshape(-1, 10).astype(float)
    tri = r[r[:, 0] < 1.5]
    box = r[r[:, 0] > 1.5]
    mine = tri[:, 0] > 0.5
    T = tri[:, 1:].reshape(-1, 3, 3)
    own = [T[mine].reshape(-1, 3)] + [b[1:7].reshape(2, 3) for b in box if b[0] > 2.5]
    own = np.concatenate([o for o in own if len(o)]) if any(len(o) for o in own) else p[None]
    lo, hi = own.min(0), own.max(0)
    c, size = (lo + hi) / 2, float(np.linalg.norm(hi - lo))
    eye = p + np.array([0, 0.75, 0])      # (a use stands at the height of a hand)
    away = eye - c
    away[1] = max(away[1], 0.35 * np.hypot(away[0], away[2]))
    if np.hypot(away[0], away[2]) < 0.05:
        away = np.array([0.5, max(away[1], 0.4), 0.7])
    n = np.linalg.norm(away)
    away = away / n
    eye = c + away * max(n, size * 1.15 + 0.35)
    f = c - eye
    f /= np.linalg.norm(f)
    s = np.cross(f, [0, 1, 0])
    s /= max(np.linalg.norm(s), 1e-6)
    u = np.cross(s, f)
    dist = np.linalg.norm(c - eye)
    k = 0.40 * H / max(math.tan(0.5 * size / dist), 0.12) / 1.0
    M = np.stack([s, u, f])

    def proj(q):
        v = (q - eye) @ M.T
        z = np.maximum(v[..., 2], 0.03)
        return np.stack([W / 2 + v[..., 0] / z * k * 0.9, H / 2 - v[..., 1] / z * k * 0.9], -1), v[..., 2]

    im = Image.new('RGB', (W, H), (18, 20, 24))
    dr = ImageDraw.Draw(im)
    if len(T):
        P, Z = proj(T)
        ok = (Z > 0.05).all(1)
        N = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
        L = np.linalg.norm(N, axis=1)
        N = -N / np.maximum(L, 1e-9)[:, None]
        see = ok & (np.einsum('ij,ij->i', N, eye - T[:, 0]) > 0) & (np.abs(P - [W / 2, H / 2]).max((1, 2)) < 6000)
        lit = 0.35 + 0.65 * np.clip(N @ SUN, 0, 1)
        idx = np.nonzero(see)[0]
        for i in idx[np.argsort(-Z[idx].mean(1))]:
            col = (255, 196, 70) if mine[i] else (108, 114, 124)
            dr.polygon([tuple(q) for q in P[i]], fill=tuple(int(v * lit[i]) for v in col))
    for b in box:
        a, e = b[1:4], b[4:7]
        q = np.array([[a[0] if i & 1 == 0 else e[0], a[1] if i & 2 == 0 else e[1], a[2] if i & 4 == 0 else e[2]] for i in range(8)])
        P, Z = proj(q)
        if (Z < 0.05).any():
            continue
        for i, j in ((0, 1), (2, 3), (4, 5), (6, 7), (0, 2), (1, 3), (4, 6), (5, 7), (0, 4), (1, 5), (2, 6), (3, 7)):
            dr.line([tuple(P[i]), tuple(P[j])], fill=(90, 180, 255) if b[0] > 2.5 else (60, 66, 76), width=2 if b[0] > 2.5 else 1)
    q, z = proj(p[None])
    if z[0] > 0.05:
        dr.ellipse([q[0][0] - 3, q[0][1] - 3, q[0][0] + 3, q[0][1] + 3], outline=(255, 90, 160))
    return im, '%.2f x %.2f x %.2f' % tuple(hi - lo)


def main():
    src, out = sys.argv[1:3]
    only = sys.argv[3].split(',') if len(sys.argv) > 3 else None
    os.makedirs(out, exist_ok=True)
    by = {}
    for f in sorted(glob.glob(os.path.join(src, '*.bin'))):
        by.setdefault(os.path.basename(f).split('__')[0], []).append(f)
    for zone, fs in by.items():
        if only and zone not in only:
            continue
        rows = (len(fs) + COLS - 1) // COLS
        sheet = Image.new('RGB', (W * COLS, (H + 16) * rows), (0, 0, 0))
        dr = ImageDraw.Draw(sheet)
        for i, f in enumerate(fs):
            im, size = picture(f)
            x, y = W * (i % COLS), (H + 16) * (i // COLS)
            sheet.paste(im, (x, y + 16))
            dr.text((x + 4, y + 2), '%s  %s' % (os.path.basename(f)[:-4].split('__')[1][:44], size), fill=(230, 230, 230))
        sheet.save(os.path.join(out, zone + '.png'))
        print(zone, len(fs))


main()
