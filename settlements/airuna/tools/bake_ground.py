#!/usr/bin/env python3
"""Airuna's site ground, baked once as data for Godot (settlements/airuna/PLAN.md stage A1):

    python settlements/airuna/tools/bake_ground.py            # write godot/data/airuna/ground.json and the grids
    python settlements/airuna/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's bake (settlements/guari/tools/bake_ground.py) on Airuna's warm SW valley pin
(scale model 5.1 px 1032,1050, ~2,660 m, Dsb, ~500 mm, mean +12 C) with Hill Talei sedimentary
sandstone, iron-ore, and granite lithology.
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

GB.PX, GB.PY = 1032.0, 1050.0
GB.ZONE_R = 650.0
GB.PALETTE = [
    [0.28, 0.34, 0.16, 0.10, 'bedded red sandstone'],
    [0.52, 0.46, 0.38, 0.28, 'pale buff sandstone'],
    [0.70, 0.30, 0.11, 0.05, 'rust: rich iron-ore beds'],
    [0.88, 0.34, 0.32, 0.29, 'granite and gneiss'],
    [1.01, 0.10, 0.10, 0.12, 'dark slate'],
]
GB.SITE = {
    'name': 'airuna',
    'label': "Airuna's valley",
    'out_rel': 'godot/data/airuna',
    'from': 'settlements/airuna/tools/bake_ground.py',
    'datum': (2350.0, 3000.0),
    'zone_grade': 0.14,
    'spring': False,
    'lakes': False,
    'zone_note': "Airuna's warm SW valley: relief eased over 650 m for the town, sanctuary spur, autumn fairground, and forge-stream",
}

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_airuna(out_dir):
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
    return bad, meta


def main(argv):
    out_dir = os.path.join(ROOT, *GB.SITE['out_rel'].split('/'))
    if '--check' in argv:
        with tempfile.TemporaryDirectory() as tmp_dir:
            bad, _ = _write_airuna(tmp_dir)
            stale = []
            for k in CHECK_FILES:
                p_exp = os.path.join(tmp_dir, k)
                p_cur = os.path.join(out_dir, k)
                if not os.path.exists(p_cur) or open(p_cur, 'rb').read() != open(p_exp, 'rb').read():
                    stale.append(k)
            print('STALE: ' + ', '.join(stale) if stale else 'fresh')
            sys.exit(1 if stale or bad else 0)
    bad, meta = _write_airuna(out_dir)
    if not bad:
        print(f"wrote Airuna ground: datum={meta['datum_m']:.1f}m, streams={len(meta.get('streams_lines', []))}, springs={len(meta.get('springs', []))}")
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
