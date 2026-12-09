#!/usr/bin/env python3
"""core/hamlet/rooms/kit_rooms.py: each village house's ground storey as the Godot kit packs draw it -> kit-rooms.json.

The village houses are the Xanadu and Qiblai kits' pieces (core/hamlet's Xanadu row; godot/oidong/ov_village.gd's mix). The
packs (godot/data/kits/<kit>.glb.json, made by tools/kit_pack.py; git-ignored) carry each piece's `lighting`: its interior
box, the floor's height (habY0), the storeys' fixtures (floorY, ceilY) and its doors (portals). This writes, for every
piece in KEYS, the ground storey in the piece's own frame (origin at its plot centre on the ground, +z the front):

    { key: { kit, open, box: [x0, z0, x1, z1], floor, ceil, door: { x, z, w, h, side, out }, outer: [x0, z0, x1, z1], storeys } }

`open`: the kit draws no walls round it (a teahouse's pavilion): furnished, no liner.

The Singing Gjar's chapel and chapter house (SET_KIT: xa_temple, xa_monastery) are written in the SET FORM instead: every
room of the Xanadu interior set's item on every storey, with its liner, solids, walk and treads (set_rooms, below).

`door` is the ground storey's street door (the portal on the floor nearest the front) moved onto the face of the box it
opens in (`side`: +z, -z, +x, -x); `out` is where the kit draws it, on the body's outer face. bake_rooms.js furnishes these
rooms (kits/interiors' placer); the hosts draw the room's liner inside the piece, its furniture and its walk. Run it after a
repack:

    python core/hamlet/rooms/kit_rooms.py [--kits <dir>]      # default godot/data/kits

The output is committed (the packs are not), so the bake runs in any checkout."""
import argparse, json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(HERE, 'kit-rooms.json')

# the pieces a village lays that someone lives or works in (core/hamlet 20 xanadu row; ov_village.gd KINDS, EXTRAS, QB_FOR)
KEYS = {
    'xanadu': ['xa_poor_a', 'xa_poor_b', 'xa_poor_c', 'xa_mid_a', 'xa_mid_b', 'xa_mid_c', 'xa_rich_a', 'xa_farmhouse',
               'xa_smithy', 'xa_workshop', 'xa_granary', 'xa_warehouse', 'xa_teahouse', 'xa_dairy', 'xa_wayside_shrine',
               'xa_temple', 'xa_watermill', 'xa_boatshed', 'xa_net_loft', 'xa_watch', 'xa_fermentary', 'xa_loom_house',
               'xa_reeling_house', 'xa_dye_works', 'xa_saffron_house', 'xa_tea_factory', 'xa_shops', 'xa_sorting_shed'],
    'qiblai': ['qb_row_poor', 'qb_row_mid', 'qb_row_rich', 'qb_corner_house', 'qb_workshop', 'qb_bakery', 'qb_butcher',
               'qb_weaver', 'qb_brewhouse', 'qb_granary', 'qb_shrine', 'qb_wheel_house', 'qb_gate_temple'],
}
MIN_SIDE = 2.4      # a box narrower than this (a shrine's niche) is no room
CEIL_MAX = 3.4      # a ground storey's clear height when the pack has no fixture for it
DOOR_UP = 1.5       # a street door's sill may stand this far over the pack's floor (a house on a plinth, up its steps)


def r3(v):
    return round(float(v), 3)


def room_of(kit, key, P):
    L = P.get('lighting') or {}
    ib, b = L.get('interiorBox'), L.get('bounds')
    if not ib or len(ib) < 6 or not b:
        return None
    hab = float(L.get('habY0', ib[1]))
    x0, z0, x1, z1 = float(ib[0]), float(ib[2]), float(ib[3]), float(ib[5])
    if x1 - x0 < MIN_SIDE or z1 - z0 < MIN_SIDE:
        return None
    # the street door: a door on the ground storey (its sill at the floor, or up a few steps: a house on a plinth), the
    # one nearest the front (+z). The room's floor is the door's sill: what the kit draws the threshold at
    doors = [p for p in L.get('portals', []) if p.get('kind') == 'door' and p.get('pos') and hab - 0.6 <= float(p['pos'][1]) <= hab + DOOR_UP]
    if not doors:
        return None
    d = max(doors, key=lambda p: float(p['pos'][2]))
    floor = max(hab, float(d['pos'][1]))
    ceils = [float(f['ceilY']) for f in L.get('fixtures', []) if f.get('ceilY') is not None and abs(float(f.get('floorY', -9)) - hab) < 0.3]
    ceil = min(ceils) if ceils else min(float(ib[4]), floor + CEIL_MAX)
    if ceil - floor < 2.2:
        ceil = floor + min(CEIL_MAX, max(2.4, float(ib[4]) - floor))
    dx, dz = float(d['pos'][0]), float(d['pos'][2])
    # the face of the box the door is cut through: the one it stands outside of, the farthest; else the nearest
    outside = {'+z': dz - z1, '-z': z0 - dz, '+x': dx - x1, '-x': x0 - dx}
    side = max(outside, key=outside.get)
    # a door drawn inside the box (a portico the box takes in: the rich house's, the temple's) moves that face of the room
    # to the door's plane, when the door is in the box's outer third (deeper, it is a court's door: the face stays)
    inset = -outside[side]
    span = (z1 - z0) if side in ('+z', '-z') else (x1 - x0)
    if 0 < inset < span / 3:
        if side == '+z':
            z1 = dz
        elif side == '-z':
            z0 = dz
        elif side == '+x':
            x1 = dx
        else:
            x0 = dx
    # where the kit's door stands (the passage's far end, the flight's head); a door deep inside the box (a court's door,
    # xa_mid_b's) is no street door: the room's own door, on its face, is
    out = [float(d['pos'][0]), float(d['pos'][2])]
    if inset >= span / 3:
        out = None
    w = min(float(d.get('w', 1.1)), 1.4)
    h = min(float(d.get('h', 2.1)), ceil - floor - 0.05)
    if side in ('+z', '-z'):
        dx = min(max(dx, x0 + w / 2 + 0.2), x1 - w / 2 - 0.2)
        dz = z1 if side == '+z' else z0
    else:
        dz = min(max(dz, z0 + w / 2 + 0.2), z1 - w / 2 - 0.2)
        dx = x1 if side == '+x' else x0
    # the passage runs straight out from the room's door: a kit door to one side of it (the butcher's, past the room's
    # end) is taken where the passage meets the body's face, within the door's width less a walker and the walk cells' reach (0.35)
    if out is not None:
        m = max(0.0, w / 2 - 0.35)
        if side in ('+z', '-z'):
            out[0] = min(max(out[0], dx - m), dx + m)
        else:
            out[1] = min(max(out[1], dz - m), dz + m)
    return {'kit': kit, 'open': not L.get('enclosed'), 'box': [r3(x0), r3(z0), r3(x1), r3(z1)], 'floor': r3(floor), 'ceil': r3(ceil),
            'door': {'x': r3(dx), 'z': r3(dz), 'w': r3(w), 'h': r3(h), 'side': side, 'out': [r3(v) for v in (out or (dx, dz))]},
            'outer': [r3(b[0]), r3(b[2]), r3(b[3]), r3(b[5])], 'storeys': int(L.get('storeys', 1))}


# ------------------------------------------------------------------------------------------------ the SET form
# The Singing Gjar Order's chapel (xa_temple) and chapter house (xa_monastery) are many rooms on several storeys: their
# rooms are the Xanadu interior set's (kits/interiors/sets/xanadu.js, written out by tools/kit_rooms.py to
# godot/data/xanadu/rooms/xanadu-rooms.json, the plans the hollow packs are cut from), in the same lot frame. What the set
# does not know is the kit's own body round them; SET_KIT gives it, from the kit's builders (kits/xanadu/src/77-xa-sacred.js)
# and rays on the drawn page:
#   masses   the kit's solid bodies [u0, v0, u1, v1, y0, y1] (y0 None: down to the footing)
#   out      for each set building, where its street doors come out on the kit's face: (axis, value); a street door on
#            another axis opens on no kit door and is shut
#   floors   the kit's walkable tops [u0, v0, u1, v1, y] (a plinth, a terrace, the portico's deck the kit leaves open)
#   flights  the kit's own stairs as walk strips {a: [u, v, y], b, w}; foot: where the approach meets the ground
#   slabs    decks the kit does not draw, drawn as treads [u0, v0, u1, v1, y]
# Each record carries, in the lot frame: its rooms (each with its doors), the LINER as quads (walls facing in, gapped at
# every door, the passages, floors and ceilings less the stairwells, the wells' sides), the SOLIDS (the masses less every
# room, passage and stairwell, by height bands: what a walker meets) and the VOIDS they were cut by, the walk's floors and
# strips, the stairs' treads, a lamp per room; and the main room (the one whose street door is the kit's front door) as the
# one-room fields (box, floor, ceil, door, outer), so a host's one-room checks read it unchanged.
SET_RUN = r'''
const fs = require('fs'), vm = require('vm');
const ctx = { console, Math, JSON, Object, Array, Number, String, Map, Set };
ctx.window = ctx; ctx.globalThis = ctx;
vm.createContext(ctx);
vm.runInContext(fs.readFileSync(process.argv[2], 'utf8') + '\n;this.KratorInteriors=KratorInteriors;', ctx);
const IX = ctx.KratorInteriors, out = {};
for (const key of JSON.parse(process.argv[3])) {
  const it = IX.sets.byName.xanadu.items.find((i) => i.key === key);
  const inst = IX.sets.instantiate(it, 0, 0, 0, { baseY: 0, register: false, seed: 0, prefix: 'local.' });
  out[key] = { rooms: inst.rooms.map((R) => {
      const xs = R.poly.map((p) => p[0]), zs = R.poly.map((p) => p[1]);
      return { id: R.id.replace(/^local\./, ''), kind: R.kind, level: R.level | 0, y: R.y, h: R.h,
        box: [Math.min(...xs), Math.min(...zs), Math.max(...xs), Math.max(...zs)],
        doors: (R.doors || []).map((D) => ({ at: D.at, w: D.w, h: D.h || 2.1, to: String(D.to || '').replace(/^local\./, ''), n: D.n || [0, 0] })) };
    }),
    stairs: [].concat(...inst.buildings.map((B) => (B.stairs || []).map((S) => ({ foot: S.foot, top: S.top, y0: S.y0, y1: S.y1, w: S.w })))) };
}
process.stdout.write(JSON.stringify(out));
'''


def set_items(keys):
    """the interior set's items, instantiated at the origin in the building's frame as the hollow packs are cut (seed 0):
    rooms with their doors, and the stairs as the set's nav climbs them (foot to top)"""
    import subprocess, tempfile
    sys.path.insert(0, os.path.join(ROOT, 'kits', 'interiors'))
    import kit_bundle
    with tempfile.TemporaryDirectory() as td:
        bp, rp = os.path.join(td, 'ix.js'), os.path.join(td, 'run.js')
        with open(bp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(kit_bundle.bundle(['xanadu']))
        with open(rp, 'w', encoding='utf-8', newline='\n') as f:
            f.write(SET_RUN)
        txt = subprocess.run(['node', rp, bp, json.dumps(keys)], check=True, capture_output=True, text=True, encoding='utf-8').stdout
    return json.loads(txt)
SET_KIT = {
    'xa_temple': {
        'main': 'house', 'outer': [-9.5, -7.0, 9.5, 7.0],
        'masses': [[-9.5, -7.0, 9.5, 7.0, 1.2, 13.2], [-10.1, -7.6, 10.1, 7.6, None, 1.2]],
        'out': {'house': ('z', 7.0)},
        'floors': [[-10.1, -7.6, 10.1, 7.6, 1.2], [-4.5, 7.0, 4.5, 10.3, 1.2]],
        'flights': [{'a': [0, 12.6, 0], 'b': [0, 10.22, 1.2], 'w': 5.0}], 'foot': {'at': [0, 12.6], 'y': 0, 'side': '+z'},
        'slabs': [[-4.5, 7.6, 4.5, 10.3, 1.2]],
    },
    'xa_monastery': {
        'main': 'hall', 'outer': [-8.0, -16.0, 8.0, -4.0],
        'masses': [[-22, -21, 22, 5, None, 4.5], [-8, -16, 8, -4, 4.5, 15.9], [-20, 6.5, -7, 13.5, None, 5.4],
                   [7, 6.5, 20, 13.5, None, 5.4], [-4.5, 18, 4.5, 22, None, 5.0],
                   [-3.75, 5.0, -3.05, 14.2, None, 3.45], [3.05, 5.0, 3.75, 14.2, None, 3.45]],
        'out': {'hall': ('z', -4.0), 'cells_w': ('x', -7.0), 'cells_e': ('x', 7.0)},
        'floors': [[-22, -21, 22, 5, 4.5]],
        'flights': [{'a': [0, 14.2, 0], 'b': [0, 5.0, 4.5], 'w': 5.8}], 'foot': {'at': [0, 14.2], 'y': 0, 'side': '+z'},
        'slabs': [],
    },
}
INSET = 0.015       # the liner stands this far in from the set's wall faces (the hollow pack draws them there)
TREAD = 0.18        # a stair's rise per tread


def _side_of(n):
    return '+z' if n[1] < -0.5 else '-z' if n[1] > 0.5 else '+x' if n[0] < -0.5 else '-x'


def _sub(r, v):
    """rectangle r less rectangle v: the pieces of r outside v ([u0, v0, u1, v1])"""
    if v[0] >= r[2] - 1e-6 or v[2] <= r[0] + 1e-6 or v[1] >= r[3] - 1e-6 or v[3] <= r[1] + 1e-6:
        return [r]
    out = []
    if v[1] > r[1] + 1e-6:
        out.append([r[0], r[1], r[2], v[1]])
    if v[3] < r[3] - 1e-6:
        out.append([r[0], v[3], r[2], r[3]])
    z0, z1 = max(r[1], v[1]), min(r[3], v[3])
    if v[0] > r[0] + 1e-6:
        out.append([r[0], z0, v[0], z1])
    if v[2] < r[2] - 1e-6:
        out.append([v[2], z0, r[2], z1])
    return [q for q in out if q[2] - q[0] > 0.01 and q[3] - q[1] > 0.01]


def _less(rects, holes):
    for h in holes:
        rects = [p for r in rects for p in _sub(r, h)]
    return rects


def _q(pts, n):
    return [[r3(c) for c in p] for p in pts] + [[r3(c) for c in n]]


def set_rooms(key, item):
    K = SET_KIT[key]
    tops = lambda u, v: max([m[5] for m in K['masses'] if m[0] <= u <= m[2] and m[1] <= v <= m[3]] or [99])
    rooms = []
    for R in item['rooms']:
        rid = R['id'].split('.', 1)[1]
        b = R['box']
        cu, cv = (b[0] + b[2]) / 2, (b[1] + b[3]) / 2
        ceil = min(R['y'] + R['h'], tops(cu, cv) - 0.15)
        bld = rid.split('.')[0]
        doors = []
        for d in R['doors']:
            side = _side_of(d['n'])
            to = d['to'].split('.', 1)[1] if '.' in d['to'] else d['to']
            D = {'x': r3(d['at'][0]), 'z': r3(d['at'][1]), 'w': r3(d['w']), 'h': r3(min(d['h'], ceil - R['y'] - 0.1)), 'side': side, 'to': to}
            if to == 'street':
                ax, val = K['out'].get(bld, (None, None))
                if ax is None or (ax == 'z') != (side in ('+z', '-z')):
                    continue        # a street door the kit draws no door for: shut
                D['out'] = [r3(val), D['z']] if ax == 'x' else [D['x'], r3(val)]
            doors.append(D)
        rooms.append({'id': rid, 'kind': R['kind'], 'level': R['level'], 'box': [r3(v) for v in b], 'floor': r3(R['y']), 'ceil': r3(ceil), 'doors': doors})
    by = {R['id']: R for R in rooms}
    # the stairs (the set's strips that climb from one storey to the next: its entry flights are the kit's, given above)
    stairs = [{'a': [S['foot'][0], S['foot'][1], S['y0']], 'b': [S['top'][0], S['top'][1], S['y1']], 'w': S['w']} for S in item['stairs']]
    wells = []
    for s in stairs:
        a, b, hw = s['a'], s['b'], s['w'] / 2 + 0.05
        lo, hi = min(a[2], b[2]), max(a[2], b[2])
        rect = [min(a[0], b[0]) - (hw if abs(a[0] - b[0]) < 0.01 else 0), min(a[1], b[1]) - (hw if abs(a[1] - b[1]) < 0.01 else 0),
                max(a[0], b[0]) + (hw if abs(a[0] - b[0]) < 0.01 else 0), max(a[1], b[1]) + (hw if abs(a[1] - b[1]) < 0.01 else 0)]
        wells.append({'rect': [r3(v) for v in rect], 'lo': lo, 'hi': hi})
    # the door gaps on each side of a room, and the passages: a street door's out to the kit's face, a door between two rooms
    # across the wall between their faces
    passages, voids = [], []
    for i, R in enumerate(rooms):
        for D in R['doors']:
            hw = D['w'] / 2
            zs = D['side'] in ('+z', '-z')
            face = D['z'] if zs else D['x']
            if D['to'] == 'street':
                far = D['out'][1] if zs else D['out'][0]
            else:
                N = by.get(D['to'])
                if not N or rooms.index(N) < i:
                    continue
                nb = N['box']
                far = (nb[1] if D['side'] == '+z' else nb[3]) if zs else (nb[0] if D['side'] == '+x' else nb[2])
            lo, hi = min(face, far), max(face, far)
            rect = [D['x'] - hw, lo, D['x'] + hw, hi] if zs else [lo, D['z'] - hw, hi, D['z'] + hw]
            passages.append({'rect': [r3(v) for v in rect], 'y': R['floor'], 'h': D['h'], 'zs': zs, 'street': D['to'] == 'street'})
    for R in rooms:
        voids.append(R['box'] + [R['floor'], R['ceil']])
    for P in passages:
        voids.append(P['rect'] + [P['y'], P['y'] + P['h']])
    for W in wells:
        voids.append(W['rect'] + [W['lo'], W['hi']])
    # THE SOLIDS: each mass, by height bands, less the voids that cross the band
    solids = []
    for m in K['masses']:
        y0 = -99.0 if m[4] is None else m[4]
        ys = sorted({y0, m[5]} | {v for V in voids for v in (V[4], V[5]) if y0 < v < m[5]})
        open_ = {}      # a rect in the band below, its solid: carried up while the next band has the same rect
        for ya, yb in zip(ys, ys[1:]):
            if yb - ya < 0.01:
                continue
            act = [V[:4] for V in voids if V[4] < yb - 1e-6 and V[5] > ya + 1e-6]
            rects = [tuple(r3(v) for v in r) for r in _less([m[:4]], act)]
            nxt = {}
            for r in rects:
                if r in open_:
                    open_[r][5] = r3(yb)
                    nxt[r] = open_[r]
                else:
                    nxt[r] = list(r) + [r3(ya), r3(yb)]
                    solids.append(nxt[r])
            open_ = nxt
    # THE LINER, in the lot frame: [[u, y, v] x 4, [nu, ny, nv]]
    walls, floors, ceils, wfl = [], [], [], []
    e = INSET
    for i, R in enumerate(rooms):
        x0, z0, x1, z1 = R['box']
        fy, cy = R['floor'], R['ceil'] - e
        for s, (p0, p1, n) in {'+z': ([x0, z1 - e], [x1, z1 - e], [0, -1]), '-z': ([x0, z0 + e], [x1, z0 + e], [0, 1]),
                               '+x': ([x1 - e, z0], [x1 - e, z1], [-1, 0]), '-x': ([x0 + e, z0], [x0 + e, z1], [1, 0])}.items():
            ax = 0 if s in ('+z', '-z') else 1
            gaps = sorted(((D['x'] if ax == 0 else D['z']) - D['w'] / 2, (D['x'] if ax == 0 else D['z']) + D['w'] / 2, D['h']) for D in R['doors'] if D['side'] == s)
            cur = p0[ax]
            at = lambda t: [t, p0[1]] if ax == 0 else [p0[0], t]
            for g0, g1, h in gaps + [(p1[ax], p1[ax], 0)]:
                if g0 - cur > 0.01:
                    a, b = at(cur), at(g0)
                    walls.append(_q([[a[0], fy, a[1]], [b[0], fy, b[1]], [b[0], cy, b[1]], [a[0], cy, a[1]]], [n[0], 0, n[1]]))
                if g1 - g0 > 0.01:
                    a, b = at(g0), at(g1)
                    walls.append(_q([[a[0], fy + h, a[1]], [b[0], fy + h, b[1]], [b[0], cy, b[1]], [a[0], cy, a[1]]], [n[0], 0, n[1]]))
                cur = max(cur, g1)
        # the floor and the ceiling, less the wells cut through them
        fl = _less([[x0, z0, x1, z1]], [W['rect'] for W in wells if W['lo'] + 0.1 < fy <= W['hi'] + 0.05])
        ce = _less([[x0, z0, x1, z1]], [W['rect'] for W in wells if W['lo'] <= R['ceil'] <= W['hi'] + 0.05])
        for r in fl:
            floors.append(_q([[r[0], fy + 0.012, r[1]], [r[2], fy + 0.012, r[1]], [r[2], fy + 0.012, r[3]], [r[0], fy + 0.012, r[3]]], [0, 1, 0]))
            wfl.append([r3(v) for v in r] + [fy])
        for r in ce:
            ceils.append(_q([[r[0], cy, r[1]], [r[2], cy, r[1]], [r[2], cy, r[3]], [r[0], cy, r[3]]], [0, -1, 0]))
    # the passages: their sides, lintel and floor
    for P in passages:
        u0, v0, u1, v1 = P['rect']
        fy, dh = P['y'], P['y'] + P['h']
        if P['zs']:
            walls.append(_q([[u0 + e, fy, v0], [u0 + e, fy, v1], [u0 + e, dh, v1], [u0 + e, dh, v0]], [1, 0, 0]))
            walls.append(_q([[u1 - e, fy, v0], [u1 - e, fy, v1], [u1 - e, dh, v1], [u1 - e, dh, v0]], [-1, 0, 0]))
        else:
            walls.append(_q([[u0, fy, v0 + e], [u1, fy, v0 + e], [u1, dh, v0 + e], [u0, dh, v0 + e]], [0, 0, 1]))
            walls.append(_q([[u0, fy, v1 - e], [u1, fy, v1 - e], [u1, dh, v1 - e], [u0, dh, v1 - e]], [0, 0, -1]))
        ceils.append(_q([[u0, dh - e, v0], [u1, dh - e, v0], [u1, dh - e, v1], [u0, dh - e, v1]], [0, -1, 0]))
        # (a passage's floor reaches 0.1 into the rooms at its ends and 0.3 past the kit's face, onto what stands outside)
        g = [u0, v0, u1, v1]
        if P['zs']:
            g[1] -= 0.3 if P['street'] else 0.1
            g[3] += 0.3 if P['street'] else 0.1
        else:
            g[0] -= 0.3 if P['street'] else 0.1
            g[2] += 0.3 if P['street'] else 0.1
        floors.append(_q([[u0, fy + 0.012, v0], [u1, fy + 0.012, v0], [u1, fy + 0.012, v1], [u0, fy + 0.012, v1]], [0, 1, 0]))
        wfl.append([r3(v) for v in g] + [fy])
    # the wells' sides, between the ceiling under them and the floor over them
    for W in wells:
        u0, v0, u1, v1 = W['rect']
        lo = max([R['ceil'] for R in rooms if R['floor'] < W['hi'] - 0.5 and R['box'][0] <= (u0 + u1) / 2 <= R['box'][2] and R['box'][1] <= (v0 + v1) / 2 <= R['box'][3]] or [W['lo']])
        hi = W['hi'] + 0.012
        for p0, p1, n in (([u0, v0], [u1, v0], [0, 1]), ([u0, v1], [u1, v1], [0, -1]), ([u0, v0], [u0, v1], [1, 0]), ([u1, v0], [u1, v1], [-1, 0])):
            walls.append(_q([[p0[0], lo, p0[1]], [p1[0], lo, p1[1]], [p1[0], hi, p1[1]], [p0[0], hi, p0[1]]], [n[0], 0, n[1]]))
    # the stairs' treads (solid to the floor under them) and the kit's missing decks
    treads = []
    for s in stairs:
        a, b = s['a'], s['b']
        if a[2] > b[2]:
            a, b = b, a
        L = ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2) ** 0.5
        n = max(2, int(-(-(b[2] - a[2]) // TREAD)))
        t = [(b[0] - a[0]) / L, (b[1] - a[1]) / L]
        for i in range(n):
            # each tread 1 cm deeper than its run (no gap between them), pushed 3.5 cm up the flight so the first starts
            # 3 cm past the foot: a tread reaching to the foot lifts the floor there by a riser (Godot's walk test, 2026-12-07)
            c = (i + 0.5) / n + 0.035 / L
            top = a[2] + (b[2] - a[2]) * (i + 1) / n
            treads.append({'u': r3(a[0] + t[0] * L * c), 'v': r3(a[1] + t[1] * L * c), 'y': r3(top), 'ry': r3(math.atan2(t[0], t[1])),
                           'w': r3(s['w']), 'h': r3(top - a[2] + 0.02), 'd': r3(L / n + 0.01)})
    for u0, v0, u1, v1, y in K['slabs']:
        treads.append({'u': r3((u0 + u1) / 2), 'v': r3((v0 + v1) / 2), 'y': r3(y), 'ry': 0, 'w': r3(u1 - u0), 'h': r3(y + 1), 'd': r3(v1 - v0)})
    strips = [{'a': [r3(v) for v in s['a']], 'b': [r3(v) for v in s['b']], 'w': r3(s['w'])} for s in stairs] + K['flights']
    lamps = []
    for i, R in enumerate(rooms):
        x0, z0, x1, z1 = R['box']
        lamps.append([r3((x0 + x1) / 2), r3(R['ceil'] - 0.45), r3((z0 + z1) / 2), r3(min(14, max(4, math.hypot(x1 - x0, z1 - z0) * 0.75))), i])
    # the main room: the main building's room with the kit's front door
    main = next(R for R in rooms if R['id'].split('.')[0] == K['main'] and any(D['to'] == 'street' for D in R['doors']))
    md = next(D for D in main['doors'] if D['to'] == 'street')
    return {'kit': 'xanadu', 'set': True, 'open': False, 'storeys': 1 + max(R['level'] for R in rooms),
            'main': main['id'], 'box': main['box'], 'floor': main['floor'], 'ceil': main['ceil'],
            'door': {'x': md['x'], 'z': md['z'], 'w': md['w'], 'h': md['h'], 'side': md['side'], 'out': md['out']},
            'outer': K['outer'], 'rooms': rooms, 'lamps': lamps,
            'liner': {'walls': walls, 'floors': floors, 'ceils': ceils},
            'solids': solids, 'voids': [[r3(v) for v in V] for V in voids],
            'walk': {'floors': wfl + [[r3(v) for v in f] for f in K['floors']], 'strips': strips},
            'treads': treads, 'foot': K['foot']}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--kits', default=os.path.join(ROOT, 'godot', 'data', 'kits'))
    a = ap.parse_args()
    out, missing = {}, []
    sets = set_items(list(SET_KIT))
    for key in SET_KIT:
        out[key] = set_rooms(key, sets[key])
    for kit, keys in KEYS.items():
        path = os.path.join(a.kits, kit + '.glb.json')
        if not os.path.isfile(path):
            sys.exit('kit_rooms: no pack manifest %s (godot/data/kits is git-ignored: copy or link the packs)' % path)
        with open(path, encoding='utf-8') as f:
            protos = json.load(f)['prototypes']
        for key in keys:
            if key in out:
                continue
            P = protos.get(key + '#0')
            R = room_of(kit, key, P) if P else None
            if R:
                out[key] = R
            else:
                missing.append(key)
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump({'note': 'core/hamlet/rooms/kit_rooms.py from the Godot kit packs; do not edit', 'rooms': out}, f, indent=1, sort_keys=True)
        f.write('\n')
    print('kit-rooms.json: %d rooms; no room: %s' % (len(out), ' '.join(missing) or 'none'))


if __name__ == '__main__':
    main()
