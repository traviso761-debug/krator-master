#!/usr/bin/env python3
"""Erehwon's site ground and the Xanadu Lake Shore far region, baked once as data for Godot (R1).

    python settlements/xanadu/tools/bake_erewhon_ground.py            # everything
    python settlements/xanadu/tools/bake_erewhon_ground.py --site     # the town only: within SITE_R of its centre

Reads openworld/xanadu-lake-shore/data/{region.json, elev.png, wlev.png} centered at Erehwon's
reconciled Edit-7 south-shore bay pin (px 841.0, py 1507.9; legacy pin 841, 1517; Lake Erehwon
at -520.0 m) and writes:
  - godot/data/xanadu-lake-shore/{meta.json, height.f32, height.png}
  - godot/data/erewhon/{ground.json, near.bin, near_wet.bin, mid.bin, mid_wet.bin}

`--site` (2026-12-25) is for a change to the town's own ground: the lake-shore raster under it has been cut again since the
grids were baked, so a whole bake also moves the hills beyond 600 m (the mid ring by up to 81 m) and the far region. It writes
the near and mid grids' samples within SITE_R of the centre and ground.json, and leaves every other sample and the far region
as they stand.
"""
import json
import math
import os
import sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'openworld', 'catch-bowl', 'tools'))
sys.path.insert(0, os.path.join(ROOT, 'settlements', 'esper', 'tools'))
import survey  # noqa: E402
import bake_ground as EB  # noqa: E402

REG_DIR = os.path.join(ROOT, 'openworld', 'xanadu-lake-shore', 'data')
OUT_REG = os.path.join(ROOT, 'godot', 'data', 'xanadu-lake-shore')
OUT_ER = os.path.join(ROOT, 'godot', 'data', 'erewhon')

PX, PY = 841.0, 1507.9
LEGACY_PX = [841.0, 1517.0]
M_PER_PX = 2000.0
LAKE_LEVEL = -520.0

NEAR = dict(cell=4.0, half=1280.0)
MID = dict(cell=32.0, half=6400.0)
SEED = 20261202
SITE_R = 470.0          # --site: the samples written, metres round the centre (the town's own cuts all lie within it)

# ------------------------------------------------------------------------------------------- the golden way's two grounds
# The golden way (er.lot.3, xa_cit_golden_way) is a court between two terraces 18 m apart, not a straight stair: its gate court
# lies 0.45 m over its seat on the low side, its balcony 18.3 m on the high side. It stands ACROSS the slope at GW_Z (lay_erewhon.js
# places it there), so the ground is a level forecourt before it (the avenue comes up to it through the palace gate) and the
# Citadel's terrace behind it, drawn forward to its back wall.
GW_Z = 239.6            # the golden way's middle; its body z 233.95 to 244.25, x -47.6 to 51.2
GW_FRONT = -499.85      # the forecourt: a hand under the way's floors (-499.60) and the gate's (-499.55)
GW_TOP = -482.0         # the terrace: a step under the way's balcony (-481.75)
GW_BANK = 0.73          # the terrace's bank beside the way, metres a metre (36 degrees)

# ------------------------------------------------------------------------------------------------------- the two boat quays
# xa_quay (er.lot.23 and er.lot.24) is a low quay: its deck stands 1.15 m over its own waterline, its boats lie on that. Seated by
# the waterline (er_town.gd) the deck is at -518.9, so the harbour's apron (-517.6) comes down to it here in a ramp of 11 degrees.
QUAY_X = 46.0           # the two stand at x -46 and 46, z -101
QUAY_BACK = -519.05     # the ground under and behind the block, a hand under its deck, back to z -96
QUAY_RAMP = 0.19

# --------------------------------------------------------------------------------------------------------- the Alph's rill
# Its line (2026-12-25): from the Caves of Ice to the bay, clear of every lot (their footprints 4.7 m or more from its middle),
# square across the three avenues it meets. The line before it ran through seven lots. Bends are rounded to ALPH_R.
ALPH_W = 4.2            # the water, metres across
ALPH_R = 7.0
ALPH_CTRL = [
    (281.0, 296.0), (281.0, 270.0), (274.0, 254.0), (266.0, 237.0), (263.8, 215.0), (267.0, 197.0), (267.0, 173.2),
    (235.6, 173.2), (233.0, 152.0), (221.0, 125.0), (205.5, 93.0), (190.2, 63.0), (187.2, 54.0),
    (183.8, 36.0), (183.4, -2.0), (185.0, -20.8), (209.5, -21.5), (213.4, -38.0), (204.6, -71.0), (203.4, -93.0), (203.2, -162.0),
]
ALPH_UNDER = 0.28       # its water under the ground it runs through
ALPH_FALL = 0.0015      # and falling at least this much a metre
ALPH_WALK = (2.45, 3.9) # the stone walk either side of it, from the water's edge outward (godot/erewhon/er_rill.gd draws it)

# ------------------------------------------------------------------------------------------------ the two workshops beside it
# The smithy (er.lot.52) and the reeling house (er.lot.55) stand open in front and have the ground for a floor. The town sets a
# lot down on its lowest corner, which on this slope leaves the lawn over its uphill side (1.4 m at the smithy's front), so these
# two have level yards: x0, x1, z0, z1, height. The bonded warehouse stands under the smithy's west corners, whose ground is
# left alone: lay_erewhon.js gives the smithy its seat.
YARDS = [(187.0, 205.0, -44.0, -29.0, -513.5), (203.0, 229.0, 51.0, 69.0, -507.45)]
YARD_BANK = 0.5         # their banks, metres a metre


def smoothstep(edge0, edge1, x):
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def load_edit7_raster():
    r = json.load(open(os.path.join(REG_DIR, 'region.json'), 'r', encoding='utf-8'))
    hinfo = r['heights']
    lo, hi = float(hinfo['lo']), float(hinfo['hi'])
    i0, j0 = [int(v) for v in hinfo['origin_cell']]
    su, sv = float(hinfo['su']), float(hinfo['sv'])
    gw, gh = [int(v) for v in hinfo['grid']]
    arr = np.array(Image.open(os.path.join(REG_DIR, 'elev.png')), dtype=np.int64)
    warr = np.array(Image.open(os.path.join(REG_DIR, 'wlev.png')), dtype=np.int64)
    elev = ((arr[:, :, 0] * 256 + arr[:, :, 1]) / 65535.0) * (hi - lo) + lo
    is_water = warr[:, :, 2] > 128
    return dict(r=r, lo=lo, hi=hi, i0=i0, j0=j0, su=su, sv=sv, gw=gw, gh=gh, elev=elev, is_water=is_water)


def sample_edit7(ras, px, py, fallback_E):
    """Sample Edit-7 500 m raster where in bounds, smoothly falling back to survey heightfield south of py=1536."""
    gx = px * ras['su'] - ras['i0']
    gy = py * ras['sv'] - ras['j0']
    ix0 = np.clip(np.floor(gx).astype(np.int64), 0, ras['gw'] - 2)
    iy0 = np.clip(np.floor(gy).astype(np.int64), 0, ras['gh'] - 2)
    tx = np.clip(gx - ix0, 0.0, 1.0)
    ty = np.clip(gy - iy0, 0.0, 1.0)
    E = ras['elev']
    e_edit7 = (
        (E[iy0, ix0] * (1.0 - tx) + E[iy0, ix0 + 1] * tx) * (1.0 - ty)
        + (E[iy0 + 1, ix0] * (1.0 - tx) + E[iy0 + 1, ix0 + 1] * tx) * ty
    )
    # Blend toward base scale model outside Edit-7 raster bounds
    bx = smoothstep(-0.5, 4.0, gx) * (1.0 - smoothstep(ras['gw'] - 5.0, ras['gw'] - 0.5, gx))
    by = smoothstep(-0.5, 4.0, gy) * (1.0 - smoothstep(ras['gh'] - 5.0, ras['gh'] - 0.5, gy))
    w = bx * by
    e_base = EB.bicubic(fallback_E, np.clip(px, 2, fallback_E.shape[1] - 3), np.clip(py, 2, fallback_E.shape[0] - 3))
    return e_base + (e_edit7 - e_base) * w


def export_far_region(ras, fallback_E):
    os.makedirs(OUT_REG, exist_ok=True)
    x0, y0, x1, y1 = 764, 1464, 896, 1560
    w, h = x1 - x0 + 1, y1 - y0 + 1
    xs = np.arange(x0, x1 + 1, dtype=np.float64)
    ys = np.arange(y0, y1 + 1, dtype=np.float64)
    PXg, PYg = np.meshgrid(xs, ys)
    H = sample_edit7(ras, PXg, PYg, fallback_E).astype(np.float32)

    f32_path = os.path.join(OUT_REG, 'height.f32')
    H.tofile(f32_path)

    lo = float(np.min(H))
    hi = float(np.max(H))
    span = max(hi - lo, 1.0)
    u8 = np.clip(np.round((H - lo) / span * 255.0), 0, 255).astype(np.uint8)
    Image.fromarray(u8, mode='L').save(os.path.join(OUT_REG, 'height.png'))

    meta = {
        "region": "xanadu-lake-shore",
        "from": "settlements/xanadu/tools/bake_erewhon_ground.py",
        "note": "Edit-7 Xanadu lake-shore caldera raster + Great Isle (845,1504) + volcanoes at 2 km samples",
        "box_px": [x0, y0, x1, y1],
        "step": 1,
        "m_per_sample": 2000.0,
        "size": [w, h],
        "km": [w * 2, h * 2],
        "height": {"lo": round(lo, 2), "hi": round(hi, 2)},
        "f32": {"file": "height.f32", "dtype": "float32le"}
    }
    with open(os.path.join(OUT_REG, 'meta.json'), 'w', encoding='utf-8') as f:
        json.dump(meta, f, indent=2, allow_nan=False)
    print(f"Far region: {w}x{h} heights [{lo:.1f}, {hi:.1f}] m -> {OUT_REG}")
    return meta


def rounded(ctrl, radius, step=1.5):
    """a polyline through ctrl with its corners rounded to `radius` (less where its legs are short), sampled every `step` or so"""
    out = [np.array(ctrl[0], dtype=np.float64)]
    for i in range(1, len(ctrl) - 1):
        a, b, c = [np.array(q, dtype=np.float64) for q in ctrl[i - 1:i + 2]]
        u, v = (a - b) / np.linalg.norm(a - b), (c - b) / np.linalg.norm(c - b)
        half = 0.5 * math.acos(float(np.clip(u @ v, -1.0, 1.0)))         # half the corner's inner angle
        if math.pi / 2 - half < 0.01:
            out.append(b)
            continue
        cut = min(radius / math.tan(half), 0.48 * float(np.linalg.norm(a - b)), 0.48 * float(np.linalg.norm(c - b)))
        r = cut * math.tan(half)
        mid = b + (u + v) / np.linalg.norm(u + v) * (r / math.sin(half))
        a0, a1 = [math.atan2(*(q - mid)[::-1]) for q in (b + u * cut, b + v * cut)]
        turn = (a1 - a0 + math.pi) % (2 * math.pi) - math.pi
        n = max(2, int(math.ceil(abs(turn) * r / step)))
        out += [mid + r * np.array([math.cos(a0 + turn * k / n), math.sin(a0 + turn * k / n)]) for k in range(n + 1)]
    out.append(np.array(ctrl[-1], dtype=np.float64))
    fine = [out[0]]
    for q in out[1:]:                                                    # the straights too, in steps of 3 m at most
        d = float(np.linalg.norm(q - fine[-1]))
        if d < 0.02:
            continue
        n = max(1, int(math.ceil(d / 3.0)))
        fine += [fine[-1] + (q - fine[-1]) * (k + 1) / n for k in range(n)]
    return np.array(fine)


_ALPH = {}


def alph(ras, fallback_E):
    """The rill, made once: its line, its water's level and its walks' tops along it, and how far each sample of the 4 m grid is
    cut for its channel. The grid is coarser than the channel is wide, so the cut is the least that keeps the ground under the
    water within the walks' inner edges, and under the walks' paving out to their outer edges, whichever way a cell's two
    triangles fold: every other sample keeps the ground it had."""
    if _ALPH:
        return _ALPH
    pts = rounded(ALPH_CTRL, ALPH_R)
    s = np.concatenate([[0.0], np.cumsum(np.hypot(*np.diff(pts, axis=0).T))])
    i0, i1 = int(math.floor((pts[:, 0].min() - 24) / 4)), int(math.ceil((pts[:, 0].max() + 24) / 4))
    j0, j1 = int(math.floor((pts[:, 1].min() - 8) / 4)), int(math.ceil((pts[:, 1].max() + 24) / 4))
    Xg, Zg = np.meshgrid(np.arange(i0, i1 + 1) * 4.0, np.arange(j0, j1 + 1) * 4.0)
    G0 = sculpt_ground(Xg, Zg, ras, fallback_E)[0].astype(np.float64)

    def corners(x, z):
        fx, fz = x / 4.0 - i0, z / 4.0 - j0
        i, j = np.floor(fx).astype(int), np.floor(fz).astype(int)
        return i, j, fx - i, fz - j

    def ground(G, x, z):
        i, j, u, v = corners(np.asarray(x), np.asarray(z))
        return (G[j, i] * (1 - u) + G[j, i + 1] * u) * (1 - v) + (G[j + 1, i] * (1 - u) + G[j + 1, i + 1] * u) * v

    d = np.gradient(pts, axis=0)
    d /= np.hypot(d[:, 0], d[:, 1])[:, None]
    left = np.stack([d[:, 1], -d[:, 0]], axis=1)                      # the left-hand side, going down it
    at = lambda off: ground(G0, pts[:, 0] + left[:, 0] * off, pts[:, 1] + left[:, 1] * off)
    lowest = np.min([at(o) for o in (-3.2, -1.6, 0.0, 1.6, 3.2)], axis=0)
    # the water: under the ground, and never uphill; into the bay it falls to the lake
    y = lowest - ALPH_UNDER
    for k in range(1, len(y)):
        y[k] = min(y[k], y[k - 1] - ALPH_FALL * (s[k] - s[k - 1]))
    y = np.maximum(y, LAKE_LEVEL + 0.02)
    # each walk's top: a hand over its own side's ground, evened along it
    wm = 0.5 * (ALPH_WALK[0] + ALPH_WALK[1])
    tops = {}
    for sg in (1.0, -1.0):
        g = np.max([at(sg * o) for o in (ALPH_WALK[0], wm, ALPH_WALK[1])], axis=0) + 0.05
        w = np.array([np.exp(-0.5 * ((s - q) / 5.0) ** 2) for q in s])
        tops[sg] = np.maximum(np.maximum((w @ g) / w.sum(axis=1), g - 0.03), y + 0.25)
    # the cut: every 0.5 m along and across, the four folds of the cell each sample lies in
    u = np.arange(0.0, s[-1], 0.5)
    lx, lz = np.interp(u, s, pts[:, 0]), np.interp(u, s, pts[:, 1])
    nx, nz = np.interp(u, s, left[:, 0]), np.interp(u, s, left[:, 1])
    rows = []
    for off in np.arange(-ALPH_WALK[1] - 0.2, ALPH_WALK[1] + 0.21, 0.41):
        lim = np.interp(u, s, y) - 0.14 if abs(off) <= ALPH_WALK[0] + 0.1 else np.interp(u, s, tops[1.0 if off > 0 else -1.0]) - 0.06
        i, j, a, b = corners(lx + nx * off, lz + nz * off)
        for fold in range(2):
            w = np.zeros((len(u), 4))                                 # weights of (i, j), (i+1, j), (i, j+1), (i+1, j+1)
            if fold == 0:                                             # the fold from (i+1, j) to (i, j+1)
                low = a + b <= 1.0
                w[low] = np.stack([1 - a - b, a, b, 0 * a], axis=1)[low]
                w[~low] = np.stack([0 * a, 1 - b, 1 - a, a + b - 1], axis=1)[~low]
            else:                                                     # and from (i, j) to (i+1, j+1)
                low = a >= b
                w[low] = np.stack([1 - a, a - b, 0 * a, b], axis=1)[low]
                w[~low] = np.stack([1 - b, 0 * a, b - a, a], axis=1)[~low]
            rows.append((np.stack([j, j, j + 1, j + 1], axis=1), np.stack([i, i + 1, i, i + 1], axis=1), w, lim))
    J, I, W, LIM = [np.concatenate([r[k] for r in rows]) for k in range(4)]
    G = G0.copy()
    for it in range(400):
        over = (G[J, I] * W).sum(axis=1) - LIM
        bad = over > 1e-4
        if not bad.any():
            break
        need, cnt = np.zeros_like(G), np.zeros_like(G)
        step = W[bad] * (over[bad] / (W[bad] ** 2).sum(axis=1))[:, None]
        np.add.at(need, (J[bad], I[bad]), step * W[bad])
        np.add.at(cnt, (J[bad], I[bad]), W[bad])
        G -= need / np.maximum(cnt, 1e-9)
    _ALPH.update(pts=pts, s=s, y=y, left=tops[1.0], right=tops[-1.0], i0=i0, j0=j0, cut=np.maximum(G0 - G, 0.0), rounds=it, ground=G0)
    return _ALPH


def sculpt_erewhon(X, Z, ras, fallback_E):
    """Erehwon's ground with the rill's channel in it (alph: cut on the 4 m grid; other grids take the nearest of its samples)"""
    h, wet = sculpt_ground(X, Z, ras, fallback_E)
    A = alph(ras, fallback_E)
    i, j = np.rint(np.asarray(X) / 4.0).astype(int) - A['i0'], np.rint(np.asarray(Z) / 4.0).astype(int) - A['j0']
    on = (i >= 0) & (j >= 0) & (i < A['cut'].shape[1]) & (j < A['cut'].shape[0])
    h = h.copy()
    h[on] -= A['cut'][j[on], i[on]].astype(np.float32)
    return h, wet


def sculpt_ground(X, Z, ras, fallback_E):
    """Build Erehwon south-shore bay, Pleasure Dome islet, amphitheater city terraces, Citadel bluff, Caves of Ice, Caravan halt."""
    px = PX + X / M_PER_PX
    py = PY + Z / M_PER_PX
    base = sample_edit7(ras, px, py, fallback_E)

    # Seeded micro-relief outside urban terraces
    n1 = (EB.vnoise(X / 240.0, Z / 240.0, SEED) - 0.5) * 4.5
    n2 = (EB.vnoise(X / 55.0, Z / 55.0, SEED + 17) - 0.5) * 1.2

    # Site amphitheater envelope (strong inside 1.3 km, eases into caldera flanks by 2.4 km)
    r_site = np.hypot(X * 0.88, (Z + 120.0) * 0.95)
    site_w = 1.0 - smoothstep(850.0, 2200.0, r_site)

    # Shoreline contour z_shore(x): curved bay with Inner Harbour Basin at z_shore=-101 m across central quays
    harbour_indent = 11.0 * (1.0 - smoothstep(95.0, 145.0, np.abs(X)))
    z_shore = -112.0 - 0.00018 * np.minimum(X * X, 480.0 * 480.0) + harbour_indent
    d_inland = Z - z_shore

    # Target urban amphitheater profile inland of z_shore:
    # - Underwater bay floor for d_inland < 0: 1.4 m shallow berth under quays, then drops smoothly to -536 m
    y_water = LAKE_LEVEL - 1.4 * smoothstep(1.0, -3.0, d_inland) - 14.5 * smoothstep(-14.0, -55.0, d_inland)
    y_lower = -517.8 + 10.8 * smoothstep(0.0, 210.0, d_inland)
    y_mid_slope = -507.0 + 13.5 * np.clip((d_inland - 210.0) / 180.0, 0.0, 1.0)
    y_upper = -493.5 + 34.0 * np.clip((d_inland - 390.0) / 420.0, 0.0, 1.0)
    urb = np.where(d_inland < 0.0, y_water, np.where(d_inland < 210.0, y_lower, np.where(d_inland < 390.0, y_mid_slope, y_upper)))

    # Blend urban amphitheater with underlying Edit-7 topography
    # Make sure offshore north of bay stays well under water
    bay_mask = smoothstep(50.0, -80.0, d_inland) * (1.0 - smoothstep(1400.0, 3200.0, np.abs(X)))
    h = base + (urb - base) * site_w
    h = np.where(d_inland < -20.0, np.minimum(h, LAKE_LEVEL - 4.0 * smoothstep(0.0, -40.0, d_inland)), h)
    h = h + (n1 + n2) * (1.0 - 0.85 * site_w) * (1.0 - 0.7 * bay_mask)

    # 1) Level Waterfront Quay apron behind harbour edge (x in [-340, 340], z in [z_shore + 2, -48]) -> -517.6 m
    quay_w = (1.0 - smoothstep(290.0, 360.0, np.abs(X))) * smoothstep(2.0, 8.0, d_inland) * (1.0 - smoothstep(-60.0, -40.0, Z))
    h = h + (-517.6 - h) * quay_w * 0.92

    # 1b) The ground behind the two boat quays (QUAY_* above): down to their decks, the apron's bank left either side
    off = np.abs(np.abs(X) - QUAY_X)
    low = QUAY_BACK + QUAY_RAMP * np.maximum(Z + 96.0, 0.0) + 0.4 * np.maximum(off - 14.0, 0.0)
    h = np.where((Z > -112.0) & (Z < -86.0) & (off < 24.0), np.minimum(h, low), h)

    # 2) Great Caravan Halt terrace on west road (cx=-320, cz=145, rx=115, rz=75) -> -507.5 m
    ch_d = np.hypot((X + 320.0) / 115.0, (Z - 145.0) / 75.0)
    ch_w = 1.0 - smoothstep(0.65, 1.15, ch_d)
    h = h + (-507.5 - h) * ch_w

    # 3) Citadel Bluff & Pleasure Dome Acropolis plateau (cx=0, cz=350, rx=175, rz=95) -> -482.0 m
    cit_d = np.hypot(X / 175.0, (Z - 350.0) / 95.0)
    cit_w = 1.0 - smoothstep(0.75, 1.25, cit_d)
    h = h + (-482.0 - h) * cit_w

    # 4) The Golden Way's two grounds (GW_* above): the terrace drawn forward to its back wall and as far as the vizier's and
    # the treasurer's houses either side (|x| < 92), its bank falling to the slope beside it; the forecourt level before it from
    # z 190, the avenue climbing to that at 11 in 100 from about z 162
    ax = np.abs(X)
    terrace = GW_TOP - GW_BANK * np.hypot(np.maximum(ax - 92.0, 0.0), np.maximum(248.0 - Z, 0.0))
    h = np.where((Z > 200.0) & (Z < 330.0), np.maximum(h, terrace), h)
    front = GW_FRONT - 0.11 * np.maximum(190.0 - Z, 0.0)
    lat = 1.0 - smoothstep(16.0, 36.0, ax)
    lat = lat + (1.0 - smoothstep(48.0, 64.0, ax) - lat) * smoothstep(180.0, 196.0, Z)
    lat = np.where(Z > 224.0, (ax < 50.0) * 1.0, lat)                  # beside the way its wing walls hold the banks
    h = np.where(Z < 246.0, h + (front - h) * lat * smoothstep(150.0, 166.0, Z), h)

    # 4b) The two workshops' yards (YARDS above), level, a bank round each
    for x0, x1, z0, z1, y in YARDS:
        off = np.hypot(np.maximum(np.maximum(x0 - X, X - x1), 0.0), np.maximum(np.maximum(z0 - Z, Z - z1), 0.0))
        h = np.where(off < 12.0, np.clip(h, y - YARD_BANK * off, y + YARD_BANK * off), h)

    # 5) Caves of Ice Karst Ravine (x ~ 280, z ~ 290..380), where the Alph rises (its channel: alph())
    ice_d = np.hypot((X - 285.0) / 52.0, (Z - 325.0) / 55.0)
    ice_w = 1.0 - smoothstep(0.55, 1.15, ice_d)
    h = h + (-492.5 - h) * ice_w

    line = rounded(ALPH_CTRL, ALPH_R)
    d_alph, _ = EB.poly_field(X, Z, line, np.zeros(len(line)))

    # 6) Pleasure Dome of the Bay Islet (613 m north of Erehwon center: (-20, -613))
    # Oval island rx=80, rz=62 with flat landscaped crown at -513.0 m (+7.0 m over -520 m Lake Erehwon)
    # and gently sloping south harbour beach at (-20, -562)
    ix, iz = -20.0, -613.0
    r_isl = np.hypot((X - ix) / 76.0, (Z - iz) / 58.0)
    isl_skirt = 1.0 - smoothstep(0.75, 1.35, r_isl)
    isl_top = 1.0 - smoothstep(0.50, 0.85, r_isl)
    y_isl_crown = -513.0
    y_isl_shore = -526.0 + 13.0 * smoothstep(1.30, 0.72, r_isl)
    y_isl = np.where(r_isl < 0.72, y_isl_crown, y_isl_shore)
    # South boat landing beach tongue on islet at (-20, -560)
    pier_d = np.hypot((X - ix) / 28.0, (Z - (iz + 52.0)) / 24.0)
    pier_w = 1.0 - smoothstep(0.5, 1.1, pier_d)
    h = h + (y_isl - h) * isl_skirt
    h = h + (-518.2 - h) * pier_w * (1.0 - isl_top)

    # Guarantee open water channel between shoreline and island stays < -524 m
    chan = smoothstep(-115.0, -135.0, Z) * (1.0 - smoothstep(-530.0, -545.0, Z)) * (1.0 - isl_skirt)
    h = np.minimum(h, np.where(chan > 0.5, -525.0, 1e9))

    # Wet field (0..255): lake shore margin + Alph creek + Pleasure Dome islet shore
    wet_shore = smoothstep(14.0, -2.0, np.abs(h - LAKE_LEVEL)) * (h >= LAKE_LEVEL - 2.0)
    wet_alph = (1.0 - smoothstep(2.0, 11.0, d_alph)) * smoothstep(380.0, 320.0, Z)
    wet_f = np.clip(np.maximum(wet_shore, wet_alph * 0.85), 0.0, 1.0)
    wet = np.clip(np.round(wet_f * 255.0), 0, 255).astype(np.uint8)
    return h.astype(np.float32), wet


def keep_outside(name, X, Z, new, dtype):
    """--site: a grid as it stands on disk, with the samples within SITE_R of the centre taken from the new bake"""
    old = np.fromfile(os.path.join(OUT_ER, name), dtype=dtype).reshape(new.shape)
    site = np.hypot(X, Z) < SITE_R
    out = np.where(site, new, old).astype(new.dtype)
    moved = np.abs(out.astype(np.float64) - old) > 1e-3
    print(f"{name}: {int(moved.sum())} samples moved, x {X[moved].min():.0f}..{X[moved].max():.0f}, z {Z[moved].min():.0f}..{Z[moved].max():.0f}"
          if moved.any() else f"{name}: no sample moved")
    return out


def main(argv=()):
    site_only = '--site' in argv
    os.makedirs(OUT_ER, exist_ok=True)
    ras = load_edit7_raster()
    fallback_E = survey.load()[1]

    if site_only:
        with open(os.path.join(OUT_REG, 'meta.json'), encoding='utf-8') as f:
            far_meta = json.load(f)
    else:
        far_meta = export_far_region(ras, fallback_E)

    n_near, Xn, Zn = EB.grid(NEAR)
    near_h, near_wet = sculpt_erewhon(Xn, Zn, ras, fallback_E)

    n_mid, Xm, Zm = EB.grid(MID)
    mid_h, mid_wet = sculpt_erewhon(Xm, Zm, ras, fallback_E)
    if site_only:
        near_h = keep_outside('near.bin', Xn, Zn, near_h, np.float32)
        near_wet = keep_outside('near_wet.bin', Xn, Zn, near_wet, np.uint8)
        mid_h = keep_outside('mid.bin', Xm, Zm, mid_h, np.float32)
        mid_wet = keep_outside('mid_wet.bin', Xm, Zm, mid_wet, np.uint8)

    near_h.tofile(os.path.join(OUT_ER, 'near.bin'))
    near_wet.tofile(os.path.join(OUT_ER, 'near_wet.bin'))
    mid_h.tofile(os.path.join(OUT_ER, 'mid.bin'))
    mid_wet.tofile(os.path.join(OUT_ER, 'mid_wet.bin'))

    # The Alph's rill (alph(): each point its x, z and water level; "walk" its two stone walks' tops there, left and right going
    # down it, and how far out from its middle they lie: godot/erewhon/er_rill.gd) & Great Caravan SW upland track. The ribbon is
    # drawn on the levels given ("bed_y") and not lifted over the ground (a lift under 0): the channel is cut for it, and its
    # paved floor lets it run clear ("calm": no white water over the ground's own unevenness, which lies under the paving)
    A = alph(ras, fallback_E)
    streams_lines = [
        {
            "id": "AlphRill",
            "w": ALPH_W,
            "bed_y": True,
            "lift": -0.001,
            "calm": True,
            "pts": [[round(float(x), 2), round(float(z), 2), round(float(y), 3)] for (x, z), y in zip(A['pts'], A['y'])],
            "walk": {
                "from": ALPH_WALK[0],
                "to": ALPH_WALK[1],
                "left": [round(float(y), 3) for y in A['left']],
                "right": [round(float(y), 3) for y in A['right']]
            }
        }
    ]
    tracks = {
        "caravan_west": [
            [-260.0, 145.0], [-360.0, 150.0], [-480.0, 175.0], [-650.0, 220.0],
            [-920.0, 290.0], [-1400.0, 410.0], [-2200.0, 580.0], [-3600.0, 820.0]
        ],
        "lake_east_road": [
            [240.0, 25.0], [380.0, 35.0], [560.0, 55.0], [820.0, 80.0], [1350.0, 120.0]
        ]
    }

    c_mid = n_near // 2
    datum = float(near_h[c_mid, c_mid])
    ground_doc = {
        "format": "krator-esper-ground",
        "version": 1,
        "site": "erewhon",
        "from": "settlements/xanadu/tools/bake_erewhon_ground.py",
        "px": [PX, PY],
        "legacy_px": LEGACY_PX,
        "m_per_px": M_PER_PX,
        "datum_m": round(datum, 2),
        "pressure_atm": 1.48,
        "frame": "metres east (x) and south (z) of Erehwon's Edit-7 south-shore pin (px 841.0, 1507.9); y metres above sea level; Godot -Z is north",
        "near": {
            "file": "near.bin",
            "n": n_near,
            "cell": NEAR['cell'],
            "half": NEAR['half'],
            "dtype": "float32le",
            "min": round(float(near_h.min()), 2),
            "max": round(float(near_h.max()), 2),
            "wet": "near_wet.bin"
        },
        "mid": {
            "file": "mid.bin",
            "n": n_mid,
            "cell": MID['cell'],
            "half": MID['half'],
            "dtype": "float32le",
            "min": round(float(mid_h.min()), 2),
            "max": round(float(mid_h.max()), 2),
            "wet": "mid_wet.bin"
        },
        "region": "res://data/xanadu-lake-shore/",
        "layers": {
            "dir": "res://data/ground_layers/xanadu/",
            "slots": {
                "valley_floor": "tex_base",
                "lake_shore": "tex_sand",
                "caldera_rock": "tex_rock",
                "terrace": "tex_scree"
            }
        },
        "far": {
            "file": "res://data/xanadu-lake-shore/height.f32",
            "box_px": far_meta["box_px"],
            "note": "Edit-7 xanadu-lake-shore caldera raster"
        },
        "lake": {
            "level_m": LAKE_LEVEL,
            "name": "Lake Erehwon",
            "rect": [-18000.0, -26000.0, 22000.0, 400.0]
        },
        "lakes": [
            {
                "id": "lake_erewhon",
                "level": LAKE_LEVEL,
                "box": [-18000.0, -26000.0, 22000.0, 400.0]
            }
        ],
        "streams_lines": streams_lines,
        "tracks": tracks,
        "landmarks": {
            "quay": [0.0, -82.0],
            "market": [0.0, 45.0],
            "citadel": [0.0, 350.0],
            "pleasure_dome": [-95.0, 325.0],
            "pleasure_dome_bay": [-20.0, -613.0],
            "caves_of_ice": [285.0, 325.0],
            "caravan_halt": [-320.0, 145.0]
        }
    }
    with open(os.path.join(OUT_ER, 'ground.json'), 'w', encoding='utf-8') as f:
        json.dump(ground_doc, f, indent=2, allow_nan=False)

    # Sanity probe
    def h_at(x, z):
        i = int(round((x + NEAR['half']) / NEAR['cell']))
        j = int(round((z + NEAR['half']) / NEAR['cell']))
        return float(near_h[np.clip(j, 0, n_near - 1), np.clip(i, 0, n_near - 1)])

    print(
        f"Baked Erehwon ground: near={n_near}x{n_near} [{near_h.min():.1f}, {near_h.max():.1f}], "
        f"mid={n_mid}x{n_mid} [{mid_h.min():.1f}, {mid_h.max():.1f}], "
        f"quay={h_at(0, -82):.2f}m, market={h_at(0, 45):.2f}m, citadel={h_at(0, 350):.2f}m, "
        f"bay_isl={h_at(-20, -613):.2f}m, channel={h_at(-20, -350):.2f}m, nan={int(np.isnan(near_h).sum() + np.isnan(mid_h).sum())}"
    )


if __name__ == '__main__':
    main(sys.argv[1:])
