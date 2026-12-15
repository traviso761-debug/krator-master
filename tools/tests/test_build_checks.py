#!/usr/bin/env python3
"""tools/test_build_checks.py: the first wave of build-quality checks (ASSET-PACK-QUALITY-PLAN.md) on files made here:
the GLB read-back lint (tools/glb_readback.py), the pivot and footprint check (tools/check_pivots.py), the material lint
(tools/check_materials.py), the z-fighting ratchet (tools/check_zfight.py) and the ratchet's scope (tools/ratchet.py).
Each check passes a clean case and fails a fault it is written for.

  python tools/tests/test_build_checks.py   (tools/test_all.py runs every tools/tests/test_*.py)
"""
import copy
import json
import os
import shutil
import sys
import tempfile

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))   # tools/
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'pack'))
import glb  # noqa: E402
import test_glb_lint as tgl  # noqa: E402
import glb_readback  # noqa: E402
import check_pivots  # noqa: E402
import check_materials  # noqa: E402
import check_zfight  # noqa: E402
import ratchet  # noqa: E402

FAILS = []
COUNT = [0]


def ok(cond, what):
    COUNT[0] += 1
    if not cond:
        FAILS.append(what)
        print('FAIL %s' % what)


def readback(tmp, js, binc, stem='test_crate'):
    path = os.path.join(tmp, stem + '.glb')
    glb.save(path, js, binc)
    return glb_readback.lint(path)


def has(msgs, start, part=''):
    return any(m.startswith(start) and part in m for m in msgs)


def test_readback(tmp):
    js, binc = tgl.clean()
    m = readback(tmp, js, binc)
    ok(m == [], 'read-back: the clean prop has no finding: %s' % m)

    j = copy.deepcopy(js)
    j['scenes'][0]['name'] = 'test_crate'
    ok(has(readback(tmp, j, binc), 'scene:', 'renamed'), 'read-back: a scene named as its top node is a clash')
    j = copy.deepcopy(js)
    del j['scenes'][0]['name']
    ok(has(readback(tmp, j, binc), 'scene:', 'renamed'), 'read-back: an unnamed scene over a top node named as the file clashes')
    j = copy.deepcopy(js)
    j['scenes'][0]['name'] = 'Scene'
    j['nodes'][0]['name'] = 'other_name'
    ok(not has(readback(tmp, j, binc), 'scene:'), 'read-back: an unnamed scene over a top node named apart is clean')

    j = copy.deepcopy(js)
    j['skins'] = [{'joints': [0, 1]}]
    m = readback(tmp, j, binc)
    ok(has(m, 'rig:', 'Socket_Emblem" is a joint'), 'read-back: a socket among a skin\'s joints is a finding: %s' % m)

    j = copy.deepcopy(js)
    j['images'][1]['bufferView'] = j['images'][0]['bufferView']
    ok(has(readback(tmp, j, binc), 'image:', 'embedded twice'), 'read-back: an image embedded twice is a finding')

    j = copy.deepcopy(js)
    j['images'][2]['bufferView'] = j['images'][0]['bufferView']
    m = readback(tmp, j, binc)
    ok(has(m, 'material:', 'is not one'), 'read-back: a brown image in the normal slot is not a normal map: %s' % m)

    j = copy.deepcopy(js)
    j['materials'][0]['extras'] = {'lib': 'nope.no_such_set'}
    ok(has(readback(tmp, j, binc), 'lib:', 'nope.no_such_set'), 'read-back: a lib that names no set is a finding')
    j['materials'][0]['extras'] = {'lib': 'stone.cut'}
    ok(not has(readback(tmp, j, binc), 'lib:'), 'read-back: a lib that names a set is clean')

    j = copy.deepcopy(js)
    j['materials'][0]['pbrMetallicRoughness'] = {}
    j['materials'][0].pop('normalTexture')
    j['materials'][0].pop('occlusionTexture')
    ok(has(readback(tmp, j, binc), 'material:', 'neither a base colour'), 'read-back: an untextured material with no colour')
    j['materials'][0]['extras'] = {'krator_pack': 'jimjam', 'fam': 'stone'}
    ok(not has(readback(tmp, j, binc), 'material:', 'neither a base colour'),
       'read-back: a material the game hydrates from its family needs no colour in the file')

    j = copy.deepcopy(js)
    j['materials'].append(copy.deepcopy(j['materials'][0]))
    j['meshes'][0]['primitives'].append(dict(j['meshes'][0]['primitives'][0], material=1))
    ok(has(readback(tmp, j, binc), 'material:', 'written 2 times identically'), 'read-back: one material written twice')
    j['materials'][1]['doubleSided'] = not j['materials'][0].get('doubleSided', False)
    ok(not has(readback(tmp, j, binc), 'material:', 'written'),
       'read-back: two materials of one name that differ (one sided, two sided) are both needed')

    m = glb_readback.findings_for
    unchecked = []
    real_lint = glb_readback.lint
    def starved(p):
        raise MemoryError()
    glb_readback.lint = starved
    try:
        f, _ = m([tmp], unchecked)
    finally:
        glb_readback.lint = real_lint
    ok(f == {} and unchecked == [tmp], 'read-back: a file with no memory to read is not checked, never a finding')

    ok(glb_readback.fold('mesh: wall_12 primitive 3 has no NORMAL') == 'mesh: <mesh> primitive # has no NORMAL',
       'read-back: a key folds the mesh name and numbers')
    ok(glb_readback.is_normal_map((0.5, 0.5, 1.0)) and not glb_readback.is_normal_map((0.5, 0.5, 0.5)),
       'read-back: a normal map is blue on average, a height map grey')

    # the ratchet: only the files read are compared, and --write-baseline keeps the others' keys
    saved = ratchet.path
    base = os.path.join(tmp, 'rb_baseline.json')
    ratchet.path = lambda name: base
    try:
        with open(base, 'w', encoding='utf-8') as fh:
            json.dump({'kits/other: mesh: x': 3}, fh)
        good = os.path.join(tmp, 'kits')
        os.makedirs(good, exist_ok=True)
        glb.save(os.path.join(good, 'test_crate.glb'), js, binc)
        ok(glb_readback.check([os.path.join(good, 'test_crate.glb')]) == 0, 'ratchet: a clean file passes; another file\'s key is left alone')
        bad = copy.deepcopy(js)
        bad['scenes'][0]['name'] = 'test_crate'
        glb.save(os.path.join(good, 'test_crate.glb'), bad, binc)
        ok(glb_readback.check([os.path.join(good, 'test_crate.glb')]) == 1, 'ratchet: a new finding fails')
        glb_readback.check([os.path.join(good, 'test_crate.glb')], ['--write-baseline'])
        with open(base, encoding='utf-8') as fh:
            b = json.load(fh)
        ok(b.get('kits/other: mesh: x') == 3 and any(k.startswith('kits/test_crate:') for k in b),
           'ratchet: --write-baseline on one file keeps the other keys: %s' % b)
        ok(glb_readback.check([os.path.join(good, 'test_crate.glb')]) == 0, 'ratchet: an accepted finding passes')
    finally:
        ratchet.path = saved


def test_pivots():
    spec = {'w': 4.0, 'd': 6.0, 'h': 5.0}
    pf = check_pivots.piece_faults
    ok(pf([-2, 0, -3], [2, 5, 3], spec) == [], 'pivots: a piece on its footprint has no fault')
    f = pf([-2, -0.6, -3], [2, 5, 3], spec)
    ok([r for r, _, _ in f] == ['base'] and f[0][1] == 6, 'pivots: a piece 0.6 m under its floor is a base fault of 6 dm: %s' % f)
    ok(pf([-2, -0.6, -3], [2, 4.4, 3], spec, depth=1.0) == [], 'pivots: a declared depth lets it reach below')
    ok([r for r, _, _ in pf([-2, 0.3, -3], [2, 5.3, 3], spec)] == ['base'], 'pivots: a floating piece is a base fault')
    ok('centre' in [r for r, _, _ in pf([-1, 0, -3], [3, 5, 3], spec)], 'pivots: an off-centre footprint')
    f = pf([-2.75, 0, -3], [2.75, 5, 3], spec)
    ok(('overhang', 8) in [(r, n) for r, n, _ in f], 'pivots: 0.75 m past the footprint is an overhang of 8 dm: %s' % f)
    ok([r for r, _, _ in pf([-2, 0, -3], [2, 6.0, 3], spec)] == ['height'], 'pivots: a piece over its h')
    js, binc = tgl.clean()
    js['nodes'][0]['translation'] = [10, 3, 0]
    lo, hi = check_pivots.subtree_bounds(js, 0)
    ok(abs(lo[1]) < 1e-6 and abs(hi[0] - 0.5) < 1e-6, 'pivots: bounds are read in the piece\'s own frame: %s %s' % (lo, hi))


def test_materials():
    r = check_materials.rules_for
    ok(r('stone.cut', 0, 0.85, 0.3, None) == [], 'materials: a matte stone passes')
    ok([x for x, _ in r('metal.bronze', 0.5, 0.5, None, None)] == ['half-metal'], 'materials: a half-metal bronze')
    ok([x for x, _ in r('metal.bronze', 0.3, 0.5, None, None)] == ['half-metal', 'dull-metal'], 'materials: a dull bare metal')
    ok(r('metal.rust.plate', 0.0, 0.8, None, None) == [], 'materials: rust over metal is a dielectric')
    ok([x for x, _ in r('wood.planks', 1.0, 0.8, None, None)] == ['metallic'], 'materials: metal on wood')
    ok([x for x, _ in r('stone.cut', 0, 0.85, None, -0.5)] == ['glossy'], 'materials: a lift that makes stone glossy')
    ok(r('stone.marble.polished', 0, 0.2, None, None) == [], 'materials: polished marble may shine')
    ok([x for x, _ in r('rock.granite', 0, 0.9, 0.7, None)] == ['specular'], 'materials: a too specular rock')
    ok([x for x, _ in r('stone.cut', 1.4, 0.9, None, None)][:1] == ['range'], 'materials: metal over 1')
    f, _ = check_materials.findings()
    ok(isinstance(f, dict) and len(f) > 0, 'materials: the repo reads')


def test_zfight(tmp):
    d = os.path.join(tmp, 'zf')
    os.makedirs(d)
    with open(os.path.join(d, 'zfight.json'), 'w', encoding='utf-8') as fh:
        json.dump({'town': 'skywatch', 'views': [{'name': 'overview', 'pixels': 1000000, 'flips': 260},
                                                 {'name': 'stairs', 'pixels': 1000000, 'flips': 3}]}, fh)
    f, _ = check_zfight.findings([d])
    ok(f.get('skywatch/overview') == 26 and 'skywatch/stairs' not in f,
       'zfight: flips per 100k pixels, under the floor dropped: %s' % f)


def main():
    tmp = tempfile.mkdtemp(prefix='build_checks_')
    try:
        test_readback(tmp)
        test_pivots()
        test_materials()
        test_zfight(tmp)
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print('test_build_checks: %d checks, %d failed' % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
