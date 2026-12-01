#!/usr/bin/env python3
"""A PROPOSAL: where Longsong's villages and the valley's shrines could stand on the Godot-native valley's land.

    python openworld/oidong-highrift/tools/valley_places.py              # write godot/data/oidong-valley/places-proposal.json
    python openworld/oidong-highrift/tools/valley_places.py --map out.png

The owner, 2026-12-01: "we may want to relocate the valley's villages and shrines into more scenic locations". The region
lays Longsong's fifteen villages on a ring by bearing and distance (src/48-world-site.js). Here each is offered a site the
land itself picks out, of the kind its name means, within 20 km of the monastery (a day's walk there with a load):
  lake      a shore of the 2,000 m lake or of a tarn: 4-40 m over the water, within 700 m of it, gentle, most where water
            lies on three sides (a promontory)
  terrace   the river's terrace: 350-1,500 m from the river, 5-30 m over its bed, flat: fields
  foot      the foot of the foothills, where the floor starts to rise: 30-140 m over the floor, gentle, looking across it
  balcony   the lip of a bench: 250-1,400 m over the floor, gentle, within 500 m of ground falling away under it at 60 %
            or more, the valley open below
  knoll     a foothill's top: the highest ground for 900 m round, 80-600 m over the floor
A site's score is its kind's fit and how much of the valley it sees (the share of 24 bearings on which the land within 6 km
stands lower than the site). Sites of one kind keep 2.5 km apart. Shrines take the best knolls and balconies no village
took, each pass's col (valley_passes.py) and the Cataract's table. NOTHING IS MOVED: this writes a proposal for the owner;
the region's ring, the sim's books and the stations' grounds are as they were.
Read-only on the model and the region; numpy, scipy and PIL.
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import valley_land as VL  # noqa: E402

OUT = os.path.join(VL.ROOT, 'godot', 'data', 'oidong-valley', 'places-proposal.json')
SEAT = [1228.88, 1621.23]          # Longsong (openworld/SITES.json sq80bzd7ep)
CELL = 100.0
HALF = 20000.0
# the villages (plan/sites.json), the kind of place each name asks for, and the side of the monastery it lies on (a
# bearing's unit vector east, south; None: anywhere). The readings are this proposal's, for the owner to correct.
VILLAGES = [
    ('Tsomo', 'lake', None, 'the lake'), ('Ngonpo', 'lake', None, 'blue: by blue water'),
    ('Shingkha', 'terrace', None, 'the fields'), ('Serpo', 'terrace', None, 'golden: the grain terraces'),
    ('Shar', 'terrace', (1, 0), 'east'), ('Nub', 'terrace', (-1, 0), 'west'),
    ('Lho', 'foot', (0, 1), 'south'), ('Jang', 'foot', (0, -1), 'north'),
    ('Nyima', 'foot', (0, -1), 'the sun: the north side\'s foot, facing it'), ('Chumig', 'foot', None, 'the spring: where a beck comes out of the hills'),
    ('Ribo', 'balcony', None, 'the mountain'), ('Dongkar', 'balcony', None, 'white: under the snows'),
    ('Drok-ri', 'knoll', None, 'the pasture hill'), ('Dzo-ling', 'knoll', None, 'the dzo\'s place: the high pasture'),
    ('Dar-ling', 'knoll', None, 'the flags\' place'),
]


def main(argv):
    L = VL.Land()
    ox, oz = (SEAT[0] - VL.OX) * VL.M, (SEAT[1] - VL.OY) * VL.M
    n = int(2 * HALF / CELL) + 1
    a = -HALF + np.arange(n) * CELL
    X, Z = np.meshgrid(a, a)
    H = L.raw(X + ox, Z + oz)
    F = L.floor(X + ox, Z + oz)
    over = H - F
    gz, gx = np.gradient(H, CELL)
    slope = ndimage.gaussian_filter(np.hypot(gx, gz), 1.5)
    dist = L.dist(X + ox, Z + oz)                                   # to the valley's waters (river and lakes)
    water = L.model(L.whas.astype(float), X + ox, Z + oz) > 0.5
    wd = ndimage.distance_transform_edt(~water) * CELL
    wfrac = ndimage.uniform_filter(water.astype(float), int(3000 / CELL))
    steep_near = ndimage.maximum_filter(slope, int(1000 / CELL))
    top = H >= ndimage.maximum_filter(H, int(1800 / CELL)) - 0.5
    # how much of the valley a point sees: the share of 24 bearings on which the land 1.5, 3 and 6 km out stands lower
    sees = np.zeros(H.shape)
    for k in range(24):
        t = 2 * math.pi * k / 24
        lower = np.ones(H.shape, bool)
        for r in (1500.0, 3000.0, 6000.0):
            di, dj = int(round(math.cos(t) * r / CELL)), int(round(math.sin(t) * r / CELL))
            lower &= np.roll(np.roll(H, -dj, 0), -di, 1) < H + 1.7
        sees += lower
    sees /= 24.0
    g = lambda v, lo, hi: VL.EB.smoothstep(lo[0], lo[1], v) * (1.0 - VL.EB.smoothstep(hi[0], hi[1], v))
    fit = {
        'lake': g(wd, (60, 200), (700, 1200)) * (1 - VL.EB.smoothstep(0.05, 0.14, slope)) * g(over, (2, 6), (40, 80)) * (0.35 + 0.65 * VL.EB.smoothstep(0.15, 0.5, wfrac)) * (~water),
        'terrace': g(dist, (300, 450), (1500, 2200)) * (1 - VL.EB.smoothstep(0.03, 0.08, slope)) * g(over, (3, 6), (30, 60)) * (wd > 1500),
        'foot': g(over, (20, 40), (140, 220)) * (1 - VL.EB.smoothstep(0.06, 0.16, slope)) * VL.EB.smoothstep(0.10, 0.30, steep_near) * (0.5 + 0.5 * sees),
        'balcony': g(over, (200, 300), (1400, 1800)) * (1 - VL.EB.smoothstep(0.06, 0.14, slope)) * VL.EB.smoothstep(0.45, 0.75, steep_near) * (0.3 + 0.7 * sees),
        'knoll': top * g(over, (60, 100), (600, 900)) * (1 - VL.EB.smoothstep(0.10, 0.30, slope)) * (0.3 + 0.7 * sees),
    }
    edge = (np.abs(X) < HALF - 800) & (np.abs(Z) < HALF - 800) & (np.hypot(X, Z) > 900.0)
    taken = []

    def pick(kind, side, apart=2500.0):
        S = fit[kind] * edge
        if side is not None:
            S = S * VL.EB.smoothstep(-0.2, 0.5, (X * side[0] + Z * side[1]) / np.maximum(np.hypot(X, Z), 1.0))
        for q in taken:
            S = S * (np.hypot(X - q[0], Z - q[1]) > apart)
        k = int(np.argmax(S))
        j, i = divmod(k, n)
        if S[j, i] <= 0.02:
            return None
        taken.append((X[j, i], Z[j, i]))
        return j, i, float(S[j, i])

    out = []
    for name, kind, side, why in VILLAGES:
        p = pick(kind, side)
        if p is None:
            out.append({'name': name, 'kind': kind, 'reading': why, 'site': None, 'note': 'no ground of this kind within 20 km'})
            continue
        j, i, sc = p
        out.append({'name': name, 'kind': kind, 'reading': why, 'score': round(sc, 2),
                    'px': [round(float(SEAT[0] + X[j, i] / VL.M), 3), round(float(SEAT[1] + Z[j, i] / VL.M), 3)],
                    'from_longsong_km': round(float(np.hypot(X[j, i], Z[j, i])) / 1000.0, 1),
                    'm': round(float(H[j, i])), 'over_floor_m': round(float(over[j, i])), 'sees': round(float(sees[j, i]), 2)})
    shrines = []
    for kind, label in (('knoll', 'a chorten on a foothill\'s top'), ('balcony', 'a shrine on a bench\'s lip'), ('knoll', 'a chorten on a foothill\'s top'),
                        ('lake', 'a water shrine on the shore'), ('balcony', 'a hermitage on a bench\'s lip')):
        p = pick(kind, None, 3000.0)
        if p is not None:
            j, i, sc = p
            shrines.append({'what': label, 'kind': kind, 'score': round(sc, 2), 'px': [round(float(SEAT[0] + X[j, i] / VL.M), 3), round(float(SEAT[1] + Z[j, i] / VL.M), 3)],
                            'm': round(float(H[j, i])), 'over_floor_m': round(float(over[j, i])), 'sees': round(float(sees[j, i]), 2)})
    pj = os.path.join(os.path.dirname(OUT), 'passes.json')
    if os.path.exists(pj):
        for P in json.load(open(pj, encoding='utf-8'))['passes']:
            shrines.append({'what': 'a cairn and flags on the col of ' + P['name'], 'kind': 'col', 'px': P['col_px'], 'm': P['col_m']})
    shrines.append({'what': 'a shrine on the Cataract\'s table, on the rim a third of the way round from the fall', 'kind': 'table', 'px': [1001.3, 1597.95]})
    doc = {'format': 'krator-valley-places-proposal', 'version': 1, 'from': 'openworld/oidong-highrift/tools/valley_places.py',
           'status': 'PROPOSED, for the owner: nothing is moved (the region\'s ring, the sim\'s books and the stations are as they were)',
           'seat': {'name': 'Longsong', 'px': SEAT}, 'reach_km': HALF / 1000.0, 'villages': out, 'shrines': shrines}
    for v in out:
        print('%-9s %-8s %s' % (v['name'], v['kind'], ('px %s, %4.1f km off, %d m (+%d), sees %.2f' % (v['px'], v['from_longsong_km'], v['m'], v['over_floor_m'], v['sees'])) if v.get('px') else v['note']))
    print('%d shrines' % len(shrines))
    if '--map' in argv:
        from PIL import Image, ImageDraw
        path = argv[argv.index('--map') + 1]
        sh = VL.hillshade(H, CELL)
        t = np.clip(over / 2200.0, 0, 1)
        rgb = np.stack([96 + 130 * t, 142 + 60 * t, 78 + 130 * t], -1) * (0.35 + 0.85 * sh)[..., None]
        rgb[water] = (60, 112, 190)
        im = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).resize((n * 4, n * 4), Image.BICUBIC)
        d = ImageDraw.Draw(im)
        T = lambda px: ((px[0] - SEAT[0]) * VL.M / CELL * 4 + n * 2, (px[1] - SEAT[1]) * VL.M / CELL * 4 + n * 2)
        c = T(SEAT)
        d.rectangle([c[0] - 6, c[1] - 6, c[0] + 6, c[1] + 6], outline=(255, 255, 255), width=3)
        d.text((c[0] + 10, c[1] - 6), 'LONGSONG', fill=(255, 255, 255))
        col = {'lake': (120, 220, 255), 'terrace': (255, 230, 90), 'foot': (255, 160, 60), 'balcony': (255, 90, 90), 'knoll': (230, 120, 255)}
        for v in out:
            if v.get('px'):
                c = T(v['px'])
                d.ellipse([c[0] - 6, c[1] - 6, c[0] + 6, c[1] + 6], outline=col[v['kind']], width=3)
                d.text((c[0] + 9, c[1] - 6), '%s (%s)' % (v['name'], v['kind']), fill=(255, 255, 255))
        for s in shrines:
            c = T(s['px'])
            if 0 < c[0] < n * 4 and 0 < c[1] < n * 4:
                d.polygon([(c[0], c[1] - 7), (c[0] + 6, c[1] + 5), (c[0] - 6, c[1] + 5)], outline=(255, 255, 255))
        im.save(path)
        print('wrote ' + path)
    else:
        with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
            f.write(json.dumps(doc, ensure_ascii=False, indent=1) + '\n')
        print('wrote godot/data/oidong-valley/places-proposal.json')


if __name__ == '__main__':
    main(sys.argv[1:])
