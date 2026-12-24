#!/usr/bin/env python3
"""camp_layout.py: a camp from a head count, as a list of pieces to place. Data in, data out: no engine needed.

Give it the pack's manifest (each piece's footprint), a head count, a style and a formation; it returns records
{piece, file, role, x, z, ry} (metres; ry turns the piece's +Z, its door, toward where the camp faces) and an
audit. The same rule in any engine gives the same camp: nothing is random.

  Styles (which piece each role takes): army, steppe, desert, expedition.
  Formations:
    ring       doors round an open common with the hearth in the middle; the leader's tent opposite the way in,
               the council beside it, sleeping tents round, the workshops, stores and mess nearest the way in;
               the latrines and the picket shelters outside the ring, downwind
    horseshoe  the same, open over a quarter of the ring toward the way in
    rows       an army's lines: streets running from the way in, tents either side facing the street, the leader
               and council at the head, the mess and stores at the foot, latrines and pickets behind
    halt       a night halt along a road: tents either side, doors to the road, guards at both ends
  The program for N heads: one leader's tent; a sleeping tent each 5 heads (a household); from 40 heads a council
  tent; a mess, a store, a latrine screen and a picket shelter each 40 heads; a guard tent each 30; a workshop
  from 40 and a second from 120.
  Every piece keeps `gap` metres (2) from every other by its footprint (its bounds seen from above, guy lines
  and the gear beside it included), tested exactly as turned boxes: audit.overlaps is 0 or the camp is wrong.

  python camp_layout.py <pack folder> --heads 40 --style army --formation ring [--out camp.json]
  python camp_layout.py <pack folder> --all <folder>     every style, formation and 12, 40, 120 heads
"""
import argparse
import json
import math
import os

GAP = 2.0
COMMON = 14.0
HOUSEHOLD = 5
STYLES = {
    'army': {'leader': 'round_end_tent_large', 'council': 'marquee_medium', 'sleep': 'ridge_tent_medium',
             'mess': 'round_end_tent_medium', 'store': 'ridge_tent_large', 'guard': 'wedge_tent_medium',
             'workshop': 'fly_shelter_large', 'pickets': 'fly_shelter_large', 'latrine': 'privacy_screen'},
    'steppe': {'leader': 'yurt_large', 'council': 'bell_tent_large', 'sleep': 'yurt_medium', 'mess': 'yurt_small',
               'store': 'wagon_tent', 'guard': 'cone_tent_small', 'workshop': 'fly_shelter_large',
               'pickets': 'fly_shelter_large', 'latrine': 'privacy_screen'},
    'desert': {'leader': 'black_tent_large', 'council': 'goat_hair_tent_long', 'sleep': 'black_tent_medium',
               'mess': 'goat_hair_tent_three_pole', 'store': 'ridge_tent_large', 'guard': 'wedge_tent_small',
               'workshop': 'awning_shelter', 'pickets': 'fly_shelter_large', 'latrine': 'privacy_screen'},
    'expedition': {'leader': 'marquee_medium', 'council': 'bell_tent_medium', 'sleep': 'wedge_tent_medium',
                   'mess': 'round_end_tent_medium', 'store': 'wagon_tent', 'guard': 'wedge_tent_small',
                   'workshop': 'ridge_tent_medium', 'pickets': 'fly_shelter_medium', 'latrine': 'privacy_screen'},
}
FORMATIONS = ('ring', 'horseshoe', 'rows', 'halt')
HEADS = (12, 40, 120)
RANK = {'leader': 0, 'council': 1, 'sleep': 3, 'guard': 4, 'workshop': 5, 'store': 5, 'mess': 6}
OUTSIDE = ('latrine', 'pickets')


def program(heads):
    """[(role, n)] for a head count."""
    per = lambda k: max(1, int(math.ceil(heads / float(k))))
    out = [('leader', 1)]
    if heads >= 40:
        out.append(('council', 1))
    out.append(('sleep', max(1, int(math.ceil(max(0, heads - HOUSEHOLD) / float(HOUSEHOLD))))))
    out += [('mess', per(40)), ('store', per(40))]
    if heads >= 12:
        out.append(('guard', per(30)))
    if heads >= 40:
        out.append(('workshop', 2 if heads >= 120 else 1))
    out += [('latrine', per(40)), ('pickets', per(40))]
    return out


def footprint(piece):
    """(w, d, cx, cz): the piece's bounds seen from above, and their middle from its origin."""
    b = piece['bounds']
    lo, hi = b['min'], b['max']
    return hi[0] - lo[0], hi[2] - lo[2], (lo[0] + hi[0]) / 2.0, (lo[2] + hi[2]) / 2.0


def corners(r, pad=0.0):
    """The footprint's four corners on the ground, turned by ry (+Z local is (sin ry, cos ry))."""
    c, s = math.cos(r['ry']), math.sin(r['ry'])
    ox = r['x'] + c * r['cx'] + s * r['cz']
    oz = r['z'] - s * r['cx'] + c * r['cz']
    hw, hd = r['w'] / 2.0 + pad, r['d'] / 2.0 + pad
    return [(ox + c * hw * a + s * hd * b, oz - s * hw * a + c * hd * b) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]


def apart(A, B):
    """True when two convex quads are separated (an exact test on both quads' edge normals)."""
    for P in (A, B):
        for j in range(4):
            a, b = P[j], P[(j + 1) % 4]
            nx, nz = -(b[1] - a[1]), b[0] - a[0]
            pa = [q[0] * nx + q[1] * nz for q in A]
            pb = [q[0] * nx + q[1] * nz for q in B]
            if max(pa) <= min(pb) + 1e-6 or max(pb) <= min(pa) + 1e-6:
                return True
    return False


def overlaps(a, b, gap):
    return not apart(corners(a, gap / 2.0), corners(b, gap / 2.0))


def audit(records, gap=GAP):
    n = 0
    for i in range(len(records)):
        for j in range(i + 1, len(records)):
            if overlaps(records[i], records[j], gap - 0.01):
                n += 1
    return {'overlaps': n, 'pieces': len(records)}


def layout(man, heads, style, formation, gap=GAP, way=(0.0, 1.0), wind=(0.7071, -0.7071)):
    """{heads, style, formation, gap, hearth, way, records: [...], short: [...], audit}."""
    pieces = {p['id']: p for p in man['pieces']}
    roles = STYLES[style]
    want = []
    for role, n in program(heads):
        pid = roles[role]
        if pid not in pieces:
            raise KeyError('the style %s names %s, which the pack does not have' % (style, pid))
        w, d, cx, cz = footprint(pieces[pid])
        for k in range(n):
            want.append({'id': '%s_%d' % (role, k + 1), 'role': role, 'piece': pid, 'file': pieces[pid]['file'],
                         'w': w, 'd': d, 'cx': cx, 'cz': cz})
    placed, short = [], []

    def fits(r):
        return all(not overlaps(r, q, gap) for q in placed)

    def face(r, tx, tz):
        r['ry'] = math.atan2(tx - r['x'], tz - r['z'])
        return r

    inner = [t for t in want if t['role'] not in OUTSIDE]
    outer = [t for t in want if t['role'] in OUTSIDE]
    order = sorted(inner, key=lambda t: (RANK[t['role']], -t['w'], t['id']))
    ux, uz = way
    wx, wz = wind
    reach = 0.0
    ox = oz = 0.0
    if formation in ('ring', 'horseshoe'):
        arc = lambda t: max(t['w'], t['d']) + gap + 1.5
        opening = math.pi / 2 if formation == 'horseshoe' else 0.55
        total = sum(arc(t) for t in order)
        maxd = max(max(t['w'], t['d']) for t in order)
        R = max(COMMON + maxd / 2.0, total / (2 * math.pi - opening))
        a0 = math.atan2(-uz, -ux)
        left, right, ul, ur = [], [], 0.0, 0.0
        for t in order[1:]:
            if ul <= ur:
                left.append(t)
                ul += arc(t)
            else:
                right.append(t)
                ur += arc(t)
        slots = [(order[0], a0)]
        for side, sg in ((left, 1), (right, -1)):
            a = arc(order[0]) / 2.0 / R
            for t in side:
                da = arc(t) / R
                slots.append((t, a0 + sg * (a + da / 2.0)))
                a += da
        tries = [(0, 0), (2, 0), (0, 0.03), (0, -0.03), (4, 0), (2, 0.05), (2, -0.05), (6, 0), (4, 0.08), (4, -0.08),
                 (9, 0), (12, 0), (9, 0.1), (9, -0.1), (16, 0), (20, 0), (26, 0), (32, 0)]
        for t, a in slots:
            done = False
            for dr, dang in tries:
                half = max(t['w'], t['d']) / 2.0
                r0 = R + half + dr
                if r0 - half < COMMON:
                    continue
                r = face(dict(t, x=math.cos(a + dang) * r0, z=math.sin(a + dang) * r0), 0.0, 0.0)
                if fits(r):
                    placed.append(r)
                    done = True
                    break
            if not done:
                short.append(t['id'])
        reach = R + maxd + 6.0
    elif formation == 'rows':
        # streets along the way in (+way); tents either side of each street, doors to it; the head (leader, council)
        # at the far end from the way in, the mess and stores at the near end
        street = 6.0
        lines = sorted(order, key=lambda t: (0 if t['role'] in ('leader', 'council') else
                                            2 if t['role'] in ('mess', 'store', 'workshop') else 1, t['id']))
        per_line = max(4, int(math.ceil(math.sqrt(len(lines) * 1.5))))
        width = max(max(t['w'], t['d']) for t in lines) + gap
        col = 0
        k = 0
        while k < len(lines):
            # a street: two lines of tents, at x = +-(street/2 + d/2) about the street's axis
            sx = col * (2 * width + street + gap)
            zl = zr = 0.0
            for n in range(per_line * 2):
                if k >= len(lines):
                    break
                t = lines[k]
                side = 1 if n % 2 == 0 else -1
                zz = zl if side == 1 else zr
                half = max(t['w'], t['d']) / 2.0
                done = False
                for step in range(60):
                    x = sx + side * (street / 2.0 + half)
                    r = face(dict(t, x=x, z=-(zz + half + step * 0.5)), sx, -(zz + half + step * 0.5))
                    # local +X along the street; the door faces the street's axis
                    if fits(r):
                        placed.append(r)
                        if side == 1:
                            zl = zz + 2 * half + step * 0.5 + gap
                        else:
                            zr = zz + 2 * half + step * 0.5 + gap
                        done = True
                        break
                if not done:
                    short.append(t['id'])
                k += 1
            col += 1
        # the lines were laid from the head toward -Z: the whole layout turned half round about the hearth (rigid, so
        # nothing comes nearer), the head is the far end from the way in (+Z) and the streets open toward it
        for r in placed:
            r['x'], r['z'], r['ry'] = -r['x'], -r['z'], r['ry'] + math.pi
        # the arcs for the latrines and pickets centre on the lines' middle, not on the hearth at their head
        if placed:
            ox = (min(r['x'] - max(r['w'], r['d']) / 2.0 for r in placed) + max(r['x'] + max(r['w'], r['d']) / 2.0 for r in placed)) / 2.0
            oz = (min(r['z'] - max(r['w'], r['d']) / 2.0 for r in placed) + max(r['z'] + max(r['w'], r['d']) / 2.0 for r in placed)) / 2.0
        reach = max([math.hypot(r['x'] - ox, r['z'] - oz) + max(r['w'], r['d']) for r in placed] or [10.0])
    elif formation == 'halt':
        # a road along +-way through the origin; tents either side, doors to the road, guards at both ends
        road = 5.0
        guards = [t for t in order if t['role'] == 'guard']
        rest = [t for t in order if t['role'] != 'guard']
        line = guards[:1] + rest + guards[1:]
        zl = zr = 0.0
        for n, t in enumerate(line):
            side = 1 if n % 2 == 0 else -1
            zz = zl if side == 1 else zr
            half = max(t['w'], t['d']) / 2.0
            done = False
            for step in range(80):
                x = side * (road / 2.0 + half)
                zc = zz + half + step * 0.5
                r = face(dict(t, x=x, z=zc), 0.0, zc)
                if fits(r):
                    placed.append(r)
                    if side == 1:
                        zl = zc + half + gap
                    else:
                        zr = zc + half + gap
                    done = True
                    break
            if not done:
                short.append(t['id'])
        # centre the line on the origin along the road
        if placed:
            mid = (min(r['z'] for r in placed) + max(r['z'] for r in placed)) / 2.0
            for r in placed:
                r['z'] -= mid
        reach = max([abs(r['x']) + max(r['w'], r['d']) for r in placed] or [10.0])
    else:
        raise ValueError('no formation %s' % formation)

    # the latrines and pickets: outside, downwind, the first fit on arcs out from the camp
    aw = math.atan2(wz, wx)
    for t in outer:
        done = False
        for ring in range(12):
            r0 = reach + ring * 7.0 + max(t['w'], t['d']) / 2.0
            n = max(3, int(r0 * 2.2 / 6))
            for j in range(n + 1):
                s = 0 if j == 0 else (1 if j % 2 else -1) * int(math.ceil(j / 2.0))
                if abs(s * 6.0 / r0) > 1.4:
                    continue
                a = aw + s * 6.0 / r0
                r = face(dict(t, x=ox + math.cos(a) * r0, z=oz + math.sin(a) * r0), ox, oz)
                if fits(r):
                    placed.append(r)
                    done = True
                    break
            if done:
                break
        if not done:
            short.append(t['id'])

    recs = [{'id': r['id'], 'role': r['role'], 'piece': r['piece'], 'file': r['file'],
             'x': round(r['x'], 3), 'z': round(r['z'], 3), 'ry': round(r['ry'], 5),
             'footprint': {'w': round(r['w'], 3), 'd': round(r['d'], 3), 'cx': round(r['cx'], 3), 'cz': round(r['cz'], 3)}}
            for r in placed]
    check = [dict(q, w=q['footprint']['w'], d=q['footprint']['d'], cx=q['footprint']['cx'], cz=q['footprint']['cz'])
             for q in recs]
    return {'heads': heads, 'style': style, 'formation': formation, 'gap': gap, 'hearth': [0.0, 0.0],
            'way': list(way), 'wind': list(wind), 'records': recs, 'short': short, 'audit': audit(check, gap)}


def write_all(pack_dir, man, out_dir=None):
    """Every style x formation x head count into <pack>/Camps/, and CAMPS.md beside them. Returns the camps."""
    out_dir = out_dir or os.path.join(pack_dir, 'Camps')
    os.makedirs(out_dir, exist_ok=True)
    # the styles as data, which the GDScript and C# rules read (and a buyer edits)
    with open(os.path.join(out_dir, 'styles.json'), 'w', encoding='utf-8', newline='\n') as f:
        json.dump(STYLES, f, indent=1)
        f.write('\n')
    camps = []
    for style in STYLES:
        for form in FORMATIONS:
            for heads in HEADS:
                c = layout(man, heads, style, form)
                name = '%s_%s_%d' % (style, form, heads)
                with open(os.path.join(out_dir, name + '.json'), 'w', encoding='utf-8', newline='\n') as f:
                    json.dump(c, f, indent=1)
                    f.write('\n')
                c['name'] = name
                camps.append(c)
    return camps


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--heads', type=int, default=40)
    ap.add_argument('--style', default='army', help='a style of Camps/styles.json (army, steppe, desert, expedition)')
    ap.add_argument('--formation', default='ring', choices=FORMATIONS)
    ap.add_argument('--gap', type=float, default=GAP)
    ap.add_argument('--out')
    ap.add_argument('--all', metavar='FOLDER')
    a = ap.parse_args()
    with open(os.path.join(a.pack, 'manifest.json'), encoding='utf-8') as f:
        man = json.load(f)
    styles = os.path.join(a.pack, 'Camps', 'styles.json')
    if os.path.isfile(styles) and not a.all:
        # the pack's own table, which a buyer may have edited or added to
        with open(styles, encoding='utf-8') as f:
            STYLES.clear()
            STYLES.update(json.load(f))
    if a.style not in STYLES:
        ap.error('no style %s; the styles are %s' % (a.style, ', '.join(sorted(STYLES))))
    if a.all:
        camps = write_all(a.pack, man, a.all)
        bad = [c['name'] for c in camps if c['audit']['overlaps'] or c['short']]
        print('%d camps written to %s; %d with an overlap or a piece not placed%s' % (
            len(camps), a.all, len(bad), (': ' + ', '.join(bad)) if bad else ''))
        return 1 if bad else 0
    c = layout(man, a.heads, a.style, a.formation, a.gap)
    text = json.dumps(c, indent=1)
    if a.out:
        with open(a.out, 'w', encoding='utf-8', newline='\n') as f:
            f.write(text + '\n')
    else:
        print(text)
    print('%d pieces, %d overlaps, %d not placed' % (len(c['records']), c['audit']['overlaps'], len(c['short'])))
    return 1 if c['audit']['overlaps'] or c['short'] else 0


if __name__ == '__main__':
    raise SystemExit(main())
