#!/usr/bin/env python3
"""Kallpamarca's northern bench ground, baked once as data for Godot (Stage K1):

    python settlements/kallpamarca/tools/bake_ground.py            # write godot/data/kallpamarca/ground.json and the grids
    python settlements/kallpamarca/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's megabreccia bake (settlements/guari/tools/bake_ground.py) on Kallpamarca's wet northern bench
(scale model 5.1 px 1097,832, ~3,537 m Dfb, 1,067 mm rain, tm +7.0 C) with ZONE_R = 540 m and
a gentle +8 m central bench crown so town lanes and Northern Huaca plaza drain cleanly.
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

GB.PX, GB.PY = 1097.0, 832.0
GB.ZONE_R = 540.0
GB.SITE = {
    'name': 'kallpamarca',
    'label': "Kallpamarca's northern bench",
    'out_rel': 'godot/data/kallpamarca',
    'from': 'settlements/kallpamarca/tools/bake_ground.py',
    'datum': (3250.0, 3850.0),
    'zone_grade': 0.14,
    'spring': True,
    'lakes': True,
    'zone_note': "Kallpamarca's northern bench: gentle +8 m crown with relief eased over 540 m for the 2.8k town, Northern Huaca, Pasture Gate & charcoal yards",
}

_orig_raw = GB.Ground.raw


def _kallpamarca_raw(self, X, Z):
    return _orig_raw(self, X, Z) + 8.0 * np.exp(-((X / 280.0) ** 2 + (Z / 260.0) ** 2))


GB.Ground.raw = _kallpamarca_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_kallpamarca(out_dir):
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
            bad, _ = _write_kallpamarca(tmp_dir)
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
    bad, meta = _write_kallpamarca(out_dir)
    if bad:
        return 1
    print('baked godot/data/kallpamarca: datum=%.1f m lakes=%d streams=%d springs=%d' % (
        meta['datum_m'], len(meta.get('lakes', [])), len(meta.get('streams_lines', [])), len(meta.get('springs', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
