#!/usr/bin/env python3
"""python3 tools/add_children.py <male|female> <dir of children.npz> [--pieces <dir> ...] [--report <json>]

Adds the child ages (CHILDREN.md; tools/children.py) to a body's kit without a whole build, from what
`blender -b --python tools/mpfb_build.py -- <body> <dir> --children` recorded: MPFB2's own age macro at 4, 8 and 12, the
body and every item of the children's wardrobe refitted by MPFB itself (no nearest-skin transfer: a loose skirt's hem
is MPFB's).
- data/mpfb_<body>/kit.json and its Godot copy: the targets child:<age> (after the targets there are, or in their own
  place again on a rerun), the joints they move (morph_joints: the joints by name, the second pair of arms as the first),
  kit.morph.child ([[age, target, head, hips]]: children.knots) and child: true on each wardrobe item it fitted;
- data/mpfb_<body>/skeleton.json and its Godot copy: each collider's radius change at each child target (dr), measured
  by make_mpfb.colliders as every other target's: without it bodyFix holds a 4-year-old's arms out from a man's trunk;
- the pieces (core/charactermodels/pieces/mpfb_<body> and godot/data/characters/pieces/mpfb_<body> by default):
  base.morph.bin and base.gshapes.bin (skin, brows, lashes, eyes) and each wardrobe item's .morph.bin and .gshapes.bin.
  Each file is written whole as a new file (a hard link to another checkout's pieces is left as it was); its other
  targets keep their bytes.
A piece is checked first: the base's rest positions must be the Blender adult's (2 mm); an item's must be MPFB's fit
for at least 80% of its vertices (make_mpfb.py settles some afterwards), else it is left out and reported (a piece built
from another version of its garment has another vertex order). A vertex the piece moved after the fit (make_mpfb's
settle, pins, a fringe or collar laid down) takes the deltas of the nearest vertex still on the fit (by the piece's rest):
MPFB's own deltas there are for a shape the piece no longer has, and on the Beast Riders' fringed shirt they stood its
collar up at 8 (CHILDREN.md). Then rerun
godot/tools/godot_native_garments/merge_native_overlay.py: Godot reads the skin's shapes from base_godot_native.gshapes.bin.
"""
import json
import os
import sys

import numpy as np
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(HERE, 'tools'))
import add_expressions as AE  # noqa: E402
import children as CH  # noqa: E402
import glbio  # noqa: E402
import make_mpfb as MM  # noqa: E402
import mods  # noqa: E402

REPO = os.path.dirname(os.path.dirname(HERE))
TOL = 0.002


def kit_children(path, names, rows_of, knots_of, fitted):
    """the targets, their joints, the knots and the wardrobe flags into one kit.json; returns {target name: index}"""
    kit = json.load(open(path, encoding='utf-8'))
    M = kit['morph']
    idx = {}
    for t in names:
        if t not in M['targets']:
            M['targets'].append(t)
        idx[t] = M['targets'].index(t)
        rows = rows_of(t)
        if rows:
            M['morph_joints'][str(idx[t])] = rows
        else:
            M['morph_joints'].pop(str(idx[t]), None)
    M['child'] = knots_of(idx)
    for e in kit['items']:
        if e['id'] in fitted:
            e['child'] = True
        else:
            e.pop('child', None)
    AE.write_kit_like(path, kit)
    return idx, kit


def main():
    body, src = sys.argv[1], sys.argv[2]
    name = 'mpfb_' + body
    piece_dirs = [os.path.join(HERE, 'pieces', name), os.path.join(REPO, 'godot', 'data', 'characters', 'pieces', name)]
    if '--pieces' in sys.argv:
        piece_dirs = [a for a in sys.argv[sys.argv.index('--pieces') + 1:] if not a.startswith('--')]
    z = np.load(os.path.join(src, 'children.npz'))
    names = [str(t) for t in z['targets']]
    ages = [int(t.split(':')[1]) for t in names]
    assert tuple(ages) == tuple(CH.AGES), (ages, CH.AGES)
    always = [str(a) for a in z['always']]
    items = [str(i) for i in z['items']]
    report = {'body': body, 'targets': names, 'left_out': {}, 'fitted': []}

    # which pieces are the Blender adult's mesh (checked in the first pieces folder; the others are the same files)
    pd0 = piece_dirs[0]
    rest = AE.glb_rest(os.path.join(pd0, 'base.glb'))
    key_of = {}
    for nm, mats, R, used in rest:
        k = 'base' if nm == 'Human' else '_always%d' % always.index(nm) if nm in always else None
        if k is None:
            continue
        err = float(np.abs(R[used] - z['p_' + k][used]).max())
        assert err < TOL, 'the base (%s) is not the Blender adult: %.1f mm off' % (nm, err * 1000)
        key_of[tuple(mats)] = k
    fitted = []
    moved = {}                 # item -> (Blender indices off the fit, the on-fit index each takes its deltas from)
    for iid in items:
        g = os.path.join(pd0, iid + '.glb')
        if not os.path.exists(g):
            report['left_out'][iid] = 'no piece'
            continue
        P = z['p_' + iid]
        bad = None
        for nm, mats, R, used in AE.glb_rest(g):
            if used.max() >= len(P):
                bad = 'vertex %d past the fitted mesh (%d)' % (used.max(), len(P))
                break
            # the same vertex order: most vertices where MPFB fitted them (make_mpfb.py's settle, pins and fringes move some
            # afterwards; their deltas are still MPFB's)
            near = float((np.linalg.norm(R[used] - P[used], axis=1) < TOL).mean())
            if near < 0.8:
                bad = 'only %.0f%% of its vertices on the fitted mesh' % (near * 100)
                break
        if bad:
            report['left_out'][iid] = bad
            continue
        fitted.append(iid)
        Rall = np.full_like(P, np.nan)
        for nm, mats, R, used in AE.glb_rest(g):
            Rall[used] = R[used]
        have = ~np.isnan(Rall[:, 0])
        off = have & (np.linalg.norm(np.nan_to_num(Rall) - P, axis=1) >= TOL)
        on = np.flatnonzero(have & ~off)
        if off.any() and len(on):
            _, k = cKDTree(Rall[on]).query(Rall[off])
            moved[iid] = (np.flatnonzero(off), on[k])
            report.setdefault('moved', {})[iid] = int(off.sum())
    report['fitted'] = fitted

    # the kits
    skel_path = os.path.join(HERE, 'data', name, 'skeleton.json')
    skel = json.load(open(skel_path, encoding='utf-8'))
    J = {j['name']: i for i, j in enumerate(skel['joints'])}
    bones = [glbio.short(str(b)) for b in z['bones']]
    alias = [(J[mods.lower(bn)], k) for k, bn in enumerate(bones) if mods.lower(bn) in J and mods.lower(bn) != bn]

    def rows_of(t):
        ti = names.index(t)
        D = z['d_joints'][ti]
        rows = [[J[bn]] + [round(float(x), 5) for x in D[k]] for k, bn in enumerate(bones) if bn in J and np.abs(D[k]).max() > 1e-4]
        rows += [[i] + [round(float(x), 5) for x in D[k]] for i, k in alias if np.abs(D[k]).max() > 1e-4]
        return rows
    idx = None
    for kp in (os.path.join(HERE, 'data', name, 'kit.json'), os.path.join(REPO, 'godot', 'data', 'characters', name, 'kit.json')):
        if os.path.exists(kp):
            i2, kit = kit_children(kp, names, rows_of, lambda ix: CH.knots(ages, [ix[t] for t in names], z['p_base'], z['d_base'],
                                                                           z['p_joints'], z['d_joints'], z['bones']), set(fitted))
            assert idx is None or idx == i2, 'the two kit.json copies disagree on target order'
            idx = i2
    report['indices'] = idx

    # the colliders' dr at each child target, as make_mpfb.colliders measures every target's
    rig = MM.mp.load(os.path.join(pd0, 'base.glb'))
    cols = MM.colliders(rig, {n: i for i, n in enumerate(rig.joints)}, os.path.join(pd0, 'base.glb'),
                        {'targets': z['targets'], 'bones': z['bones'], 'd_base': z['d_base'], 'd_joints': z['d_joints']})
    for sp in (skel_path, os.path.join(REPO, 'godot', 'data', 'characters', name, 'skeleton.json')):
        if not os.path.exists(sp):
            continue
        sk = json.load(open(sp, encoding='utf-8'))
        assert len(cols) == len(sk['colliders'])
        for c0, c1 in zip(sk['colliders'], cols):
            assert c0['a'] == c1['a'] and c0['b'] == c1['b'] and abs(c0['r'] - c1['r']) < 2e-3, (c0, c1)
            dr = c0.setdefault('dr', {})
            for t in names:
                dr.pop(str(idx[t]), None)
            dr.update({str(idx[names[int(t)]]): v for t, v in c1.get('dr', {}).items()})
        AE.write_kit_like(sp, sk)

    # the pieces
    for pd in piece_dirs:
        if not os.path.isdir(pd):
            print('no pieces at', pd)
            continue
        base_glb = os.path.join(pd, 'base.glb')
        k_of = lambda mats: key_of.get(tuple(mats)) or next((v for kk, v in key_of.items()
                                                              if kk[:len(mats)] == tuple(mats) or tuple(mats)[:len(kk)] == kk), None)
        for t in names:
            ti, n = idx[t], names.index(t)

            def base_d(mats, n=n):
                k = k_of(mats)
                return None if k is None else z['d_' + k][n].astype(float)
            p = os.path.join(pd, 'base.morph.bin')
            if os.path.exists(p):
                AE.write_new(p, AE.kmr_add(open(p, 'rb').read(), base_d, ti))
            p = os.path.join(pd, 'base.gshapes.bin')
            if os.path.exists(p):
                AE.write_new(p, AE.gsh_add(open(p, 'rb').read(), base_glb, base_d, ti))
            for iid in fitted:
                def item_d(mats, iid=iid, n=n):
                    d = z['d_' + iid][n].astype(float)
                    if iid in moved:
                        d[moved[iid][0]] = d[moved[iid][1]]
                    return d
                g = os.path.join(pd, iid + '.glb')
                mp = os.path.join(pd, iid + '.morph.bin')
                if os.path.exists(mp):
                    AE.write_new(mp, AE.kmr_add(open(mp, 'rb').read(), item_d, ti))
                gp = os.path.join(pd, iid + '.gshapes.bin')
                if os.path.exists(gp) and os.path.exists(g):
                    AE.write_new(gp, AE.gsh_add(open(gp, 'rb').read(), g, item_d, ti))
            print(name, pd, t, '-> target', ti, '; the base and', len(fitted), 'items')
    if report['left_out']:
        print('LEFT OUT', json.dumps(report['left_out'], indent=1))
    if '--report' in sys.argv:
        with open(sys.argv[sys.argv.index('--report') + 1], 'w', encoding='utf-8', newline='\n') as f:
            json.dump(report, f, indent=1)


if __name__ == '__main__':
    main()
