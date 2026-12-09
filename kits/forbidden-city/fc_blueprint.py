#!/usr/bin/env python3
"""The Forbidden City of Fulcrum: the plan sheets and AREAS.md.

Everything drawn comes from the plan (src/42b-fc-plan.js, the one source; its rules src/43-fc-audit.js), read through
`node layout_dump.js`. Only the drawing is here: change a court, a hall or a stratum in the plan, never in this file.
The sheets take their fonts and text wrap from the shared generator settlements/voth/palace/blueprint.py.

Frame: x east (drawn right), z south (drawn down), so north is up. Metres.

    python3 fc_blueprint.py        # writes floors/*.png and AREAS.md next to this file (needs node)
"""
import json, math, os, subprocess, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'settlements', 'voth', 'palace'))
from blueprint import font, wrap                    # noqa: E402
from PIL import Image, ImageDraw                    # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'floors')
D = json.loads(subprocess.run(['node', os.path.join(HERE, 'layout_dump.js')], capture_output=True, text=True, check=True, encoding='utf-8').stdout)
if not D['audit']['ok']:
    sys.exit('the plan fails its audit (node tests/test-forbidden-city.js):\n  ' + '\n  '.join(D['audit']['fails'][:12]))

S = 1.42                       # px per metre
PW, PH, SIDE = 2960, 2960, 1500
CX, CY = PW // 2, PH // 2 + 20
INK, PAPER, MUTED = (40, 38, 34), (250, 247, 240), (120, 114, 104)
WATER, WATER_E = (176, 208, 226), (96, 140, 170)
ERA_FILL = {'e0': (52, 150, 170), 'e1': (74, 74, 80), 'e2': (196, 150, 52), 'e3': (104, 160, 132), 'e4': (190, 96, 70)}
SIDE_FILL = {'state': (226, 232, 240), 'heirs': (244, 234, 204)}
YARD_FILL = (214, 226, 210)
SIDE_INK = {'state': (54, 84, 130), 'heirs': (150, 104, 20)}
USE_FILL = {'office': (120, 146, 190), 'archive': (150, 130, 170), 'store': (170, 150, 120), 'works': (176, 128, 96), 'household': (206, 168, 96),
            'guard': (120, 120, 126), 'shrine': (200, 170, 70), 'ceremony': (216, 190, 80)}
ERAS = {e['id']: e for e in D['eras']}
POINTS = D['points']


def X(p):
    return (CX + p[0] * S, CY + p[1] * S)


def poly(dr, pts, fill=None, outline=None, width=1):
    q = [X(p) for p in pts]
    if fill is not None:
        dr.polygon(q, fill=fill)
    if outline is not None:
        dr.line(q + [q[0]], fill=outline, width=width, joint='curve')


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def label(dr, p, text, f, fill=INK, halo=PAPER, anchor='mm'):
    x, y = X(p)
    dr.text((x, y), text, font=f, fill=fill, anchor=anchor, stroke_width=3, stroke_fill=halo)


def rect_of(a, b, t):
    dx, dz = b[0] - a[0], b[1] - a[1]
    L = math.hypot(dx, dz) or 1
    nx, nz = -dz / L * t / 2, dx / L * t / 2
    return [[a[0] + nx, a[1] + nz], [b[0] + nx, b[1] + nz], [b[0] - nx, b[1] - nz], [a[0] - nx, a[1] - nz]]


def gate_rect(g):
    c, s = math.cos(g['th']), math.sin(g['th'])
    w, d = g['w'] / 2, g['d'] / 2
    return [[g['x'] + c * a * d - s * b * w, g['z'] + s * a * d + c * b * w] for a, b in ((1, 1), (1, -1), (-1, -1), (-1, 1))]


def star_use(s):
    for u, fns in USES.items():
        if s['fn'] in fns:
            return u
    return 'office'


USES = {}
for r in D['ranges']:
    if r.get('fn'):
        USES.setdefault(r['use'], set()).add(r['fn'])
FN_USE = {'household': 'household', 'kitchens': 'works', 'stores': 'store', 'bondservants': 'household', 'laundry': 'works', 'physic': 'works',
          'power': 'works', 'audience': 'ceremony', 'oracle': 'shrine', 'tube': 'works', 'examination': 'ceremony', 'printing': 'works',
          'censorate': 'office', 'armoury': 'guard', 'gaol': 'guard', 'ancestors': 'shrine', 'withdrawal': 'shrine', 'carving': 'works',
          'veiled': 'shrine', 'call': 'shrine', 'relics': 'archive', 'quarantine': 'guard', 'dossiers': 'archive', 'records': 'archive'}


def base(dr, floors_by):
    """Ground, water, floors, the Sanctum: everything under the buildings."""
    poly(dr, D['skirt'], fill=(232, 228, 214))
    poly(dr, D['dike'], fill=(206, 212, 190), outline=MUTED)
    poly(dr, D['moat'], fill=WATER, outline=WATER_E, width=2)
    poly(dr, D['berm'], fill=(222, 218, 204), outline=WATER_E, width=2)
    poly(dr, D['outline'], fill=(236, 232, 222))
    for f in D['floors']:
        poly(dr, f['pts'], fill=floors_by(f), outline=(190, 184, 170))
    poly(dr, D['inner']['bank'], fill=WATER, outline=WATER_E, width=2)
    poly(dr, D['inner']['apron'], fill=(238, 234, 224), outline=WATER_E, width=2)
    for i in D['islands']:
        poly(dr, i['pts'], fill=SIDE_FILL['heirs'], outline=SIDE_INK['heirs'], width=2)
    for b in D['bridges']:
        poly(dr, rect_of(b['a'], b['b'], b['w']), fill=(214, 208, 194), outline=MUTED)
    for t in D['terraces']:
        poly(dr, t['pts'], fill=None, outline=(170, 160, 140), width=2)
    # the Sanctum: the podium, its six ministries, the star over it
    RP = D['sanctum']['RP']
    pod = [[RP * math.cos(k * math.pi / 3), RP * math.sin(k * math.pi / 3)] for k in range(6)]
    poly(dr, pod, fill=(252, 250, 244), outline=(140, 106, 52), width=5)
    for m in D['sanctum']['mins']:
        poly(dr, m.get('star') or [[m['c'][0] + m['R'] * math.cos(m['th'] + k * math.pi / 3), m['c'][1] + m['R'] * math.sin(m['th'] + k * math.pi / 3)] for k in range(6)],
             fill=(236, 230, 214), outline=(140, 106, 52), width=2)
    # the star, tier on tier (the target's own outlines: SANCTUM.outline(i))
    for i, tp in enumerate(D['sanctum'].get('tiers') or [D['sanctum']['solid']]):
        poly(dr, tp, fill=(226 + 6 * i, 220 + 6 * i, 204 + 8 * i), outline=(140, 106, 52), width=3 if i == 0 else 2)
    for t in D['trees']:
        x, y = X(t['at'])
        dr.ellipse([x - 4, y - 4, x + 4, y + 4], fill=(120, 158, 96))


def structures(dr, colour):
    for w in D['walls']:
        poly(dr, rect_of(w['a'], w['b'], max(w['t'], 3.2)), fill=colour(w, 'wall'))
    for r in D['ranges']:
        poly(dr, r['rect'], fill=colour(r, 'range'), outline=INK)
    for s in D['stars']:
        for k, t in enumerate(s['tiers']):
            poly(dr, t, fill=colour(s, 'star') if k == 0 else None, outline=INK if k == 0 else (255, 255, 255), width=2 if k == 0 else 1)
    for g in D['gates']:
        poly(dr, gate_rect(g), fill=colour(g, 'gate'), outline=INK, width=2)
    for t in D['turrets']:
        x, y = X([t['x'], t['z']])
        r = t['r'] * S
        dr.ellipse([x - r, y - r, x + r, y + r], fill=colour(t, 'turret'), outline=INK)
    for h in D['heads']:
        x, y = X([h['at'][0], h['at'][2]])
        c = {'gold': (214, 170, 40), 'silver': (190, 194, 200), 'bronze': (160, 104, 50), 'gunmetal': (70, 74, 82), 'stone': (150, 146, 138)}.get(h['metal'], INK)
        r = 3 if h['h'] < 8 else 6
        dr.ellipse([x - r, y - r, x + r, y + r], fill=(255, 255, 255) if h['veiled'] else c, outline=INK)
    for m in D['masts']:
        dr.line([X(m['a']), X(m['b'])], fill=(190, 96, 70), width=4)


def furniture(dr, title, sub):
    f = font(54, True)
    dr.text((60, 44), title, font=f, fill=INK)
    dr.text((62, 112), sub, font=font(26), fill=MUTED)
    # north arrow and scale bar
    ax, ay = PW - 150, 170
    dr.polygon([(ax, ay - 70), (ax - 22, ay + 10), (ax, ay - 6), (ax + 22, ay + 10)], fill=INK)
    dr.text((ax, ay + 40), 'N', font=font(34, True), fill=INK, anchor='mm')
    bx, by = 70, PH - 80
    dr.line([(bx, by), (bx + 200 * S, by)], fill=INK, width=5)
    for i in range(0, 201, 50):
        dr.line([(bx + i * S, by - 10), (bx + i * S, by + 10)], fill=INK, width=3)
    dr.text((bx, by + 34), '0', font=font(24), fill=INK, anchor='mm')
    dr.text((bx + 200 * S, by + 34), '200 m', font=font(24), fill=INK, anchor='mm')


def names(dr, numbered):
    for pt in POINTS:
        c = pt['court']['c']
        th = pt['th']
        out = [c[0] + math.cos(th) * 196, c[1] + math.sin(th) * 196]
        label(dr, out, pt['name'].replace('The ', '').upper(), font(27, True), fill=SIDE_INK[pt['side']])
    for g in D['gates']:
        if g['kind'] == 'outer':
            p = [g['x'] + math.cos(g['th']) * 44, g['z'] + math.sin(g['th']) * 44]
            label(dr, p, g['name'].replace('The ', ''), font(22), fill=INK)
    for i in D['islands']:
        th = math.atan2(i['c'][1], i['c'][0])
        label(dr, [i['c'][0] - math.cos(th) * 44, i['c'][1] - math.sin(th) * 44], i['name'].replace('The Island of ', '').replace('the ', ''), font(18), fill=SIDE_INK['heirs'])
    for m in D['sanctum']['ministries']:
        label(dr, [m['r'] * 0.78 * math.cos(m['th']), m['r'] * 0.78 * math.sin(m['th'])], m['office'].upper(), font(20, True), fill=(120, 90, 40))
    label(dr, [0, -24], 'THE SANCTUM', font(40, True), fill=(120, 90, 40))
    label(dr, [0, 22], 'the Ancient arcology, kept', font(22), fill=(120, 90, 40))
    label(dr, [0, 392], 'the Mirror Moat', font(20), fill=WATER_E)
    label(dr, [0, 946], 'the outer moat', font(20), fill=WATER_E)
    for s in D['stars']:
        if s['id'] in numbered:
            x, y = X([s['cx'], s['cz']])
            n = str(numbered[s['id']])
            r = 15
            dr.ellipse([x - r, y - r, x + r, y + r], fill=PAPER, outline=INK, width=2)
            dr.text((x, y), n, font=font(17, True), fill=INK, anchor='mm')


def side_panel(img, blocks):
    """blocks: [(heading, [(swatch or None, text)])] drawn down the right-hand panel."""
    dr = ImageDraw.Draw(img)
    x0, y = PW + 30, 50
    dr.line([(PW, 30), (PW, PH - 30)], fill=(200, 194, 180), width=2)
    for head, rows in blocks:
        dr.text((x0, y), head, font=font(28, True), fill=INK)
        y += 42
        for sw, text, *rest in rows:
            f = font(rest[0] if rest else 19)
            tx = x0
            if sw is not None:
                dr.rectangle([x0, y + 2, x0 + 30, y + 22], fill=sw, outline=INK)
                tx = x0 + 42
            for ln in wrap(dr, text, f, PW + SIDE - 40 - tx):
                dr.text((tx, y), ln, font=f, fill=INK)
                y += f.size + 6
            y += 3
        y += 20
    return y


NUM = {}
KEY = []
for pt in POINTS:
    rows = []
    for s in D['stars']:
        if s['point'] == pt['k'] and s['kind'] != 'pavilion':
            NUM[s['id']] = len(NUM) + 1
            rows.append((NUM[s['id']], s))
    KEY.append((pt, rows))
for s in D['stars']:
    if s['id'] not in NUM:
        NUM[s['id']] = len(NUM) + 1


def era_tag(e):
    return ERAS[e]['name']


def sheet_functions():
    img = Image.new('RGB', (PW + SIDE, PH), PAPER)
    dr = ImageDraw.Draw(img)
    floor_fill = {}
    for pt in POINTS:
        floor_fill[pt['court']['id'] + '.floor'] = SIDE_FILL[pt['side']]
        floor_fill[pt['barbican']['id'] + '.floor'] = (232, 228, 218)
        for y in pt['yards']:
            floor_fill[y['id'] + '.floor'] = YARD_FILL
    base(dr, lambda f: floor_fill.get(f['id'], (238, 234, 224)))

    def colour(o, kind):
        if kind in ('wall', 'turret'):
            return (92, 88, 82)
        if kind == 'gate':
            return (150, 110, 60)
        if kind == 'range':
            return USE_FILL.get(o['use'], (150, 150, 150))
        return USE_FILL.get(FN_USE.get(o['fn'], 'office'), (150, 150, 150))
    structures(dr, colour)
    names(dr, NUM)
    for pt in POINTS:
        for y in pt['yards']:
            label(dr, [y['c'][0], y['c'][1] + 34], y['office'], font(17, True), fill=(60, 96, 60))
    furniture(dr, 'The Forbidden City of Fulcrum: courts by function',
              'A hexagram of six great hexagonal courts round the Sanctum; twelve bureau yards under the Six Ministries; six islands of the Heirs. Seed %d.' % D['seed'])
    Z = D['size']
    blocks = [('Whose ground', [(SIDE_FILL['state'], 'a court of the State (Petitions, the Brush, the Wardens)'),
                               (SIDE_FILL['heirs'], 'a court or island of the Heirs (the Household, the Ancestors, the Call)'),
                               (YARD_FILL, 'a bureau yard: two per ministry, beside the valley its ministry stands over')]),
              ('What a building is for', [(USE_FILL[u], '%s: %s m2, %s people' % (u, format(Z['byUse'].get(u, 0), ','), format(Z['peopleByUse'].get(u, 0), ','))) for u in
                                          ('ceremony', 'shrine', 'office', 'archive', 'household', 'works', 'store', 'guard')])]
    for pt, rows in KEY:
        head = '%s  (%s, depth %d%s)' % (pt['name'], 'the State' if pt['side'] == 'state' else 'the Heirs', D['depth']['all'].get(pt['court']['id'], 0),
                                          ', leaving only' if pt['traffic'] == 'out' else '')
        lines = [(None, pt['what'], 17)]
        lines += [(None, '%d  %s: %s (%s)' % (n, s['name'].replace('The ', ''), s['fn'], era_tag(s['era'])), 17) for n, s in rows]
        rg = {}
        for r in D['ranges']:
            if r['point'] == pt['k']:
                k = (r['name'].rstrip('0123456789 '), r['use'], r['era'])
                rg[k] = rg.get(k, 0) + 1
        lines += [(None, 'ranges: ' + '; '.join('%d x %s (%s, %s)' % (n, k[0], k[1], era_tag(k[2])) for k, n in rg.items()), 17)]
        blocks.append((head, lines))
    blocks.append(('Islands in the Mirror Moat (Heirs only)', [(None, '; '.join('%s: %s' % (i['name'].replace('The Island of ', ''), i['fn']) for i in D['islands']), 17)]))
    side_panel(img, blocks)
    img.save(os.path.join(OUT, 'forbidden-city-functions.png'), optimize=True)


def sheet_strata():
    img = Image.new('RGB', (PW + SIDE, PH), PAPER)
    dr = ImageDraw.Draw(img)
    base(dr, lambda f: (240, 237, 229))
    structures(dr, lambda o, kind: ERA_FILL.get(o.get('era'), (150, 150, 150)))
    names(dr, {})
    for sc in D['scaffolds']:
        x, y = X(sc['c'])
        r = sc['r'] * S + 4
        dr.ellipse([x - r, y - r, x + r, y + r], outline=ERA_FILL['e4'], width=4)
    for s in D['stars']:
        if s['state'] != 'standing':
            x, y = X([s['cx'], s['cz']])
            r = s['R'] * S + 6
            dr.ellipse([x - r, y - r, x + r, y + r], outline=ERA_FILL['e4'], width=4)
    furniture(dr, 'The Forbidden City of Fulcrum: a thousand years of building',
              'Every wall, gate, hall and range by the stratum that raised it. The Sanctum and the Star of the Call are the Ancients\'; all else is the Heirs\'.')
    Z = D['size']
    rows = []
    for e in D['eras']:
        when = 'before the Cataclysm, kept' if e['kept'] else '%d to %d years ago' % (e['from'], e['to'])
        rows.append((ERA_FILL[e['id']], '%s (%s): %d%% of the floor. %s' % (e['name'], when, round(100 * Z['share'].get(e['id'], 0)), e['what'])))
    blocks = [('The five strata', rows)]
    pal = []
    for role in ('wall', 'roof', 'trim', 'stone', 'pave'):
        pal.append((None, role, 19))
    blocks.append(('The midway style', [(None, 'Each stratum stands at a point t between the Star Arcology (0: dark hull, steel roofs, pale gold) and the Sanctum (1: white, '
                                          'bronze). The house palette is t = 0.5; the floor-weighted mean of what stands is t = %.2f.' % Z['meanT'])]))
    y = side_panel(img, blocks)
    # the palette table: rows = roles, columns = Star, e1..e4, house, Sanctum
    cols = [('Star', D['src']['star'])] + [(e['name'], None, e) for e in D['eras'] if not e['kept']] + [('house', D['src']['house']), ('Sanctum', D['src']['sanctum'])]
    x0, cw, rh = PW + 150, 180, 62
    f = font(18, True)
    for i, c in enumerate(cols):
        dr.text((x0 + i * cw + cw / 2, y), c[0], font=f, fill=INK, anchor='mm')
        if len(c) == 3:
            dr.text((x0 + i * cw + cw / 2, y + 22), 't %.2f' % c[2]['t'], font=font(16), fill=MUTED, anchor='mm')
    dr.text((x0 + cw / 2, y + 22), 't 0', font=font(16), fill=MUTED, anchor='mm')
    dr.text((x0 + 5 * cw + cw / 2, y + 22), 't 0.50', font=font(16), fill=MUTED, anchor='mm')
    dr.text((x0 + 6 * cw + cw / 2, y + 22), 't 1', font=font(16), fill=MUTED, anchor='mm')
    y += 44
    for j, role in enumerate(('wall', 'roof', 'trim')):
        dr.text((PW + 34, y + j * rh + rh / 2), role, font=font(20, True), fill=INK, anchor='lm')
        for i, c in enumerate(cols):
            h = c[2][role] if len(c) == 3 else c[1][role]
            dr.rectangle([x0 + i * cw + 6, y + j * rh + 4, x0 + (i + 1) * cw - 6, y + (j + 1) * rh - 4], fill=hexrgb(h), outline=INK)
    y += 3 * rh + 30
    late = [s for s in D['stars'] if s['era'] == 'e4'] + [r for r in D['ranges'] if r['era'] == 'e4']
    old = [s for s in D['stars'] if s['era'] in ('e0', 'e1')]
    more = [('Oldest standing', [(None, '; '.join('%s (%s)' % (s['name'], era_tag(s['era'])) for s in old), 17)]),
            ('Latter-day additions', [(None, '; '.join(sorted(set(s['name'].rstrip('0123456789 ') for s in late))) +
                                       '; the Listening Arches (wire masts over the Court of Wardens); electric standards on the Ring Avenue; '
                                       'the pneumatic tube exchange. Ringed: work under scaffold today.', 17)]),
            ('Heads', [(None, '%d carved heads: gold, silver, bronze and gunmetal by the rank of the dead Heir, stone for a human servant; every eye closed; '
                               '%d veiled (white).' % (len(D['heads']), sum(1 for h in D['heads'] if h['veiled'])), 17)])]
    x1 = PW + 30
    for head, lines in more:
        dr.text((x1, y), head, font=font(28, True), fill=INK)
        y += 42
        for _, text, sz in lines:
            ff = font(sz)
            for ln in wrap(dr, text, ff, SIDE - 70):
                dr.text((x1, y), ln, font=ff, fill=INK)
                y += sz + 6
        y += 22
    img.save(os.path.join(OUT, 'forbidden-city-strata.png'), optimize=True)


def areas_md():
    Z = D['size']
    L = ['# The Forbidden City of Fulcrum: areas and people', '',
         'Written by `fc_blueprint.py` from the plan (`node layout_dump.js`). Do not edit: change the plan and run it again.', '',
         '| | |', '|---|---|',
         '| Precinct inside the outer wall | %.1f ha |' % (Z['area'] / 1e4),
         '| Floor (all storeys) | %s m2 |' % format(Z['floor'], ','),
         '| Building footprint | %s m2 |' % format(Z['footprint'], ','),
         '| People by day | %s |' % format(Z['people'], ','),
         '| of them living in | %s |' % format(Z['residents'], ','),
         '| Strata mean t (0 the Star Arcology, 1 the Sanctum) | %.3f |' % Z['meanT'], '',
         '## By use', '', '| Use | Floor m2 | m2 a head | People |', '|---|---:|---:|---:|']
    for u in sorted(Z['byUse'], key=lambda k: -Z['byUse'][k]):
        L.append('| %s | %s | %s | %s |' % (u, format(Z['byUse'][u], ','), D['density'][u], format(Z['peopleByUse'].get(u, 0), ',')))
    L += ['', '## By stratum', '', '| Stratum | When | t | Floor m2 | Share |', '|---|---|---:|---:|---:|']
    for e in D['eras']:
        when = 'before the Cataclysm, kept' if e['kept'] else '%d to %d years ago' % (e['from'], e['to'])
        L.append('| %s | %s | %.2f | %s | %d%% |' % (e['name'], when, e['t'], format(Z['byEra'].get(e['id'], 0), ','), round(100 * Z['share'].get(e['id'], 0))))
    L += ['', '## By court', '', '| Court | Whose | Depth | Floor m2 | Open ground |', '|---|---|---:|---:|---:|']
    for pt in POINTS:
        c = Z['courts'][pt['code']]
        L.append('| %s | %s | %d | %s | %d%% |' % (pt['name'], pt['side'], D['depth']['all'].get(pt['court']['id'], 0), format(Z['byPoint'][pt['code']], ','), round(100 * c['open'])))
    L += ['', '## Every named building', '', '| # | Building | Court | Function | Stratum | Style | Height m |', '|---:|---|---|---|---|---|---:|']
    for s in D['stars']:
        where = POINTS[s['point']]['name'] if s['point'] is not None and s['kind'] != 'pavilion' else 'the Mirror Moat'
        L.append('| %d | %s | %s | %s | %s | %s | %.1f |' % (NUM[s['id']], s['name'], where, s['fn'], era_tag(s['era']), s['style'], s['height']))
    with open(os.path.join(HERE, 'AREAS.md'), 'w', encoding='utf-8', newline='\n') as fh:
        fh.write('\n'.join(L) + '\n')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    sheet_functions()
    sheet_strata()
    areas_md()
    print('wrote floors/forbidden-city-functions.png, floors/forbidden-city-strata.png, AREAS.md')
