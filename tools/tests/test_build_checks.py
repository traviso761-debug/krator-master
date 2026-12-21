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
import glb_manifest  # noqa: E402
import check_piece_budgets  # noqa: E402
import kit_status  # noqa: E402
import check_coplanar  # noqa: E402
import check_scene_stats  # noqa: E402
import check_sightlines  # noqa: E402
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
    ok(pf([-2, -1.0, -3], [2, 5.0, 3], spec, depth=1.0) == [], 'pivots: h is measured over the floor, a declared footing not counted')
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


def test_wave2(tmp):
    """The per-piece manifest (glb_manifest), the class budgets (check_piece_budgets) and the status (kit_status)."""
    root = os.path.join(tmp, 'root')
    kd = os.path.join(root, 'godot', 'data', 'kits')
    os.makedirs(kd)
    os.makedirs(os.path.join(root, 'kits'))
    js, binc = tgl.clean()
    js['nodes'][0]['name'] = 'crate__v0'
    js['nodes'].append({'name': 'crate-colonly', 'translation': [0, 0.25, 0]})
    js['nodes'][0]['children'].append(2)
    js['animations'] = [{'name': 'lid_open', 'channels': [{'sampler': 0, 'target': {'node': 1, 'path': 'translation'}}],
                         'samplers': []}]
    path = os.path.join(kd, 'testkit.glb')
    glb.save(path, js, binc)
    meta = {'kitId': 'testkit', 'prototypes': {
        'crate#0': {'node': 'crate__v0', 'key': 'crate', 'v': 0},
        'barrel#0': {'node': 'barrel__v0', 'key': 'barrel', 'v': 0}}}
    with open(path + '.json', 'w', encoding='utf-8') as fh:
        json.dump(meta, fh)
    man = {'kits': {'testkit': {'pieces': {'crate': {'name': 'Crate', 'w': 1, 'd': 1, 'h': 1, 'types': [], 'cls': 'prop'},
                                           'well': {'name': 'Well', 'w': 2, 'd': 2, 'h': 2, 'types': []}}}}}
    with open(os.path.join(root, 'kits', 'kits-manifest.json'), 'w', encoding='utf-8') as fh:
        json.dump(man, fh)

    st = glb_manifest.stats(path)['crate__v0']
    ok(st['tris'] == 2, 'manifest: the crate has 2 triangles as exported: %s' % st['tris'])
    ok(st['materials'] == ['test_crate_wood'], 'manifest: its material by name: %s' % st['materials'])
    ok(st['colliders'] == 1 and st['clips'] == ['lid_open'], 'manifest: a -colonly node and a clip on a child are the piece\'s: %s' % st)
    ok(st['lowY'] is not None and st['bounds'][0][1] == st['lowY'], 'manifest: the lowest point is the bounds\' floor')
    out = glb_manifest.annotate(path, man['kits']['testkit'])
    pc = out['pieces']
    ok(pc['missing'] == ['well'] and pc['unregistered'] == ['barrel'] and pc['written'] == 1 and pc['registered'] == 2,
       'manifest: registered against written, the missing and the unregistered: %s' % pc)
    with open(path + '.json', encoding='utf-8') as fh:
        ok('export' in json.load(fh)['prototypes']['crate#0'], 'manifest: the export block is written to the sidecar')

    B = check_piece_budgets
    ok(B.klass('xa_atl_rich~end+two', {}) == 'module', 'budgets: a menu entry is a module')
    ok(B.klass('k', {'cls': 'flora'}) == 'prop' and B.klass('k', {'types': ['statue']}) == 'landmark'
       and B.klass('k', {'types': ['infrastructure']}) == 'works' and B.klass('k', None) == 'building',
       'budgets: the classes from the registry')
    pieces = {'crate': {'tris': 9000, 'materials': 3, 'class': 'prop'}}
    budgets = {'classes': {'prop': {'tris': 8000, 'materials': 8}}, 'pieces': {}}
    ok([t for _, t in B.piece_faults('testkit', pieces, budgets)] and 'class ceiling' in B.piece_faults('testkit', pieces, budgets)[0][1],
       'budgets: a prop over its class fails')
    budgets['pieces']['testkit/crate'] = {'tris': 9000, 'why': 'a carved crate', 'raised': '2026-12-16'}
    ok(B.piece_faults('testkit', pieces, budgets) == [], 'budgets: an entry allows it')
    pieces['crate']['tris'] = 9001
    ok(B.piece_faults('testkit', pieces, budgets), 'budgets: one triangle past its entry fails')
    ok(B.entry_faults(budgets) == [], 'budgets: an entry with a why and a date is sound')
    ok(B.entry_faults({'pieces': {'k/x': {'tris': 1}}}), 'budgets: an entry without a why fails')
    head = {'pieces': {'testkit/crate': {'tris': 8500, 'why': 'a carved crate', 'raised': '2026-12-01'}}}
    ok(B.entry_faults(budgets, head), 'budgets: a raise that kept its old why fails')
    budgets['pieces']['testkit/crate']['why'] = 'a carved crate, now with its rope handles'
    ok(B.entry_faults(budgets, head) == [], 'budgets: a raise with a new why passes')
    ok(B.kit_pieces(path, man['kits']['testkit'])['crate']['class'] == 'prop', 'budgets: a kit reads from its sidecar')
    ok(B.main(['--root=' + root]) == 0, 'budgets: the small kit passes the repo\'s ceilings')
    other = os.path.join(tmp, 'other_worktree.glb.json')
    os.link(path + '.json', other)
    glb_manifest.write_sidecar(path + '.json', {'kitId': 'testkit', 'changed': True})
    with open(other, encoding='utf-8') as fh:
        ok('changed' not in json.load(fh), 'manifest: a sidecar hard-linked into another worktree keeps that worktree\'s bytes')
    ok(kit_status.main(['--root=' + root]) == 0 and kit_status.main(['testkit', '--root=' + root]) == 0,
       'status: the table and the piece list run')


def _quad_glb(path, parts):
    """A kit GLB of one piece `wall__v0`, one primitive a part: parts = [(material name, blend, [(x, y, z) * 4])]."""
    import struct
    js = {'asset': {'version': '2.0'}, 'scenes': [{'name': 'kit_test', 'nodes': [0]}], 'scene': 0,
          'nodes': [{'name': 'wall__v0', 'mesh': 0}], 'meshes': [{'name': 'wall', 'primitives': []}],
          'materials': [], 'accessors': [], 'bufferViews': []}
    binc = b''
    for k, (name, blend, quad) in enumerate(parts):
        m = {'name': name}
        if blend:
            m['alphaMode'] = 'BLEND'
        js['materials'].append(m)
        pos = struct.pack('<12f', *[c for v in quad for c in v])
        idx = struct.pack('<6H', 0, 1, 2, 0, 2, 3)
        for data, target in ((pos, 34962), (idx, 34963)):
            js['bufferViews'].append({'buffer': 0, 'byteOffset': len(binc), 'byteLength': len(data), 'target': target})
            binc += data + b'\x00' * (-len(data) % 4)
        lo = [min(v[i] for v in quad) for i in range(3)]
        hi = [max(v[i] for v in quad) for i in range(3)]
        js['accessors'].append({'bufferView': 2 * k, 'componentType': 5126, 'count': 4, 'type': 'VEC3', 'min': lo, 'max': hi})
        js['accessors'].append({'bufferView': 2 * k + 1, 'componentType': 5123, 'count': 6, 'type': 'SCALAR'})
        js['meshes'][0]['primitives'].append({'attributes': {'POSITION': 2 * k}, 'indices': 2 * k + 1, 'material': k})
    glb.save(path, js, binc)
    return path


def test_wave3(tmp):
    """The coplanar audit (check_coplanar) and the scene statistics ratchet (check_scene_stats)."""
    wall = lambda z, x0=0.0, x1=2.0: [(x0, 0.5, z), (x1, 0.5, z), (x1, 2.5, z), (x0, 2.5, z)]
    p = os.path.join(tmp, 'cop.glb')
    r = check_coplanar.kit_results(_quad_glb(p, [('k.plaster', False, wall(0.0)), ('k.tile', False, wall(0.0, 1.0, 3.0))]))
    ok(abs(r['wall'][1]['parts'] - 2.0) < 1e-6, 'coplanar: two parts sharing 2 m2 of one plane: %s' % r['wall'][1])
    r = check_coplanar.kit_results(_quad_glb(p, [('k.plaster', False, wall(0.0)), ('k.tile', False, wall(check_coplanar.GROUND_TOL, 1.0, 3.0))]))
    ok(r['wall'][1]['parts'] == 0, 'coplanar: a layer lifted by the seating rule (1.2 cm) is clean')
    r = check_coplanar.kit_results(_quad_glb(p, [('k.plaster', False, wall(0.0)), ('k.tile', False, wall(0.0, 2.5, 4.0))]))
    ok(r['wall'][1]['parts'] == 0, 'coplanar: two parts side by side in one plane do not overlap')
    r = check_coplanar.kit_results(_quad_glb(p, [('k.paneDay', True, wall(0.0)), ('k.paneNight', True, wall(0.0))]))
    ok(r['wall'][1]['parts'] == 0, 'coplanar: two blended panes write no depth and cannot fight')
    floor = lambda y: [(0, y, 0), (0, y, 2), (2, y, 2), (2, y, 0)]   # wound to face up
    r = check_coplanar.kit_results(_quad_glb(p, [('k.floor', False, floor(0.004))]))
    ok(abs(r['wall'][1]['ground'] - 4.0) < 1e-6, 'coplanar: a floor 4 mm above y = 0 lies on its ground: %s' % r['wall'][1])
    r = check_coplanar.kit_results(_quad_glb(p, [('k.floor', False, floor(0.02))]))
    ok(r['wall'][1]['ground'] == 0, 'coplanar: a floor 2 cm up is seated')
    ok(abs(check_coplanar.tri_overlap([(0, 0), (2, 0), (0, 2)], [(0, 0), (2, 0), (0, 2)]) - 2.0) < 1e-9,
       'coplanar: a triangle overlaps itself by its area')

    d = os.path.join(tmp, 'stats')
    os.makedirs(d)
    with open(os.path.join(d, 'scene_stats.json'), 'w', encoding='utf-8') as fh:
        json.dump({'town': 'skywatch', 'placements': 3, 'kinds': {'house': 3}, 'refused': None, 'overlaps': 2,
                   'overlap_pairs': [{'a': 'A', 'b': 'B', 'a_kind': 'house', 'b_kind': 'house', 'm2': 4.5}]}, fh)
    f, det = check_scene_stats.findings([check_scene_stats.load(d)])
    ok(f == {'skywatch/overlaps': 2} and 'house' in det['skywatch/overlaps'][0],
       'scene stats: overlapping pairs are a key, an unkept refusal count is none: %s' % f)
    f, _ = check_scene_stats.findings([{'town': 't', 'refused': 3, 'overlaps': 0}])
    ok(f == {'t/refused': 3}, 'scene stats: a refusal the builder counts is a key')


def _bowl(heights, r0=10.0, depth=1.0, n=32):
    """Triangles of a round stand: a floor disc of radius r0 at y 0, then rows `depth` deep at the given heights, each with
    its riser (a cylinder wall) from the row in front, and a back wall to the ground."""
    import math
    import numpy as np
    tris = []
    ang = [2 * math.pi * i / n for i in range(n + 1)]
    pt = lambda r, a, y: (r * math.cos(a), y, r * math.sin(a))
    for i in range(n):
        a0, a1 = ang[i], ang[i + 1]
        tris.append([(0, 0, 0), pt(r0, a1, 0), pt(r0, a0, 0)])
        prev = 0.0
        for k, h in enumerate(heights):
            ri, ro = r0 + k * depth, r0 + (k + 1) * depth
            tris += [[pt(ri, a0, h), pt(ri, a1, h), pt(ro, a1, h)], [pt(ri, a0, h), pt(ro, a1, h), pt(ro, a0, h)]]
            lo, hi = min(prev, h), max(prev, h)
            tris += [[pt(ri, a0, lo), pt(ri, a1, lo), pt(ri, a1, hi)], [pt(ri, a0, lo), pt(ri, a1, hi), pt(ri, a0, hi)]]
            prev = h
        ro = r0 + len(heights) * depth
        tris += [[pt(ro, a0, 0), pt(ro, a1, 0), pt(ro, a1, prev)], [pt(ro, a0, 0), pt(ro, a1, prev), pt(ro, a0, prev)]]
    return np.array(tris, float)


def test_sightlines():
    """The sight-line check (check_sightlines, ideas 33 and 34): a raked bowl sees its floor, one built inside out does not."""
    import numpy as np
    good = _bowl([1.0 + 0.5 * k for k in range(8)])
    r = check_sightlines.piece_sightlines(good, np.zeros(len(good), bool), {})
    ok(r['places'] > 20 and r['see'] == r['places'], 'sightlines: every row of a raked bowl sees the floor: %d of %d' % (r['see'], r['places']))
    bad = _bowl([6.0 - 0.5 * k for k in range(8)])
    r = check_sightlines.piece_sightlines(bad, np.zeros(len(bad), bool), {})
    ok(r['places'] > 20 and r['see'] < r['places'] * check_sightlines.MIN_SEE,
       'sightlines: tiers stepping inwards as they rise hide the floor: %d of %d' % (r['see'], r['places']))
    r = check_sightlines.piece_sightlines(bad, np.ones(len(bad), bool) & (np.arange(len(bad)) >= 0), {})
    ok(r.get('error') or r['places'] == 0, 'sightlines: a piece drawn wholly in netting has no floor to stand on')


def _boxes(*bs):
    """Triangles of closed axis-aligned boxes (x0, x1, y0, y1, z0, z1)."""
    import numpy as np
    out = []
    for x0, x1, y0, y1, z0, z1 in bs:
        c = [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
        for q in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)):
            out += [[c[q[0]], c[q[1]], c[q[2]]], [c[q[0]], c[q[2]], c[q[3]]]]
    return np.array(out, float)


def test_walk():
    """The sight-line check's walk (check_sightlines.walk_reach): a deck is reached by its stair, not without one, and a yard
    inside a wall is not reached at all."""
    deck = (0, 4, 0, 2.0, 0, 4)
    stair = [(4 + 0.3 * i, 4 + 0.3 * (i + 1), 0, 2.0 - 0.2 * (i + 1) + 0.2, 1, 2.5) for i in range(10)]
    on = (2, 2.0, 2)
    r = check_sightlines.walk_reach(_boxes(deck, *stair), [on])
    ok(r == [True], 'walk: a 2 m deck is reached up its stair of 0.2 m steps')
    r = check_sightlines.walk_reach(_boxes(deck), [on])
    ok(r == [False], 'walk: a 2 m deck with no stair is not reached')
    wall = [(-1, 9, 0, 2.5, -1, -0.8), (-1, 9, 0, 2.5, 8.8, 9), (-1, -0.8, 0, 2.5, -1, 9), (8.8, 9, 0, 2.5, -1, 9)]
    r = check_sightlines.walk_reach(_boxes(*wall), [(4, 0.0, 4), (12, 0.0, 4)])
    ok(r == [False, True], 'walk: a yard inside a 2.5 m wall is shut, the street outside open: %s' % r)


def main():
    tmp = tempfile.mkdtemp(prefix='build_checks_')
    try:
        test_readback(tmp)
        test_pivots()
        test_materials()
        test_zfight(tmp)
        test_wave2(tmp)
        test_wave3(tmp)
        test_sightlines()
        test_walk()
    finally:
        shutil.rmtree(tmp, ignore_errors=True)
    print('test_build_checks: %d checks, %d failed' % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == '__main__':
    sys.exit(main())
