#!/usr/bin/env python3
"""Read the scale model at a map px, before a pin is written there (the map keeper; the README's owed `probe.py`).

For each point: the ground (m), the relief within 5 px (10 km), whether the cell is water and the nearest water cell, the
Koppen class, the rain, the regions holding it, and the nearest pins.

    python tools/scale-model/probe.py "Name=1035,390" "Other=1113,1164" ...
"""
import json
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import smodel.page as P     # noqa: E402

KM_PER_PX = 2.0


class Probe:
    def __init__(self, D=None):
        from matplotlib.path import Path
        D = D or P.load()
        self.D = D
        self.E = np.asarray(P.heights(D)[0], float)
        self.whas, self.wlev = P.water_levels(D)
        self.wet = np.argwhere(self.whas)
        self.pins = P.settlements()
        self.regs = [(r, Path(r['points'])) for r in P.regions() if len(r.get('points') or []) > 2]
        self.c = P.raster(D, 'c')
        self.p = P.raster(D, 'p')

    def at(self, px, py, k=3):
        x, y = int(round(px)), int(round(py))
        E, r = self.E, 5
        win = E[max(0, y - r):y + r + 1, max(0, x - r):x + r + 1]
        d = np.hypot(self.wet[:, 0] - py, self.wet[:, 1] - px)
        i = int(d.argmin())
        near = sorted((math.hypot(s['px'] - px, s['py'] - py), s['name'], s['type'], s['px'], s['py']) for s in self.pins)[:k]
        return {'px': [px, py], 'ground_m': round(float(E[y, x])), 'lo_m': round(float(win.min())), 'hi_m': round(float(win.max())),
                'water': bool(self.whas[y, x]), 'water_km': round(float(d[i]) * KM_PER_PX, 1),
                'water_m': round(float(self.wlev[self.wet[i][0], self.wet[i][1]])),
                'c': self.c[int(y * self.c.shape[0] / self.D['fullH']), int(x * self.c.shape[1] / self.D['fullW'])].tolist(),
                'regions': ['%s [%s]' % (g.get('name'), g.get('type') or g.get('layer')) for g, path in self.regs if path.contains_point((px, py))],
                'near': [{'km': round(a * KM_PER_PX, 1), 'name': n, 'type': t, 'px': [u, v]} for a, n, t, u, v in near]}


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    pr = Probe()
    for a in sys.argv[1:]:
        name, xy = a.rsplit('=', 1)
        px, py = (float(v) for v in xy.split(','))
        print('%-28s %s' % (name, json.dumps(pr.at(px, py), ensure_ascii=False)))


if __name__ == '__main__':
    main()
