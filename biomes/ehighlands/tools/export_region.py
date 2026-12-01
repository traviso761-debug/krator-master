#!/usr/bin/env python3
"""The eastern highlands plateau's far land for Godot (biomes/ehighlands/PLAN-PLATEAU.md section 7, G1): the scale model's
heights over the plateau and a margin, at its own 2 km cells, in the catch-bowl region's format (openworld/catch-bowl/tools/
export_godot.py: height.png 16-bit greyscale over [lo, hi], meta.json box_px and height), so Esper's ground module
(godot/esper/es_ground.gd) draws it as any site's far ring when a ground.json names `region: res://data/ehighlands/`.

    python biomes/ehighlands/tools/export_region.py            # write godot/data/ehighlands/height.png and meta.json
    python biomes/ehighlands/tools/export_region.py --check    # fail if the written files differ from a fresh export

The box (5.1 px) holds the Guari's land (Tiguantin, ~1060-1160 x 820-960), the unclaimed pasture north of it (to the summit at
1119,735), the Hill Talei's upland (Airuna 1032,1050) and 45 px (90 km) round them: every site on the plateau sees 80 km of far
land (es_ground.gd FAR_HALF_KM) inside it. Read-only on the model.
"""
import io, json, os, sys
import numpy as np
from PIL import Image

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'scale-model'))
from smodel import page as P  # noqa: E402

OUT = os.path.join(ROOT, 'godot', 'data', 'ehighlands')
BOX = (945, 645, 1250, 1160)      # x0, y0, x1, y1 (5.1 px, inclusive of x0/y0, exclusive of x1/y1)
M_PER_PX = 2000.0


def export():
    D = P.load()
    E, W = P.heights(D)
    x0, y0, x1, y1 = BOX
    sub = E[y0:y1, x0:x1].astype(np.float64)
    lo, hi = float(np.floor(sub.min())), float(np.ceil(sub.max()))
    h16 = np.clip(np.round((sub - lo) / max(1.0, hi - lo) * 65535.0), 0, 65535).astype('<u2')
    buf = io.BytesIO()
    Image.frombytes('I;16', (h16.shape[1], h16.shape[0]), h16.tobytes()).save(buf, 'PNG')
    meta = {'region': 'ehighlands', 'from': 'biomes/ehighlands/tools/export_region.py',
            'note': 'the scale model 5.1 at 2 km a pixel over the eastern highlands plateau; the far ring of every plateau site',
            'box_px': [x0, y0, x1, y1], 'step': 1, 'm_per_sample': M_PER_PX,
            'size': [x1 - x0, y1 - y0], 'km': [(x1 - x0) * 2, (y1 - y0) * 2],
            'height': {'lo': lo, 'hi': hi}, 'water_px': int(W[y0:y1, x0:x1].sum()),
            'f32': {'file': 'height.f32', 'dtype': 'float32le',
                    'note': 'the same heights at full precision, row-major: Godot loads a 16-bit png as 8 bits (37 m steps over this range)'}}
    return {'height.png': buf.getvalue(), 'height.f32': sub.astype('<f4').tobytes(),
            'meta.json': (json.dumps(meta, indent=1) + '\n').encode('utf-8')}, meta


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
    print('wrote godot/data/ehighlands: %dx%d px (%d x %d km), heights %.0f..%.0f m' % (
        meta['size'][0], meta['size'][1], meta['km'][0], meta['km'][1], meta['height']['lo'], meta['height']['hi']))


if __name__ == '__main__':
    main(sys.argv[1:])
