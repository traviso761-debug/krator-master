#!/usr/bin/env python3
"""Uintarfera's lee-valley winter-fair ground, baked once as data for Godot (Stage Uf1):

    python settlements/uintarfera/tools/bake_ground.py
    python settlements/uintarfera/tools/bake_ground.py --check

Imports Guari's bake at (1080, 1052) (~2,651 m BSk lee valley, ~204 mm rain, tm +11.0 C) with ZONE_R = 460 m.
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

GB.PX, GB.PY = 1080.0, 1052.0
GB.ZONE_R = 460.0
GB.PALETTE = [
    [0.28, 0.36, 0.18, 0.11, 'dry bedded red sandstone'],
    [0.54, 0.50, 0.40, 0.28, 'warm lee-steppe sandstone'],
    [0.72, 0.32, 0.13, 0.06, 'ochre iron-stained scree'],
    [0.88, 0.36, 0.33, 0.29, 'granite and gneiss'],
    [1.01, 0.11, 0.11, 0.13, 'dark slate'],
]
GB.SITE = {
    'name': 'uintarfera',
    'label': "Uintarfera's lee valley",
    'out_rel': 'godot/data/uintarfera',
    'from': 'settlements/uintarfera/tools/bake_ground.py',
    'datum': (2350.0, 2950.0),
    'zone_grade': 0.14,
    'spring': False,
    'lakes': False,
    'zone_note': "Uintarfera's lee valley: warm BSk steppe shelf eased over 460 m for winter flock folds, ruined nuraghe knoll & winter fairground",
}

_orig_raw = GB.Ground.raw


def _uintarfera_raw(self, X, Z):
    return _orig_raw(self, X, Z) + 6.0 * np.exp(-((X / 260.0) ** 2 + (Z / 240.0) ** 2))


GB.Ground.raw = _uintarfera_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_site(out_dir):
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
            bad, _ = _write_site(tmp_dir)
            stale = []
            for k in CHECK_FILES:
                p_exp = os.path.join(tmp_dir, k)
                p_cur = os.path.join(out_dir, k)
                if not os.path.exists(p_cur) or open(p_cur, 'rb').read() != open(p_exp, 'rb').read():
                    stale.append(k)
            if bad or stale:
                print('STALE: ' + ', '.join(stale) if stale else 'FAILED')
                return 1
            print('fresh')
            return 0
    bad, meta = _write_site(out_dir)
    if bad:
        return 1
    print('baked godot/data/uintarfera: datum=%.1f m streams=%d' % (
        meta['datum_m'], len(meta.get('streams_lines', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
