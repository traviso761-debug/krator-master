#!/usr/bin/env python3
"""Samarfera's summer-fair basin ground, baked once as data for Godot (Stage S1):

    python settlements/samarfera/tools/bake_ground.py
    python settlements/samarfera/tools/bake_ground.py --check

Imports Guari's bake at (1094, 990) (~3,350 m Dfb, ~345 mm rain, tm +8.0 C) with ZONE_R = 460 m.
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

GB.PX, GB.PY = 1094.0, 990.0
GB.ZONE_R = 460.0
GB.PALETTE = [
    [0.28, 0.34, 0.16, 0.10, 'bedded red sandstone'],
    [0.52, 0.46, 0.38, 0.28, 'pale buff sandstone'],
    [0.70, 0.30, 0.11, 0.05, 'rust: iron-stained sandstone'],
    [0.88, 0.34, 0.32, 0.29, 'granite and gneiss'],
    [1.01, 0.10, 0.10, 0.12, 'dark slate'],
]
GB.SITE = {
    'name': 'samarfera',
    'label': "Samarfera's summer fair basin",
    'out_rel': 'godot/data/samarfera',
    'from': 'settlements/samarfera/tools/bake_ground.py',
    'datum': (3050.0, 3650.0),
    'zone_grade': 0.14,
    'spring': False,
    'lakes': False,
    'zone_note': "Samarfera's summer fair basin: broad crest meadow eased over 460 m for the market village, folds & summer fairground",
}

_orig_raw = GB.Ground.raw


def _samarfera_raw(self, X, Z):
    return _orig_raw(self, X, Z) + 6.0 * np.exp(-((X / 260.0) ** 2 + (Z / 240.0) ** 2))


GB.Ground.raw = _samarfera_raw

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
    print('baked godot/data/samarfera: datum=%.1f m lakes=%d streams=%d' % (
        meta['datum_m'], len(meta.get('lakes', [])), len(meta.get('streams_lines', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
