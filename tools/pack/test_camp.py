#!/usr/bin/env python3
"""tools/pack/test_camp.py: the camp rule (camp.py) on a made-up manifest.

  python tools/pack/test_camp.py
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import camp  # noqa: E402

COUNT = [0]
FAILS = []


def ok(cond, what):
    COUNT[0] += 1
    if not cond:
        FAILS.append(what)
        print('FAIL', what)


def manifest():
    ids = set(v for s in camp.STYLES.values() for v in s.values())
    pieces = []
    for k, pid in enumerate(sorted(ids)):
        w, d = 4.0 + (k % 5) * 1.5, 5.0 + (k % 3) * 2.0
        # every third piece's footprint off its origin, as a tent with its gear to one side
        cx = 1.0 if k % 3 == 0 else 0.0
        pieces.append({'id': pid, 'file': 'Models/tents/%s.glb' % pid,
                       'bounds': {'min': [cx - w / 2, 0, -d / 2], 'max': [cx + w / 2, 3, d / 2]}})
    return {'pieces': pieces}


def main():
    man = manifest()
    prog = dict(camp.program(12))
    ok(prog['leader'] == 1 and prog['sleep'] == 2 and 'council' not in prog, '12 heads: a leader, two sleeping tents, no council')
    prog = dict(camp.program(120))
    ok(prog['sleep'] == 23 and prog['council'] == 1 and prog['workshop'] == 2 and prog['guard'] == 4,
       '120 heads: 23 sleeping tents, a council, two workshops, four guard tents')
    for style in camp.STYLES:
        for form in camp.FORMATIONS:
            for heads in camp.HEADS:
                c = camp.layout(man, heads, style, form)
                n = sum(n for _, n in camp.program(heads))
                ok(c['audit']['overlaps'] == 0 and not c['short'] and len(c['records']) == n,
                   '%s %s %d: all %d placed, none within the gap (%s, short %s)' % (
                       style, form, heads, n, c['audit'], c['short']))
                # the latrines and pickets stand outside the camp, but by it: within 25 m of a tent (a second arc out at 120 heads)
                recs = [dict(r, **r['footprint']) for r in c['records']]
                inner = [r for r in recs if r['role'] not in camp.OUTSIDE]
                far = 0.0
                for r in recs:
                    if r['role'] in camp.OUTSIDE:
                        far = max(far, min(min(math.hypot(p[0] - q[0], p[1] - q[1]) for p in camp.corners(r)
                                               for q in camp.corners(t)) for t in inner))
                ok(far <= 25.0, '%s %s %d: latrines and pickets within 25 m of a tent (%.1f m)' % (style, form, heads, far))
    a = camp.layout(man, 40, 'army', 'ring')
    b = camp.layout(man, 40, 'army', 'ring')
    ok(a == b, 'the same camp twice is the same camp')
    lead = [r for r in a['records'] if r['role'] == 'leader'][0]
    ok(lead['z'] < 0 and abs(lead['x']) < 1e-6, 'in a ring the leader stands opposite the way in (+Z)')
    for r in a['records']:
        if r['role'] in camp.OUTSIDE:
            continue
        door = (r['x'] + math.sin(r['ry']), r['z'] + math.cos(r['ry']))
        ok(math.hypot(*door) < math.hypot(r['x'], r['z']), '%s faces the hearth' % r['id'])
    rows = camp.layout(man, 40, 'army', 'rows')
    head = [r for r in rows['records'] if r['role'] == 'leader'][0]
    others = [r for r in rows['records'] if r['role'] not in camp.OUTSIDE and r['role'] != 'leader']
    # every street starts at the head, so the leader is in the head row: its near edge level with the first tents'
    edge = lambda r: r['z'] - max(r['footprint']['w'], r['footprint']['d']) / 2
    ok(edge(head) <= min(edge(r) for r in others) + 0.6 and head['z'] < sum(r['z'] for r in others) / len(others),
       'in rows the leader is in the head row, the far end from the way in')
    # the audit itself: two pieces moved onto each other are found
    bad = [dict(r, **r['footprint']) for r in a['records']]
    bad[1]['x'], bad[1]['z'] = bad[0]['x'], bad[0]['z']
    ok(camp.audit(bad)['overlaps'] >= 1, 'the audit finds two pieces on one spot')
    print('test_camp: %d checks, %d failed' % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
