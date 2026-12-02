#!/usr/bin/env python3
"""Chakipunku's eastern lee-slope oasis ground, baked once as data for Godot (Stages C1):

    python settlements/chakipunku/tools/bake_ground.py            # write godot/data/chakipunku/ground.json and the grids
    python settlements/chakipunku/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's megabreccia bake (settlements/guari/tools/bake_ground.py) on Chakipunku's eastern oasis fan
(scale model 5.1 px 1170,867, ~2,366 m, Cfa oasis amidst BSk/BWk 141 mm lee escarpment) with ZONE_R = 480 m and
a gentle +10 m central oasis shelf crown so runoff skirts Salt-Fair Plaza and the Dasri Caravan Serai cleanly.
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

GB.PX, GB.PY = 1170.0, 867.0
GB.ZONE_R = 480.0
GB.SITE = {
    'name': 'chakipunku',
    'label': "Chakipunku's oasis gate",
    'out_rel': 'godot/data/chakipunku',
    'from': 'settlements/chakipunku/tools/bake_ground.py',
    'datum': (2100.0, 2650.0),
    'zone_grade': 0.14,
    'spring': True,
    'lakes': True,
    'zone_note': "Chakipunku's eastern oasis gate: gentle +10 m alluvial fan crown with relief eased over 480 m for the 1.3k town, Salt-Fair Plaza, Dasri Caravan Serai & saltpeter nitre yards",
}

_orig_raw = GB.Ground.raw


def _chakipunku_raw(self, X, Z):
    # Subtle +10 m oasis-fan shelf crown so runoff skirts Salt-Fair Plaza cleanly
    return _orig_raw(self, X, Z) + 10.0 * np.exp(-((X / 260.0) ** 2 + (Z / 240.0) ** 2))


GB.Ground.raw = _chakipunku_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_chakipunku(out_dir):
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
            bad, _ = _write_chakipunku(tmp_dir)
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
    bad, meta = _write_chakipunku(out_dir)
    if bad:
        return 1
    print('baked godot/data/chakipunku: datum=%.1f m lakes=%d streams=%d springs=%d' % (
        meta['datum_m'], len(meta.get('lakes', [])), len(meta.get('streams_lines', [])), len(meta.get('springs', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
