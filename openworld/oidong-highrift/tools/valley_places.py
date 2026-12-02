#!/usr/bin/env python3
"""A PROPOSAL: where Longsong's villages and the valley's shrines stand on the Godot-native valley's ground.

    python openworld/oidong-highrift/tools/valley_places.py              # write godot/data/oidong-valley/longsong/hamlets.json
    python openworld/oidong-highrift/tools/valley_places.py --check      # fail if the written file is behind the baked ground
    python openworld/oidong-highrift/tools/valley_places.py --map out.png

The owner, 2026-12-01: "we may want to relocate the valley's villages and shrines into more scenic locations". The region
lays Longsong's fifteen villages on a ring by bearing and distance (src/48-world-site.js). Here each is offered a site that
the station's own baked ground picks out (godot/data/oidong-valley/longsong: its mid ring, 32 m cells to 9.6 km, with the
tarns, the becks and the river its bake made), of the kind its name means, within 9 km of the monastery:
  lake      by a tarn: 60-380 m from its water, 1.5-16 m over it, level ground; the bigger the tarn the better
  terrace   the river's terrace: 250-1,300 m from the river, 4-30 m over its bed, flat, dry: fields
  spring    where a beck comes out of the hills: 70-260 m from a beck that drains 15-250 km2, 20-140 m over the floor
  foot      the foot of the foothills: 25-150 m over the floor, gentle, the ground steepening within a kilometre
  balcony   a bench's lip: 180-900 m over the floor, gentle, the ground falling away within 400 m, the valley open below
  knoll     a foothill's top or a spur's brow: 6 m and more over the mean of the ground a kilometre round, 40-600 m over the floor
A site is ground a hamlet can stand on (no slope over 6 % for 80 m round it, not wet). Its score is its kind's fit and how
much of the valley it sees (the share of 24 bearings on which the land 1.5, 3 and 6 km out stands lower). Sites keep 1.6 km
apart and 900 m from the monastery. The villages' names are read for their kind (the readings are this proposal's own, for
the owner to correct); the four named for a quarter take that side. Shar is kept where it is drawn already.
SHRINES take the best knolls, bench lips and tarn shores no village took (a kilometre from any hamlet).
NOTHING IS MOVED: the region's ring, the sim's books and the scale model are as they were. godot/oidong.gd draws these
sites (oidong/ov_village.gd, ov_shrine.gd); the px in the file are for the owner's decision.
Read-only on the station's bake; numpy and scipy (PIL for the map).
"""
import json, math, os, sys
import numpy as np
from scipy import ndimage
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
STATION = os.path.join(ROOT, 'godot', 'data', 'oidong-valley', 'longsong')
OUT = os.path.join(STATION, 'hamlets.json')
M = 2000.0
REACH = 9000.0
APART = 1600.0
# the villages (plan/sites.json), the kind of place each name asks for, the side of the monastery it lies on (east, south;
# None: anywhere) and the reading. FIXED: drawn already at the first proposal's site
VILLAGES = [
    ('Shar', 'terrace', (1, 0), 'east'),
    ('Tsomo', 'lake', None, 'the lake'), ('Ngonpo', 'lake', None, 'blue: by blue water'),
    ('Chumig', 'spring', None, 'the spring: where a beck comes out of the hills'),
    ('Shingkha', 'terrace', None, 'the fields'), ('Serpo', 'terrace', None, 'golden: the grain terraces'),
    ('Nub', 'terrace', (-1, 0), 'west'),
    ('Lho', 'foot', (0, 1), 'south'), ('Jang', 'terrace', (0, -1), 'north: across the river'),
    ('Nyima', 'foot', None, 'the sun: an open foot of the hills'),
    ('Ribo', 'balcony', None, 'the mountain'), ('Dongkar', 'balcony', None, 'white: the white house on the bench'),
    ('Drok-ri', 'knoll', None, 'the pasture hill'), ('Dzo-ling', 'knoll', None, 'the dzo\'s place: the high pasture'),
    ('Dar-ling', 'knoll', None, 'the flags\' place'),
]
FIXED = {'Shar': (1000.0, -1700.0)}
SHRINES = [('knoll', 'a chorten on a foothill\'s top'), ('balcony', 'a chorten on a bench\'s lip'), ('lake', 'a chorten by the water'),
           ('knoll', 'a chorten on a foothill\'s top')]


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def band(v, lo, hi):
    return ss(lo[0], lo[1], v) * (1.0 - ss(hi[0], hi[1], v))


def plan():
    meta = json.load(open(os.path.join(STATION, 'ground.json'), encoding='utf-8'))
    g = meta['mid']
    n, cell, half = g['n'], g['cell'], g['half']
    H = np.fromfile(os.path.join(STATION, g['file']), '<f4').reshape(n, n).astype(float)
    wet = np.fromfile(os.path.join(STATION, g['wet']), np.uint8).reshape(n, n) / 255.0
    a = -half + np.arange(n) * cell
    X, Z = np.meshgrid(a, a)
    over = H - meta['floor_m']
    gz, gx = np.gradient(H, cell)
    slope = ndimage.gaussian_filter(np.hypot(gx, gz), 1.2)
    level = ndimage.maximum_filter(slope, 5) < 0.06                 # ground a hamlet can stand on: 80 m round it
    steep_1km = ndimage.maximum_filter(slope, int(2000 / cell) | 1)
    steep_400 = ndimage.maximum_filter(slope, int(800 / cell) | 1)
    tpi = H - ndimage.uniform_filter(H, int(1000 / cell) | 1)        # how far a point stands over the ground a kilometre round it
    # the waters: the tarns (their own level over their box), the river's line, the becks'
    tarn = np.zeros(H.shape, bool)
    tarn_lv = np.full(H.shape, np.nan)
    tarn_km2 = np.zeros(H.shape)
    for L in meta['lakes']:
        if 'tarn' not in L['id']:
            continue
        b = L['box']
        m = (X >= b[0]) & (X <= b[2]) & (Z >= b[1]) & (Z <= b[3]) & (H < L['level'])
        tarn |= m
        tarn_lv[m] = L['level']
        tarn_km2[m] = L.get('km2', 0.1)
    d_tarn, (tj, ti) = ndimage.distance_transform_edt(~tarn, return_indices=True) if tarn.any() else (np.full(H.shape, 1e9), (None, None))
    d_tarn = d_tarn * cell
    lv_near = tarn_lv[tj, ti] if tarn.any() else np.zeros(H.shape)
    km2_near = tarn_km2[tj, ti] if tarn.any() else np.zeros(H.shape)
    pts = np.stack([X.ravel(), Z.ravel()], 1)

    def line_field(keep):
        P, V = [], []
        for S in meta['streams_lines']:
            if keep(S):
                for p in S['pts']:
                    P.append((p[0], p[1]))
                    V.append(p[2])
        if not P:
            return np.full(H.shape, 1e9), np.zeros(H.shape)
        d, i = cKDTree(np.array(P)).query(pts)
        return d.reshape(H.shape), np.array(V)[i].reshape(H.shape)
    d_riv, riv_bed = line_field(lambda S: S['id'].startswith('ov.river.'))
    d_beck, _ = line_field(lambda S: S['id'].startswith('ov.beck.') and 15.0 <= S.get('km2', 0) <= 250.0)
    # how much of the valley a point sees
    sees = np.zeros(H.shape)
    for k in range(24):
        t = 2 * math.pi * k / 24
        lower = np.ones(H.shape, bool)
        for r in (1500.0, 3000.0, 6000.0):
            di, dj = int(round(math.cos(t) * r / cell)), int(round(math.sin(t) * r / cell))
            lower &= np.roll(np.roll(H, -dj, 0), -di, 1) < H + 1.7
        sees += lower
    sees /= 24.0
    dry = wet < 0.35
    R = np.hypot(X, Z)
    inreach = dry & ~tarn & (R > 900.0) & (R < REACH) & (np.abs(X) < half - 500) & (np.abs(Z) < half - 500)
    ok = level & inreach
    # the hills' hamlets are small and take rougher ground (no slope over 13 % for 50 m round): a top or a bench's lip is not a field
    ok_hill = (ndimage.maximum_filter(slope, 3) < 0.13) & inreach
    near_k = 1.0 - 0.30 * R / REACH                       # of two sites as good, the nearer
    fit = {
        'lake': band(d_tarn, (40, 110), (380, 700)) * band(H - lv_near, (0.8, 1.5), (16, 30)) * (0.45 + 0.55 * ss(0.06, 0.5, km2_near)),
        'terrace': band(d_riv, (200, 320), (1300, 2000)) * band(H - riv_bed, (2.5, 4.0), (30, 55)) * (1 - ss(0.025, 0.05, slope)) * (d_tarn > 250),
        'spring': band(d_beck, (50, 90), (260, 420)) * band(over, (12, 22), (140, 220)) * ss(0.05, 0.14, steep_1km),
        'foot': band(over, (18, 28), (150, 230)) * ss(0.08, 0.2, steep_1km) * (0.5 + 0.5 * sees),
        'balcony': band(over, (110, 160), (900, 1300)) * ss(0.22, 0.45, steep_400) * (0.3 + 0.7 * sees),
        'knoll': ss(6.0, 26.0, tpi) * band(over, (30, 45), (600, 800)) * (0.3 + 0.7 * sees),
    }
    taken = []
    used_levels = []

    def pick(kind, side, fixed=None, apart=APART, least=0.03):
        if fixed is not None:
            j, i = int(round((fixed[1] + half) / cell)), int(round((fixed[0] + half) / cell))
            taken.append((X[j, i], Z[j, i]))
            return j, i, 1.0
        S = fit[kind] * (ok_hill if kind in ('balcony', 'knoll') else ok) * near_k * (0.75 + 0.25 * sees)
        if kind == 'lake':
            for lv in used_levels:
                S = S * (np.abs(lv_near - lv) > 0.01)        # each lake hamlet its own tarn
        if side is not None:
            S = S * ss(-0.1, 0.6, (X * side[0] + Z * side[1]) / np.maximum(R, 1.0))
        for q in taken:
            S = S * (np.hypot(X - q[0], Z - q[1]) > apart)
        k = int(np.argmax(S))
        j, i = divmod(k, n)
        if S[j, i] <= least:
            return None
        taken.append((X[j, i], Z[j, i]))
        return j, i, float(S[j, i])

    def rec(j, i, sc):
        x, z = float(X[j, i]), float(Z[j, i])
        return {'x': round(x, 1), 'z': round(z, 1), 'm': round(float(H[j, i]), 1), 'over_floor_m': round(float(over[j, i])),
                'from_seat_km': round(math.hypot(x, z) / 1000.0, 2), 'sees': round(float(sees[j, i]), 2), 'score': round(sc, 2),
                'px': [round(meta['px'][0] + x / M, 3), round(meta['px'][1] + z / M, 3)]}
    hamlets, missed = [], []
    for name, kind, side, why in VILLAGES:
        p = pick(kind, side, FIXED.get(name))
        if p is None and kind == 'lake':
            kind, p = 'terrace', pick('terrace', side)       # no tarn's shore left: the river's terrace
        if p is None:
            missed.append(name)
            continue
        h = dict(id=name.lower().replace('-', ''), name=name, kind=kind, reading=why, **rec(*p))
        if kind == 'lake':
            # which way the water lies (the lane runs along the shore, the houses on its landward side)
            j, i = p[0], p[1]
            h['water'] = [round(float(X[tj[j, i], ti[j, i]]), 1), round(float(Z[tj[j, i], ti[j, i]]), 1)]
            h['water_level'] = round(float(lv_near[j, i]), 2)
            used_levels.append(float(lv_near[j, i]))
        if name in FIXED:
            h['fixed'] = 'drawn at the first proposal\'s site'
        hamlets.append(h)
    shrines = []
    for kind, what in SHRINES:
        p = pick(kind, None, None, 1000.0, 0.008)
        if p is not None:
            shrines.append(dict(what=what, kind=kind, **rec(*p)))
    doc = {'format': 'krator-valley-hamlets', 'version': 1, 'from': 'openworld/oidong-highrift/tools/valley_places.py',
           'status': 'PROPOSED sites, drawn in godot/oidong.gd: nothing is moved in the region\'s plan, the sim or the scale model',
           'station': 'longsong', 'frame': meta['frame'], 'reach_m': REACH, 'apart_m': APART,
           'hamlets': hamlets, 'shrines': shrines, 'no_site': missed}
    return doc, dict(H=H, over=over, X=X, Z=Z, tarn=tarn, d_riv=d_riv, cell=cell, half=half, n=n)


def accepted(argv):
    """THE SITES ARE ACCEPTED (the owner, 2026-12-01: "sites are fine"): hamlets.json is the record now, and a later bake of
    the station's ground (the monastery's site, 2026-12-01) must not move a village. Without --repick this tool only
    checks the record against the ground as it is: every village still on land, off the river, and no tarn under it."""
    doc = json.load(open(OUT, encoding='utf-8'))
    _, G = plan()
    bad = []
    for h in doc['hamlets']:
        i = int(round((h['x'] + G['half']) / G['cell']))
        j = int(round((h['z'] + G['half']) / G['cell']))
        if not (0 <= i < G['n'] and 0 <= j < G['n']) or bool(G['tarn'][j, i]) or float(G['d_riv'][j, i]) < 55.0:
            bad.append(h['name'])
    print('%d accepted villages, %d shrine sites; off their ground: %s' % (len(doc['hamlets']), len(doc['shrines']), ', '.join(bad) or 'none'))
    print('hamlets.json: ' + ('the accepted sites hold' if not bad else 'STALE'))
    sys.exit(0 if not bad else 1)


def main(argv):
    if '--repick' not in argv and '--map' not in argv and os.path.exists(OUT):
        accepted(argv)
    doc, G = plan()
    text = json.dumps(doc, ensure_ascii=False, indent=1) + '\n'
    for h in doc['hamlets']:
        print('%-9s %-8s x %7.0f z %7.0f  %4.1f km off, %5.0f m (+%d), sees %.2f, score %.2f' % (
            h['name'], h['kind'], h['x'], h['z'], h['from_seat_km'], h['m'], h['over_floor_m'], h['sees'], h['score']))
    print('%d hamlets, %d shrines; no site for: %s' % (len(doc['hamlets']), len(doc['shrines']), ', '.join(doc['no_site']) or 'none'))
    if '--check' in argv:
        fresh = os.path.exists(OUT) and open(OUT, encoding='utf-8', newline='').read() == text
        print('hamlets.json: ' + ('fresh' if fresh else 'STALE'))
        sys.exit(0 if fresh else 1)
    if '--map' in argv:
        from PIL import Image, ImageDraw
        sys.path.insert(0, HERE)
        import valley_land as VL
        path = argv[argv.index('--map') + 1]
        sh = VL.hillshade(G['H'], G['cell'])
        t = np.clip(G['over'] / 900.0, 0, 1)
        rgb = np.stack([96 + 110 * t, 142 + 40 * t, 78 + 100 * t], -1) * (0.35 + 0.85 * sh)[..., None]
        rgb[G['tarn']] = (60, 112, 190)
        rgb[G['d_riv'] < 55] = (80, 140, 210)
        K = 2
        im = Image.fromarray(np.clip(rgb, 0, 255).astype(np.uint8)).resize((G['n'] * K, G['n'] * K), Image.BICUBIC)
        d = ImageDraw.Draw(im)
        T = lambda x, z: ((x + G['half']) / G['cell'] * K, (z + G['half']) / G['cell'] * K)
        c = T(0, 0)
        d.rectangle([c[0] - 6, c[1] - 6, c[0] + 6, c[1] + 6], outline=(255, 255, 255), width=3)
        d.text((c[0] + 10, c[1] - 6), 'LONGSONG', fill=(255, 255, 255))
        col = {'lake': (120, 220, 255), 'terrace': (255, 230, 90), 'foot': (255, 160, 60), 'balcony': (255, 90, 90), 'knoll': (230, 120, 255), 'spring': (120, 255, 170)}
        for h in doc['hamlets']:
            c = T(h['x'], h['z'])
            d.ellipse([c[0] - 6, c[1] - 6, c[0] + 6, c[1] + 6], outline=col[h['kind']], width=3)
            d.text((c[0] + 9, c[1] - 6), '%s (%s)' % (h['name'], h['kind']), fill=(255, 255, 255))
        for s in doc['shrines']:
            c = T(s['x'], s['z'])
            d.polygon([(c[0], c[1] - 7), (c[0] + 6, c[1] + 5), (c[0] - 6, c[1] + 5)], outline=(255, 255, 255))
        im.save(path)
        print('wrote ' + path)
        return
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    print('wrote godot/data/oidong-valley/longsong/hamlets.json')


if __name__ == '__main__':
    main(sys.argv[1:])
