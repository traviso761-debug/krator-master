#!/usr/bin/env python3
"""Scale model 5.1, edit 56 (2026-12-23, model key edit_556, key 5.1e56): the straight wall in the far west taken out.

The owner, 2026-12-23 (through the coordinator): "Yes, fix the wall".

THE WALL. Between map rows 1209 and 1210 the ground stepped up 1,200 to 2,900 m in one cell, dead straight, from the canvas's west
edge to px 60 (120 km). The west expansion of the open world saw 5 km of it (tile (-21,-7)).

THE CAUSE. Commit 260b90d44 (2026-11-09). build_425_master.py's Firebliss pass worked in a box (y0_fb = 1210) and raised a "western
map-edge airless barrier" (9,250 m and up, x under about 62) in every row of the box, so the barrier began at full height on the
box's edge. The revision before it (68b6aa22b) steps 37 m there.

THE REPAIR. The barrier fades in from the old line southward over about 50 to 110 km, along a front broken by smooth noise, over the
ground that stood there before that commit (edit_556_old_ground.json, its cells in this window). Only the barrier's own uplift is
taken away: no cell is raised, none changes north of row 1210, east of px 84 or south of row 1290, and no cell in or beside water.
Then the usual follow-up (edit 32's finish: temperature, air, climate, paint, relief).
THE PAINT. The old wall's colour line and shadows were in the painted maps too, which a relight cannot take out. Where the barrier
is gone, the terrain and satellite paint of 68b6aa22b comes back (edit_556_old_paint.npz), and the rain and climate paint take
today's colours under that revision's relief. Lone climate cells the edit made take the class round them.
The paint, not the ground, is mended from row 1206.

    python tools/scale-model/edit_556_west_barrier.py [--dry [preview.png]]
"""
import json
import os
import sys

import numpy as np
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import smodel.page as P                         # noqa: E402
import smodel.geom as G                         # noqa: E402
import smodel.paint as PA                       # noqa: E402
import edit_532_sw_wall_trigemini as T32        # noqa: E402

KEY = 'edit_556'
SEED = 5561
ROW = 1210                                      # the Firebliss box's first row
X1, Y1 = 84, 1290                               # the window's far edges
OLD = os.path.join(HERE, 'edit_556_old_ground.json')
OLD_PAINT = os.path.join(HERE, 'edit_556_old_paint.npz')


def noise(shape, sigma, seed):
    a = nd.gaussian_filter(np.random.default_rng(seed).standard_normal(shape), sigma, mode='reflect')
    return a / a.std()


def new_ground(E0, water):
    """(the repaired heights: E0 less the part of the barrier's uplift the front has not reached yet; that part, 0 to 1)"""
    J = json.load(open(OLD, encoding='utf-8'))
    old = np.array(J['m'], float)
    assert J['x0'] == 0 and J['y0'] == ROW and old.shape == (Y1 - ROW, X1)
    now = E0[ROW:Y1, :X1]
    yy, xx = np.mgrid[ROW:Y1, 0:X1].astype(float)
    broad, fine = noise(old.shape, 9.0, SEED), noise(old.shape, 3.0, SEED + 1)
    south = yy - ROW
    t = (south - 4.0 + 7.0 * broad + 2.5 * fine) / (40.0 + 5.0 * noise(old.shape, 14.0, SEED + 2))
    up = G.sstep(0.0, 1.0, t) * G.sstep(0.0, 9.0, south)            # nothing of the barrier on the old line itself
    up = np.maximum(up, G.sstep(62.0, 79.0, south))                 # all of it by the window's south edge
    up = np.maximum(up, G.sstep(64.0, 82.0, xx + 1.5 * fine))       # and nothing touched toward Firebliss
    En = E0.copy()
    gone = 1.0 - up
    gone[nd.binary_dilation(water, iterations=2)[ROW:Y1, :X1]] = 0.0
    En[ROW:Y1, :X1] = now - gone * np.maximum(now - old, 0.0)
    return En, gone


def settle_classes(cls, cls0):
    """each cell of the window whose class the edit changed takes the commonest class of the 7 by 7 cells round it"""
    out = cls.copy()
    for y, x in np.argwhere(cls != cls0):
        if y < Y1 + 10 and x < X1 + 10:
            out[y, x] = np.bincount(cls0[max(0, y - 3):y + 4, max(0, x - 3):x + 4].ravel()).argmax()
    return out


def clean_paint(D, gone):
    """the four painted maps over the ground the barrier has left"""
    o = np.load(OLD_PAINT)
    col = np.array([[int(c['color'].lstrip('#')[i:i + 2], 16) for i in (0, 2, 4)] for c in D['climate']['classes']], float)
    win = np.s_[ROW - 4:Y1, :X1]                 # the wall's lit edge was painted on the rows above it
    gone = np.vstack([gone[:1] * f for f in (0.1, 0.25, 0.5, 0.5)] + [gone])
    rain = lambda p: np.asarray(PA.ramp(p.astype(float) / 255 * 4000), float)
    shade = lambda paint, flat: np.clip(paint.astype(float).mean(-1) / np.maximum(flat.mean(-1), 1), 0.4, 1.6)[..., None]
    want = {'t': o['t'], 'st': o['st'],
            'rt': rain(P.raster(D, 'p', 'L')[win]) * shade(o['rt'], rain(o['p'])),
            'ct': col[P.raster(D, 'c', 'L')[win]] * shade(o['ct'], col[o['c']])}
    w = G.sstep(0.0, 0.5, gone)[..., None]
    for k, v in want.items():
        a = P.raster(D, k).astype(float)
        a[win] = a[win] * (1 - w) + v * w
        D[k] = P.jpeg_like(D, k, np.clip(np.round(a), 0, 255).astype(np.uint8))


def seam(E):
    """the step across the old line: (mean, largest) metres between rows 1209 and 1210 over px 0 to 60"""
    d = np.abs(E[ROW, :61] - E[ROW - 1, :61])
    return float(d.mean()), float(d.max())


def straightest(E):
    """the largest mean row-to-row step over px 0 to 60, rows 1195 to 1300: a new straight edge would show here"""
    d = np.abs(np.diff(E[1195:1301, :61], axis=0)).mean(1)
    return float(d.max()), int(1196 + d.argmax())


def picture(E0, En, out):
    from PIL import Image
    im = Image.new('L', (1220, 900))
    for k, E in enumerate((E0, En)):
        gy, gx = np.gradient(E[1150:1330, :120], 2000.0)
        im.paste(Image.fromarray((np.clip(0.6 - 2.2 * (gx + gy), 0, 1) * 255).astype(np.uint8)).resize((600, 900)), (k * 620, 0))
    im.save(out)


def main():
    dry = '--dry' in sys.argv
    D = P.load()
    assert not D.get(KEY), 'edit 56 has run already'
    E0, W0 = P.heights(D)
    E0 = np.asarray(E0, float)
    whas0, wlev0 = P.water_levels(D)
    En, gone = new_ground(E0, whas0 | W0)
    ch = np.abs(En - E0) > 1
    ys, xs = np.nonzero(ch)
    pins = [s['name'] for s in P.settlements() if ch[int(round(s['py'])), int(round(s['px']))]]
    rep = {'edit': '5.1 edit 56: the straight wall in the far west taken out', 'date': '2026-12-23', 'key': '5.1e56',
           'cause': '260b90d44, build_425_master.py y0_fb = 1210', 'land_changed_cells': int(ch.sum()),
           'changed_box_px': [int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())],
           'lowered_max_m': round(float((E0 - En).max())), 'raised_max_m': round(float((En - E0).max())),
           'seam_m': {'before': [round(v) for v in seam(E0)], 'after': [round(v) for v in seam(En)]},
           'straightest_row': {'before': [round(v) for v in straightest(E0)], 'after': [round(v) for v in straightest(En)]},
           'pins_on_changed_ground': pins}
    print(json.dumps(rep, indent=1))
    assert not pins and rep['raised_max_m'] <= 0 and not (ch & (whas0 | W0)).any()
    if dry:
        if sys.argv[-1].endswith('.png'):
            picture(E0, En, sys.argv[-1])
        print('dry run: nothing written')
        return
    T32.rivers_downhill(D, E0, En, whas0)
    none = np.zeros(E0.shape, bool)
    cls0 = P.raster(D, 'c', 'L')
    settle = lambda D_, rain, cls, zon: (rain, settle_classes(cls, cls0), zon)
    rep['reclimate'] = T32.finish(D, E0, En, W0.copy(), whas0, wlev0, whas0.copy(), wlev0.copy(), none, none, SEED,
                                  after_reclimate=settle)
    clean_paint(D, gone)
    D[KEY] = '5.1 edit 56'
    P.save(D)
    json.dump(rep, open(os.path.join(HERE, 'edit_556_west_barrier.report.json'), 'w', encoding='utf-8', newline='\n'),
              ensure_ascii=False, indent=1)
    print('saved')


if __name__ == '__main__':
    main()
