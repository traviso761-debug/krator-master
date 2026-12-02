#!/usr/bin/env python3
"""Tiguantin Viejo's site ground, baked once as data for Godot (settlements/tiguantin-viejo/PLAN.md stage V1).

    python settlements/tiguantin-viejo/tools/bake_ground.py            # write godot/data/tiguantin-viejo/ground.json and the grids
    python settlements/tiguantin-viejo/tools/bake_ground.py --check    # bake again and fail if the written files differ

Guari's bake (settlements/guari/tools/bake_ground.py, imported, not copied: the megabreccia, the three rings, the streams and the
lagunas, the wet field, the climate and the rock) on Viejo's site: scale model 5.1 px 1093,860 (edit 43, the owner: "Move viejo to
cloud forest"), 2,682 m on the plateau's wet western face, Cfa, 4,000 mm. The frame: metres east (x) and south (z) of Viejo's
pin. The town's ground (450 m round the pin) keeps the face's own fall, its slump blocks eased as Guari's basin's are, so the
terraces step down a slope and no scarp crosses them. No spring is sought: the face streams with water.
"""
import importlib.util, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
spec = importlib.util.spec_from_file_location('guari_bake', os.path.join(ROOT, 'settlements', 'guari', 'tools', 'bake_ground.py'))
GB = importlib.util.module_from_spec(spec)
spec.loader.exec_module(GB)

GB.PX, GB.PY = 1093.0, 860.0
GB.ZONE_R = 450.0
GB.SITE = {'name': 'tiguantin-viejo', 'label': "Tiguantin Viejo's pin", 'out_rel': 'godot/data/tiguantin-viejo',
           'from': 'settlements/tiguantin-viejo/tools/bake_ground.py', 'datum': (2400.0, 3000.0), 'zone_grade': 0.30,
           'spring': False, 'lakes': False,
           'zone_note': "the town's ground on the wet face: the slump blocks eased, the face's own fall kept (the terraces step down it)"}

if __name__ == '__main__':
    GB.main(sys.argv[1:])
