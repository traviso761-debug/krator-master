#!/usr/bin/env python3
"""A map of what one meets looking straight down (or up) over a patch of a building, in letters.

    python3 godot/sanctum/tools/floor.py <dump_tris dir> <zone[,zone...]> "x0 z0 x1 z1 step lowest highest [up]" ...

Reads what tools/dump_tris.gd wrote. The first zone's own axes, x from left to right, z from top to bottom (so its north is at the top); of what lies
between the heights `lowest` and `highest` the first face met: a letter is a stuff, an exclamation mark before it says that one meets its BACK (the renderer
does not draw it: a hole), a dot is nothing at all. The legend has the heights. For a floor that should close under a doorway, a lid over a gap, the
place where two zones meet.
"""
import sys
import numpy as np
import peep
np.seterr(all='ignore')


def patch(d, zone, first, fr, lo, hi):
    out, names = [], []
    for row, v, ix, places in peep.surfaces(d, zone, first, fr, True):
        a, b = v.min(0), v.max(0)
        box = np.array([[x, y, z] for x in (a[0], b[0]) for y in (a[1], b[1]) for z in (a[2], b[2])])
        for M3, o in places:
            w = box @ M3 + o
            if (w.max(0) < lo).any() or (w.min(0) > hi).any():
                continue
            q = (v @ M3 + o)[ix]
            k = (q.max(1) >= lo).all(1) & (q.min(1) <= hi).all(1)
            if k.any():
                out.append(q[k])
                names += [((row['key'] or row['name']) + ('' if zone == first else '@' + zone), peep.kind(row))] * int(k.sum())
    return (np.concatenate(out) if out else np.zeros((0, 3, 3))), names


args = [a for a in sys.argv[1:] if not a.startswith('--')]
if len(args) < 3:
    sys.exit(__doc__)
fr = peep.frames(args[0])
zones = args[1].split(',')
for spec in args[2:]:
    s = spec.split()
    x0, z0, x1, z1, st, ylo, yhi = map(float, s[:7])
    x0, x1, z0, z1, up = min(x0, x1), max(x0, x1), min(z0, z1), max(z0, z1), 'up' in s[7:]
    Q, N = [], []
    for z in zones:
        q, n = patch(args[0], z, zones[0], fr, np.array([x0, ylo, z0]), np.array([x1, yhi, z1]))
        Q.append(q)
        N += n
    Q = np.concatenate(Q)
    print("== %s, x %g..%g (left to right), z %g..%g (top to bottom), step %g, y %g..%g, looking %s; %d faces" % (','.join(zones), x0, x1, z0, z1, st, ylo, yhi, 'up' if up else 'down', len(Q)))
    a, b, c = Q[:, 0], Q[:, 1], Q[:, 2]
    n = np.cross(b - a, c - a)                     # (clockwise seen from the front: the front's normal is its negative)
    den = (b[:, 2] - c[:, 2]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 2] - c[:, 2])
    ok = np.abs(den) > 1e-12
    leg = {}
    for z in np.arange(z0 + st / 2, z1, st):
        line = ''
        for x in np.arange(x0 + st / 2, x1, st):
            l1 = ((b[:, 2] - c[:, 2]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (z - c[:, 2])) / den
            l2 = ((c[:, 2] - a[:, 2]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (z - c[:, 2])) / den
            l3 = 1 - l1 - l2
            y = l1 * a[:, 1] + l2 * b[:, 1] + l3 * c[:, 1]
            i = np.where(ok & (l1 >= -1e-6) & (l2 >= -1e-6) & (l3 >= -1e-6) & (y >= ylo) & (y <= yhi))[0]
            if not len(i):
                line += ' .'
                continue
            face = (n[i][:, 1] > 0) if up else (n[i][:, 1] < 0)   # (of two faces in one place, a skin laid on both sides, the front one is met)
            j = i[np.argmin(y[i] - 1e-4 * face)] if up else i[np.argmax(y[i] + 1e-4 * face)]
            front = N[j][1] > 0 or ((n[j][1] > 0) if up else (n[j][1] < 0))
            e = leg.setdefault(N[j][0], [peep.LETTERS[len(leg) % 62], 1e9, -1e9])
            e[1], e[2] = min(e[1], y[j]), max(e[2], y[j])
            line += (' ' if front else '!') + e[0]
        print('%8.2f %s' % (z, line))
    print('    ' + '; '.join("%s %s %.2f..%.2f" % (e[0], k, e[1], e[2]) for k, e in leg.items()))
