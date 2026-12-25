#!/usr/bin/env python3
"""A pack stays upright on every body: the rigid parts of a back piece never lean or turn to a side.

Each rigid part used to turn with the one triangle of skin it was nearest, and beside the spine that triangle shears as
the muscles there grow: on heavy, muscular, old and thin bodies baskets leaned by up to 26 degrees and their lids came
off. Two checks:

  1. The rule (compute_mhclo_morph_deltas in core/charactermodels/tools/garments/core.py) carries a pack straight, in one
     piece and with the back under it. Lifted from the source and run on a made-up trunk, so it runs anywhere; then on
     the real bodies, under every shape they have, where they are here (git ignores them: SKIP without).
  2. The tool that gives the rule to pieces already built (godot/tools/godot_native_garments/refresh_back_shapes.py), on
     a piece made here: the rigid parts end where the rule puts them, the cape keeps its shapes, a second run changes
     nothing, and a file shared with another worktree keeps its bytes there.
"""
import ast, importlib.util, json, math, os, struct, sys, tempfile, types
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = ROOT / 'core' / 'charactermodels' / 'tools'
BODIES = ROOT / 'core' / 'charactermodels' / 'pieces'
lack = [m for m in ('numpy', 'scipy') if not importlib.util.find_spec(m)]
if lack:
    print('SKIP: not here: ' + ', '.join(lack))
    sys.exit(0)
import numpy as np
from scipy.spatial import cKDTree

sys.path[:0] = [str(ROOT / 'godot' / 'tools' / 'godot_native_garments'), str(TOOLS)]
import refresh_back_shapes as tool


def tube(x, z, y0, y1, hx, hz, rows=7, cols=16):
    """an upright elliptic tube, the same on both sides of its middle: vertices, triangles facing out"""
    a = 2 * np.pi * (np.arange(cols) + 0.5) / cols
    P = np.stack([np.tile(x + hx * np.cos(a), rows), np.repeat(np.linspace(y0, y1, rows), cols), np.tile(z + hz * np.sin(a), rows)], 1)
    i, j = [k.reshape(-1) for k in np.meshgrid(np.arange(rows - 1), np.arange(cols), indexing='ij')]
    a, b, c, d = i * cols + j, (i + 1) * cols + j, (i + 1) * cols + (j + 1) % cols, i * cols + (j + 1) % cols
    return P, np.concatenate([np.stack([a, b, c], 1), np.stack([a, c, d], 1)])


def lifted_core():
    """core.py's own functions round a made-up trunk (importing core.py loads the real body)"""
    src = TOOLS / 'garments' / 'core.py'
    have = {n.name: n for n in ast.parse(src.read_text(encoding='utf-8')).body if isinstance(n, ast.FunctionDef)}
    need, todo = {}, ['compute_mhclo_morph_deltas', '_build_mhclo_tri_pool', '_build_body_morph_vnormals']
    while todo:
        n = todo.pop()
        if n in have and n not in need:
            need[n] = have[n]
            todo += [x.id for x in ast.walk(have[n]) if isinstance(x, ast.Name)]
    P, T = tube(0, 0, 0.90, 1.60, 0.16, 0.11, 57, 64)
    x, y, z = P.T
    out = np.stack([x / 0.16, 0 * x, z / 0.11], 1)
    ridges = np.exp(-((np.abs(x) - 0.035) / 0.015) ** 2 - ((y - 1.3) / 0.12) ** 2) * (z < 0)
    D = np.stack([out * (0.05 - 0.06 * (y - 0.9))[:, None],                             # heavy: more at the hips
                  np.stack([0 * x, 0 * x, -0.03 * ridges], 1),                          # strong: a ridge each side of the spine
                  np.stack([0 * x, -0.03 * (y - 0.9), 0.5 * np.maximum(0, y - 1.1) ** 2], 1),     # old: hunched
                  np.stack([0 * x, 0.15 * y, 0 * x], 1)]).astype(np.float32)             # tall
    n = np.arange(len(P))
    core = types.SimpleNamespace(np=np, math=math, cKDTree=cKDTree, BP_GL=P, BASE_VIDX=n, TRUNK_IDX=n, BASE_TREE_GL=cKDTree(P), BASE_MORPH_D=D, MHCLO_POOL_ARM=None)
    exec(compile(ast.Module(list(need.values()), []), str(src), 'exec'), vars(core))
    core.BASE_VN0_VID, core.BASE_MORPH_DVN = core._build_body_morph_vnormals(P, T, n, D)
    core.MHCLO_POOL_ALL = core.MHCLO_POOL_TRUNK = core._build_mhclo_tri_pool(P, T)
    return core


def pack(core, y):
    """a pad on the back at height y, a basket on it, its lid, a bottle at one side, and a cape: (P, T, each part's range)"""
    B = core.BP_GL[core.TRUNK_IDX]
    z = B[(np.abs(B[:, 0]) < 0.09) & (np.abs(B[:, 1] - y) < 0.10), 2].min()
    made = [tube(0, z - 0.020, y - 0.10, y + 0.10, 0.09, 0.012), tube(0, z - 0.105, y - 0.13, y + 0.12, 0.10, 0.07),
            tube(0, z - 0.105, y + 0.12, y + 0.15, 0.105, 0.075, 3), tube(0.12, z - 0.07, y - 0.08, y + 0.04, 0.02, 0.02),
            tube(0, z - 0.21, y - 0.30, y + 0.16, 0.16, 0.01, 12)]
    ends = np.cumsum([0] + [len(P) for P, _ in made])
    return np.concatenate([P for P, _ in made]), np.concatenate([T + e for (_, T), e in zip(made, ends)]), list(zip(ends[:-1], ends[1:]))


def check_rule(core, who, y):
    """what is wrong with how a pack at height y follows each body shape"""
    P, _, parts = pack(core, y)
    rigid = [(a, b, 'Spine2') for a, b in parts[:-1]]
    D = core.compute_mhclo_morph_deltas(P_arr=P, VI_arr=np.arange(len(P)), slot='back', rigid_overrides=rigid).astype(float)
    stiff = slice(0, rigid[-1][1])
    R, apart = zip(*(tool.stiff_fit(P[stiff], (P + d)[None, stiff]) for d in D))
    R = np.concatenate(R)
    lean, turn = np.degrees(np.abs(np.arctan2(R[:, 1, 0], R[:, 0, 0]))), np.degrees(np.abs(np.arcsin(R[:, 2, 0])))
    pad = P[:rigid[0][1]]
    B = core.BP_GL
    under = core.BASE_VIDX[(np.abs(B[:, 0]) < 0.09) & (np.abs(B[:, 1] - y) < 0.10) & (B[:, 2] < pad[:, 2].max() + 0.05)]
    left = np.abs(D[:, :len(pad)].mean(1) - core.BASE_MORPH_D[:, under].mean(1))
    left[:, 0] = np.abs(D[:, :len(pad), 0].mean(1))                 # to a side: not at all, whatever the skin does
    seen = {'leans, degrees': (lean, 0.1), 'turns, degrees': (turn, 0.1), 'comes apart, mm': (1000 * np.array(apart), 0.1),
            'goes to a side, mm': (1000 * left[:, 0], 2.0), 'is left by the back, mm': (1000 * left[:, 1:].max(1), 25.0)}
    print('%s, %d body shapes: ' % (who, len(D)) + '; '.join('%s %.2f' % (k, v.max()) for k, (v, _) in seen.items()))
    return ['on %s a pack %s: %.2f under body shape %d (at most %g)' % (who, k, v.max(), v.argmax(), most) for k, (v, most) in seen.items() if not v.max() <= most]


def write_glb(path, P, T, joints, weights):
    """the least of a skinned piece that the tool reads: one mesh on the joints Spine and Spine2"""
    N = np.tile(np.float32([0.6, 0, -0.8]), (len(P), 1))
    arrays = [(P.astype('<f4'), 5126, 'VEC3'), (N, 5126, 'VEC3'), (joints.astype('u1'), 5121, 'VEC4'), (weights.astype('<f4'), 5126, 'VEC4'), (T.astype('<u4').reshape(-1), 5125, 'SCALAR')]
    blob, views, acc = b'', [], []
    for a, kind, shape in arrays:
        acc.append({'bufferView': len(views), 'componentType': kind, 'count': len(a), 'type': shape})
        views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': a.nbytes})
        blob += a.tobytes()
    at = {'POSITION': 0, 'NORMAL': 1, 'JOINTS_0': 2, 'WEIGHTS_0': 3}
    js = json.dumps({'asset': {'version': '2.0'}, 'nodes': [{'name': 'Spine'}, {'name': 'Spine2'}], 'skins': [{'joints': [0, 1]}], 'buffers': [{'byteLength': len(blob)}],
                     'bufferViews': views, 'accessors': acc, 'meshes': [{'primitives': [{'attributes': at, 'indices': 4}]}]}).encode()
    js += b' ' * (-len(js) % 4)
    path.write_bytes(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(blob)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(blob), b'BIN\0') + blob)
    return N


def check_tool(core):
    """what is wrong with how the tool puts right a pack whose parts each lean their own way, as pieces built before the rule do"""
    P, T, parts = pack(core, 1.28)
    n, cape = len(P), slice(*parts[-1])
    want = P + core.compute_mhclo_morph_deltas(P_arr=P, VI_arr=np.arange(n), slot='back', rigid_overrides=[(a, b, 'Spine2') for a, b in parts[:-1]])
    old = want.copy()
    for k, (a, b) in enumerate(parts[:-1]):
        c, s, mid = math.cos(0.1 * (k + 1)), math.sin(0.1 * (k + 1)), P[a:b].mean(0)
        old[:, a:b] = (P[a:b] - mid) @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]]) + mid
    want, old = want.astype('<f4'), old.astype('<f4')
    with tempfile.TemporaryDirectory() as tmp:
        glb, mine, theirs = [Path(tmp) / f for f in ('pack.glb', 'pack.gshapes.bin', 'theirs.bin')]
        N = write_glb(glb, P, T, np.tile([1, 0, 0, 0], (n, 1)), np.tile([1.0, 0, 0, 0], (n, 1)))
        at = [12 * n * k for k in range(2 * len(old))]
        surface = {'material': 'pack', 'n': n, 'region': None, 'pos': at[:len(old)], 'nrm': at[len(old):]}
        was = tool.write_shapes({'meshes': {'pack': {'shapes': list(range(len(old))), 'surfaces': [surface]}}, 'whole': True}, [old, np.tile(N, (len(old), 1, 1))])
        theirs.write_bytes(was)
        os.link(theirs, mine)
        looked, unread = tool.refresh(glb, core, check=True)[0], mine.read_bytes() == was
        did, now = tool.refresh(glb, core)[0], mine.read_bytes()
        again, still = tool.refresh(glb, core)[0], mine.read_bytes() == now
        head, blob = tool.read_gsh(mine)
        sf = head['meshes']['pack']['surfaces'][0]
        pos, nrm = [np.stack([np.frombuffer(blob, '<f4', 3 * n, o).reshape(-1, 3) for o in sf[k]]) for k in ('pos', 'nrm')]
        tidy = sorted(p.name for p in Path(tmp).iterdir()) == ['pack.glb', 'pack.gshapes.bin', 'theirs.bin']
        kept = theirs.read_bytes() == was
    R = tool.stiff_fit(P[:parts[-2][1]], want[:, :parts[-2][1]].astype(float))[0]
    turned = np.einsum('tij,mj->tmi', R, N[:parts[-2][1]])
    return ['the tool: ' + what for what, ok in {
        'it does not see that the pack is behind (%s)' % looked: looked == 'refreshed',
        '--check wrote to the piece': unread,
        'it does not refresh the pack (%s)' % did: did == 'refreshed',
        'a rigid part is %.2f mm from where the rule puts it' % (1000 * np.abs(pos - want).max()): np.abs(pos - want).max() < 1e-5,
        'the shading of a rigid part does not turn with it': np.abs(nrm[:, :parts[-2][1]] - turned).max() < 1e-4,
        'the cape was touched': (pos[:, cape] == old[:, cape]).all() and (nrm[:, cape] == N[cape]).all(),
        'a second run changes the piece again (%s)' % again: again == 'already right' and still,
        'it wrote through the hard link into the other worktree': kept,
        'it left a temporary file behind': tidy}.items() if not ok]


def main():
    core = lifted_core()
    bad = check_rule(core, 'a made-up trunk', 1.28) + check_tool(core)
    bodies = [b for b in ('mpfb_male', 'mpfb_female', 'mpfb_giant') if (BODIES / b / 'base.glb').exists()]
    if 'mpfb_male' in bodies:                                       # importing the core loads the man
        from garments import core as real
        for body in bodies:
            real.set_body(body)
            bad += check_rule(real, body, float(real.J('Spine2')[2]))
    else:
        print('SKIP: the real bodies; not here: ' + os.path.relpath(BODIES / 'mpfb_male' / 'base.glb', ROOT))
    for b in bad:
        print('FAIL: ' + b)
    print('%d wrong' % len(bad) if bad else 'ok')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
