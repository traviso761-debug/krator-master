#!/usr/bin/env python3
"""THE ROOMS OF A ZONE and every way out of them, in the zone's own axes (x east, y up, z south), as the plan has them.

    python3 godot/longsong/tools/rooms.py <zone> [<zone> ...]        # "all": every zone, one line each

Reads the dump of the plan test (tests/longsong_plan_test.gd -- --dump=...), which it makes again when ls_plan.gd is newer.
"""
import json
import os
import subprocess
import sys
import tempfile

REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
PLAN = os.path.join(REPO, 'godot', 'longsong', 'ls_plan.gd')
DUMP = os.environ.get('LONGSONG_PLAN') or os.path.join(tempfile.gettempdir(), 'longsong_plan.json')


def load():
    if not os.path.exists(DUMP) or os.path.getmtime(DUMP) < os.path.getmtime(PLAN):
        r = subprocess.run([sys.executable, 'tools/harness.py', 'lock', '--desc', 'longsong: plan dump', '--priority', '--lane', 'auto', '--stall', '5', '--',
                            'godot', '--headless', '--path', 'godot', '--script', 'res://tests/longsong_plan_test.gd', '--', '--dump=' + DUMP],
                           cwd=REPO, capture_output=True, text=True, encoding='utf-8', errors='replace')
        if not os.path.exists(DUMP):
            sys.exit('rooms.py: the plan test made no dump\n' + r.stdout[-2000:] + r.stderr[-2000:])
    with open(DUMP, encoding='utf-8') as f:
        return json.load(f)


def origin(frame):
    if isinstance(frame, dict):
        frame = frame.get('origin', frame)
    if isinstance(frame, list) and len(frame) == 12:
        return frame[9:12]
    return frame[0] if isinstance(frame[0], list) else frame


def show(d, z):
    spec = d['zones'][z]
    o = origin(d['frames'][z])
    rooms = {r['id']: r for r in d['rooms']}
    print(f"## {z}: {spec['title']} / {spec['sub']} | grammar {spec['grammar']}, hour {spec['hour']}, exp {spec.get('exp')}, eye {spec.get('eye')}, "
          f"fog {spec.get('fog')}, {'open to the sky, ' if spec.get('sky') else ''}sees {spec.get('sees')}, bounces {spec.get('bounces')}, rev {spec.get('rev')} | origin {o}")
    known = {'id', 'name', 'zone', 'ring', 'y', 'h', 'poly', 'area', 'density', 'state', 'open'}
    for r in d['rooms']:
        if r['zone'] != z:
            continue
        xs = [p[0] - o[0] for p in r['poly']]
        zs = [p[1] - o[2] for p in r['poly']]
        more = {k: v for k, v in r.items() if k not in known}
        shape = '' if len(r['poly']) == 4 else f" ({len(r['poly'])} sides)"
        print(f"  {r['id']:<13} {r['name']:<34} ring {r['ring']}  y {r['y'] - o[1]:+.1f}  h {r['h']:g}  x {min(xs):.1f}..{max(xs):.1f}  z {min(zs):.1f}..{max(zs):.1f}{shape}  "
              f"{r['area']:.0f} m2{'  OPEN' if r.get('open') else ''}{'  ' + str(more) if more else ''}")
    for l in d['links']:
        za, zb = rooms[l['a']]['zone'], rooms[l['b']]['zone']
        if z not in (za, zb):
            continue
        a = l['at']
        more = ' '.join(f'{k}={v}' for k, v in l.items() if k not in ('a', 'b', 'at', 'kind', 'w', 'h'))
        other = '' if za == zb else f" <{zb if za == z else za}>"
        print(f"    {l['kind']:<6} {l['a']} > {l['b']}{other}  at {a[0] - o[0]:.1f}, {a[1] - o[1]:.1f}, {a[2] - o[2]:.1f}  w {l['w']}  h {l['h']}  {more}")


def main():
    d = load()
    names = sys.argv[1:] or ['all']
    if names == ['all']:
        for z, spec in d['zones'].items():
            print(f"{z:<10} {spec['title']} / {spec['sub']}")
        return
    for z in names:
        show(d, z)


if __name__ == '__main__':
    main()
