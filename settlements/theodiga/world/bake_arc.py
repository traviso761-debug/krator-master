#!/usr/bin/env python3
"""Theodiga in the open world: bake the dam's inhabited levels at the world's scale for Godot.

    python settlements/theodiga/world/bake_arc.py [--scale 0.7]

1. theodiga_blueprint.py --export --scale S writes world/43-th-arc-program-sS.js (the one plan, full-size storeys in the
   scaled shell: the owner, 2026-12-08).
2. The page's interiors bundle (kits/ancients/build.py interior_bundle('theodiga-today'): the catalog's furniture in the
   cultures the page takes, kits/interiors with its sets, kits/ancients-interiors) goes to world/.cache/bundle.js.
3. node world/bake_arc.js plans the storeys (TH_ARC on the AI plates), draws the shell's walls and roofs as records
   (TH_ARC_SHELL.draw with a recording host), furnishes the rooms (AI.furnishPlan, culture xanadu, the page's DRESS) and
   writes godot/data/theodiga/theodiga-arc.json, which godot/xanadu/xa_theodiga.gd draws.
"""
import contextlib, importlib.util, io, os, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
S = float(sys.argv[sys.argv.index('--scale') + 1]) if '--scale' in sys.argv else 0.7


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(m)
    return m


def main():
    subprocess.run([sys.executable, os.path.join(HERE, '..', 'theodiga_blueprint.py'), '--export', '--scale', '%g' % S], check=True)
    # the page's own bundle (its cultures and sets, not a copy of its lists): kits/ancients/build.py imported as a module, not
    # run (KRATOR_ALLOW_PLAIN_BUILD keeps it from re-running itself through tools/build.py; --no-checks skips its port lint)
    os.environ['KRATOR_ALLOW_PLAIN_BUILD'] = '1'
    argv, sys.argv = sys.argv, [sys.argv[0], '--no-checks']
    try:
        with contextlib.redirect_stdout(io.StringIO()):            # its import prints the kit's notes
            anc = load('th_world_anc_build', os.path.join(ROOT, 'kits', 'ancients', 'build.py'))
    finally:
        sys.argv = argv
    js = anc.interior_bundle('theodiga-today')
    os.makedirs(os.path.join(HERE, '.cache'), exist_ok=True)
    with open(os.path.join(HERE, '.cache', 'bundle.js'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(js)
    prog = os.path.relpath(os.path.join(HERE, '43-th-arc-program-s%g.js' % S), ROOT).replace(os.sep, '/')
    out = os.path.join(ROOT, 'godot', 'data', 'theodiga', 'theodiga-arc.json')
    os.makedirs(os.path.dirname(out), exist_ok=True)
    r = subprocess.run(['node', os.path.join(HERE, 'bake_arc.js'), prog, out], cwd=ROOT)
    sys.exit(r.returncode)


if __name__ == '__main__':
    main()
