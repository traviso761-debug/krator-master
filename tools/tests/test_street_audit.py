#!/usr/bin/env python3
"""tools/check_streets.py's rules, with a negative test for each (a building planted on a road, a dangling street). With
--godot-out=<file> (the output of godot/tests/street_audit_test.gd) it also compares every plan's counts with the Godot twin."""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HERE))
import check_streets as C  # noqa: E402

fails = 0


def ok(c, msg):
    global fails
    print(('PASS ' if c else 'FAIL ') + msg)
    fails += 0 if c else 1


def lot(i, x, z):
    return {'id': i, 'x': x, 'z': z, 'ry': 0.0, 'w': 10.0, 'd': 8.0}


lots = [lot('%s%d' % (r, i), i * 20.0, float(z)) for i in range(12) for r, z in (('h', 12), ('k', -12), ('n', 70), ('s', -70))]
main = {'id': 'm', 'cls': 'main', 'w': 8.0, 'pts': [[-60, 0], [300, 0]]}
good = {'ways': [main], 'lots': lots}
r = C.audit(good)
ok(not r['on_road'] and not r['dead_ends'], 'a clean street plan has no fault')
ok(len(C.audit({'ways': [main], 'lots': lots + [lot('planted', 100.0, 0.0)]})['on_road']) == 1, 'a building planted on the road is found')
ok(not C.audit({'ways': [main], 'lots': lots + [lot('kerb', 100.0, 7.5)]})['on_road'], 'a building 0.5 m onto the kerb is not on the road')
# a kit piece's origin is not its footprint's middle: the footprint is its box (the town lots of theodiga/town-laid.json)
boxed = dict(lot('boxed', 100.0, 12.0), box={'x': 100.0, 'z': 3.0, 'w': 10.0, 'd': 8.0, 'ry': 0.0})
ok(len(C.audit({'ways': [main], 'lots': lots + [boxed]})['on_road']) == 1, 'a building whose box stands on the road is found (its origin off it)')
ok(not C.audit({'ways': [main], 'lots': lots + [dict(lot('boxed2', 100.0, 0.0), box={'x': 100.0, 'z': 12.0, 'w': 10.0, 'd': 8.0, 'ry': 0.0})]})['on_road'],
   'a building whose origin is on the road but its box clear is not on the road')
d = {'id': 'd', 'cls': 'side', 'w': 4.0}
ok(len(C.audit({'ways': [main, dict(d, pts=[[110, 2], [110, 30]])], 'lots': lots})['dead_ends']) == 1, 'a street that ends in nothing is found')
ok(not C.audit({'ways': [main, dict(d, pts=[[120, 2], [120, 9]])], 'lots': lots})['dead_ends'], 'a street that ends at a door is not a dead end')
ok(not C.audit({'ways': [main, dict(d, pts=[[110, 2], [110, 120]])], 'lots': lots})['dead_ends'], 'a street running out past the town is not a dead end')
ok(not C.audit({'ways': [main, dict(d, closed=True, pts=[[110, 20], [110, 40], [130, 40]])], 'lots': lots})['dead_ends'], 'a closed ring has no ends')
t = C.audit({'ways': [main, dict(d, cls='tunnel', w=8.0, pts=[[100, -30], [100, 30]])], 'lots': lots})
ok(not t['dead_ends'] and not t['on_road'], 'a tunnel is neither a road nor a dead end')

for a in sys.argv[1:]:
    if a.startswith('--godot-out='):
        P = C.plans()
        seen = 0
        for ln in open(a[12:], encoding='utf-8', errors='replace'):
            if ln.startswith('STREETS '):
                _, key, b, o, e, dd = ln.split()
                if key not in P:
                    ok(False, 'godot read a plan python did not: ' + key)
                    continue
                m = C.audit(P[key])
                seen += 1
                ok((m['buildings'], len(m['on_road']), m['ends'], len(m['dead_ends'])) == (int(b), int(o), int(e), int(dd)), 'godot and python agree on ' + key)
        ok(seen > 0, 'godot output held plans')
sys.exit(1 if fails else 0)
