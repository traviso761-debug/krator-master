#!/usr/bin/env python3
"""How much of a standard view is missing from its picture, because a zone that the game would draw there was not built for it.

    python3 godot/sanctum/tools/view_miss.py <dump_tris dir> <views.json> <shown.json> [--least=0.5] [--only=text,...] [--grid=96x54]

`shown.json` is written by tools/view_zones.gd (which zones the game shows from every view's eye), the triangles by tools/dump_tris.gd. For each view of which `build` leaves out
a zone that is shown there, lines of sight go out through the whole picture, once with everything the game draws: a line says which share of them ends on something of a zone that
is not in `build`, and which stuffs those are; a view with a dash before it misses less than `--least` per cent. Doors stand open in this. No lane; half a minute to two minutes a view.
"""
import sys
import os
import json
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import peep


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict((a[2:].split('=', 1) + ['1'])[:2] for a in sys.argv[1:] if a.startswith('--'))
    if len(args) < 3:
        sys.exit(__doc__)
    d = args[0]
    views = json.load(open(args[1], encoding='utf-8'))
    shown = json.load(open(args[2], encoding='utf-8'))
    fr = peep.frames(d)
    W, H = map(int, opt.get('grid', '96x54').split('x'))
    only = [q for q in opt.get('only', '').split(',') if q]
    first = sorted(fr)[0]      # (everything in this one's axes; the eye is given in the world's)
    B0, o0 = fr[first]
    inv = np.linalg.inv(B0)
    have = {}
    for v in views:
        if only and not any(q in v['name'] for q in only):
            continue
        built = v.get('build', '').split(',')
        away = [z for z in shown.get(v['name'], []) if z not in built and z in fr]
        if not away:
            continue
        zones = [z for z in shown[v['name']] if z in fr]
        for z in list(have):
            if z not in zones:
                del have[z]      # (the triangles of a great house do not all fit)

        def of(zs):
            for z in zs:
                if z not in have:
                    have[z] = [(row, z, vv, ix, places) for row, vv, ix, places in peep.surfaces(d, z, first, fr, False, True)]
            return [q for z in zs for q in have[z]]
        eye = (np.array(v['eye'], float) - o0) @ inv
        at = (np.array(v['at'], float) - o0) @ inv
        # first with nothing but what is left out: where that covers next to nothing, whatever stands before it need not be asked
        R = of(away)
        best, who, _, _, _ = peep.cast(R, eye, at, float(v.get('fov', 70)), W, H, 16.0 / 9.0, True)
        most = 100.0 * float((who >= 0).sum()) / (W * H)
        if most < float(opt.get('least', 0.5)):
            print('  -      %-36s has nothing of %s before it' % (v['name'], ','.join(away)), flush=True)
            continue
        R = of(zones)
        best, who, _, _, _ = peep.cast(R, eye, at, float(v.get('fov', 70)), W, H, 16.0 / 9.0, True)
        by = {}
        for i in np.nonzero(who >= 0)[0]:
            row, z = R[who[i]][:2]
            if z in away:
                e = by.setdefault('%s@%s' % (row['key'] or row['name'], z), [0, 1e9])
                e[0] += 1
                e[1] = min(e[1], 1.0 / best[i])
        n = sum(e[0] for e in by.values())
        share = 100.0 * n / (W * H)
        if share >= float(opt.get('least', 0.5)):
            print('%5.1f %%  %-36s built for %-24s misses %s: %s' % (share, v['name'], v.get('build', ''), ','.join(sorted(set(k.split('@')[1] for k in by))),
                  '; '.join('%s %.1f%% from %.1f m' % (k, 100.0 * e[0] / (W * H), e[1]) for k, e in sorted(by.items(), key=lambda q: -q[1][0])[:4])), flush=True)
        else:
            print('  -      %-36s %.1f %% of %s' % (v['name'], share, ','.join(away)), flush=True)


if __name__ == '__main__':
    main()
