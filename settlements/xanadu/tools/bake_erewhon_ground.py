#!/usr/bin/env python3
"""Erehwon's site ground and the Xanadu Lake Shore far region, baked once as data for Godot (R1).

    python settlements/xanadu/tools/bake_erewhon_ground.py

Reads openworld/xanadu-lake-shore/data/{region.json, elev.png, wlev.png} centered at Erehwon's
reconciled Edit-7 south-shore bay pin (px 841.0, py 1507.9; legacy pin 841, 1517; Lake Erehwon
at -520.0 m) and writes:
  - godot/data/xanadu-lake-shore/{meta.json, height.f32, height.png}
  - godot/data/erewhon/{ground.json, near.bin, near_wet.bin, mid.bin, mid_wet.bin}
"""
import json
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


def sculpt_erewhon(X, Z, ras, fallback_E):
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

    # 2) Great Caravan Halt terrace on west road (cx=-320, cz=145, rx=115, rz=75) -> -507.5 m
    ch_d = np.hypot((X + 320.0) / 115.0, (Z - 145.0) / 75.0)
    ch_w = 1.0 - smoothstep(0.65, 1.15, ch_d)
    h = h + (-507.5 - h) * ch_w

    # 3) Citadel Bluff & Pleasure Dome Acropolis plateau (cx=0, cz=350, rx=175, rz=95) -> -482.0 m
    cit_d = np.hypot(X / 175.0, (Z - 350.0) / 95.0)
    cit_w = 1.0 - smoothstep(0.75, 1.25, cit_d)
    h = h + (-482.0 - h) * cit_w

    # 4) Golden Way Ceremonial Ramp (x in [-24, 24], z from 165 to 275): smooth climb -500.0 -> -482.0 m
    gw_x = 1.0 - smoothstep(16.0, 36.0, np.abs(X))
    gw_z = smoothstep(155.0, 175.0, Z) * (1.0 - smoothstep(270.0, 290.0, Z))
    gw_w = gw_x * gw_z
    gw_t = np.clip((Z - 165.0) / 105.0, 0.0, 1.0)
    gw_y = -500.5 + 18.5 * (gw_t * gw_t * (3.0 - 2.0 * gw_t))
    h = h + (gw_y - h) * gw_w * 0.95

    # 5) Caves of Ice Karst Ravine (x ~ 280, z ~ 290..380) & Alph meltwater swale draining NW to bay (x ~ 185, z ~ -115)
    ice_d = np.hypot((X - 285.0) / 52.0, (Z - 325.0) / 55.0)
    ice_w = 1.0 - smoothstep(0.55, 1.15, ice_d)
    h = h + (-492.5 - h) * ice_w

    alph_pts = np.array([
        [285.0, 310.0],
        [255.0, 210.0],
        [220.0, 100.0],
        [200.0, 0.0],
        [192.0, -125.0],
    ], dtype=np.float64)
    vals = np.zeros(len(alph_pts))
    d_alph, _ = EB.poly_field(X, Z, alph_pts, vals)
    alph_w = 1.0 - smoothstep(4.0, 16.0, d_alph)
    h = h - 1.6 * alph_w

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


def main():
    os.makedirs(OUT_ER, exist_ok=True)
    ras = load_edit7_raster()
    fallback_E = survey.load()[1]

    far_meta = export_far_region(ras, fallback_E)

    n_near, Xn, Zn = EB.grid(NEAR)
    near_h, near_wet = sculpt_erewhon(Xn, Zn, ras, fallback_E)

    n_mid, Xm, Zm = EB.grid(MID)
    mid_h, mid_wet = sculpt_erewhon(Xm, Zm, ras, fallback_E)

    near_h.tofile(os.path.join(OUT_ER, 'near.bin'))
    near_wet.tofile(os.path.join(OUT_ER, 'near_wet.bin'))
    mid_h.tofile(os.path.join(OUT_ER, 'mid.bin'))
    mid_wet.tofile(os.path.join(OUT_ER, 'mid_wet.bin'))

    # Alph meltwater rill polyline & Great Caravan SW upland track
    streams_lines = [
        {
            "id": "AlphRill",
            "w": 4.2,
            "pts": [[285.0, 310.0], [255.0, 210.0], [220.0, 100.0], [200.0, 0.0], [192.0, -125.0]]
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
    main()
