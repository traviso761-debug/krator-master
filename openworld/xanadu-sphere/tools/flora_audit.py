#!/usr/bin/env python3
"""The Xanadu sphere's biome audit, the map half (the owner, 2026-12-08: "audit biome to make sure all species and features actually
show up in the open world. Make note of bare regions where unexpected (is, not arid, not covered by another undeployed biome)").

    & <godot> --headless --path godot --script res://tests/xanadu_flora_audit.gd '--' --drawn --no-grass --no-life --out=<grid.json>
    python openworld/xanadu-sphere/tools/flora_audit.py <grid.json> <out.png> [<report.md>]

godot/tests/xanadu_flora_audit.gd samples the drawn region with xa_flora's own species choice and writes a grid: per cell the
trees' and the floor's picks out of its draws and what the scene knows there (water, slope, rain, temperature, dry, alpine, snow,
a town). Here each cell's drawn point is carried back to the scale model (world_map's inverse: the adopted k30 world with
Abora's lens) and looked up in the model's biome polygons (openworld/ehighlands/source/regions.json, 5.1 px), and every cell is
classed:
  planted     trees or floor plants picked
  water       a lake
  cliff       slope over 0.75 (the trees' limit) and no floor plant
  snow        over the permanent snow line
  town        a town's footprint or ring (its own plants are the town's)
  arid        dry (arid or dry over 0.35, or rain under 300 mm)
  other-biome inside another biome's polygon and not Xanadu's: that biome's ground, not deployed here
  BARE        none of these: bare where it should not be
The map: planted green by density, water blue, cliff grey, snow white, town tan, arid ochre, other-biome violet, BARE red. The
report lists the bare patches (4-connected, largest first) with their scene and model points, height, rain and temperature."""
import json
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, HERE)
_argv = sys.argv
sys.argv = [_argv[0]]
import bake_corridor as BC              # noqa: E402  (bake_xanadu_ground reads --box= at import)
sys.argv = _argv

REGIONS = os.path.join(ROOT, 'openworld', 'ehighlands', 'source', 'regions.json')
PX0 = (960.0, 1540.0)                   # the sphere frame's origin, scale-model 5.1 px
M_PER_PX = 2000.0
CLASSES = ['planted', 'water', 'cliff', 'snow', 'town', 'arid', 'other-biome', 'BARE']
COLOURS = {'water': (60, 110, 200), 'cliff': (130, 130, 130), 'snow': (245, 245, 250), 'town': (205, 180, 130),
           'arid': (215, 170, 80), 'other-biome': (150, 100, 200), 'BARE': (230, 30, 30)}


def biome_masks():
    R = json.load(open(REGIONS, encoding='utf-8'))
    out = []
    for r in R:
        if r.get('kind') != 'biome':
            continue
        P = r['points']
        P = json.loads(P) if isinstance(P, str) else P
        out.append((r['name'], np.asarray(P, float)))
    return out


def inside(P, x, y):
    """points in a polygon (even-odd), vectorised"""
    res = np.zeros(x.shape, bool)
    n = len(P)
    for a in range(n):
        x1, y1 = P[a]
        x2, y2 = P[(a + 1) % n]
        c = ((y1 > y) != (y2 > y)) & (x < (x2 - x1) * (y - y1) / ((y2 - y1) + 1e-12) + x1)
        res ^= c
    return res


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    G = json.load(open(sys.argv[1], encoding='utf-8'))
    cols = G['cols']
    A = np.asarray(G['cells'], float)
    c = {k: A[:, i] for i, k in enumerate(cols)}
    step = float(G['step'])
    box = G['box']
    off = G['off']
    nx = int((box[2] - box[0]) / step)
    nz = int((box[3] - box[1]) / step)
    # the drawn point back to the model: sphere frame = scene + off; the world's inverse to real metres; px
    W = BC.world(30)
    rx, rz = W.inverse(c['x'] + off[0], c['z'] + off[1])
    px = PX0[0] + np.asarray(rx) / M_PER_PX
    pz = PX0[1] + np.asarray(rz) / M_PER_PX
    names = np.full(px.shape, '', dtype=object)
    xan = np.zeros(px.shape, bool)
    for nm, P in biome_masks():
        m = inside(P, px, pz)
        if nm == 'xanadu':
            xan |= m
        else:
            names = np.where(m & (names == ''), nm, names)
    draws = float(G['draws'])
    dens = (c['trees'] + c['floor']) / (2.0 * draws)
    cls = np.full(px.shape, 'BARE', dtype=object)
    planted = dens > 0.0
    arid = (c['arid'] > 0.35) | (c['dry'] > 0.35) | ((c['rain'] >= 0) & (c['rain'] < 300))
    other = (names != '') & ~xan
    for name, m in [('arid', arid), ('other-biome', other), ('town', c['town'] > 0), ('snow', c['snow'] > 0),
                    ('cliff', c['sl'] > 0.75), ('water', c['lake'] > 0), ('planted', planted)]:
        cls = np.where(m, name, cls)
    # the map
    img = Image.new('RGB', (nx, nz))
    pix = img.load()
    k = 0
    for j in range(nz):
        for i in range(nx):
            cl = cls[k]
            if cl == 'planted':
                g = int(90 + 165 * min(1.0, dens[k] * 2.0))
                pix[i, j] = (30, g, 40)
            else:
                pix[i, j] = COLOURS[cl]
            k += 1
    img = img.resize((nx * 4, nz * 4), Image.NEAREST)
    d = ImageDraw.Draw(img)
    d.text((6, 6), 'scene x %d..%d, z %d..%d, %d m cells; red = BARE' % (box[0], box[2], box[1], box[3], step), fill=(255, 255, 255))
    img.save(sys.argv[2])
    # the bare patches
    bare = (cls == 'BARE').reshape(nz, nx)
    lab, nl = ndimage.label(bare)
    patches = []
    for q in range(1, nl + 1):
        mm = (lab == q).ravel()
        n = int(mm.sum())
        patches.append((n, float(c['x'][mm].mean()), float(c['z'][mm].mean()), float(px[mm].mean()), float(pz[mm].mean()),
                        float(np.median(c['y'][mm])), float(np.median(c['rain'][mm])), float(np.median(c['temp'][mm])),
                        float(np.median(c['sl'][mm])), float(np.median(c['wet'][mm]))))
    patches.sort(reverse=True)
    tally = {k2: int((cls == k2).sum()) for k2 in CLASSES}
    lines = ['# The Xanadu sphere: bare ground audit', '',
             'Grid %d x %d at %d m over the drawn tiles (scene x %d..%d, z %d..%d); %d draws a cell for trees and for floor plants.'
             % (nx, nz, step, box[0], box[2], box[1], box[3], draws), '',
             '| class | cells | share |', '|---|---|---|']
    for k2 in CLASSES:
        lines.append('| %s | %d | %.1f%% |' % (k2, tally[k2], 100.0 * tally[k2] / len(cls)))
    lines += ['', 'Other biomes the bare ground falls in (undeployed here): ' + ', '.join(
        '%s %d' % (nm, int(((names == nm) & ~planted).sum())) for nm in sorted(set(names) - {''})), '',
        '## Bare where unexpected (not water, cliff, snow, a town, dry, or another biome), largest first', '',
        '| cells | km2 | scene x, z | model px | height | rain | temp | slope | wet |', '|---|---|---|---|---|---|---|---|---|']
    for p in patches[:30]:
        lines.append('| %d | %.2f | %.0f, %.0f | %.1f, %.1f | %.0f | %.0f | %.1f | %.2f | %.2f |'
                     % (p[0], p[0] * step * step / 1e6, p[1], p[2], p[3], p[4], p[5], p[6], p[7], p[8], p[9]))
    rep = '\n'.join(lines) + '\n'
    if len(sys.argv) > 3:
        with open(sys.argv[3], 'w', encoding='utf-8', newline='\n') as f:
            f.write(rep)
    print(rep)


if __name__ == '__main__':
    main()
