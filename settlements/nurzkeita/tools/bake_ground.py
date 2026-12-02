#!/usr/bin/env python3
"""Nurzkeita's north-gate pass ground, baked once as data for Godot (Stage N1):

    python settlements/nurzkeita/tools/bake_ground.py
    python settlements/nurzkeita/tools/bake_ground.py --check

Imports Guari's bake at (1084, 954) (~2,532 m wet Cfa pass above Talia) with ZONE_R = 400 m and
a localized Gaussian pass-saddle shelf carve on GB.Ground.base so the steep 0.316 model grade
flattens into a natural mountain-pass market saddle inside the village core.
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

GB.PX, GB.PY = 1084.0, 954.0
GB.ZONE_R = 400.0
GB.PALETTE = [
    [0.24, 0.32, 0.16, 0.11, 'bedded wet sandstone'],
    [0.48, 0.44, 0.36, 0.27, 'pale buff sandstone'],
    [0.68, 0.28, 0.11, 0.05, 'rust: iron-stained scarp rock'],
    [0.86, 0.32, 0.31, 0.28, 'granite and gneiss'],
    [1.01, 0.09, 0.09, 0.11, 'dark wet slate'],
]
GB.SITE = {
    'name': 'nurzkeita',
    'label': "Nurzkeita's north-gate pass",
    'out_rel': 'godot/data/nurzkeita',
    'from': 'settlements/nurzkeita/tools/bake_ground.py',
    'datum': (2150.0, 2900.0),
    'zone_grade': 0.28,
    'spring': False,
    'lakes': False,
    'zone_note': "Nurzkeita's north-gate pass saddle: localized mountain-pass shelf between Talia's scarp and the night road to Guari",
}

_orig_base = GB.Ground.base


def _nurzkeita_base(self, X, Z):
    base0 = float(_orig_base(self, 0.0, 0.0))
    w = 0.84 * np.exp(-((X / 360.0) ** 2 + (Z / 360.0) ** 2))
    return _orig_base(self, X, Z) * (1.0 - w) + base0 * w


GB.Ground.base = _nurzkeita_base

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
    print('baked godot/data/nurzkeita: datum=%.1f m streams=%d' % (
        meta['datum_m'], len(meta.get('streams_lines', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
