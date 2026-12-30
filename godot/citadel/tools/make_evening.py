#!/usr/bin/env python3
"""make_evening.py: the evening on the back wall of the Talar (cd_evening.gd): an orchard without leaves, hung with fruit, and before it people who wait and turn their backs.
Writes data/art/tr_evening.webp (the people, cut out, SCALE metres a point) and data/evening.json (where each of them is on that sheet, the trees as lines with a breadth, the fruit).

The people sat for it: tools/sitters.gd draws residents from straight behind, once in an even light (<nr>_a.png) and once with only a low light from beyond (<nr>_b.png). Here they are
painted over: the tones drawn together in patches, the folds gone over with a darker shade of their own colour, a line of ink round them, and along caps and shoulders, where the evening
catches them, a line of gold leaf (c8a054: the shader knows it).

    venv/bin/python make_evening.py <folder with the sitters> [<another folder> ...]        (about two minutes; `trees` alone: a few seconds)
"""
import glob
import json
import math
import os
import sys

import numpy as np
from PIL import Image
from scipy import ndimage as nd
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(HERE, '..', 'data', 'art')
OUT = os.path.join(HERE, '..', 'data', 'evening.json')
MM = 1.25e-3          # the sitters' pictures: metres a point, from LOW upward, WIDE broad
LOW, HIGH, WIDE = 0.70, 2.75, 1.50
SCALE = 2.6e-3        # the sheet
GOLD = np.array([200, 160, 84]) / 255.0
LUM = np.array([0.30, 0.59, 0.11])


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------------ the people
def patches(c, A, r):
    """each point takes the mean of that quarter round it that is most of one mind"""
    s = r + 1
    off = r // 2 + r % 2
    w = np.maximum(A, 1e-4)
    L = c @ LUM
    best = None
    for dy in (-off, off):
        for dx in (-off, off):
            sh = (dy, dx)
            n = nd.shift(nd.uniform_filter(w, s), sh, order=0, mode='nearest')
            m = np.stack([nd.shift(nd.uniform_filter(c[..., q] * w, s), sh, order=0, mode='nearest') for q in range(3)], -1) / n[..., None]
            l1 = nd.shift(nd.uniform_filter(L * w, s), sh, order=0, mode='nearest') / n
            l2 = nd.shift(nd.uniform_filter(L * L * w, s), sh, order=0, mode='nearest') / n
            v = l2 - l1 * l1
            if best is None:
                best, var = m, v
            else:
                t = v < var
                best = np.where(t[..., None], m, best)
                var = np.where(t, v, var)
    return best


def steps(x, edges, soft):
    """a tone in so many washes, their edges a little soft"""
    y = np.zeros_like(x)
    lo = edges[0]
    y += lo
    for a, b in zip(edges[:-1], edges[1:]):
        y += (b - a) * step((a + b) / 2 - soft, (a + b) / 2 + soft, x)
    return y


def painted(folder, i, face):
    a = np.asarray(Image.open('%s/%02d_a.png' % (folder, i))).astype(np.float64) / 255
    b = np.asarray(Image.open('%s/%02d_b.png' % (folder, i))).astype(np.float64) / 255
    ys, xs = np.nonzero(a[..., 3] > 0.02)
    y0, y1, x0, x1 = max(ys.min() - 6, 0), ys.max() + 1, max(xs.min() - 6, 0), min(xs.max() + 7, a.shape[1])
    a, b = a[y0:y1, x0:x1], b[y0:y1, x0:x1]
    A = a[..., 3]
    c = a[..., :3] / np.maximum(A, 1e-3)[..., None]
    glow = (b[..., :3] / np.maximum(A, 1e-3)[..., None]) @ LUM
    m = patches(np.clip(c, 0, 1), A, 3 if face else 6)
    L = m @ LUM + 1e-3
    blur = lambda q, s: nd.gaussian_filter(q * A, s) / np.maximum(nd.gaussian_filter(A, s), 1e-3)
    base = blur(L, 26)
    S = np.clip(L / base, 0.25, 2.4)
    fold = np.clip(blur(L, 3.0) / blur(L, 20), 0.5, 1.6)
    if face:
        tone = np.clip(S ** 1.08, 0.2, 2.2)
    else:
        tone = steps(np.clip(S, 0.3, 1.9), [0.34, 0.60, 0.80, 0.97, 1.14, 1.42, 1.85], 0.045) * steps(fold ** 1.9, [0.42, 0.62, 0.82, 1.0, 1.22], 0.05) ** 0.9
    p = m / L[..., None] * (base * tone)[..., None]
    grey = (p @ LUM)[..., None]
    p = grey + (p - grey) * (1.05 if face else 1.24)
    # the folds, gone over with a darker shade of the cloth; what is patterned already needs less of it
    crease = nd.gaussian_laplace(blur(L, 1.6) / base, 3.4)
    busy = blur(np.abs(L - blur(L, 5)) / base, 16)
    line = step(0.0045, 0.0115, crease) * (1.0 - step(0.10, 0.20, busy)) * (0.35 if face else 0.9)
    edge = nd.gaussian_gradient_magnitude(L, 1.3)
    seam = step(0.045, 0.10, edge) * (0.25 if face else 0.42)
    dark = np.clip(line + seam, 0, 0.9)[..., None]
    p = p * (1 - dark) + (p * np.array([0.30, 0.24, 0.34])) * dark
    # evening: the lower, the bluer and the darker
    H, W = A.shape
    up = (HIGH - (np.arange(H) + y0) * MM)[:, None]
    e = step(0.95, 1.75, up)[..., None]
    p = p * (np.array([0.60, 0.54, 0.74]) * (1 - e) + np.array([1.0, 0.95, 0.94]) * e) * (1.0 if face else 0.93)
    # ink round them, gold where the light comes over
    d = nd.distance_transform_edt(A > 0.5)
    ink = (1 - step(1.2, 2.8, d)) * step(0.4, 0.6, A)
    p = p * (1 - 0.86 * ink[..., None]) + np.array([0.10, 0.06, 0.13]) * 0.86 * ink[..., None]
    soft = nd.gaussian_filter(A, 5)
    gy, gx = np.gradient(soft)
    ny = gy / np.maximum(np.hypot(gx, gy), 1e-5)
    rng = np.random.default_rng(i * 7 + len(folder))
    wob = nd.zoom(rng.random((H // 40 + 3, W // 40 + 3)), 40, order=1)[:H, :W]
    wide = 3.2 + 5.6 * wob * step(-0.1, 0.8, ny)
    lit = step(0.16, 0.42, blur(glow, 2.0) / (blur(L, 2.0) + 0.05)) * step(-0.25, 0.25, ny)
    rim = step(1.6, 2.6, d) * (1 - step(wide - 0.9, wide + 0.4, d)) * lit
    p = p * (1 - rim[..., None]) + GOLD * rim[..., None]
    out = np.dstack([np.clip(p, 0, 1) * A[..., None], A])
    # onto the sheet's own scale
    q = MM / SCALE
    im = Image.fromarray(np.uint8(out * 255 + 0.5), 'RGBA')      # (colours times what they cover: only so may they be made smaller)
    sm = np.asarray(im.resize((max(1, round(W * q)), max(1, round(H * q))), Image.LANCZOS)).astype(np.float64) / 255
    al = sm[..., 3:]
    col = np.where(al > 0.02, sm[..., :3] / np.maximum(al, 0.02), 0)
    # (their colour goes on a little beyond their edge, or the edge would draw in black)
    near = nd.distance_transform_edt(al[..., 0] < 0.35, return_distances=False, return_indices=True)
    col = col[near[0], near[1]]
    left = (x0 - WIDE / MM / 2) * MM
    return Image.fromarray(np.uint8(np.clip(np.dstack([col, al]), 0, 1) * 255 + 0.5), 'RGBA'), left, HIGH - y1 * MM, HIGH - y0 * MM


def people(folders):
    got = []
    for f in folders:
        for a in sorted(glob.glob(f + '/*_a.png')):
            i = int(os.path.basename(a)[:2])
            im, left, low, high = painted(f, i, f.rstrip('/').endswith('face'))
            got.append({'im': im, 'left': left, 'low': low, 'high': high, 'from': '%s %d' % (os.path.basename(f.rstrip('/')), i)})
            print(got[-1]['from'], im.size, '%.2f..%.2f' % (low, high), flush=True)
    # laid on the sheet in rows, the tallest first
    W = 3072
    order = sorted(range(len(got)), key=lambda j: -got[j]['im'].size[1])
    x = y = 4
    row = 0
    for j in order:
        w, h = got[j]['im'].size
        if x + w + 4 > W:
            x, y, row = 4, y + row + 6, 0
        got[j]['at'] = (x, y)
        x += w + 6
        row = max(row, h)
    H = (y + row + 4 + 63) // 64 * 64
    sheet = Image.new('RGBA', (W, H))
    for g in got:
        sheet.paste(g['im'], g['at'])
    sheet.save(os.path.join(ART, 'tr_evening.webp'), quality=92, method=5, exact=True)
    print('the sheet:', sheet.size)
    return [{'uv': [round(g['at'][0] / W, 5), round(g['at'][1] / H, 5), round(g['im'].size[0] / W, 5), round(g['im'].size[1] / H, 5)], 'left': round(g['left'], 4), 'low': round(g['low'], 4),
             'high': round(g['high'], 4), 'wide': round(g['im'].size[0] * SCALE, 4), 'from': g['from']} for g in got]


# ------------------------------------------------------------------ the trees: each limb grows toward the room there is
def few(pts, off=0.0022):
    """a line with only those of its points that it needs"""
    keep = {0, len(pts) - 1}
    todo = [(0, len(pts) - 1)]
    while todo:
        a, b = todo.pop()
        if b - a < 2:
            continue
        p, q = np.array(pts[a]), np.array(pts[b])
        d = q[:2] - p[:2]
        n = np.hypot(*d) + 1e-9
        w = [abs(d[0] * (pts[j][1] - p[1]) - d[1] * (pts[j][0] - p[0])) / n for j in range(a + 1, b)]
        j = int(np.argmax(w))
        if w[j] > off or b - a > 9:
            j = j + a + 1 if w[j] > off else (a + b) // 2
            keep.add(j)
            todo += [(a, j), (j, b)]
    return [round(float(v) * 1000) for j in sorted(keep) for v in (pts[j][0], pts[j][1], pts[j][2] * 10)]


def tree(seed, inside, box, fork, lean, trunk, many, fruit):
    """inside(points) -> which of them the crown may fill; box x0 y0 x1 y1; the trunk goes from (0, 1.1) to a fork at that height, leaning"""
    rng = np.random.default_rng(seed)
    pts = rng.random((many * 6, 2)) * [box[2] - box[0], box[3] - box[1]] + [box[0], box[1]]
    pts = pts[inside(pts)][:int(many * 2.3)]
    n0 = int((fork - 1.1) / 0.075)
    P = []
    sway = rng.random(3) * 6
    for j in range(n0 + 1):
        t = j / n0
        P.append([lean * t ** 1.3 + 0.07 * math.sin(sway[0] + 4.2 * t) * t + 0.03 * math.sin(sway[1] + 11 * t) * t, 1.1 + (fork - 1.1) * t])
    par = [-1] + list(range(n0))
    left = pts
    for _ in range(230):
        if not len(left):
            break
        T = cKDTree(np.array(P))
        d, near = T.query(left, distance_upper_bound=1.15)
        ok = np.isfinite(d)
        if not ok.any():
            break
        want = {}
        for q, j in zip(left[ok], near[ok]):
            v = q - P[j]
            want.setdefault(int(j), []).append(v / (np.hypot(*v) + 1e-6))
        for j, vs in want.items():
            v = np.sum(vs, 0)
            v /= np.hypot(*v) + 1e-6
            if par[j] >= 0:
                u = np.array(P[j]) - P[par[j]]
                v = v + 0.30 * u / (np.hypot(*u) + 1e-6)
            v = v + rng.normal(0, 0.46, 2) + [0, -0.07]
            v /= np.hypot(*v) + 1e-6
            new = np.array(P[j]) + 0.066 * v
            if inside(new[None])[0] or new[1] < fork + 0.4:
                P.append(list(new))
                par.append(j)
        d, _n = cKDTree(np.array(P)).query(left)
        left = left[d > 0.125]
    P = np.array(P)
    N = len(P)
    kids = [[] for _ in range(N)]
    for j, p in enumerate(par):
        if p >= 0:
            kids[p].append(j)
    r = np.zeros(N)
    for j in range(N - 1, -1, -1):
        r[j] = 0.0038 if not kids[j] else (sum(r[c] ** 2.25 for c in kids[j])) ** (1 / 2.25) * 1.0035
    k = trunk / r[0]
    r = np.where(r > 0.012, 0.012 + (r - 0.012) * (trunk - 0.012) / (r[0] - 0.012), r) if r[0] > 0.012 else r * k
    for _ in range(2):      # (a little smoother than they grew)
        Q = P.copy()
        for j in range(1, N):
            if kids[j]:
                c = max(kids[j], key=lambda q: r[q])
                Q[j] = P[j] * 0.5 + (P[par[j]] + P[c]) * 0.25
        P = Q
    lines = []
    todo = [(0, None)]
    while todo:
        j, start = todo.pop()
        run = [] if start is None else [start]
        while True:
            run.append(j)
            if not kids[j]:
                break
            c = sorted(kids[j], key=lambda q: -r[q])
            for q in c[1:]:
                todo.append((q, j))
            j = c[0]
        if len(run) < 2:
            continue
        first = min(r[run[0]], r[run[1]] * 1.25)
        lines.append(few([(P[q][0], P[q][1], first if q == run[0] else r[q]) for q in run]))
    # the fruit: each at the end of a twig of its own that hangs from a limb, no two in one place, some lots of it and some nearly nothing
    thin = [j for j in range(1, N) if r[j] < 0.017 and P[j][1] > fork + 0.1]
    rng.shuffle(thin)
    rich = rng.random((9, 9))
    hung = []
    for j in thin:
        x, y = P[j]
        u = (x - box[0]) / (box[2] - box[0]) * 7.99
        v = (y - box[1]) / (box[3] - box[1]) * 7.99
        if rng.random() > 0.18 + 0.82 * rich[int(np.clip(u, 0, 8)), int(np.clip(v, 0, 8))]:
            continue
        s = 0.034 + 0.016 * rng.random()
        way = rng.choice([-1, 1])
        l = rng.uniform(0.05, 0.17)
        bow = [(x, y, 0.0066), (x + way * l * 0.45, y + 0.012 * rng.normal(), 0.0058), (x + way * l * 0.82, y - l * 0.24, 0.0050), (x + way * l * 0.95, y - l * 0.52 - 0.02, 0.0046)]
        q = (bow[-1][0] + 0.002, bow[-1][1] - s * 0.93)
        if hung and min(math.hypot(q[0] - h[0], q[1] - h[1]) - s - h[2] for h in hung) < 0.012:
            continue
        lines.append([round(float(v2) * 1000) for b in bow for v2 in (b[0], b[1], b[2] * 10)])
        hung.append((q[0], q[1], s, y))
        if rng.random() < 0.42:      # (and its brother beside it)
            t = s * rng.uniform(0.82, 1.0)
            o = -way if rng.random() < 0.7 else way
            q2 = (bow[2][0] + o * (s + t) * 0.90, bow[2][1] - 0.045 - t * rng.uniform(0.9, 1.6))
            if min(math.hypot(q2[0] - h[0], q2[1] - h[1]) - t - h[2] for h in hung) > 0.002:
                lines.append([round(float(v2) * 1000) for b in [(bow[1][0], bow[1][1], 0.0052), ((bow[1][0] + q2[0]) / 2 + 0.01 * o, bow[1][1] - 0.008, 0.0050), (q2[0], q2[1] + t * 0.93, 0.0046)] for v2 in (b[0], b[1], b[2] * 10)])
                hung.append((q2[0], q2[1], t, y))
        if len(hung) >= fruit * 0.88:
            break
    print('a tree: %d points, %d limbs, %d fruit, %.2f..%.2f x %.2f..%.2f' % (N, len(lines), len(hung), P[:, 0].min(), P[:, 0].max(), P[:, 1].min(), P[:, 1].max()), flush=True)
    return {'limbs': lines, 'fruit': [[round(h[0] * 1000), round(h[1] * 1000), round(h[2] * 1000), round(h[3] * 1000)] for h in hung]}


def orchard():
    def crown(wide, low, high, seed):
        rng = np.random.default_rng(seed)
        lobes = [(rng.uniform(-0.55, 0.55) * wide, rng.uniform(low + 0.9, high - 0.9), rng.uniform(0.55, 0.95) * wide * 0.72, rng.uniform(0.8, 1.35)) for _ in range(7)]
        lobes.append((0.0, (low + high) / 2, wide * 0.62, (high - low) * 0.42))
        def inside(p):
            ok = np.zeros(len(p), bool)
            for x, y, a, b in lobes:
                ok |= ((p[:, 0] - x) / a) ** 2 + ((p[:, 1] - y) / b) ** 2 < 1
            return ok & (p[:, 1] < high) & (p[:, 1] > low)
        return inside
    T = {}
    for n, (seed, wide, low, high, fork, lean, trunk, many, fruit) in enumerate([
            (3, 2.75, 2.75, 7.42, 2.95, 0.22, 0.150, 620, 120), (8, 2.45, 2.60, 7.10, 2.70, -0.34, 0.128, 520, 105), (21, 2.95, 3.00, 7.45, 3.25, 0.10, 0.165, 660, 130),
            (34, 2.35, 2.50, 6.60, 2.55, 0.42, 0.112, 460, 95), (55, 2.65, 2.85, 7.35, 3.05, -0.18, 0.140, 580, 110)]):
        T['tree%d' % n] = tree(seed, crown(wide, low, high, seed * 13), (-wide * 1.25, low, wide * 1.25, high), fork, lean, trunk, many, fruit)
    # beside a wheel's niche (3.1 wide, its arch at 7.22, its frame half a metre): one goes up the strip that is left and bends over it. Its foot is .63 from the pier's edge, the pier 6.5 broad
    def strip(p):
        x, y = p[:, 0] + 0.62, p[:, 1]      # (from the pier's edge)
        arch = 7.95 - 0.9 * np.abs(np.clip((x - 3.25) / 2.2, -1, 1)) ** 1.6
        return (x > 0.10) & (y > 2.4) & (y < 8.75) & ((x < 0.98) | ((y > arch) & (x < 3.6)))
    T['side'] = tree(91, strip, (-0.6, 2.4, 3.0, 8.75), 2.6, 0.02, 0.085, 420, 46)
    def narrow(p):
        return (np.abs(p[:, 0]) < 1.06) & (p[:, 1] > 2.6) & (p[:, 1] < 7.4)
    T['narrow'] = tree(17, narrow, (-1.06, 2.6, 1.06, 7.4), 2.9, 0.12, 0.100, 330, 52)
    return T


# ------------------------------------------------------------------ who stands where: u runs to the right as one faces the wall (the world's -x)
FIELDS = [(-30.0, -18.5), (-12.0, -3.75), (3.75, 12.0), (18.5, 30.0)]
NOBODY = [(9.0, 11.55)]      # (there is the stone of the oath)
HER = 8.0                    # the one who has turned round


def rows(P):
    """two rows of them, and nobody in it twice: if there are more places than people, some places stay empty"""
    rng = np.random.default_rng(1816)
    her = [j for j, p in enumerate(P) if p['from'].split()[0].endswith('face')][0]
    clear = lambda u, w: all(u + w < a or u - w > b for a, b in NOBODY)
    near, far = [], []
    for a, b in FIELDS:
        u = a + 0.34
        while u < b - 0.30:
            if a < HER < b and abs(u - HER) < 0.62:
                near.append(HER)
                u = HER + 0.72
                continue
            if clear(u, 0.30):
                near.append(u)
            u += rng.choice([0.50, 0.55, 0.60, 0.66, 1.05, 1.5], p=[0.24, 0.24, 0.20, 0.14, 0.11, 0.07]) + rng.normal(0, 0.03)
        u = a + 0.6
        while u < b - 0.4:
            if clear(u, 0.2) and abs(u - HER) > 0.9 and min(abs(u - n) for n in near) > 0.13 and rng.random() < 0.93:
                far.append(u)
            u += 0.42 + abs(rng.normal(0, 0.12))
    # the farther row wants those who are tall enough to be seen over the nearer, and no spears
    rest = [j for j in range(len(P)) if j != her]
    rng.shuffle(rest)
    fit = [j for j in rest if P[j]['high'] < 2.3 and P[j]['high'] - P[j]['low'] > 0.62]
    many = len(near) - 1 + len(far)
    gone = max(0, many - len(rest))
    if gone:
        far = sorted(rng.choice(far, len(far) - gone, replace=False))
    back = fit[:len(far)]
    front = [j for j in rest if j not in back]
    print('%d places, %d people; %d places stay empty' % (many + 1, len(P), gone))
    it = iter(front)
    return [[u, her, False] if u == HER else [u, next(it), bool(rng.random() < 0.3)] for u in near], [[u, j, bool(rng.random() < 0.3)] for u, j in zip(far, back)]


def main(argv):
    folders = [a for a in argv if a != 'trees']
    old = json.load(open(OUT, encoding='utf-8')) if os.path.exists(OUT) else {}
    P = people(folders) if folders else old['people']
    T = orchard()
    near, far = rows(P)
    show = lambda q: [[round(float(u), 3), int(j), bool(f)] for u, j, f in q]
    d = {'people': P, 'near': show(near), 'far': show(far), 'trees': T}
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        json.dump(d, f, separators=(',', ':'))
    print('people: %d in front, %d behind them; %d different; %d KB' % (len(near), len(far), len(P), os.path.getsize(OUT) // 1024))


if __name__ == '__main__':
    main(sys.argv[1:])
