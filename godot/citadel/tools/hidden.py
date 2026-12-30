"""WHERE THE GROUND LIES OVER A FLOOR: python3 hidden.py [--map <out.png>] [zone ...]. Between the houses the ground is a sheet of its own (cd_ground.gd INNER, drawn by cd_z_walls.gd
`_ground` on a grid of two metres): it runs from one place's level to the next, and where a place is deeper than what is about it, it could lie over its paving. This reads what every zone
draws (CITADEL_RAW/drawn, written by tools/drawn.gd) and prints how many square metres of its floors the ground covers, by zone and place. Let the ground down there: cd_ground.gd LOW.
Without a zone named it also says where one can stand on ground that was sunk under a building (`pits`).
Left as it is on purpose: the needles round the Bowl's brink, which end a little way under the slope beyond them."""
import json, os, re, sys, zlib
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
D = os.path.join(os.environ.get('CITADEL_RAW', '.'), 'drawn') + '/'
R = 0.5      # a sample every half metre
X0, Z0 = -205.75, 2.25


def table(src, name):
    a = src.index('const %s := ' % name) + len('const %s := ' % name)
    n, b = 0, a
    while True:
        n += {'[': 1, ']': -1}.get(src[b], 0)
        b += 1
        if n == 0:
            break
    return json.loads(re.sub(r',\s*\]', ']', re.sub(r'#[^\n]*', '', src[a:b])))


SRC = open(os.path.join(HERE, '..', 'cd_ground.gd'), encoding='utf-8').read()
INNER = np.array(table(SRC, 'INNER'), float)
LOW = table(SRC, 'LOW')


def level(X, Z):
    """cd_ground.gd `inner`, and what cd_z_walls.gd makes of it: seven centimetres under the level, and sunk well inside a place"""
    sw = np.zeros_like(X)
    sh = np.zeros_like(X)
    deep = np.full_like(X, -1e9)
    for q in INNER:
        dx = np.maximum(q[0] - X, X - q[2])
        dz = np.maximum(q[1] - Z, Z - q[3])
        deep = np.maximum(deep, -np.maximum(dx, dz))
        w = 1 / (np.maximum(dx, 0) ** 2 + np.maximum(dz, 0) ** 2 + .02) ** 2
        sw += w
        sh += w * q[4]
    u = np.clip((deep - 1.6) / 1.4, 0, 1)
    return sh / sw - .07 - 1.7 * u * u * (3 - 2 * u)


def dug(x, z):
    """cd_ground.gd `dug`, word for word: change both"""
    r = (abs(x) < 62) & (z > 6) & (z < 243) | (abs(x) < 68) & (z > 14) & (z < 96) | (abs(x) < 26) & (z < 14)
    r |= (x > 62) & (x < 97.9) & (z > 98) & (z < 242) | (np.hypot(x - 168, z - 43) < 29.5)
    r |= (x > 97) & (x < 99) & (z > 143) & (z < 149)
    r |= (x > 189) & (x < 193) & (z > 127) & (z < 136) | (x > 188.1) & (x < 201.9) & (z > 112.1) & (z < 127.9)
    r |= (x > -200.5) & (x < -179.5) & (z > 27.5) & (z < 44.5) | (x > 158.5) & (x < 185.9) & (z > 98.5) & (z < 111.4)
    a = (x + 126 + z - 70) * .70711
    b = (z - 70 - x - 126) * .70711
    r |= (abs(a) < 22) & (abs(b) < 23) & ((b < 22.5) | (a > -19)) | (np.hypot(a - 37.5, b) < 8.5) | (abs(a) < 7.5) & (b > 20) & (b < 33.5)
    return r


def sheet(X, Z):
    """the ground as it is drawn: straight from corner to corner of its two-metre grid"""
    gx, gz = np.meshgrid(np.arange(-206, 207, 2.0), np.arange(2, 243, 2.0), indexing='ij')
    g = level(gx, gz)
    for q in LOW:
        m = (gx > q[0] - 2) & (gx < q[2] + 2) & (gz > q[1] - 2) & (gz < q[3] + 2)
        g[m] = np.minimum(g[m], q[4])
    g[dug(gx, gz)] = np.nan
    i = ((X + 206) // 2).astype(int)
    j = ((Z - 2) // 2).astype(int)
    u = (X + 206) / 2 - i
    v = (Z - 2) / 2 - j
    b = (g[i, j] * (1 - u) + g[i + 1, j] * u) * (1 - v) + (g[i, j + 1] * (1 - u) + g[i + 1, j + 1] * u) * v
    b[np.isnan(b)] = -1000
    return b


def floors(zone, X, Z, B):
    """the highest flat face of a zone near the ground at every sample, and which stuff it is of"""
    J = json.load(open(D + zone + '.json', encoding='utf-8'))
    raw = np.memmap(D + zone + '.bin', np.uint8, 'r')
    at = np.array(J['xf'], float).reshape(3, 4)
    top = np.full(X.shape, -1e9)
    what = np.zeros(X.shape, int)
    names = []
    for key, off, nv, ni, xfs in J['meshes']:
        names.append(key)
        if len(xfs) > 60:      # (what stands there sixty times over is no floor)
            continue
        P = np.frombuffer(raw[off:off + nv * 12].tobytes(), np.float32).reshape(-1, 3).astype(float)
        I = np.frombuffer(raw[off + nv * 12:off + nv * 12 + ni * 4].tobytes(), np.int32).reshape(-1, 3)
        for xf in xfs:
            m = np.array(xf, float).reshape(3, 4)
            q = P @ m[:, :3].T + m[:, 3]
            T = (q @ at[:, :3].T + at[:, 3])[I]
            n = np.cross(T[:, 2] - T[:, 0], T[:, 1] - T[:, 0])
            long = np.linalg.norm(n, axis=1)
            for tr in T[(long > .02) & (np.abs(n[:, 1]) > .93 * long)]:
                i0 = max(int(np.ceil((tr[:, 0].min() - X0) / R)), 0)
                i1 = min(int(np.floor((tr[:, 0].max() - X0) / R)), X.shape[0] - 1)
                j0 = max(int(np.ceil((tr[:, 2].min() - Z0) / R)), 0)
                j1 = min(int(np.floor((tr[:, 2].max() - Z0) / R)), X.shape[1] - 1)
                if i1 < i0 or j1 < j0:
                    continue
                here = (slice(i0, i1 + 1), slice(j0, j1 + 1))
                gx, gz = X[here], Z[here]
                (ax, ay, az), (bx, by, bz), (cx, cy, cz) = tr
                d = (bz - cz) * (ax - cx) + (cx - bx) * (az - cz)
                if abs(d) < 1e-9:
                    continue
                l1 = ((bz - cz) * (gx - cx) + (cx - bx) * (gz - cz)) / d
                l2 = ((cz - az) * (gx - cx) + (ax - cx) * (gz - cz)) / d
                l3 = 1 - l1 - l2
                y = l1 * ay + l2 * by + l3 * cy
                m2 = (l1 >= -1e-6) & (l2 >= -1e-6) & (l3 >= -1e-6) & (y < B[here] + 1.4) & (y > B[here] - 1.3) & (y > top[here])
                top[here][m2] = y[m2]
                what[here][m2] = len(names) - 1
    return top, what, names


def groups(hid):
    seen = np.zeros_like(hid)
    out = []
    for i, j in zip(*np.nonzero(hid)):
        if seen[i, j]:
            continue
        todo = [(i, j)]
        seen[i, j] = True
        g = []
        while todo:
            p = todo.pop()
            g.append(p)
            for d in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                q = (p[0] + d[0], p[1] + d[1])
                if 0 <= q[0] < hid.shape[0] and 0 <= q[1] < hid.shape[1] and hid[q] and not seen[q]:
                    seen[q] = True
                    todo.append(q)
        out.append(np.array(g))
    return sorted((g for g in out if len(g) >= 6), key=len, reverse=True)


def pits():
    """where one can stand on ground that was sunk under a building (CITADEL_RAW/cells.bin, every half metre one can stand on, written by tools/walk_raw.gd). There is
    none, if INNER's boxes keep to the houses: a box round an L leaves a pit 1.7 m deep where the house is not (2026-12-26: four of them, and one could walk down into each)"""
    p = os.path.join(os.path.dirname(D.rstrip('/')), 'cells.bin')
    if not os.path.exists(p):
        return []
    C = np.fromfile(p, np.float32).reshape(-1, 3).astype(float)
    C = C[(np.abs(C[:, 0]) < 204) & (C[:, 2] > 3) & (C[:, 2] < 240) & (np.abs(C[:, 1]) < 6)]
    g = sheet(C[:, 0], C[:, 2])
    sunk = level(C[:, 0], C[:, 2])
    flat = np.zeros(len(C))      # how much lower it lies there than the place's own level
    for i in range(0, len(C), 20000):
        x, z = C[i:i + 20000, 0][:, None], C[i:i + 20000, 2][:, None]
        dx = np.maximum(INNER[None, :, 0] - x, x - INNER[None, :, 2])
        dz = np.maximum(INNER[None, :, 1] - z, z - INNER[None, :, 3])
        w = 1 / (np.maximum(dx, 0) ** 2 + np.maximum(dz, 0) ** 2 + .02) ** 2
        flat[i:i + 20000] = (w * INNER[None, :, 4]).sum(1) / w.sum(1) - .07
    B = C[(flat - sunk > .5) & (np.abs(C[:, 1] - g) < .15)]
    out, used = [], np.zeros(len(B), bool)
    for i in range(len(B)):
        if used[i]:
            continue
        todo, one = [i], []
        used[i] = True
        while todo:
            j = todo.pop()
            one.append(j)
            n = np.nonzero(~used & (np.abs(B[:, [0, 2]] - B[j, [0, 2]]).max(1) < .8))[0]
            used[n] = True
            todo += n.tolist()
        if len(one) > 5:
            out.append(B[one])
    return sorted(out, key=len, reverse=True)


def main():
    args = sys.argv[1:]
    out = None
    if args[:1] == ['--map']:
        out, args = args[1], args[2:]
    X, Z = np.meshgrid(np.arange(X0, 206, R), np.arange(Z0, 242, R), indexing='ij')
    B = sheet(X, Z)
    pic = np.zeros(X.shape + (3,), np.uint8) + 22
    for zone in args or [f[:-5] for f in sorted(os.listdir(D)) if f.endswith('.json') and f[:-5] not in ('walls', 'land')]:
        top, what, names = floors(zone, X, Z, B)
        hid = (top > -1e8) & (top < B - .02)
        q = zlib.crc32(zone.encode())
        pic[(top > -1e8) & ~hid] = (70, 70, 70)
        pic[hid] = [120 + (q & 127), 80 + ((q >> 8) & 127), 120 + ((q >> 16) & 127)]
        if not hid.any():
            continue
        print('%-8s %6.1f m2 hidden' % (zone, hid.sum() * R * R))
        for g in groups(hid)[:9]:
            x, z = X0 + g[:, 0] * R, Z0 + g[:, 1] * R
            d = (B - top)[g[:, 0], g[:, 1]]
            k, n = np.unique(what[g[:, 0], g[:, 1]], return_counts=True)
            print('     %6.1f m2  x %.1f..%.1f  z %.1f..%.1f  by %.2f..%.2f m  %s' % (len(g) * R * R, x.min(), x.max(), z.min(), z.max(), d.min(), d.max(),
                ' '.join('%s:%.0f' % (names[a], b * R * R) for a, b in sorted(zip(k, n), key=lambda t: -t[1])[:5])))
    P = [] if args else pits()
    for g in P:
        print('PIT %5d places  x %.1f..%.1f  z %.1f..%.1f  y %.2f..%.2f  (one stands on ground that was sunk under a building: an INNER box is larger than its house)' % (
            len(g), g[:, 0].min(), g[:, 0].max(), g[:, 2].min(), g[:, 2].max(), g[:, 1].min(), g[:, 1].max()))
    if out:
        from PIL import Image
        Image.fromarray(pic.transpose(1, 0, 2)).resize((X.shape[0] * 3, X.shape[1] * 3), 0).save(out)


if __name__ == '__main__':
    main()
