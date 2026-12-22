#!/usr/bin/env python3
"""Where Greater Xanadu's already-built places and the roads between them stand in the drawn world
(openworld/xanadu-sphere/PLAN-SE-EXPANSION.md, "The placed sites"; read by godot/xanadu/xa_placed_sites_mount.gd):

    python godot/tools/bake_gx_placed.py            write godot/data/gx-placed/places.json
    python godot/tools/bake_gx_placed.py --check    compare it with the sources, and check it (with negatives)

The scale model's pixels (godot/data/catch-bowl/meta.json: the stops, the bothies, the outlaws, the routes) go through the
same forward map the SE expansion's pins went through (tools/bake_se_expansion.py), to the sphere's drawn metres. No GPU.
The Rangers know of no trail to Hub 01 and none is written (the owner: "There is no trail towards hub 01").
"""
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
sys.path.insert(0, os.path.join(REPO, 'openworld', 'xanadu-sphere', 'tools'))
import numpy as np  # noqa: E402

META = os.path.join(REPO, 'godot', 'data', 'catch-bowl', 'meta.json')
OUT = os.path.join(REPO, 'godot', 'data', 'gx-placed', 'places.json')
# the routes drawn: the Rangers' three (to the kept wayhouses) and the highways that reach Mantis, Solta and pass Esper
ROUTES = {'gate.west': 'trail', 'gate.northeast': 'trail', 'gate.southeast': 'trail',
          'net.75': 'highway', 'net.110': 'highway'}
HUB = 'sodpa02bfv'


def bake():
    import bake_se_expansion as B
    W = B.BC.world(B.K)
    idx = B.gx_index()
    have = {tuple(t[:2]) for t in idx['tile']['list']}

    def fwd(px, py):
        x, z = B.px_to_real(float(px), float(py))
        d = W.forward(np.array([x]), np.array([z]))
        return [round(float(d[0, 0]), 1), round(float(d[1, 0]), 1)]

    def on_tile(p):
        return (math.floor(p[0] / B.TILE), math.floor(p[1] / B.TILE)) in have

    m = json.load(open(META, encoding='utf-8'))
    camps = []
    for r in m['stops']:
        if r['id'].startswith('gate.'):
            camps.append({'key': r['id'], 'kind': 'wayhouse', 'name': r['name'], 'at': fwd(r['px'], r['py'])})
        elif r['id'] == 'rangers.last_cairn':
            camps.append({'key': r['id'], 'kind': 'cairn', 'name': r['name'], 'at': fwd(r['px'], r['py'])})
    for r in m['bothies']:
        camps.append({'key': r['id'], 'kind': 'bothy', 'name': 'An unkept bothy', 'at': fwd(r['px'], r['py'])})
    for o in m['outlaws']:
        camps.append({'key': o['id'], 'kind': 'outlaw_hq', 'name': o['name'], 'at': fwd(*o['hq_px'])})
        for i, s in enumerate(o['subs_px']):
            camps.append({'key': '%s.sub%d' % (o['id'], i), 'kind': 'outlaw_camp', 'name': o['name'], 'at': fwd(*s)})
    roads = []
    for r in m['routes']:
        if r['id'] in ROUTES:
            roads.append({'id': r['id'], 'cls': ROUTES[r['id']], 'pts': [fwd(*p) for p in r['px']]})
    hub = next(s for s in m['sites'] if s['id'] == HUB)
    return {'format': 'krator-gx-placed', 'version': 1, 'frame': 'the sphere\'s drawn metres, x east, z south',
            'from': 'godot/data/catch-bowl/meta.json', 'camps': camps, 'roads': roads}, on_tile, fwd(hub['px'], hub['py'])


def seg_d(p, a, b):
    ax, az = b[0] - a[0], b[1] - a[1]
    t = max(0.0, min(1.0, ((p[0] - a[0]) * ax + (p[1] - a[1]) * az) / max(ax * ax + az * az, 1e-9)))
    return math.hypot(p[0] - a[0] - t * ax, p[1] - a[1] - t * az)


def check(doc, on_tile, hub):
    bad = []
    off = [c['key'] for c in doc['camps'] if not on_tile(c['at'])]
    if off:
        bad.append('off the baked tiles: %s' % off)
    for r in doc['roads']:
        if not all(on_tile(p) for p in r['pts']):
            bad.append('%s leaves the baked tiles' % r['id'])
    d = min(seg_d(hub, r['pts'][i], r['pts'][i + 1]) for r in doc['roads'] for i in range(len(r['pts']) - 1))
    if d < 5000:
        bad.append('a road comes within %.0f m of the hidden ruin' % d)
    return bad, d


def main():
    doc, on_tile, hub = bake()
    bad, d = check(doc, on_tile, hub)
    worse = json.loads(json.dumps(doc))
    worse['roads'][0]['pts'].append(hub)
    worse['camps'][0]['at'] = [9e6, 9e6]
    if len(check(worse, on_tile, hub)[0]) < 2:
        bad.append('the check missed a planted road to the ruin or a camp off the tiles')
    text = json.dumps(doc, ensure_ascii=False, separators=(',', ':')) + '\n'
    if '--check' in sys.argv:
        if not os.path.exists(OUT) or open(OUT, encoding='utf-8').read() != text:
            bad.append('places.json is behind its sources: run this without --check')
    else:
        with open(OUT, 'w', encoding='utf-8', newline='\n') as fh:
            fh.write(text)
    print('%d camps, %d roads, nearest road to the ruin %.1f km' % (len(doc['camps']), len(doc['roads']), d / 1000))
    for b in bad:
        print('FAIL ', b)
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
