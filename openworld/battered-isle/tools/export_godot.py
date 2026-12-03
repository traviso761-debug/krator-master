#!/usr/bin/env python3
"""Battered Isle's far land for Godot (settlements/battered-port/PLAN-GODOT.md section 1): the scale model 5.1's heights at its
own 2 km cells over the isle (biome polygon rmwetgzft4x9d "battered isle", px 429..504 x 222..285), the tidal sound and the
Shroudhills / Tsunami Coast mainland shore east of it, with a margin, in the format the catch-bowl and eastern highlands regions
use (openworld/catch-bowl/tools/export_godot.py, biomes/ehighlands/tools/export_region.py), so Esper's ground module
(godot/esper/es_ground.gd) draws it as the far ring of Bè-tõ-pò's ground (godot/data/battered-port/ground.json `region`).

    python openworld/battered-isle/tools/export_godot.py            # write godot/data/battered-isle/
    python openworld/battered-isle/tools/export_godot.py --check    # fail if the written files differ from a fresh export

Writes godot/data/battered-isle/:
  height.f32   the heights at full precision (float32le, row-major over meta.json's size): what es_ground.gd's far_at reads
  height.png   the same, 16-bit greyscale over meta.json height [lo, hi] (Godot loads it at 8 bits: a fallback only)
  water.png    8-bit, 255 where the model has water (here all of it the sea: the Ring Sea round the isle and the sound)
  wlevel.png   16-bit, the water's surface on height.png's own [lo, hi], 0 where there is none
  temp.png, rain.png   the model's mean temperature byte (degC + 90) and rain byte (x 4000/255 = mm a year)
  inside.png   8-bit, 255 inside the isle's polygon
  meta.json    box_px, size, height lo/hi, the sea level (the model's water levels: 0 m, the Ring Sea), the climate at the pin
The box: px 395..530 x 200..305. Its west edge is 40 px (80 km, es_ground.gd FAR_HALF_KM) west of the town's pin (435,259), so
the far ring never runs off it there; north and south hold the pin's 80 km too. Read-only on the model.
"""
import io, json, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
from smodel import page as P  # noqa: E402
from smodel.geom import region_mask  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'battered-isle')
BOX = (395, 200, 530, 305)          # x0, y0, x1, y1 (5.1 px; x0/y0 inclusive, x1/y1 exclusive)
POLYGON = ('rmwetgzft4x9d', 'battered isle')
PIN = (435, 259)                    # Bè-tõ-pò, sbattered1 (tools/scale-model/model/src/60-settlements.js)
M_PER_PX = 2000.0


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
    sub = E[y0:y1, x0:x1].astype(np.float64)
    wsub = np.asarray(whas, bool)[y0:y1, x0:x1]
    wl = np.asarray(wlev, float)[y0:y1, x0:x1]
    lo, hi = float(np.floor(sub.min())), float(np.ceil(sub.max()))
    span = max(1.0, hi - lo)
    h16 = np.clip(np.round((sub - lo) / span * 65535.0), 0, 65535)
    wl16 = np.where(wsub, np.clip(np.round((wl - lo) / span * 65535.0), 1, 65535), 0)
    regs = P.regions()
    m = region_mask(regs, POLYGON[1], *P.grid(D), E.shape)
    msub = m[y0:y1, x0:x1]
    levels = sorted(set(round(float(v), 2) for v in wl[wsub]))
    blob = {'height.png': png16(h16), 'height.f32': sub.astype('<f4').tobytes(), 'water.png': png8(wsub * 255),
            'wlevel.png': png16(wl16), 'inside.png': png8(msub * 255)}
    rasters = {}
    for key, name in (('tm', 'temp.png'), ('p', 'rain.png')):
        a = P.raster(D, key, 'L')
        rasters[key] = a
        blob[name] = png8(a[y0:y1, x0:x1])
    px, py = PIN
    tm = float(rasters['tm'][py, px]) - 90.0
    rain = float(rasters['p'][py, px]) / 255.0 * 4000.0
    isle = sub[msub & ~wsub]
    meta = {'region': 'battered-isle', 'from': 'openworld/battered-isle/tools/export_godot.py', 'map': '5.1',
            'note': "the scale model 5.1 at 2 km a pixel over Battered Isle, the tidal sound and the Shroudhills / Tsunami Coast "
                    "shore east of it; the far ring of Bè-tõ-pò's ground (godot/data/battered-port)",
            'box_px': [x0, y0, x1, y1], 'step': 1, 'm_per_sample': M_PER_PX,
            'size': [x1 - x0, y1 - y0], 'km': [(x1 - x0) * 2, (y1 - y0) * 2],
            'height': {'lo': lo, 'hi': hi},
            'f32': {'file': 'height.f32', 'dtype': 'float32le',
                    'note': 'the heights at full precision, row-major: Godot loads a 16-bit png as 8 bits'},
            'water': {'png': 'water.png', 'level_png': 'wlevel.png', 'cells': int(wsub.sum()), 'levels_m': levels[:8],
                      'sea_level_m': 0.0, 'note': "the model's water levels: every water cell in the box is the sea, at 0 m"},
            'polygon': {'id': POLYGON[0], 'name': POLYGON[1], 'png': 'inside.png', 'cells': int(msub.sum()),
                        'land_cells': int((msub & ~wsub).sum()),
                        'land_m': [round(float(isle.min()), 1), round(float(isle.max()), 1)] if isle.size else None},
            'pin': {'site': 'sbattered1', 'px': [px, py], 'height_m': round(float(E[py, px]), 2), 'water': bool(whas[py, px]),
                    'tm': round(tm, 1), 'rain_mm': round(rain)},
            'rasters': {'temp.png': 'the mean temperature byte (degC + 90)', 'rain.png': 'the rain byte (x 4000/255 = mm a year)'}}
    blob['meta.json'] = (json.dumps(meta, ensure_ascii=False, indent=1) + '\n').encode('utf-8')
    return blob, meta


def main(argv):
    blob, meta = export()
    if '--check' in argv:
        stale = [k for k, v in blob.items() if not os.path.exists(os.path.join(OUT, k)) or open(os.path.join(OUT, k), 'rb').read() != v]
        print('STALE: ' + ', '.join(stale) if stale else 'fresh')
        sys.exit(1 if stale else 0)
    os.makedirs(OUT, exist_ok=True)
    for k, v in blob.items():
        with open(os.path.join(OUT, k), 'wb') as f:
            f.write(v)
    print('wrote godot/data/battered-isle: %dx%d px (%d x %d km), heights %.0f..%.0f m; %d sea cells at %s m; the isle %d cells '
          '(land %s m); the pin %.1f m, tm %.1f C, rain %d mm' % (
              meta['size'][0], meta['size'][1], meta['km'][0], meta['km'][1], meta['height']['lo'], meta['height']['hi'],
              meta['water']['cells'], meta['water']['levels_m'], meta['polygon']['cells'], meta['polygon']['land_m'],
              meta['pin']['height_m'], meta['pin']['tm'], meta['pin']['rain_mm']))


if __name__ == '__main__':
    main(sys.argv[1:])
