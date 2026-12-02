#!/usr/bin/env python3
"""Furtxa's iron-crest ground, baked once as data for Godot (Stage F1):

    python settlements/furtxa/tools/bake_ground.py            # write godot/data/furtxa/ground.json and the grids
    python settlements/furtxa/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's bake (settlements/guari/tools/bake_ground.py) on Furtxa's crest iron works pin
(scale model 5.1 px 1038,1024, ~3,652 m, ~628 mm rain, tm +5.0 C) with Hill Talei sedimentary
sandstone, rich iron-ore (180/255), and granite lithology.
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

GB.PX, GB.PY = 1038.0, 1024.0
GB.ZONE_R = 440.0
GB.PALETTE = [
    [0.24, 0.34, 0.16, 0.10, 'bedded red sandstone'],
    [0.44, 0.46, 0.38, 0.28, 'pale buff sandstone'],
    [0.74, 0.30, 0.10, 0.045, 'rust: rich Furtxa iron-ore beds'],
    [0.90, 0.34, 0.32, 0.29, 'granite and gneiss'],
    [1.01, 0.10, 0.10, 0.12, 'dark slate'],
]
GB.SITE = {
    'name': 'furtxa',
    'label': "Furtxa's iron crest",
    'out_rel': 'godot/data/furtxa',
    'from': 'settlements/furtxa/tools/bake_ground.py',
    'datum': (3350.0, 3950.0),
    'zone_grade': 0.16,
    'spring': False,
    'lakes': False,
    'zone_note': "Furtxa's crest iron works: relief eased over 440 m for the wind-bloomeries, cyclopean nuraghe, burdinola forges & Tumak cliff-tomb spur",
}

_orig_raw = GB.Ground.raw


def _furtxa_raw(self, X, Z):
    return _orig_raw(self, X, Z) + 6.0 * np.exp(-((X / 240.0) ** 2 + (Z / 220.0) ** 2))


GB.Ground.raw = _furtxa_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_furtxa(out_dir):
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
            bad, _ = _write_furtxa(tmp_dir)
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
    bad, meta = _write_furtxa(out_dir)
    if bad:
        return 1
    print('baked godot/data/furtxa: datum=%.1f m streams=%d' % (
        meta['datum_m'], len(meta.get('streams_lines', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
