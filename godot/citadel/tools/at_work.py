#!/usr/bin/env python3
"""Has whoever works something under the hands?  python3 at_work.py [room prefix ...]   (needs numpy)

A cook stirred the air beside a table for a week before a picture showed it. For every place of data/walk.json at which somebody stirs, kneads, mends, writes, paints,
turns a crank ... this takes where the hands and what they hold are in that movement (measured from data/folk/, in metres before and over the feet) and asks what is DRAWN there:
the faces dumped by tools/drawn.gd into $CITADEL_RAW/drawn/<zone>.bin/.json (renew them first: they are only as good as they are new).
Prints the places at which there is nothing, and what the nearest thing under the hands is. Exits 1 if there are any that ALLOWED does not name."""
import collections, json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(os.environ.get('CITADEL_RAW', os.path.join(HERE, 'raw')), 'drawn')

# movement: how it is looked for, the points (to the left, before one), from which height down, what height will do; or the points (left, up, before) of which one must have something near;
# or the floor that must be free: (left from, to, before one from, to), and what may lie on it
WORK = {
    'stir':  ('down', [(0, .66), (-.07, .62), (.07, .62), (0, .56)], 1.02, (.30, 1.00)),
    'knead': ('down', [(-.09, .40), (.10, .42), (0, .46)], 1.32, (.60, 1.18)),
    'tend':  ('down', [(-.12, .45), (.08, .46), (.16, .47), (0, .42)], 1.10, (.72, 1.04)),
    'mend':  ('near', [(-.16, .36, .52), (.25, .43, .65), (0, .55, .72), (0, .30, .75)], .24, None),
    'paint': ('near', [(-.08, 1.32, .72), (-.08, 1.05, .70), (0, 1.60, .72), (0, 1.0, .95), (0, 1.35, .95), (0, .85, .70)], .27, None),
    'crank': ('near', [(-.23, 1.43, .49), (.23, 1.29, .44), (0, 1.15, .52), (0, .95, .50)], .24, None),
    'draw':  ('near', [(0, 1.17, .42), (0, .95, .45), (0, 1.45, .42)], .25, None),
    'peer':  ('near', [(0, 1.45, .40), (.15, 1.38, .42), (-.15, 1.38, .42)], .22, None),
    'strike': ('near', [(0, 1.2, .9), (0, .9, .9), (0, 1.4, 1.1), (0, .7, .9)], .40, None),
    'beat':  ('near', [(-.1, 1.0, .75), (-.1, 1.4, .75), (0, .7, .8), (0, 1.2, 1.0)], .40, None),
    'write': ('down', [(-.10, .66), (.02, .66), (.15, .63)], 1.22, (.68, .96)),
    'count': ('down', [(-.18, .66), (-.02, .64), (.15, .64)], 1.22, (.62, .96)),
    'weave': ('near', [(-.13, .82, .53), (0, .80, .55), (0, 1.0, .62), (0, .7, .62)], .26, None),
    'scribe': ('down', [(-.2, .30), (-.12, .40), (0, .42)], .85, (.16, .62)),
    'scour': ('free', (-.24, .28, -.45, .42), .13, None),
    'patch': ('free', (-.18, .26, .10, .82), .13, None),
}
# (what they have in hand is a person or a beast, or moves about, and so is in no dump)
ALLOWED = {('sultan.levee', 'mend')}


def faces(zone):
    """everything that is drawn in a zone, in the world's metres: (triangles, whose)"""
    J = json.load(open(os.path.join(RAW, zone + '.json')))
    D = open(os.path.join(RAW, zone + '.bin'), 'rb').read()
    M0 = np.array(J['xf']).reshape(3, 4)
    out, who = [], []
    for key, off, nv, ni, xfs in J['meshes']:
        if not ni:
            continue
        v = np.frombuffer(D, np.float32, nv * 3, off).reshape(-1, 3)
        i = np.frombuffer(D, np.int32, ni, off + nv * 12).reshape(-1, 3)
        for xf in xfs or [None]:
            p = v
            if xf is not None:
                M = np.array(xf).reshape(3, 4)
                p = v @ M[:, :3].T + M[:, 3]
            out.append((p @ M0[:, :3].T + M0[:, 3])[i].astype(np.float32))
            who += [key]
    n = [len(o) for o in out]
    return np.concatenate(out), np.repeat(np.arange(len(n)), n), who


def under(T, x, z, y0):
    """the heights of what a line straight down from (x, y0, z) goes through"""
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    d = (b[:, 2] - c[:, 2]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 2] - c[:, 2])
    d = np.where(np.abs(d) > 1e-10, d, np.nan)
    with np.errstate(invalid='ignore'):
        u = ((b[:, 2] - c[:, 2]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (z - c[:, 2])) / d
        v = ((c[:, 2] - a[:, 2]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (z - c[:, 2])) / d
        ok = (u >= -1e-4) & (v >= -1e-4) & (u + v <= 1.0001)
    y = u * a[:, 1] + v * b[:, 1] + (1 - u - v) * c[:, 1]
    y = y[ok]
    return y[y <= y0]


def nearest(T, p):
    """how far the nearest of the triangles is from a point (from nineteen points spread over each of them: near enough)"""
    if not len(T):
        return 9.0
    best = 9.0
    for u, v in ((1 / 3, 1 / 3), (1, 0), (0, 1), (0, 0), (.5, .5), (.5, 0), (0, .5), (.25, .25), (.5, .25), (.25, .5), (.75, 0), (0, .75), (.75, .25), (.25, .75), (.25, 0), (0, .25), (.1, .1), (.8, .1), (.1, .8)):
        q = T[:, 0] * u + T[:, 1] * v + T[:, 2] * (1 - u - v)
        best = min(best, float(np.sqrt(((q - p) ** 2).sum(1)).min()))
    return best


def wrong(t, x, z, floor, f, l, mv, up):
    """what is wrong with this work at this place, or None. (up: how much higher than a stool of .45 the seat is)"""
    way, P, a, b = WORK[mv]
    at = np.array([x, 0, z])
    if way == 'down':
        tops = []
        for px, pz in P:
            q = at + l * px + f * pz
            ys = under(t, q[0], q[2], floor + a + up)
            if any(b[0] <= v - floor - up <= b[1] for v in ys):
                return None
            tops.append(float(ys.max() - floor - up) if len(ys) else 0.0)
        return 'highest thing under the hands %.2f m over the floor (%.2f to %.2f would do)' % (max(tops), b[0], b[1])
    if way == 'near':
        d = min(nearest(t, np.array([x, floor + py + up, z]) + l * px + f * pz) for px, py, pz in P)
        return None if d <= a else 'nearest thing to the hands %.2f m away (%.2f would do)' % (d, a)
    top = 0.0
    for px in np.linspace(P[0], P[1], 5):
        for pz in np.linspace(P[2], P[3], 8):
            q = at + l * px + f * pz
            ys = under(t, q[0], q[2], floor + .95)
            top = max(top, float(ys.max() - floor) if len(ys) else 0.0)
    return None if top <= a else 'something %.2f m high stands where he kneels' % top


def fits(t, x, z, floor, f, l, mv, up):
    """how far he would have to go forward (or, below nought, back) for the work to be under his hands; None: nowhere near"""
    for i in range(1, 33):
        for d in (.05 * i, -.05 * i) if i < 13 else (.05 * i,):
            q = np.array([x, 0, z]) + f * d
            if wrong(t, q[0], q[2], floor, f, l, mv, up) is None:
                b = [under(t, *(q + l * px + f * pz)[[0, 2]], floor + 1.7) for px in (-.12, 0, .12) for pz in (-.14, 0, .14, .22)]      # (and there is room there for a body)
                if mv in ('scour', 'patch') or max([float(v.max()) - floor for v in b if len(v)] + [0.0]) < .30:
                    return d
    return None


def main():
    only = [a for a in sys.argv[1:] if not a.startswith('-')]
    W = json.load(open(os.path.join(HERE, '..', 'data', 'walk.json')))
    by = collections.defaultdict(list)
    for room, L in W['spots'].items():
        if only and not any(room.startswith(o) for o in only):
            continue
        for n, s in enumerate(L):
            if any(h in WORK for h in s[5].split('|')):
                by[room.split('.')[0]].append((room, n, s))
    looked, bad = 0, []
    for zone in sorted(by):
        if not os.path.exists(os.path.join(RAW, zone + '.bin')):
            print('   nothing is dumped of', zone)
            continue
        T, whose, names = faces(zone)
        lo, hi = T.min(1), T.max(1)
        for room, n, s in by[zone]:
            x, y, z, yaw, _, how, h, kind = s[:8]
            h = float(h or 0.0)
            floor = y - (h if kind == 'seat' else 0.0)
            f = np.array([math.sin(yaw), 0, math.cos(yaw)])
            l = np.array([f[2], 0, -f[0]])      # (to one's left)
            c = np.array([x, floor, z]) + f * .7
            m = (lo[:, 0] < c[0] + 1.9) & (hi[:, 0] > c[0] - 1.9) & (lo[:, 2] < c[2] + 1.9) & (hi[:, 2] > c[2] - 1.9) & (lo[:, 1] < floor + 2.2) & (hi[:, 1] > floor + .04)
            t = T[m]
            for mv in dict.fromkeys(how.split('|')):
                if kind == 'seat' and h < .34 and mv == 'write':      # (on the floor one writes on one's knee: cd_people.gd LAP)
                    mv = 'scribe'
                if mv not in WORK:
                    continue
                looked += 1
                up = (h - .45 if mv != 'scribe' else h) if kind == 'seat' else 0.0
                if kind == 'at' and mv in ('write', 'count', 'scribe'):      # (on one's feet that is a board on the arm, or a cord: cd_people.gd UP)
                    continue
                what = wrong(t, x, z, floor, f, l, mv, up)
                if what:
                    d = None if (room, mv) in ALLOWED else fits(t, x, z, floor, f, l, mv, up)
                    bad.append((room, n, mv, what + ('; %.2f m %s would do' % (abs(d), 'forward' if d > 0 else 'back') if d is not None else ''), s))
    new = [b for b in bad if (b[0], b[2]) not in ALLOWED]
    for room, n, mv, what, s in new:
        print('   %-28s %2d  %-7s %s   at (%.2f, %.2f, %.2f) yaw %.0f' % (room, n, mv, what, s[0], s[1], s[2], math.degrees(s[3])))
    print('at work: %d looked at, %d with nothing under the hands' % (looked, len(new)))
    return 1 if new else 0


if __name__ == '__main__':
    sys.exit(main())
