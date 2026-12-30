#!/usr/bin/env python3
"""A view of a building in letters: what one sees from here, by the stuff it is made of, and where one looks at the back of a face.

    python3 godot/sanctum/tools/peep.py <dump_tris dir> <zone[,zone...]> "ex ey ez ax ay az fov [columns rows]" ... [--solid] [--open] [--most=12]

Reads what tools/dump_tris.gd wrote (no lane, some seconds a view). The eye and the point it looks at are in the first zone's own axes; the
other zones are put in their places by the dump's frames.json. A letter is a stuff; an exclamation mark before it says that one sees its BACK, which
the renderer does not draw: one looks through it. A dot is nothing at all. Under the picture stand the backs with their places, and the legend with the
distances. Glass, lattices, paper and cards are looked through. `--solid` leaves the backs out, as the renderer does, and so shows what stands behind;
`--open` leaves out the leaves of doors, which stand shut in a dump.

No picture shows a hole in a dark room, or a thing that is inside out in front of another of the same colour. This does. Two or three zones with a
wide view take a minute and a half.
"""
import sys
import os
import re
import glob
import json
import numpy as np
np.seterr(all='ignore')
HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(os.path.dirname(HERE))
LETTERS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'


def kinds():
    """what a shader lets one see: 0 its front only, 1 both sides, 2 it is looked through"""
    got = {}
    for f in glob.glob(os.path.join(GODOT, '*', 'shaders', '*.gdshader')) + glob.glob(os.path.join(GODOT, 'krator', '*', '*.gdshader')):
        code = re.sub(r'//.*', '', open(f, encoding='utf-8').read())
        got[os.path.basename(f)] = 2 if ('ALPHA' in code or 'discard' in code or 'blend_' in code) else (1 if 'cull_disabled' in code else 0)
    return got


KIND = kinds()


def kind(row):
    """a dump made since 2026-12-28 says it itself (`sides`)"""
    if 'sides' in row:
        return row['sides']
    return KIND.get(row['sh'], 2 if row['key'] == 'glass' else 0)


def frames(d):
    """zone -> (its three axes as rows, its origin), in the world"""
    out = {}
    for z, f in json.load(open(os.path.join(d, 'frames.json'))).items():
        a = np.array(f, float).reshape(4, 3)
        out[z] = (a[:3], a[3])
    return out


def surfaces(d, zone, first, fr, through=False, open_=False):
    """every surface of a zone: its row, its corners, its triangles, and the places it is drawn at as (3x3, 3) in the first zone's axes"""
    rows = json.load(open(os.path.join(d, zone + '.json')))
    data = np.memmap(os.path.join(d, zone + '.bin'), dtype=np.uint8, mode='r')
    B, o = fr[zone]
    B0, o0 = fr[first]
    inv = np.linalg.inv(B0)
    for r in rows:
        nv, ni, nt, at = r['nv'], r['ni'], r['nt'], r['off']
        if ni == 0 or (not through and kind(r) == 2) or (open_ and r.get('leaf')):
            continue
        v = np.frombuffer(data[at:at + nv * 12].tobytes(), dtype=np.float32).reshape(-1, 3)
        ix = np.frombuffer(data[at + nv * 20:at + nv * 20 + ni * 4].tobytes(), dtype=np.uint32).reshape(-1, 3)
        t = np.frombuffer(data[at + nv * 20 + ni * 4:at + nv * 20 + ni * 4 + nt * 48].tobytes(), dtype=np.float32).reshape(-1, 4, 3).astype(float)
        yield r, v, ix, [(m[:3] @ B @ inv, ((m[3] @ B + o) - o0) @ inv) for m in t]


def cast(R, eye, at, fov, W, H, asp, solid):
    """what is met first along W x H lines of sight: one over its distance (0 for nothing), which row of R, whether from behind; and the lines, and the camera's axes"""
    f = at - eye
    f /= np.linalg.norm(f)
    up = np.array([0, 1.0, 0]) if abs(f[1]) < .98 else np.array([0, 0, -1.0])
    r = np.cross(f, up)
    r /= np.linalg.norm(r)
    u = np.cross(r, f)
    th = np.tan(np.radians(fov) / 2)
    X, Y = np.meshgrid(((np.arange(W) + .5) / W * 2 - 1) * th * asp, (1 - (np.arange(H) + .5) / H * 2) * th)
    D = np.stack([X.ravel(), Y.ravel(), np.ones(W * H)]).astype(np.float32)
    C = np.stack([r, u, f])                        # world -> camera
    best = np.zeros(W * H, dtype=np.float32)
    who = -np.ones(W * H, dtype=int)
    back = np.zeros(W * H, dtype=bool)
    for ri, (row, zone, v, ix, places) in enumerate(R):
        both = kind(row) == 1
        lo, hi = v.min(0), v.max(0)
        box = np.array([[x, y, z] for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])])
        for M3, o in places:
            q = ((box @ M3 + o) - eye) @ C.T
            if (q[:, 2] <= 0.01).all() or any((s * q[:, a] > b * q[:, 2]).all() for a, b in ((0, th * asp), (1, th)) for s in (1, -1)):
                continue
            T = (((v @ M3 + o) - eye) @ C.T)[ix]
            z = T[:, :, 2]
            k = (z > 0.01).any(1)
            for a, b in ((0, th * asp), (1, th)):
                k &= ~(T[:, :, a] > b * z).all(1)
                k &= ~(-T[:, :, a] > b * z).all(1)
            T = T[k]
            if not len(T):
                continue
            nn = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
            M = np.transpose(T, (0, 2, 1)).astype(np.float64)
            g = np.abs(np.linalg.det(M)) > 1e-12
            M, nn = M[g], nn[g]
            if not len(M):
                continue
            I = np.linalg.inv(M).astype(np.float32)
            for i0 in range(0, len(I), 6000):
                J, n2 = I[i0:i0 + 6000], nn[i0:i0 + 6000]
                l3 = (J.reshape(-1, 3) @ D).reshape(len(J), 3, -1)
                near = l3.sum(1)
                near[~(l3 >= -1e-6).all(1)] = 0
                front = ~((n2.astype(np.float32) @ D) > 0)   # (clockwise is a front; the camera's axes are left-handed, so the sign turns)
                if solid and not both:
                    near[~front] = 0
                near[~front] *= 0.99997                      # (a skin laid on both sides is two faces in one place: the front one is seen)
                j = near.argmax(0)
                val = near[j, np.arange(W * H)]
                b2 = val > best
                best[b2] = val[b2]
                who[b2] = ri
                back[b2] = False if both else ~front[j, np.arange(W * H)][b2]
    return best, who, back, D, C


def view(R, zones, eye, at, fov, W, H, solid, most):
    best, who, back, D, C = cast(R, eye, at, fov, W, H, W / H * 0.5, solid)      # (a letter is twice as high as wide)
    leg = {}
    print("== %s from %s to %s, fov %g" % (','.join(zones), eye.tolist(), at.tolist(), fov))
    for y in range(H):
        line = ''
        for x in range(W):
            i = y * W + x
            if who[i] < 0:
                line += ' .'
                continue
            nm = R[who[i]][0]['key'] or R[who[i]][0]['name']
            nm += '@' + R[who[i]][1] if len(zones) > 1 else ''
            e = leg.setdefault(nm, [LETTERS[len(leg) % 62], 1e9, 0, 0])
            far = 1 / best[i]
            e[1], e[2], e[3] = min(e[1], far), max(e[2], far), e[3] + int(back[i])
            line += ('!' if back[i] else ' ') + e[0]
        print(line)
    bk = {}
    for i in np.where((who >= 0) & back)[0]:
        P = eye + (D[:, i].astype(float) / best[i]) @ C
        row, zone = R[who[i]][:2]
        e = bk.setdefault((row['name'] + '/' + row['key'] + '@' + zone, tuple(np.round(P / 0.4).astype(int))), [0, np.zeros(3)])
        e[0] += 1
        e[1] += P
    for (nm, _), (n, P) in sorted(bk.items(), key=lambda x: -x[1][0])[:most]:
        print('   back %3d  %-34s (%.2f, %.2f, %.2f)' % (n, nm, *(P / n)))
    print('  ' + '; '.join("%s %s %.1f..%.1f m" % (e[0], k, e[1], e[2]) + (" (%d back)" % e[3] if e[3] else '') for k, e in leg.items()))


if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    opt = dict((a[2:].split('=') + ['1'])[:2] for a in sys.argv[1:] if a.startswith('--'))
    if len(args) < 3:
        sys.exit(__doc__)
    fr = frames(args[0])
    zones = args[1].split(',')
    R = [(row, z, v, ix, places) for z in zones for row, v, ix, places in surfaces(args[0], z, zones[0], fr, False, 'open' in opt)]
    for spec in args[2:]:
        s = list(map(float, spec.split()))
        view(R, zones, np.array(s[:3]), np.array(s[3:6]), s[6], int(s[7]) if len(s) > 7 else 72, int(s[8]) if len(s) > 8 else 34, 'solid' in opt, int(opt.get('most', 12)))
