#!/usr/bin/env python3
"""Tiguantin Viejo's site ground, baked once as data for Godot (settlements/tiguantin-viejo/PLAN.md stage V1+):

    python settlements/tiguantin-viejo/tools/bake_ground.py            # write godot/data/tiguantin-viejo/ground.json and the grids
    python settlements/tiguantin-viejo/tools/bake_ground.py --check    # bake again and fail if the written files differ

Guari's bake (settlements/guari/tools/bake_ground.py, imported, not copied: the megabreccia, the three rings, the streams and the
lagunas, the wet field, the climate and the rock) on Viejo's site (scale model 5.1 px 1093,860, edit 43, 2,684 m on the plateau's
wet western face, Cfa, 4,000 mm), followed by station 7's land, zones, gully stream, spring pool, and skylight hole
(settlements/tiguantin-viejo/tools/bake_station7_ground.py).
"""
import importlib.util
import json
import os
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))

spec = importlib.util.spec_from_file_location('guari_bake', os.path.join(ROOT, 'settlements', 'guari', 'tools', 'bake_ground.py'))
GB = importlib.util.module_from_spec(spec)
spec.loader.exec_module(GB)

spec_s7 = importlib.util.spec_from_file_location('station7_bake', os.path.join(HERE, 'bake_station7_ground.py'))
S7 = importlib.util.module_from_spec(spec_s7)
spec_s7.loader.exec_module(S7)

GB.PX, GB.PY = 1093.0, 860.0
GB.ZONE_R = 450.0
GB.SITE = {
    'name': 'tiguantin-viejo',
    'label': "Tiguantin Viejo's pin",
    'out_rel': 'godot/data/tiguantin-viejo',
    'from': 'settlements/tiguantin-viejo/tools/bake_ground.py',
    'datum': (2400.0, 3000.0),
    'zone_grade': 0.30,
    'spring': False,
    'lakes': False,
    'zone_note': "the town's ground on the wet face: the slump blocks eased, the face's own fall kept (the terraces step down it)",
}

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin', 'near_zones.bin')


def _write_guari_base(out_dir):
    meta, out, wets, clims, G = GB.bake()
    bad = GB.checks(meta, out, G)
    for b in bad:
        print('FAIL ' + b)
    os.makedirs(out_dir, exist_ok=True)
    with open(os.path.join(out_dir, 'ground.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(meta, f, ensure_ascii=False, indent=1)
        f.write('\n')
    for name in ('near', 'mid', 'wide'):
        out[name][2].astype('<f4').tofile(os.path.join(out_dir, name + '.bin'))
        clims[name].tofile(os.path.join(out_dir, name + '_clim.bin'))
        if name in wets:
            wets[name].tofile(os.path.join(out_dir, name + '_wet.bin'))
    return bad


def main(argv):
    out_dir = os.path.join(ROOT, *GB.SITE['out_rel'].split('/'))
    if '--check' in argv:
        with tempfile.TemporaryDirectory() as tmp_dir:
            bad = _write_guari_base(tmp_dir)
            S7.apply_station7(tmp_dir, quiet=True)
            stale = []
            for k in CHECK_FILES:
                p_exp = os.path.join(tmp_dir, k)
                p_cur = os.path.join(out_dir, k)
                if not os.path.exists(p_cur) or open(p_cur, 'rb').read() != open(p_exp, 'rb').read():
                    stale.append(k)
            print('STALE: ' + ', '.join(stale) if stale else 'fresh')
            sys.exit(1 if stale or bad else 0)
    bad = _write_guari_base(out_dir)
    S7.apply_station7(out_dir)
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
