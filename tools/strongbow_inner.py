"""What the scrap kit leaves undrawn inside Strongbow's houses, measured on the kit itself.

The room records (godot/data/xanadu/rooms/xanadu-rooms.json) give each house its partitions, its flights and the wells they come up
through; godot/xanadu/xa_rooms.gd makes them solid. The main Xanadu kit draws them too. The scrap kit (data/kits/xanadu-scrap.glb)
draws the shell alone, each upper floor whole over the stairs. This writes, for each kind of house the town has:
  walls    [x0, x1, z0, z1 at the foot, the same at the top, y0, y1]: a partition out to the drawn walls and up to the drawn ceiling,
           or the piece over a door
  flights  [x, z, y of its foot, x, z, y of its head, width]
  wells    [x0, z0, x1, z1, y0, y1]: what of the floor over a flight goes, from the ceiling under it to its boards
  sheets   heights at which a floor's sheet and the ceiling's under it lie in one plane, over SHARED m2 or more, and flicker
into godot/strongbow/sb_inner.json, which strongbow/sb_homes.gd draws. It lists the open rooms with no drawn floor (they must stay
shut: XaRooms.SCRAP_OPEN). Run it again when the kit pack or the records change:  python tools/strongbow_inner.py [--check]
"""
import json
import struct
import sys
from pathlib import Path

import numpy as np

G = Path(__file__).resolve().parent.parent / 'godot'
KINDS = ['bath', 'bazaar', 'court', 'farm', 'gate', 'glint', 'guild_hall', 'guild_salvage', 'house', 'hull', 'row', 'shacks', 'shrine',
         'silos', 'store', 'tank_house', 'tower']
DRAWN = 0.5      # a partition with this much of its face drawn already is the kit's own
THICK = 0.12     # as the records' rooms leave between them
REACH = 1.4      # a partition's end is this far from the drawn wall at most
SIDE = 0.45      # a well's half width
SHARED = 15.0


def kit():
    with open(G / 'data/kits/xanadu-scrap.glb', 'rb') as f:
        f.read(12)
        n, _ = struct.unpack('<II', f.read(8))
        doc = json.loads(f.read(n))
        n, _ = struct.unpack('<II', f.read(8))
        blob = f.read(n)

    def acc(i):
        a = doc['accessors'][i]
        v = doc['bufferViews'][a['bufferView']]
        t = {5126: np.float32, 5123: np.uint16, 5125: np.uint32}[a['componentType']]
        c = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}[a['type']]
        return np.frombuffer(blob, t, c * a['count'], v.get('byteOffset', 0) + a.get('byteOffset', 0)).reshape(a['count'], c)
    out = {}
    for k in KINDS:
        T = []
        for nd in doc['nodes']:
            if nd.get('name', '').startswith('xa_scrap_%s__v0_' % k) and 'mesh' in nd:
                for p in doc['meshes'][nd['mesh']]['primitives']:
                    T.append(acc(p['attributes']['POSITION'])[acc(p['indices'])[:, 0].astype(int)].reshape(-1, 3, 3))
        out[k] = np.concatenate(T).astype(float)
    return out


def ray(T, o, ax, sg):
    """how far from o along an axis the nearest face is (None: none)"""
    u, v = [i for i in range(3) if i != ax]
    a, b, c = T[:, 0], T[:, 1], T[:, 2]
    n = np.cross(b - a, c - a)
    face = np.abs(n[:, ax]) > 0.35 * np.maximum(np.linalg.norm(n, axis=1), 1e-12)

    def side(p, q):
        return (q[:, u] - p[:, u]) * (o[v] - p[:, v]) - (q[:, v] - p[:, v]) * (o[u] - p[:, u])
    d = np.stack([side(a, b), side(b, c), side(c, a)])
    m = face & ((d >= 0).all(0) | (d <= 0).all(0))
    if not m.any():
        return None
    t = (np.einsum('ij,ij->i', n[m], a[m] - o) / n[m][:, ax]) * sg
    t = t[t > 0]
    return float(t.min()) if len(t) else None


def drawn(T, x0, x1, z0, z1, y0, y1):
    """how much of an upright rectangle has a face within 8 cm of it, its middle plane sampled"""
    ax = 0 if x1 - x0 < z1 - z0 else 2
    hit = tot = 0
    for s in np.linspace(0.08, 0.92, 9):
        for y in np.linspace(y0 + 0.35, y1 - 0.35, 5):
            o = np.array([x0 - 0.05, y, z0 + (z1 - z0) * s]) if ax == 0 else np.array([x0 + (x1 - x0) * s, y, z0 - 0.05])
            t = ray(T, o, ax, 1.0)
            tot += 1
            hit += t is not None and t < (x1 - x0 if ax == 0 else z1 - z0) + 0.1
    return hit / tot


def sheets(T):
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    a = np.linalg.norm(n, axis=1)
    m = (a > 0.02) & (np.abs(n[:, 1]) > 0.99 * a)
    T, up, y = T[m], n[m][:, 1] > 0, np.round(T[m][:, :, 1].mean(1), 3)
    out = []
    for h in sorted(set(y)):
        q = y == h
        if min(a[m][q & up].sum(), a[m][q & ~up].sum()) / 2 < SHARED:
            continue
        lo, hi = T[q].min((0, 1)), T[q].max((0, 1))
        X = np.stack(np.meshgrid(np.linspace(lo[0], hi[0], 60), np.linspace(lo[2], hi[2], 40)), -1).reshape(-1, 2)
        cov = []
        for w in (q & up, q & ~up):
            c = np.zeros(len(X), bool)
            for f in T[w][:, :, [0, 2]]:
                d = np.stack([(f[(i + 1) % 3][0] - f[i][0]) * (X[:, 1] - f[i][1]) - (f[(i + 1) % 3][1] - f[i][1]) * (X[:, 0] - f[i][0]) for i in range(3)])
                c |= (d >= 0).all(0) | (d <= 0).all(0)
            cov.append(c)
        if (cov[0] & cov[1]).mean() * (hi[0] - lo[0]) * (hi[2] - lo[2]) >= SHARED:
            out.append(h)
    return out


def floor_under(T, r):
    x0, z0, x1, z1 = r['box']
    P = [(x0 + (x1 - x0) * u, z0 + (z1 - z0) * v) for u in np.linspace(.12, .88, 6) for v in np.linspace(.12, .88, 6)]
    hit = [ray(T, np.array([x, r['y'] + 0.15, z]), 1, -1.0) for x, z in P]
    return sum(t is not None and t < 0.5 for t in hit) / len(P)


def kind(key, T, it):
    rooms, walk = it['rooms'], it.get('walk') or {}
    out = {'walls': [], 'flights': [], 'wells': []}
    if not walk:
        return out

    def room(x, z, y):
        return next((r for r in rooms if r['box'][0] <= x <= r['box'][2] and r['box'][1] <= z <= r['box'][3] and r['y'] - .3 <= y <= r['y'] + r['h'] - .3), None)
    parts = []
    for x0, x1, z0, z1, y0, y1 in (b[:6] for b in walk['blocks']):
        ax = 2 if x1 - x0 < z1 - z0 else 0           # the way it runs
        if min(x1 - x0, z1 - z0) > 0.5 or max(x1 - x0, z1 - z0) < 0.05:
            continue
        cx, cz = (x0 + x1) / 2, (z0 + z1) / 2
        P = [(cx - .6, cz), (cx + .6, cz)] if ax == 2 else [(cx, cz - .6), (cx, cz + .6)]
        a, b = (room(x, z, y0 + .1) for x, z in P)
        if a is None or b is None or a is b or drawn(T, x0, x1, z0, z1, y0, y1) > DRAWN:
            continue
        lo, hi, c = (z0, z1, cx) if ax == 2 else (x0, x1, cz)
        half = THICK / 2 if (x1 - x0 if ax == 2 else z1 - z0) < 0.35 else 0.2
        parts.append({'ax': ax, 'lo': lo, 'hi': hi, 'c': c, 'half': half, 'y0': y0, 'y1': y1})
    for p in parts:
        ax, c = p['ax'], p['c']

        def at(s, y):
            return np.array([c, y, s] if ax == 2 else [s, y, c])
        top = [ray(T, at(s, p['y1'] - .3), 1, 1.0) for s in np.linspace(p['lo'] + .05, p['hi'] - .05, 7)]
        top = [t for t in top if t is not None and t < 1.2]
        p['top'] = max(p['y1'], p['y1'] - .3 + (float(np.median(top)) if top else 0)) + 0.01
        mate = next((q for q in parts if q is not p and q['ax'] == ax and abs(q['c'] - c) < .05 and q['y0'] == p['y0'] and 0.4 < q['lo'] - p['hi'] < 1.7), None)
        if mate:
            p['mate'] = mate
            mate['mated'] = True
    for p in parts:
        ax, c, ends = p['ax'], p['c'], {}
        for sg, s in ((-1.0, p['lo']), (1.0, p['hi'])):
            ends[sg] = [s, s]
            if (sg > 0 and 'mate' in p) or (sg < 0 and p.get('mated')):
                continue
            # another partition there: up to it
            if any(q is not p and q['ax'] != ax and abs(q['c'] - s) < .6 and q['lo'] - .3 < c < q['hi'] + .3 and q['y0'] == p['y0'] for q in parts):
                ends[sg] = [next(q['c'] for q in parts if q is not p and q['ax'] != ax and abs(q['c'] - s) < .6)] * 2
                continue
            H, D = [], []
            for y in np.linspace(p['y0'] + .15, p['top'] - .15, 9):
                o = np.array([c, y, s - sg * .3] if ax == 2 else [s - sg * .3, y, c])
                t = ray(T, o, ax, sg)
                if t is not None and t < REACH + .3:
                    H.append(y)
                    D.append(t - .3)
            if len(H) >= 3:
                m, k = np.polyfit(H, D, 1)
                keep = np.abs(np.array(D) - (m * np.array(H) + k)) < 0.12
                if keep.sum() >= 3:
                    m, k = np.polyfit(np.array(H)[keep], np.array(D)[keep], 1)
                ends[sg] = [s + sg * (m * y + k + .01) for y in (p['y0'], p['top'])]
            elif H:
                ends[sg] = [s + sg * (min(D) + .01)] * 2
        lo, hi, h = ends[-1.0], ends[1.0], p['half']
        row = []
        for i in (0, 1):
            row += [c - h, c + h, lo[i], hi[i]] if ax == 2 else [lo[i], hi[i], c - h, c + h]
        out['walls'].append(row + [p['y0'], p['top']])
        if 'mate' in p:
            q = p['mate']
            r = [c - h, c + h, p['hi'], q['lo']] if ax == 2 else [p['hi'], q['lo'], c - h, c + h]
            out['walls'].append(r + r + [p['y0'] + 2.13, p['top']])
    for s in walk['strips']:
        a, b = (s['a'], s['b']) if s['a'][2] < s['b'][2] else (s['b'], s['a'])
        below = room(a[0], a[1], a[2] + .1)
        if below is None or below['y'] > a[2] + .3 or not any(abs(r['y'] - b[2]) < .05 for r in rooms) or b[2] - a[2] < 1.5:
            continue
        dx, dz = abs(b[0] - a[0]), abs(b[1] - a[1])
        w = [min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1])]
        if dx > dz:
            w[1], w[3] = w[1] - SIDE, w[3] + SIDE
        else:
            w[0], w[2] = w[0] - SIDE, w[2] + SIDE
        mid = [(w[0] + w[2]) / 2, (w[1] + w[3]) / 2]
        up = ray(T, np.array([mid[0], b[2] - .8, mid[1]]), 1, 1.0)      # the ceiling under that floor
        y0 = b[2] - .8 + up if up is not None and up < .85 else b[2] - .1
        out['flights'].append([*a, *b, max(s.get('w', .8), .85)])
        down = [ray(T, np.array([w[0] + (w[2] - w[0]) * u, b[2] + .4, w[1] + (w[3] - w[1]) * v]), 1, -1.0) for u in (.2, .5, .8) for v in (.2, .5, .8)]
        boards = max([b[2] + .4 - t for t in down if t is not None and t < .8] + [b[2]])          # (they lie up to 6 cm over the records' level)
        out['wells'].append(w + [min(y0, b[2]) - .02, boards + .01])
    return out


def main():
    items = json.loads((G / 'data/xanadu/rooms/xanadu-rooms.json').read_text(encoding='utf-8'))['items']
    K, doc = kit(), {}
    for k in KINDS:
        key = 'xa_scrap_' + k
        d = kind(key, K[k], items[key])
        n = len([1 for r in items[key]['rooms'] for x in r['doors'] if x.get('to') != 'street']) // 2
        bare = [r['id'][len(key) + 1:] for r in items[key]['rooms'] if r['y'] > .3 and floor_under(K[k], r) < .9]
        print('%-24s %2d walls (%d inner doors), %d flights, %d wells%s' % (key, len(d['walls']), n, len(d['flights']), len(d['wells']), ('; NO FLOOR in ' + ', '.join(bare)) if bare else ''))
        d = {a: [[round(float(x), 3) for x in q] for q in v] for a, v in d.items()}
        d['sheets'] = [round(float(h), 3) for h in sheets(K[k])] if items[key]['rooms'] else []
        if any(d.values()):
            doc[key] = d
    text = '{\n' + ',\n'.join('"%s": {\n%s\n}' % (k, ',\n'.join('  "%s": [%s]' % (a, ',\n    '.join(json.dumps(q) for q in v)) for a, v in d.items())) for k, d in doc.items()) + '\n}\n'
    path = G / 'strongbow/sb_inner.json'
    if '--check' in sys.argv:
        same = path.read_text(encoding='utf-8') == text
        print('up to date' if same else 'STALE: run tools/strongbow_inner.py')
        sys.exit(0 if same else 1)
    path.write_text(text, encoding='utf-8', newline='\n')
    print(path, len(text))


if __name__ == '__main__':
    main()