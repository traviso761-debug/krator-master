"""Kyrene's strewn field on scale model 5.1: the classes of entry.py laid along the ground track, and the map.

    python3 openworld/kyrene-fall/tools/strewn.py        # data/strewn.json, strewn-map.jpg
Each piece is seeded from a hash of (world, class, index, salt), never from draw order. Reads the scale model, never writes it.
Counts, sizes and spreads are a first proposal, not derived from Kyrene's mass.
"""
import hashlib, json, math, os, re, sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
sys.path[:0] = [HERE, os.path.join(ROOT, 'tools', 'scale-model')]
import entry                                      # noqa: E402
from smodel import page                           # noqa: E402

KM = 2.0                                          # km per map px
START, END = (1464.0, 1490.0), (1752.0, 1104.0)   # the Siphon Pits' SW corner; the wreck, on the NE shelf under the east wall
REGIONS = {'rmvraoas90co7': 'Loom-Chasms', 'rmvmidbasin101': 'Slabfields', 'rmvra9zogfm9t': 'Siphon Pits'}
PINS = {'Spindle Fan': (1561, 1140), 'Darling': (1582, 1341), 'Ostrukh-on-Water': (1516, 1471), 'Pit-Head 04': (1687, 1555),
        'Siphon Maar Works': (1678, 1542)}
STATIONS = {'the Loom': (1664, 1161), 'Mount Caelum': (1622, 1166), 'the White Loom': (1697, 1176), 'Pits terraces': (1519, 1453),
            'Pits scarp': (1559, 1457), 'Pits polynya': (1520, 1465)}
AT_DARLING = {'terrace': (1582.1, 1340.95), 'suntube-1': (1581.9, 1341.1)}    # the owner, 2026-12-22: they make the scrap town (PLAN-DARLING.md)
KEEP_OFF = 4.0                                    # km: no drawn piece this close to a pin or a built station
#        class    beta  count  size m       cross-track sigma km  colour
CLASSES = [('sheet', 150, 2600, (2, 12), 26, (150, 170, 190)),      # drawn sample; in the world, a density
           ('car', 600, 2600, (3, 8), 19, (222, 196, 120)),         # drawn sample; in the world, a density
           ('house', 2000, 1500, (8, 40), 13, (240, 150, 60)),
           ('tower', 7000, 1500, (60, 300), 8, (226, 60, 40))]
#          id          what                                                     beta   let go km  size m  cross km
LANDMARKS = [('lattice-1', 'window lattice, a sheet of ribs and mullions',        420,  54, 1800,  9),
             ('lattice-2', 'window lattice, folded over a mesa edge',             560,  54, 1400, -12),
             ('lattice-3', 'window lattice with three ring frames still in it',   800,  53, 2200,  6),
             ('terrace',   'a piece of terraced end cap, its fields still steps', 2600, 55, 700, -7),
             ('suntube-1', 'a length of the sun tube, 68 m through',              5200, 60, 1100,  4),
             ('valley',    'a slab of valley floor with a town grid on it',       5200, 47, 1300, -8),
             ('dock',      'the north dock and its bearing ring',                 9000, 52, 900,   7),
             ('suntube-2', 'the sun tube again, driven in like a spear',         11000, 47, 1600, -3),
             ('north-cap', 'half the north end cap, a broken bowl',              10500, 36, 3200,  5)]


def h01(*k):
    return int.from_bytes(hashlib.sha256('|'.join(map(str, ('kyrene-fall',) + k)).encode()).digest()[:7], 'big') / 2 ** 56


def gauss(*k):
    return math.sqrt(-2 * math.log(1 - h01(*k, 'g1'))) * math.cos(2 * math.pi * h01(*k, 'g2'))


def polygons():
    s = open(os.path.join(ROOT, 'tools/scale-model/model/src/51-region-store.js'), encoding='utf-8').read()
    out = {}
    for rid, name in REGIONS.items():
        m = re.search(rid + r'",\s*"name":[^\[]*"points":\s*(\[\[.*?\]\])', s)
        out[name] = json.loads(m.group(1))
    return out


def inside(p, poly):
    x, y = p
    c = False
    for i in range(len(poly)):
        (a, b), (e, f) = poly[i], poly[i - 1]
        if (b > y) != (f > y) and x < (e - a) * (y - b) / (f - b) + a:
            c = not c
    return c


def main():
    D = page.load()
    E, _ = page.heights(D)
    polys = polygons()
    L = math.hypot(END[0] - START[0], END[1] - START[1])
    u = ((END[0] - START[0]) / L, (END[1] - START[1]) / L)
    at = lambda short, cross: (END[0] - u[0] * short / KM + u[1] * cross / KM, END[1] - u[1] * short / KM - u[0] * cross / KM)
    ground = lambda p: float(E[int(round(p[1])), int(round(p[0]))])
    region = lambda p: next((n for n, q in polys.items() if inside(p, q)), None)
    clear = lambda p: all(math.hypot(p[0] - q[0], p[1] - q[1]) * KM >= KEEP_OFF for q in [*PINS.values(), *STATIONS.values()])
    touch = entry.main_touch()
    alts = np.linspace(entry.LAST, entry.FIRST, 29)
    pieces, tally = [], {}
    for name, beta, n, size, sig, col in CLASSES:
        short = [entry.land(beta, a, touch=touch)[0] for a in alts]
        kept = {}
        for i in range(n):
            a = entry.LAST + (entry.FIRST - entry.LAST) * h01(name, i, 'alt')
            p = at(float(np.interp(a, alts, short)) + 6 * gauss(name, i, 'along'), sig * gauss(name, i, 'cross'))
            r = region(p)
            if r is None or not clear(p):
                continue
            kept[r] = kept.get(r, 0) + 1
            s = size[0] * (size[1] / size[0]) ** (h01(name, i, 'size') ** 1.6)
            pieces.append((name, i, p, s, r))
        tally[name] = kept
    marks = []
    for mid, what, beta, alt, size, cross in LANDMARKS:
        km, v, ang = entry.land(beta, alt * 1e3, touch=touch)
        p = at(km, cross)
        if mid in AT_DARLING:                     # moved by hand: say what height it would have been let go at to land there
            p = AT_DARLING[mid]
            km = ((END[0] - p[0]) * u[0] + (END[1] - p[1]) * u[1]) * KM
            alt = min((abs(entry.land(beta, a, touch=touch)[0] - km), a / 1e3) for a in alts)[1]
            print('%s at Darling: %.0f km short, %.1f km off the line, let go near %.0f km up' % (mid, km, abs((p[0] - END[0]) * u[1] - (p[1] - END[1]) * u[0]) * KM, alt))
        marks.append(dict(id='kf-' + mid, what=what, px=[round(p[0], 1), round(p[1], 1)], ground_m=round(ground(p)), size_m=size,
                          km_short=round(km), region=region(p), clear=clear(p) or mid in AT_DARLING))
    wreck = dict(id='kf-wreck', what='the south end cap with about 5 km of barrel', px=list(END), ground_m=round(ground(END)),
                 size_m=6400, km_short=0, region=region(END), clear=clear(END))
    groove = dict(id='kf-groove', touchdown=[round(c, 1) for c in at(entry.SKID, 0)], rest=list(END), km=entry.SKID)
    out = dict(model='5.1', track=dict(start=START, end=END, km=round(L * KM), bearing=round(math.degrees(math.atan2(u[0], -u[1])))),
               sample_tally=tally, wreck=wreck, groove=groove, landmarks=marks,
               towers=[dict(id='kf-tower-%d' % i, px=[round(p[0], 2), round(p[1], 2)], size_m=round(s), region=r)
                       for n, i, p, s, r in pieces if n == 'tower'])
    os.makedirs(os.path.join(HERE, '..', 'data'), exist_ok=True)
    with open(os.path.join(HERE, '..', 'data', 'strewn.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(out, f, indent=1); f.write('\n')
    print(json.dumps(dict(tally=tally, wreck=wreck, groove=groove), indent=0))
    for m in marks:
        print(m)
    draw(E, polys, pieces, marks, groove, L)


def draw(E, polys, pieces, marks, groove, L):
    x0, y0, x1, y1, S = 1400, 960, 1820, 1660, 3
    e = E[y0:y1, x0:x1].astype(float)
    gy, gx = np.gradient(e, KM * 1000)
    shade = np.clip(0.62 + 2.6 * (gx * 0.7 + gy * 0.7), 0.25, 1.15)
    stops = np.array([200, 1500, 2500, 4500, 7000, 11000.])
    cols = np.array([[96, 104, 96], [128, 116, 92], [140, 122, 96], [120, 112, 108], [150, 150, 156], [214, 218, 224.]]) * 0.8
    rgb = np.stack([np.interp(e, stops, cols[:, k]) for k in range(3)], -1) * shade[..., None]
    im = Image.fromarray(np.clip(rgb, 0, 255).astype('u1')).resize(((x1 - x0) * S, (y1 - y0) * S), Image.BICUBIC)
    d = ImageDraw.Draw(im)
    try:
        F = lambda s: ImageFont.load_default(size=s)
        F(12)
    except TypeError:
        F = lambda s: ImageFont.load_default()
    q = lambda p: ((p[0] - x0) * S, (p[1] - y0) * S)

    def text(p, s, size=19, fill='white', anchor='lm'):
        d.text(p, s, font=F(size), fill=fill, anchor=anchor, stroke_width=3, stroke_fill=(16, 16, 18))
    for name, poly in polys.items():
        d.line([q(p) for p in poly + poly[:1]], fill=(230, 230, 230), width=2)
    col = {c[0]: c[5] for c in CLASSES}
    for n, i, p, s, r in pieces:
        a, b = q(p)
        k = {'sheet': 1, 'car': 1, 'house': 1.6, 'tower': 3.4}[n]
        d.ellipse([a - k, b - k, a + k, b + k], fill=col[n])
    d.line([q(groove['touchdown']), q(groove['rest'])], fill=(255, 240, 200), width=5)
    for i, m in enumerate(marks):
        a, b = q(m['px'])
        d.rectangle([a - 7, b - 7, a + 7, b + 7], fill=(255, 80, 200), outline='white')
        if m['id'][3:] not in AT_DARLING:                                       # Darling's own label stands for the two beside it
            text((a + 13, b), m['id'][3:], 17)
    a, b = q(END)
    d.ellipse([a - 13, b - 13, a + 13, b + 13], fill=(255, 255, 255), outline=(200, 20, 20), width=5)
    text((a - 22, b + 6), 'main wreck', 24, anchor='rm')
    for n, p in PINS.items():
        a, b = q(p)
        d.ellipse([a - 5, b - 5, a + 5, b + 5], fill=(90, 220, 255), outline='black')
        text((a + 10, b), n, 16, (150, 232, 255))
    for n, p in (('LOOM-CHASMS', (1690, 1090)), ('SLABFIELDS', (1722, 1340)), ('SIPHON PITS', (1532, 1440))):
        text(q(p), n, 28, (255, 255, 255), 'mm')
    y = 24
    text((20, y), "Kyrene's fall: strewn field, scale model 5.1", 28)
    for t, c in (('sheet and car-sized (drawn sample)', col['car']), ('house-sized, 8-40 m (drawn sample)', col['house']), ('tower-sized, 60-300 m', col['tower']),
                 ('landmark, 0.7-3.2 km', (255, 80, 200)), ('skid groove, %d km' % entry.SKID, (255, 240, 200)), ('settlement or works', (90, 220, 255))):
        y += 32
        d.rectangle([20, y - 7, 34, y + 7], fill=c)
        text((44, y), t, 18)
    yb = (y1 - y0) * S - 30
    d.line([(20, yb), (20 + 100 / KM * S, yb)], fill='white', width=5)
    text((20, yb - 22), '100 km', 18)
    im.save(os.path.join(HERE, '..', 'strewn-map.jpg'), quality=88)


if __name__ == '__main__':
    main()
