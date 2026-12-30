#!/usr/bin/env python3
"""WHOSE PICTURE IN THE FLOOR IS THIS: a level polished floor (or still water) shows every lamp once more, and a burnt white point on it is a lamp's highlight. This says which lamp's.

    python3 godot/sanctum/tools/mirrored.py <dump_tris dir> <views.json> "<view name or its beginning> x y [floor's height]" ... [--size=800x450] [--most=4]

x y: the point in the picture. The height is the floor's in the world, 0 if it is not said. Reads what tools/dump_tris.gd wrote (`lamps.json`, `frames.json`); no lane, at once. For each point the lamps
whose mirror image lies nearest to it, by pixels, with their place, their strength and their `spec`: lower that one's `spec` (0.0 before a floor that shines), not the floor's gloss.
What it does not ask: whether something stands between, and which zones the lamp lights."""
import json
import math
import os
import sys
import numpy as np


def place(frame, p):
    """a lamp's place in the world: three rows of the zone's turning and its origin, or origin and two directions, whichever way the dump wrote it"""
    f = np.array(frame, float).ravel()
    if len(f) == 12:
        return p @ f[:9].reshape(3, 3) + f[9:]
    if len(f) == 7:
        o, bx, bz = f[:3], f[3:5], f[5:7]
        return np.array([o[0] + p[0] * bx[0] + p[2] * bz[0], o[1] + p[1], o[2] + p[0] * bx[1] + p[2] * bz[1]])
    return p


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict(a[2:].split('=', 1) for a in sys.argv[1:] if a.startswith('--') and '=' in a)
    if len(args) < 3:
        sys.exit(__doc__)
    w, h = (int(v) for v in opt.get('size', '800x450').split('x'))
    most = int(opt.get('most', 4))
    views = json.load(open(args[1], encoding='utf-8'))
    views = views if isinstance(views, list) else views.get('views', views)
    lit = json.load(open(os.path.join(args[0], 'lamps.json'), encoding='utf-8'))
    frames = json.load(open(os.path.join(args[0], 'frames.json'), encoding='utf-8'))
    frames = frames.get('frames', frames)
    lamps = []
    for zone, q in lit.items():
        for l in q['lamps']:
            lamps.append((zone, l, place(frames[zone], np.array(l['xf'][9:12], float))))
    for a in args[2:]:
        name, x, y, *more = a.split()
        level = float(more[0]) if more else 0.0
        v = next((q for q in views if q['name'].startswith(name)), None)
        if v is None:
            print('== %s: no such view' % name)
            continue
        eye, at = np.array(v['eye'], float), np.array(v['at'], float)
        f = (at - eye) / np.linalg.norm(at - eye)
        r = np.cross(f, [0, 1, 0])
        r /= np.linalg.norm(r)
        u = np.cross(r, f)
        k = 0.5 * h / math.tan(math.radians(float(v.get('fov', 72))) / 2)
        out = []
        for zone, l, p in lamps:
            q = np.array([p[0], 2 * level - p[1], p[2]]) - eye
            deep = q @ f
            if deep <= 0.1 or p[1] < level:
                continue
            sx, sy = 0.5 * w + k * (q @ r) / deep, 0.5 * h - k * (q @ u) / deep
            out.append((math.hypot(sx - float(x), sy - float(y)), sx, sy, zone, l, p))
        out.sort(key=lambda q: q[0])
        print('== %s at %s,%s (floor at %.2f)' % (v['name'], x, y, level))
        for off, sx, sy, zone, l, p in out[:most]:
            print('  %4.0f px off (%4.0f,%4.0f)  %-9s %-5s %-24s at (%.2f, %.2f, %.2f)  energy %.2f, spec %s' % (off, sx, sy, zone, l['kind'], str(l.get('name', '?'))[:24], p[0], p[1], p[2], l.get('e', 0), l.get('spec', '?')))


if __name__ == '__main__':
    main()
