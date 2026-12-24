#!/usr/bin/env python3
"""tools/pack/godot_check.py: load an exported pack in Godot and hold it against its manifest.

  python tools/harness.py lock --lane arc --stall 90 -- python tools/pack/godot_check.py <pack folder> [--out result.json]

Every Godot run goes through the harness lock, headless ones too (owner, 2026-12-15): this script does not take the
lock itself, so run it as above. It makes a throwaway Godot project in a temporary folder (nothing is written into the
repo or the pack), copies tools/pack/engines/godot/check_pack.gd into it and runs it headless on the pack. Godot comes
from --godot, KRATOR_GODOT, PATH or the owner's Downloads. Exit code: the check's (0 pass, 1 a file failed).
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))


def find_godot(arg):
    for c in [arg, os.environ.get('KRATOR_GODOT'), shutil.which('godot'),
              shutil.which('Godot_v4.7.2-stable_win64_console.exe'),
              os.path.expanduser('~/Downloads/Godot_v4.7.2-stable_win64_console.exe')]:
        if c and os.path.isfile(c):
            return c
    sys.exit('godot_check: no Godot found (pass --godot or set KRATOR_GODOT)')


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out')
    ap.add_argument('--godot')
    a = ap.parse_args()
    pack = os.path.abspath(a.pack).replace(os.sep, '/')
    if not os.path.isfile(os.path.join(pack, 'manifest.json')):
        sys.exit('godot_check: no manifest.json in %s' % pack)
    godot = find_godot(a.godot)
    proj = tempfile.mkdtemp(prefix='pack_godot_check_')
    try:
        with open(os.path.join(proj, 'project.godot'), 'w', encoding='utf-8', newline='\n') as f:
            f.write('config_version=5\n\n[application]\n\nconfig/name="pack-check"\n')
        shutil.copy(os.path.join(HERE, 'engines', 'godot', 'check_pack.gd'), os.path.join(proj, 'check_pack.gd'))
        # the pack's own GDScript camp rule, as shipped: the check lays every camp out again with it
        shipped = os.path.join(pack, 'Tools', 'camp_layout.gd')
        if os.path.isfile(shipped):
            shutil.copy(shipped, os.path.join(proj, 'camp_layout.gd'))
        cmd = [godot, '--headless', '--path', proj, '--script', 'res://check_pack.gd', '--', pack]
        if a.out:
            cmd.append(os.path.abspath(a.out).replace(os.sep, '/'))
        print('godot_check: %s' % ' '.join(cmd), flush=True)
        try:
            r = subprocess.run(cmd, timeout=1500)
        except subprocess.TimeoutExpired:
            print('godot_check: Godot did not finish in 25 minutes')
            return 124
        return r.returncode
    finally:
        shutil.rmtree(proj, ignore_errors=True)


if __name__ == '__main__':
    sys.exit(main())
