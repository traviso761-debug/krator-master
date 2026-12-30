#!/usr/bin/env python3
"""The citadel's tests, all of them or those named, two at a time and each in a lane (tools/harness.py), and at the end what failed.

  python3 godot/citadel/tools/all_tests.py [walk hill ...] [--out=<folder for the logs>]

GODOT=<path> in the environment if the executable is not called `godot`. Never two of the heavy ones side by side: each builds the whole house (up to 8 GB).
About a quarter of an hour on four cores."""
import os
import re
import subprocess
import sys
import tempfile
import threading
import time

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..', '..'))
T = 'res://tests/citadel_%s_test.gd'
HEAVY = [
    ('walk', T % 'walk', ['--no-gi', '--no-people'], 240),
    ('ways', T % 'ways', ['--no-gi', '--no-people'], 240),
    ('mount', T % 'mount', ['--citadel', '--no-gi', '--zones=land,walls,shells,gate,court'], 240),
    ('week', T % 'sim', [], 240),
    ('audit', 'res://tests/sim/town_audit.gd', ['--town=citadel', '--days=7', '--no-crowd', '--zones=none'], 240),
]
LIGHT = [
    ('compile', 'res://citadel/tools/chk.gd', [], 120),
    ('plan', T % 'plan', [], 90),
    ('words', T % 'words', [], 120),
    ('hill', T % 'hill', ['--no-gi', '--no-people', '--zones=land,walls,shells'], 120),
    ('doors', T % 'doors', ['--no-gi', '--no-people'], 120),
    ('hand', T % 'hand', ['--no-gi', '--zones=court,tower,under,vizier,street'], 120),
    ('sound', T % 'sound', ['--no-gi', '--sound'], 120),
]


def main():
    if '--help' in sys.argv or '-h' in sys.argv:
        sys.exit(__doc__ + '\nNames: ' + ' '.join(q[0] for q in LIGHT + HEAVY))
    out = next((a[6:] for a in sys.argv[1:] if a.startswith('--out=')), None) or tempfile.mkdtemp(prefix='citadel_tests_')
    os.makedirs(out, exist_ok=True)
    named = [a for a in sys.argv[1:] if not a.startswith('--')]
    unknown = set(named) - {q[0] for q in HEAVY + LIGHT}
    if unknown:
        sys.exit('no such test: %s (there are %s)' % (', '.join(sorted(unknown)), ', '.join(q[0] for q in HEAVY + LIGHT)))
    print('logs in', out, flush=True)
    results = {}

    def run(row):
        for name, script, args, stall in row:
            if named and name not in named:
                continue
            log = os.path.join(out, name + '.log')
            began = time.time()
            cmd = [sys.executable, os.path.join(ROOT, 'tools', 'harness.py'), 'lock', '--lane', 'auto', '--stall', str(stall), '--desc', 'citadel ' + name, '--',
                   os.environ.get('GODOT', 'godot'), '--headless', '--path', os.path.join(ROOT, 'godot'), '-s', script, '--'] + args
            with open(log, 'w', encoding='utf-8') as f:
                code = subprocess.run(cmd, stdout=f, stderr=subprocess.STDOUT, cwd=ROOT).returncode
            with open(log, encoding='utf-8', errors='replace') as f:
                lines = f.read().splitlines()
            failed = [q.strip() for q in lines if re.match(r'\s*(FAIL|BAD)\b', q)]
            broken = [q.strip() for q in lines if 'SCRIPT ERROR' in q or 'Parse Error' in q]
            tally = [q.strip() for q in lines if re.search(r'\d+ passed|\d+ failed|\d+ bad\b', q)]
            results[name] = (code, tally[-1] if tally else 'no tally: see the log', failed, broken)
            print('%-8s exit %d  %4d s  %s%s' % (name, code, time.time() - began, results[name][1][:150], '  SCRIPT ERRORS: %d' % len(broken) if broken else ''), flush=True)

    rows = [threading.Thread(target=run, args=(row,)) for row in (HEAVY, LIGHT)]
    for t in rows:
        t.start()
    for t in rows:
        t.join()
    worst = 0
    for name, (code, _, failed, broken) in results.items():
        for q in failed[:12] + sorted(set(broken))[:6]:
            print('  %s: %s' % (name, q[:400]))
        worst = worst or code or len(failed) or len(broken)
    sys.exit(1 if worst else 0)


if __name__ == '__main__':
    main()
