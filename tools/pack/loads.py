#!/usr/bin/env python3
"""tools/pack/loads.py: what of one pack's goods fits on another pack's beds.

A carrier (a wagon, a pack animal) declares beds in its manifest: flat rectangles with a load depth and a mass limit.
A good (a prop of the cargo pack) has a size and what it holds. The rule is the game's (godot/krator/CARGO.md,
`KratorItemCatalog._cargo_layout`): units in columns, rows and layers with a gap, the bottom layer first, never more
than the bed shows and never more than the carrier's mass limit. One difference: a unit may be turned a quarter about Y
when that lays more, since a pack has no fixed facing for a crate.

  layout(bed size, depth, unit size)   {cols, rows, layers, turned, units}
  place(lay, u)                        unit u's (x, y, z) from the bed's socket
  table(carrier manifest, cargo manifest)
  python tools/pack/loads.py <carrier pack folder> <cargo pack folder>      # prints the table's summary
"""
import json
import math
import os
import sys

GAP = 0.02


def layout(bed, depth, size):
    """How units of `size` (w, h, d) lie on a bed of `bed` (width, length) and `depth`."""
    best = None
    for turned in (False, True):
        w, d = (size[2], size[0]) if turned else (size[0], size[2])
        cols = int(math.floor((bed[0] + GAP + 1e-9) / (w + GAP)))
        rows = int(math.floor((bed[1] + GAP + 1e-9) / (d + GAP)))
        layers = int(math.floor((depth + 1e-4) / max(0.01, size[1])))
        units = max(0, cols) * max(0, rows) * max(0, layers)
        lay = {'cols': cols, 'rows': rows, 'layers': layers, 'turned': turned, 'units': units, 'w': w, 'd': d,
               'h': size[1]}
        if best is None or units > best['units']:
            best = lay
    return best


def place(lay, u):
    per = lay['cols'] * lay['rows']
    layer = u // per
    r = (u % per) // lay['cols']
    c = u % lay['cols']
    return [round((c - (lay['cols'] - 1) * 0.5) * (lay['w'] + GAP), 4), round(layer * lay['h'], 4),
            round((r - (lay['rows'] - 1) * 0.5) * (lay['d'] + GAP), 4)]


def unit_kg(piece):
    """What one whole prop of the cargo pack weighs in goods: a parcel or a store its holds_kg, a stack its pieces."""
    c = piece.get('cargo') or {}
    if c.get('mode') == 'stack':
        kg = c.get('piece_kg', [])
        return sum(kg[s['piece']] for s in c.get('slots', []) if s['piece'] < len(kg))
    return float(c.get('holds_kg', 0) or 0)


def fit(carrier, piece):
    """One good on one carrier: units on each bed, cut at the carrier's mass limit."""
    kg = unit_kg(piece)
    ld = carrier['load']
    beds = []
    total = 0
    for b in ld['beds']:
        lay = layout(b['size'], b['depth'], piece['size'])
        beds.append({'socket': b['socket'], 'cols': lay['cols'], 'rows': lay['rows'], 'layers': lay['layers'],
                     'turned': lay['turned'], 'units': lay['units']})
        total += lay['units']
    by_mass = int(math.floor(ld['holds_kg'] / kg + 1e-6)) if kg > 0 else total
    units = min(total, by_mass)
    for b, n in zip(beds, allot([b['units'] for b in beds], [b['socket'] for b in ld['beds']], units)):
        b['laid'] = n
    return {'units': units, 'by_space': total, 'by_mass': by_mass if kg > 0 else None,
            'kg': round(units * kg, 2), 'unit_kg': round(kg, 3), 'beds': beds}


def allot(room, sockets, units):
    """How many of `units` each bed takes, given the room on each: a pair of side beds (`..._Left`, `..._Right`)
    first and in turn, one unit each, so an animal is loaded evenly; then the other beds in order."""
    laid = [0] * len(room)
    side = [i for i, s in enumerate(sockets) if s.endswith('_Left') or s.endswith('_Right')]
    rest = [i for i in range(len(room)) if i not in side]
    left = units
    while left > 0 and side:
        moved = False
        for i in side:
            if left > 0 and laid[i] < room[i]:
                laid[i] += 1
                left -= 1
                moved = True
        if not moved:
            break
    for i in rest:
        n = min(left, room[i])
        laid[i] = n
        left -= n
    return laid


def table(man, cman):
    carriers = [p for p in man['pieces'] if p.get('load')]
    goods = [p for p in cman['pieces'] if p.get('cargo')]
    rows = {}
    fitn = 0
    for c in carriers:
        row = {}
        for g in goods:
            f = fit(c, g)
            if f['units'] > 0:
                fitn += 1
            row[g['id']] = [f['units'], f['kg'], 'mass' if (f['by_mass'] is not None and f['by_mass'] < f['by_space'])
                            else 'space']
        rows[c['id']] = row
    return {'gap': GAP, 'cargo_pack': cman['pack']['id'], 'cargo_version': cman['pack']['version'],
            'columns': ['units', 'kg', 'limit'], 'beds': sum(len(c['load']['beds']) for c in carriers),
            'props': len(goods), 'carriers': len(carriers), 'fit': fitn, 'loads': rows}


def markdown(tab, man, cman):
    goods = {p['id']: p for p in cman['pieces']}
    lines = ['# %s: what fits on what' % man['pack']['title'], '',
             'Every prop of %s (version %s) on every carrier here, by the rule in README.md. A cell is the units that'
             ' fit and their mass in goods; `m` marks a load cut by the carrier\'s mass limit, not by its beds.' % (
                 cman['pack']['title'], cman['pack']['version']), '']
    carriers = [p for p in man['pieces'] if p.get('load')]
    lines += ['## The carriers', '', '| Carrier | Carries | Beds (w x l x depth, m) | Props that fit, of %d |' % tab['props'],
              '|---|---|---|---|']
    for c in carriers:
        row = tab['loads'][c['id']]
        lines.append('| `%s` | %g kg | %s | %d |' % (
            c['id'], c['load']['holds_kg'],
            '; '.join('%.2f x %.2f x %.2f' % (b['size'][0], b['size'][1], b['depth']) for b in c['load']['beds']),
            sum(1 for v in row.values() if v[0] > 0)))
    none = [g for g in sorted(goods) if g in next(iter(tab['loads'].values()), {})
            and all(tab['loads'][c['id']][g][0] == 0 for c in carriers)]
    lines += ['', '%d props fit on no carrier here: %s.' % (len(none), ', '.join('`%s`' % g for g in none) or 'none'), '']
    cats = {}
    for g in goods.values():
        if g.get('cargo'):
            cats.setdefault(g['category'], []).append(g['id'])
    for cat in sorted(cats):
        lines += ['## %s' % cman['categories'][cat]['title'], '',
                  '| Prop (w x h x d, m) | ' + ' | '.join('`%s`' % c['id'] for c in carriers) + ' |',
                  '|---|' + '---|' * len(carriers)]
        for g in sorted(cats[cat]):
            s = goods[g]['size']
            cells = []
            for c in carriers:
                u, kg, lim = tab['loads'][c['id']][g]
                cells.append('-' if u == 0 else '%d, %g kg%s' % (u, kg, ' m' if lim == 'mass' else ''))
            lines.append('| `%s` (%.2f x %.2f x %.2f) | %s |' % (g, s[0], s[1], s[2], ' | '.join(cells)))
        lines.append('')
    return '\n'.join(lines)


if __name__ == '__main__':
    with open(os.path.join(sys.argv[1], 'manifest.json'), encoding='utf-8') as fh:
        m = json.load(fh)
    with open(os.path.join(sys.argv[2], 'manifest.json'), encoding='utf-8') as fh:
        cm = json.load(fh)
    t = table(m, cm)
    print('%d carriers, %d beds, %d props, %d pairs fit' % (t['carriers'], t['beds'], t['props'], t['fit']))
    for cid, row in t['loads'].items():
        print('  %-34s %3d props fit, most units %d' % (cid, sum(1 for v in row.values() if v[0] > 0),
                                                       max([v[0] for v in row.values()] or [0])))
