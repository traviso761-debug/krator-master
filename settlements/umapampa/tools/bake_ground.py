#!/usr/bin/env python3
"""Umapampa's high-puna ground, baked once as data for Godot (settlements/umapampa/PLAN.md Stage U1):

    python settlements/umapampa/tools/bake_ground.py            # write godot/data/umapampa/ground.json and the grids
    python settlements/umapampa/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's megabreccia bake (settlements/guari/tools/bake_ground.py) on Umapampa's high-puna seat
(scale model 5.1 px 1104,828, ~3,751 m, Dfb, ~345 mm, mean +4 C) with ZONE_R = 800 m and a gentle +18 m
carbonate bench crown at the town center so drainage skirts the rim (> 300 m out) instead of crossing
the Plaza, keeping the 4.5k town, Jimjamite Quarter, NE Lunar Megalith Sanctuary Ridge, and SE Fair Maidan dry.
"""
import importlib.util
import json
import os
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))

spec = importlib.util.spec_from_file_location('guari_bake', os.path.join(ROOT, 'settlements', 'guari', 'tools', 'bake_ground.py'))
GB = importlib.util.module_from_spec(spec)
spec.loader.exec_module(GB)

GB.PX, GB.PY = 1104.0, 828.0
GB.ZONE_R = 800.0
GB.SITE = {
    'name': 'umapampa',
    'label': "Umapampa's high puna",
    'out_rel': 'godot/data/umapampa',
    'from': 'settlements/umapampa/tools/bake_ground.py',
    'datum': (3400.0, 4200.0),
    'zone_grade': 0.12,
    'spring': False,
    'lakes': True,
    'zone_note': "Umapampa's high-puna sanctuary basin: carbonate bench crown with relief eased over 800 m for the 4.5k town, Jimjamite Quarter, NE Lunar Megalith Ridge, and SE Fair Maidan",
}

_orig_raw = GB.Ground.raw


def _umapampa_raw(self, X, Z):
    # Subtle +18 m carbonate limestone shelf crown so puna runoff skirts the town rim instead of flooding the plaza
    return _orig_raw(self, X, Z) + 18.0 * np.exp(-((X / 380.0) ** 2 + ((Z + 40.0) / 340.0) ** 2))


GB.Ground.raw = _umapampa_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_umapampa(out_dir):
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
            bad, _ = _write_umapampa(tmp_dir)
            stale = []
            for k in CHECK_FILES:
                p_exp = os.path.join(tmp_dir, k)
                p_cur = os.path.join(out_dir, k)
                if not os.path.exists(p_cur) or open(p_cur, 'rb').read() != open(p_exp, 'rb').read():
                    stale.append(k)
            print('STALE: ' + ', '.join(stale) if stale else 'fresh')
            sys.exit(1 if stale or bad else 0)
    bad, meta = _write_umapampa(out_dir)
    if not bad:
        print(f"wrote Umapampa ground: datum={meta['datum_m']:.1f}m, streams={len(meta.get('streams_lines', []))}, springs={len(meta.get('springs', []))}, lakes={len(meta.get('lakes', []))}")
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main(sys.argv[1:])
