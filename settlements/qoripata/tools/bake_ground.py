#!/usr/bin/env python3
"""Qoripata's silver-smelter ground, baked once as data for Godot (settlements/qoripata/PLAN.md Stage Q1):

    python settlements/qoripata/tools/bake_ground.py            # write godot/data/qoripata/ground.json and the grids
    python settlements/qoripata/tools/bake_ground.py --check    # bake again and fail if the written files differ

Imports Guari's megabreccia bake (settlements/guari/tools/bake_ground.py) on Qoripata's southern bench seat
(scale model 5.1 px 1097,919, ~3,408 m, Dfb, ~350 mm, mean +7.5 C) with ZONE_R = 520 m and a gentle +14 m
shelf crown at the center so drainage skirts the Silver Plaza and downwind Blowpipe Smelters' Quarter cleanly.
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

GB.PX, GB.PY = 1097.0, 919.0
GB.ZONE_R = 520.0
GB.SITE = {
    'name': 'qoripata',
    'label': "Qoripata's silver terrace",
    'out_rel': 'godot/data/qoripata',
    'from': 'settlements/qoripata/tools/bake_ground.py',
    'datum': (3150.0, 3650.0),
    'zone_grade': 0.13,
    'spring': False,
    'lakes': True,
    'zone_note': "Qoripata's silver-smelting bench: gentle +14 m shelf crown with relief eased over 520 m for the 2.1k town, Silver Plaza, downwind Blowpipe Smelters' Quarter & South Izani Tollhouse",
}

_orig_raw = GB.Ground.raw


def _qoripata_raw(self, X, Z):
    # Subtle +14 m silver-bearing limestone shelf crown so runoff skirts the central plaza rim
    return _orig_raw(self, X, Z) + 14.0 * np.exp(-((X / 280.0) ** 2 + (Z / 260.0) ** 2))


GB.Ground.raw = _qoripata_raw

CHECK_FILES = ('ground.json', 'near.bin', 'mid.bin', 'wide.bin', 'near_wet.bin', 'mid_wet.bin', 'near_clim.bin', 'mid_clim.bin', 'wide_clim.bin')


def _write_qoripata(out_dir):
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
            bad, _ = _write_qoripata(tmp_dir)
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
    bad, meta = _write_qoripata(out_dir)
    if bad:
        return 1
    print('baked godot/data/qoripata: datum=%.1f m lakes=%d streams=%d' % (
        meta['datum_m'], len(meta.get('lakes', [])), len(meta.get('streams_lines', []))
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
