#!/usr/bin/env python3
"""kits/xanadu/tools/bake_murals.py: bake the Atitlan houses' painted murals into the material library.

Runs the procedural painter (xat_murals.js: one exactly periodic tile a set, from the record's table XATMOD.MURALS) and makes
each tile a library set with tools/textures/process.py: core/materials/patterns/xanadu-atitlan/<id>/ (albedo.jpg, normal.jpg,
roughness.png, meta.json). The painter's tiles already repeat, so the seam pass is a hair's cross-fade, nothing is delit or
lifted, and a wide frieze keeps its shape. The kit's sheet and the Godot pack then read the same images.

  python kits/xanadu/tools/bake_murals.py [id ...]     every generated set, or the ones named
Deterministic: the painter writes the same bytes for the same id.
"""
import json, os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, '..', '..', '..'))
sys.path.insert(0, os.path.join(ROOT, 'tools', 'textures'))
import process  # noqa: E402

OUT = 'core/materials/patterns/xanadu-atitlan'
OPT = dict(pattern=False, band=0.004, delight=0.0, lift=0.0, keep_aspect=True, normal_strength=0.3, rough=0.85,
           rough_var=0.1, size=1024)


def sets():
    js = ("global.KRAND=undefined;const M=require(process.argv[1]);process.stdout.write(JSON.stringify(M.sets()))")
    out = subprocess.run(['node', '-e', js, os.path.join(HERE, 'xat_murals.js')], check=True, capture_output=True, text=True,
                         encoding='utf-8').stdout
    return json.loads(out)


def main():
    want = sys.argv[1:]
    todo = [s for s in sets() if not want or s['id'] in want]
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(['node', os.path.join(HERE, 'xat_murals.js'), tmp] + [s['id'] for s in todo] + ['--px', '1024'],
                       check=True)
        for s in todo:
            rec = {'id': 'xanadu-atitlan/' + s['id'], 'family': 'paint', 'colour': '#ffffff', 'pattern': True,
                   'roughness': OPT['rough'], 'metal': 0, 'scale': [s['tile'][0], s['tile'][1]], 'tint': False,
                   '_source': {'generator': 'kits/xanadu/tools/xat_murals.js (recipe %s, palette %s), procedural' % (s['gen'], s['pal']),
                               'licence': 'generated for this project'}}
            process.run_one(os.path.join(tmp, s['id'] + '.png'), os.path.join(ROOT, OUT, s['id']), rec, dict(OPT))


if __name__ == '__main__':
    main()
