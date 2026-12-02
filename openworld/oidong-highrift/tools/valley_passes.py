#!/usr/bin/env python3
"""The ways out of the Oidong Valley, found on its own land (valley_land.py's eroded region).

    python openworld/oidong-highrift/tools/valley_passes.py            # write godot/data/oidong-valley/passes.json
    python openworld/oidong-highrift/tools/valley_passes.py --map out.png

The owner, 2026-12-01: "There should be four ways out of the valley: difficult passes to the basin floor and the twins at the
west end, the Strongbow elevator there as well, and the high rift pass to the tectonic basin. there may be a few smaller
passes connecting to ricochet valley too". Each pass here is the line a laden walker would take between two points of the
model: the least cost over the region's land on a 1 km lattice, a step costing its length x (1 + (grade / 10 %)^2), and half
as much again for every 1,500 m it stands over 5,000 m (the cold and the thin air). A pass is a record, not a road: its
line (scale-model px), its length, its col (the highest ground on it), the climb and the worst 2 km of it. The elevator is
a record without a line: Strongbow's own (openworld/SITES.json sfgtxw10kr).
Read-only on the model and the region; numpy and PIL.
"""
import heapq, json, math, os, sys
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import valley_land as VL  # noqa: E402

OUT = os.path.join(VL.ROOT, 'godot', 'data', 'oidong-valley', 'passes.json')
STEP = 2      # region cells a lattice step (1 km)
# from a point of the valley's floor to a point outside it (scale-model px)
PASSES = [
    dict(id='basin', name='the Lip Stair', kind='difficult pass', frm=[1004.0, 1602.5], to=[986.0, 1609.0],
         to_name='the basin floor (Xanadu, the lower lake\'s shore)', note='down the scarp south of the Cataract, ledge to ledge'),
    dict(id='twins', name='the Twins\' Col', kind='difficult pass', frm=[1012.0, 1594.0], to=[996.0, 1504.0],
         to_name='the Twins (route B\'s first oasis, biomes/twins/PLAN.md)', note='north over the wall at the west end'),
    dict(id='highrift', name='the High Rift Pass', kind='pass', frm=[1596.0, 1640.0], to=[1642.0, 1598.0],
         to_name='the tectonic basin\'s side (the Siphon Pits\' plateau, the Slabfields beyond)', note='over the High Rift\'s head'),
    dict(id='ricochet-west', name='the West Crater Pass', kind='small pass', frm=[1226.0, 1612.0], to=[1215.0, 1535.0],
         to_name='the Ricochet\'s West Crater (biomes/ricochetpeaks/PLAN.md)', note='north from the Longsong reach'),
    dict(id='ricochet-mirror', name='the Mirror Canyon', kind='small pass', frm=[1452.0, 1628.0], to=[1440.0, 1557.0],
         to_name='the Ricochet\'s great crater north of the Mirror Graben', note='up the model\'s own canyon from the High Rift\'s north edge'),
]
ELEVATOR = dict(id='strongbow', name='the Strongbow elevator', kind='elevator', px=[1001.0, 1596.0], foot_px=[991.14, 1596.84],
                note='the cliff arcology on the lip, 4 km north of the Cataract: about 3,100 m down to Xanadu\'s floor (openworld/SITES.json sfgtxw10kr, sstrongbowft)')


def route(H, a, b, cell):
    """least-cost path on the lattice from a to b (row, col): cost = length x (1 + (grade / 0.10)^2) x the height's share"""
    h, w = H.shape
    dist = np.full(H.shape, np.inf)
    prev = np.full(H.shape + (2,), -1, int)
    dist[a] = 0.0
    pq = [(0.0, a)]
    nb = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    while pq:
        d, (j, i) = heapq.heappop(pq)
        if (j, i) == b:
            break
        if d > dist[j, i]:
            continue
        for dj, di in nb:
            jj, ii = j + dj, i + di
            if not (0 <= jj < h and 0 <= ii < w):
                continue
            L = math.hypot(dj, di) * cell
            g = (H[jj, ii] - H[j, i]) / L
            hi = max(0.0, (max(H[jj, ii], H[j, i]) - 5000.0) / 1500.0)
            c = d + L * (1.0 + (g / 0.10) ** 2) * (1.0 + 0.5 * hi)
            if c < dist[jj, ii]:
                dist[jj, ii] = c
                prev[jj, ii] = (j, i)
                heapq.heappush(pq, (c, (jj, ii)))
    path = [b]
    while path[-1] != a and prev[path[-1]][0] >= 0:
        path.append(tuple(int(v) for v in prev[path[-1]]))
    return path[::-1]


def main(argv):
    L = VL.Land()
    R = L.region()
    Hs = R[::STEP, ::STEP]
    cell = VL.REG['cell'] * STEP
    to_rc = lambda px: (int(round((px[1] - VL.REG['py0']) * VL.M / cell)), int(round((px[0] - VL.REG['px0']) * VL.M / cell)))
    to_px = lambda rc: [round(VL.REG['px0'] + rc[1] * cell / VL.M, 2), round(VL.REG['py0'] + rc[0] * cell / VL.M, 2)]
    out = []
    xs = (VL.REG['px0'] - VL.OX) * VL.M + np.arange(Hs.shape[1]) * cell
    zs = (VL.REG['py0'] - VL.OY) * VL.M + np.arange(Hs.shape[0]) * cell
    over = Hs - L.floor(*np.meshgrid(xs, zs))
    for P in PASSES:
        a, b = to_rc(P['frm']), to_rc(P['to'])
        # the start snapped onto the floor: the nearest lattice point within 12 km that stands under 40 m over it
        jj, ii = np.mgrid[max(a[0] - 12, 0):a[0] + 13, max(a[1] - 12, 0):a[1] + 13]
        ok = np.abs(over[jj, ii]) < 40.0
        if ok.any():
            q = np.argmin(np.where(ok, np.hypot(jj - a[0], ii - a[1]), 1e9))
            a = (int(jj.flat[q]), int(ii.flat[q]))
        j0, j1 = max(min(a[0], b[0]) - 40, 0), min(max(a[0], b[0]) + 40, Hs.shape[0])
        i0, i1 = max(min(a[1], b[1]) - 40, 0), min(max(a[1], b[1]) + 40, Hs.shape[1])
        sub = Hs[j0:j1, i0:i1]
        path = route(sub, (a[0] - j0, a[1] - i0), (b[0] - j0, b[1] - i0), cell)
        path = [(j + j0, i + i0) for j, i in path]
        hs = np.array([Hs[p] for p in path])
        seg = np.array([math.hypot(q[0] - p[0], q[1] - p[1]) * cell for p, q in zip(path, path[1:])])
        km = float(seg.sum()) / 1000.0
        k = int(hs.argmax())
        g2 = max((abs(hs[min(q + 2, len(hs) - 1)] - hs[q]) / max(seg[q:q + 2].sum(), 1.0) for q in range(len(hs) - 1)), default=0.0)
        rec = dict(P, km=round(km, 1), col_m=round(float(hs.max())), col_px=to_px(path[k]), from_m=round(float(hs[0])), to_m=round(float(hs[-1])),
                   climb_m=round(float(np.maximum(np.diff(hs), 0).sum())), descent_m=round(float(np.maximum(-np.diff(hs), 0).sum())),
                   worst_2km_pct=round(float(g2) * 100.0, 1), px=[to_px(p) for p in path[::2]] + [to_px(path[-1])])
        out.append(rec)
        print('%-22s %6.1f km  col %5d m at px %s  (from %d m to %d m; up %d, down %d; the worst 2 km %.0f %%)' % (
            P['name'], km, rec['col_m'], rec['col_px'], rec['from_m'], rec['to_m'], rec['climb_m'], rec['descent_m'], rec['worst_2km_pct']))
    doc = {'format': 'krator-valley-passes', 'version': 1, 'from': 'openworld/oidong-highrift/tools/valley_passes.py',
           'note': 'the ways out of the Oidong Valley and the High Rift, each the least-cost line over the valley\'s eroded land (1 km lattice); px on scale model 5.1',
           'passes': out, 'elevator': ELEVATOR}
    if '--map' in argv:
        from PIL import Image, ImageDraw
        path = argv[argv.index('--map') + 1]
        box = ((940 - VL.OX) * VL.M, (1490 - VL.OY) * VL.M, (1680 - VL.OX) * VL.M, (1721 - VL.OY) * VL.M)
        VL.overview(L, path, box, 1000.0)
        im = Image.open(path).convert('RGB')
        d = ImageDraw.Draw(im)
        T = lambda p: ((p[0] - 940) * 2, (p[1] - 1490) * 2)
        for rec in out:
            d.line([T(p) for p in rec['px']], fill=(255, 60, 40), width=2)
            c = T(rec['col_px'])
            d.ellipse([c[0] - 4, c[1] - 4, c[0] + 4, c[1] + 4], outline=(255, 240, 0), width=2)
            d.text((c[0] + 6, c[1] - 12), '%s %d m' % (rec['name'], rec['col_m']), fill=(255, 255, 255))
        e = T(ELEVATOR['px'])
        d.rectangle([e[0] - 4, e[1] - 4, e[0] + 4, e[1] + 4], outline=(60, 200, 255), width=2)
        d.text((e[0] + 6, e[1] - 4), 'Strongbow', fill=(255, 255, 255))
        im.save(path)
        print('wrote ' + path)
    else:
        os.makedirs(os.path.dirname(OUT), exist_ok=True)
        with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
            f.write(json.dumps(doc, ensure_ascii=False, indent=1) + '\n')
        print('wrote godot/data/oidong-valley/passes.json')


if __name__ == '__main__':
    main(sys.argv[1:])
