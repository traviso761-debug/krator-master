#!/usr/bin/env python3
"""Ys & Hykkousoi Karst Province far-ring region exporter for Godot 4.7.2.

Cuts Scale Model 5.1 at 2 km/px over Ys (pin siauw28o8v, px 788, 741), the NW Bay (nwbay),
the inland Hykkousoi fenglin plain & Trigon lake (k-guilin), Tethis (733, 775), Port Visas (800, 712),
and the Ring Sea approach (px 700..845 x 690..805 -> 290 x 230 km, covering +-80 km around Ys).

Normalizes elevations by the local Ring Sea water datum (-1500.2 m on Scale Model 5.1) so sea level
is y = 0.0 m everywhere in Godot (`es_ground.gd`, `hyk_water_lagoon.gdshader`, `hyk_shell.gdshader`),
preserving exact 1:1 relief (+47.9 m cliffed bench at Ys pin, +450 m k-guilin plain, +1,200 m Inner Wall).
"""
import io
import json
import os
import sys
import numpy as np
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
from smodel import page as P  # noqa: E402
from smodel.geom import region_mask  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'ys-region')
BOX = (700, 690, 845, 805)          # 5.1 px: holds +-80 km around Ys (788, 741) + k-guilin + Tethis + Trigon
POLYGON = ('nwbay', 'NW bay')
PIN = (788, 741)                    # Ys, siauw28o8v (tools/scale-model/model/src/60-settlements.js)
M_PER_PX = 2000.0
SEA_DATUM_51 = -1500.2              # Ring Sea surface elevation on Scale Model 5.1 near Ys


def png16(a):
    buf = io.BytesIO()
    Image.frombytes('I;16', (a.shape[1], a.shape[0]), a.astype('<u2').tobytes()).save(buf, 'PNG')
    return buf.getvalue()


def png8(a):
    buf = io.BytesIO()
    Image.fromarray(a.astype(np.uint8), mode='L').save(buf, 'PNG')
    return buf.getvalue()


def export():
    D = P.load()
    E, _ = P.heights(D)
    whas, wlev = P.water_levels(D)
    x0, y0, x1, y1 = BOX
    # Shift by -SEA_DATUM_51 (+1500.2 m) so Ring Sea level is y = 0.0 m in local Godot scene metres
    sub = E[y0:y1, x0:x1].astype(np.float64) - SEA_DATUM_51
    wsub = np.asarray(whas, bool)[y0:y1, x0:x1]
    wl = np.asarray(wlev, float)[y0:y1, x0:x1] - SEA_DATUM_51
    lo, hi = float(np.floor(sub.min())), float(np.ceil(sub.max()))
    span = max(1.0, hi - lo)
    h16 = np.clip(np.round((sub - lo) / span * 65535.0), 0, 65535)
    wl16 = np.where(wsub, np.clip(np.round((wl - lo) / span * 65535.0), 1, 65535), 0)

    regs = P.regions()
    try:
        m = region_mask(regs, POLYGON[1], *P.grid(D), E.shape)
    except Exception:
        m = ~np.asarray(whas, bool)
    msub = m[y0:y1, x0:x1]
    levels = sorted(set(round(float(v), 2) for v in wl[wsub] if np.isfinite(v)))

    blob = {
        'height.png': png16(h16),
        'height.f32': sub.astype('<f4').tobytes(),
        'water.png': png8(wsub * 255),
        'wlevel.png': png16(wl16),
        'inside.png': png8(msub * 255),
    }
    rasters = {}
    for key, name in (('tm', 'temp.png'), ('p', 'rain.png')):
        a = P.raster(D, key, 'L')
        rasters[key] = a
        blob[name] = png8(a[y0:y1, x0:x1])

    px, py = PIN
    tm = float(rasters['tm'][py, px]) - 90.0
    rain = float(rasters['p'][py, px]) / 255.0 * 4000.0
    pin_h = float(E[py, px] - SEA_DATUM_51)
    land_vals = sub[~wsub]

    meta = {
        'region': 'ys-region',
        'from': 'settlements/ys/tools/export_ys_region.py',
        'map': '5.1',
        'sea_datum_51_m': SEA_DATUM_51,
        'note': 'Scale Model 5.1 at 2 km/px over Ys (788,741), NW Bay, k-guilin (Trigon), Tethis, and the Ring Sea; shifted by +1500.2 m so local Ring Sea level is 0.0 m.',
        'box_px': [x0, y0, x1, y1],
        'step': 1,
        'm_per_sample': M_PER_PX,
        'size': [x1 - x0, y1 - y0],
        'km': [(x1 - x0) * 2, (y1 - y0) * 2],
        'height': {'lo': lo, 'hi': hi},
        'f32': {'file': 'height.f32', 'dtype': 'float32le'},
        'water': {
            'png': 'water.png',
            'level_png': 'wlevel.png',
            'cells': int(wsub.sum()),
            'levels_m': levels[:8],
            'sea_level_m': 0.0,
        },
        'polygon': {
            'id': POLYGON[0],
            'name': POLYGON[1],
            'png': 'inside.png',
            'cells': int(msub.sum()),
            'land_cells': int((~wsub).sum()),
            'land_m': [round(float(land_vals.min()), 1), round(float(land_vals.max()), 1)] if land_vals.size else None,
        },
        'pin': {
            'site': 'siauw28o8v',
            'name': 'Ys',
            'px': [px, py],
            'height_m': round(pin_h, 2),
            'model_height_m': round(float(E[py, px]), 2),
            'water': bool(whas[py, px]),
            'tm': round(tm, 1),
            'rain_mm': round(rain),
        },
        'rasters': {
            'temp.png': 'mean temperature byte (degC + 90)',
            'rain.png': 'annual precipitation byte (x 4000/255 = mm/yr)',
        },
    }
    blob['meta.json'] = (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')
    return blob, meta


def main(argv):
    blob, meta = export()
    if '--check' in argv:
        stale = [
            k for k, v in blob.items()
            if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v
        ]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print(
        'wrote godot/data/ys-region: %dx%d px (%d x %d km), heights %.0f..%.0f m (local sea=0.0 m); '
        'Ys pin +%.1f m (5.1 %.1f m), tm %.1f C, rain %d mm'
        % (
            meta['size'][0], meta['size'][1], meta['km'][0], meta['km'][1],
            meta['height']['lo'], meta['height']['hi'],
            meta['pin']['height_m'], meta['pin']['model_height_m'],
            meta['pin']['tm'], meta['pin']['rain_mm'],
        )
    )


if __name__ == '__main__':
    main(sys.argv[1:])
