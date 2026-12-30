#!/usr/bin/env python3
"""LOOSE THINGS, LAID DOWN: reads what `tests/black_ninth_walk_test.gd -- --part=settle` has printed (a log file) and writes the places into the builders' LIES tables.
    python3 godot/black_ninth/tools/settle.py <log> [--dry]
A line reads SETTLE zone name x y z -> x y z; the row is found by the place it has now. What lies nowhere near anything is only named: somebody has to look at it."""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent


def main():
    log = Path(sys.argv[1]).read_text(encoding='utf-8', errors='replace')
    dry = '--dry' in sys.argv
    files = {}
    left = 0
    for m in re.finditer(r'^\s*SETTLE (\S+) (.+?) (-?[\d.]+) (-?[\d.]+) (-?[\d.]+) -> (.+)$', log, re.M):
        zone, name, x, y, z, to = m.groups()
        if to.startswith('nowhere'):
            print('  ??', zone, name, x, y, z)
            left += 1
            continue
        p = HERE / ('bn_z_%s.gd' % zone)
        s = files.get(p) or open(p, encoding='utf-8', newline='').read()
        at = (float(x), float(y), float(z))
        new = [float(v) for v in to.split()]
        hit = 0

        def put(r):
            nonlocal hit
            if all(abs(float(r.group(i + 2)) - at[i]) < 0.0011 for i in range(3)):
                hit += 1
                return r.group(1) + ', '.join(('%.3f' % v) for v in new) + r.group(5)
            return r.group(0)

        a = s.index('const LIES')
        b = s.index('\n]', a)
        t = re.sub(r'(\["\w+",\s*)(-?[\d.]+),\s*(-?[\d.]+),\s*(-?[\d.]+)(\s*,)', put, s[a:b])
        if hit != 1:
            print('  !! %d rows: %s %s %s' % (hit, zone, name, at))
            left += 1
            continue
        files[p] = s[:a] + t + s[b:]
        print('  %s %s: %s -> %s' % (zone, name, at, new))
    if not dry:
        for p, s in files.items():
            open(p, 'w', encoding='utf-8', newline='').write(s)
    print('%d files, %d left' % (len(files), left))


main()
