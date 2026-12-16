#!/usr/bin/env python3
"""tools/pack/godot_shots.py: every scene of an exported pack, built in Godot with the pack's own camp_layout.gd and
shot on the GPU from each of its cameras (Scenes/, manifest `scenes`).

  python tools/harness.py lock --lane rtx --stall 90 -- python tools/pack/godot_shots.py <pack folder> --out <folder>

Makes a throwaway project outside the repo, copies tools/pack/engines/godot/shot_scenes.gd and the pack's
Tools/camp_layout.gd into it, and runs Godot with a window (not headless: the shots are what the GPU draws). Look at
every picture before calling a scene done.
"""
import argparse
import os
import shutil
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from godot_check import find_godot  # noqa: E402


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('pack')
    ap.add_argument('--out', required=True)
    ap.add_argument('--godot')
    a = ap.parse_args()
    pack = os.path.abspath(a.pack).replace(os.sep, '/')
    out = os.path.abspath(a.out)
    os.makedirs(out, exist_ok=True)
    godot = find_godot(a.godot)
    proj = tempfile.mkdtemp(prefix='pack_godot_shots_')
    try:
        with open(os.path.join(proj, 'project.godot'), 'w', encoding='utf-8', newline='\n') as f:
            f.write('config_version=5\n\n[application]\n\nconfig/name="pack-shots"\n')
        shutil.copy(os.path.join(HERE, 'engines', 'godot', 'shot_scenes.gd'), os.path.join(proj, 'shot_scenes.gd'))
        shutil.copy(os.path.join(a.pack, 'Tools', 'camp_layout.gd'), os.path.join(proj, 'camp_layout.gd'))
        cmd = [godot, '--path', proj, '--resolution', '1600x900', '--script', 'res://shot_scenes.gd', '--', pack,
               out.replace(os.sep, '/')]
        print('godot_shots: %s' % ' '.join(cmd), flush=True)
        try:
            r = subprocess.run(cmd, timeout=1500)
        except subprocess.TimeoutExpired:
            print('godot_shots: Godot did not finish in 25 minutes')
            return 124
        return r.returncode
    finally:
        shutil.rmtree(proj, ignore_errors=True)


if __name__ == '__main__':
    sys.exit(main())
