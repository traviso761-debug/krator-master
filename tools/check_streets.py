#!/usr/bin/env python3
"""tools/check_streets.py: the street check for every laid Godot town (World Menagerie idea M4), ratcheted.

  python tools/check_streets.py [town ...]       every laid plan under godot/data (or these, by key)
  python tools/check_streets.py --list | --write-baseline

Reads each town's laid plan (`ways` and `lots`, as godot/data/<town>/*-laid.json, town-laid.json, laid.json or
pinnacle_rock/plan.json's `town`), with no Godot. Two rules, both meant to reach zero:

  on-road   a building whose footprint (its `box` where it has one, else x, z, w x d, turned ry; w along (cos ry, -sin ry), d along (sin ry, cos ry), as
            godot/krator/street_audit.gd) reaches more than TOL_ON m into a way's carriageway (half its width). Not
            counted: gardens, water lots, bridges, gates, walk-through lots, stalls and walls; a tunnel way.
  dead-end  an open way's end that touches no other way (within max(3, half the other's width) m), stands at no lot (a
            door, gate or quay: within DOOR_M m of a footprint) and is not at the town's edge (outside the hull of the
            lots' centres, or within EDGE_M m of it). A closed ring has no ends; the first end of a `door` way is its door.

The same rules are godot/krator/street_audit.gd (`KStreetAudit.audit`), which isles/is_wards.gd calls; tests/test_street_audit
runs the two over one plan and compares counts. Keys are "<town>: on-road" and "<town>: dead-end"; the baseline is
tools/check_streets_baseline.json, and a town may not grow past it.
"""
import glob
import json
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
import ratchet  # noqa: E402

NAME = 'check_streets'
DATA = os.path.join(ROOT, 'godot', 'data')
TOL_ON = 1.0     # m a footprint may reach into the carriageway (kerb frontage)
DOOR_M = 4.0     # m from an end to a footprint that makes it a door
EDGE_M = 30.0    # m inside the lots' hull that still counts as the town's edge
TOUCH_M = 3.0
SKIP_WAY_CLS = ('tunnel',)
SKIP_LOT_KIND = ('garden', 'stall')
SKIP_LOT_CLS = ('garden', 'wall')
SKIP_LOT_FLAGS = ('garden', 'water', 'bridge', 'gate', 'walk_through')


def pts2(w):
    """(x, z) of a way's points; a 3-number point is (x, y, z), a 2-number one (x, z)."""
    out = []
    for p in w.get('pts', []):
        out.append((float(p[0]), float(p[-1])))
    return out


def is_building(L):
    if any(L.get(f) for f in SKIP_LOT_FLAGS):
        return False
    return L.get('kind') not in SKIP_LOT_KIND and L.get('cls') not in SKIP_LOT_CLS


def foot(L):
    """the lot's footprint: its `box` where it has one (a kit piece's origin, x and z, is not its middle: the Theodiga and
    Viridian lots, the hamlets'), else the lot itself"""
    b = L.get('box')
    return b if isinstance(b, dict) and all(k in b for k in ('x', 'z', 'w', 'd')) else L


def corners(L):
    L = foot(L)
    ry = float(L.get('ry', 0.0) or 0.0)
    ax = (math.cos(ry), -math.sin(ry))
    az = (math.sin(ry), math.cos(ry))
    hw, hd = float(L['w']) / 2.0, float(L['d']) / 2.0
    x, z = float(L['x']), float(L['z'])
    return [(x + ax[0] * a + az[0] * b, z + ax[1] * a + az[1] * b)
            for a, b in ((-hw, -hd), (hw, -hd), (hw, hd), (-hw, hd))]


def _cross(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])


def pt_seg(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    n = dx * dx + dz * dz
    t = 0.0 if n == 0 else max(0.0, min(1.0, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dz) / n))
    return math.hypot(p[0] - (a[0] + t * dx), p[1] - (a[1] + t * dz))


def seg_cross(a, b, c, d):
    d1, d2 = _cross(a, b, c), _cross(a, b, d)
    d3, d4 = _cross(c, d, a), _cross(c, d, b)
    return ((d1 > 0) != (d2 > 0)) and ((d3 > 0) != (d4 > 0))


def seg_seg(a, b, c, d):
    if seg_cross(a, b, c, d):
        return 0.0
    return min(pt_seg(a, c, d), pt_seg(b, c, d), pt_seg(c, a, b), pt_seg(d, a, b))


def in_poly(p, poly):
    inside = False
    n = len(poly)
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        if (a[1] > p[1]) != (b[1] > p[1]) and p[0] < (b[0] - a[0]) * (p[1] - a[1]) / (b[1] - a[1]) + a[0]:
            inside = True if not inside else False
    return inside


def seg_rect(a, b, rect):
    """how far the segment a-b is from the rectangle (0 when they cross or it lies inside)."""
    if in_poly(a, rect) or in_poly(b, rect):
        return 0.0
    return min(seg_seg(a, b, rect[i], rect[(i + 1) % 4]) for i in range(4))


def hull(points):
    pts = sorted(set(points))
    if len(pts) < 3:
        return pts
    lo, up = [], []
    for p in pts:
        while len(lo) >= 2 and _cross(lo[-2], lo[-1], p) <= 0:
            lo.pop()
        lo.append(p)
    for p in reversed(pts):
        while len(up) >= 2 and _cross(up[-2], up[-1], p) <= 0:
            up.pop()
        up.append(p)
    return lo[:-1] + up[:-1]


class Grid:
    CELL = 60.0

    def __init__(self):
        self.c = {}

    def add(self, item, lo, hi):
        for i in range(int(lo[0] // self.CELL), int(hi[0] // self.CELL) + 1):
            for j in range(int(lo[1] // self.CELL), int(hi[1] // self.CELL) + 1):
                self.c.setdefault((i, j), []).append(item)

    def near(self, lo, hi):
        seen, out = set(), []
        for i in range(int(lo[0] // self.CELL), int(hi[0] // self.CELL) + 1):
            for j in range(int(lo[1] // self.CELL), int(hi[1] // self.CELL) + 1):
                for it in self.c.get((i, j), ()):
                    if id(it) not in seen:
                        seen.add(id(it))
                        out.append(it)
        return out


def audit(plan):
    """{'on_road': [text], 'dead_ends': [text], 'buildings', 'ends'} for one plan (dict with ways, lots)."""
    ways = [w for w in plan.get('ways', []) if w.get('cls') not in SKIP_WAY_CLS and len(w.get('pts', [])) >= 2]
    lots = [L for L in plan.get('lots', []) if 'w' in L and 'd' in L]
    rects = [(L, corners(L)) for L in lots]
    seg_grid = Grid()
    wid = {}
    for wi, w in enumerate(ways):
        p = pts2(w)
        wid[wi] = float(w.get('w', 4.0))
        for k in range(len(p) - 1):
            a, b = p[k], p[k + 1]
            seg_grid.add((wi, a, b), (min(a[0], b[0]) - 20, min(a[1], b[1]) - 20), (max(a[0], b[0]) + 20, max(a[1], b[1]) + 20))
    # buildings on a road
    on_road = []
    for L, r in rects:
        if not is_building(L):
            continue
        xs, zs = [c[0] for c in r], [c[1] for c in r]
        worst = None
        for wi, a, b in seg_grid.near((min(xs), min(zs)), (max(xs), max(zs))):
            half = wid[wi] / 2.0
            depth = half - seg_rect(a, b, r)
            if depth > TOL_ON and (worst is None or depth > worst[0]):
                worst = (depth, wi)
        if worst:
            w = ways[worst[1]]
            on_road.append('%s on %s (%.1f m into a %.0f m way)' % (L.get('id', L.get('key', '?')), w.get('id') or w.get('tag') or worst[1], worst[0], wid[worst[1]]))
    # streets that end in nothing
    centres = [(float(foot(L)['x']), float(foot(L)['z'])) for L in lots if is_building(L)]
    hl = hull(centres)
    lot_grid = Grid()
    for _, r in rects:
        xs, zs = [c[0] for c in r], [c[1] for c in r]
        lot_grid.add(r, (min(xs), min(zs)), (max(xs), max(zs)))
    dead, ends = [], 0
    for wi, w in enumerate(ways):
        if w.get('closed'):
            continue
        p = pts2(w)
        for end in (0, 1):
            if str(w.get('tag', '')) == 'door' and end == 0:
                continue
            e = p[0] if end == 0 else p[-1]
            ends += 1
            touched = False
            for wj, a, b in seg_grid.near((e[0] - 1, e[1] - 1), (e[0] + 1, e[1] + 1)):
                if wj != wi and pt_seg(e, a, b) < max(TOUCH_M, wid[wj] / 2.0):
                    touched = True
                    break
            if touched:
                continue
            if any(seg_rect(e, e, r) < DOOR_M or min(pt_seg(e, r[i], r[(i + 1) % 4]) for i in range(4)) < DOOR_M
                   for r in lot_grid.near((e[0] - DOOR_M, e[1] - DOOR_M), (e[0] + DOOR_M, e[1] + DOOR_M))):
                continue
            if len(hl) >= 3:
                if not in_poly(e, hl):
                    continue
                if min(pt_seg(e, hl[i], hl[(i + 1) % len(hl)]) for i in range(len(hl))) < EDGE_M:
                    continue
            dead.append('%s end %d at %d,%d' % (w.get('id') or w.get('tag') or wi, end, e[0], e[1]))
    return {'on_road': on_road, 'dead_ends': dead, 'buildings': sum(1 for L in lots if is_building(L)), 'ends': ends}


def plans():
    """{town key: plan dict} for every laid plan under godot/data."""
    out = {}
    for f in sorted(glob.glob(os.path.join(DATA, '**', '*.json'), recursive=True)):
        n = os.path.basename(f)
        if not (n.endswith('-laid.json') or n in ('town-laid.json', 'laid.json', 'plan.json')):
            continue
        try:
            d = json.load(open(f, encoding='utf-8'))
        except (ValueError, OSError):
            continue
        o = d if isinstance(d.get('ways'), list) and isinstance(d.get('lots'), list) else d.get('town')
        if not isinstance(o, dict) or not isinstance(o.get('ways'), list) or not isinstance(o.get('lots'), list):
            continue
        rel = os.path.relpath(f, DATA).replace(os.sep, '/')
        key = rel.split('/')[0] if n in ('town-laid.json', 'laid.json', 'plan.json') else rel[:-5]
        out[key if key not in out else rel[:-5]] = o
    return out


def main(argv=None):
    argv = list(sys.argv[1:] if argv is None else argv)
    flags = [a for a in argv if a.startswith('--')]
    only = [a for a in argv if not a.startswith('--')]
    findings, detail = {}, {}
    table = []
    for town, plan in plans().items():
        if only and town not in only:
            continue
        r = audit(plan)
        for rule, items in (('on-road', r['on_road']), ('dead-end', r['dead_ends'])):
            if items:
                findings['%s: %s' % (town, rule)] = len(items)
                detail['%s: %s' % (town, rule)] = items
        table.append((town, r['buildings'], len(r['on_road']), r['ends'], len(r['dead_ends'])))
    if '--list' in flags:
        print('%-34s %9s %8s %6s %9s' % ('town', 'buildings', 'on-road', 'ends', 'dead-end'))
        for t in table:
            print('%-34s %9d %8d %6d %9d' % t)
        print('%-34s %9d %8d %6d %9d' % ('TOTAL', *[sum(x[i] for x in table) for i in (1, 2, 3, 4)]))
    return ratchet.main(NAME, findings, flags, detail, what='street fault',
                        scope=(lambda k: k.split(':')[0] in only) if only else None)


if __name__ == '__main__':
    sys.exit(main())
