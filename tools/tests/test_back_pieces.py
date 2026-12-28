#!/usr/bin/env python3
"""A pack keeps the shape its builder gave it, on every body, and every closed part of a garment faces out.

Until 2026-12-25 three things went wrong with back pieces. Each rigid part turned with the one triangle of skin it was
nearest, so on heavy, muscular, old and thin bodies baskets leaned by up to 26 degrees and their lids came off. A small
part was slid onto the nearest corner of another one, so baskets came out through their lids. And which way a part that
stands off the back faced was a toss-up, so some lids were drawn as a lining: black. Glove thumbs had that last fault too,
until 2026-12-26, and every finger ended in a hole. The checks:

  1. The rule for body shapes (compute_mhclo_morph_deltas in core/charactermodels/tools/garments/core.py) carries a pack
     straight, in one piece and with the back under it. Lifted from the source and run on a made-up trunk, so it runs
     anywhere; then on the real bodies, under every shape they have, where they are here (git ignores them: SKIP without).
  2. A small part ends where its builder put it unless it floats, a hoop goes where its pack goes, and closed parts face
     out: the assembler's rules (same file) on made-up parts, then a pack and a pair of gloves through the whole compiler
     (compiler.py beside the tool) on the real bodies.
  3. The tool that puts pieces already built right (godot/tools/godot_native_garments/refresh_back_shapes.py), on a
     piece made here: every part ends where and as the rules have it, the cape keeps its shapes, a second run changes
     nothing, a run cut short is finished by the next, and a file shared with another worktree keeps its bytes there. Of
     a piece that is no pack it turns round what faces in, shuts a glove's fingertips, and leaves the rest as it is.
  4. The compiler keeps the straps of an older core piece, not where its lid was slid to.
"""
import ast, importlib.util, json, math, os, struct, sys, tempfile, types
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
TOOLS = ROOT / 'core' / 'charactermodels' / 'tools'
NATIVE = ROOT / 'godot' / 'tools' / 'godot_native_garments'
BODIES = ROOT / 'core' / 'charactermodels' / 'pieces'
lack = [m for m in ('numpy', 'scipy') if not importlib.util.find_spec(m)]
if lack:
    print('SKIP: not here: ' + ', '.join(lack))
    sys.exit(0)
import numpy as np
from scipy.spatial import cKDTree

sys.path[:0] = [str(NATIVE), str(TOOLS)]
import refresh_back_shapes as tool


def tube(x, z, y0, y1, hx, hz, rows=7, cols=16):
    """an upright elliptic tube, the same on both sides of its middle, as the assembler stores one (each row ends where
    it began): vertices, triangles facing out, texture coordinates"""
    a = 2 * np.pi * (np.arange(cols + 1) % cols + 0.5) / cols
    P = np.stack([np.tile(x + hx * np.cos(a), rows), np.repeat(np.linspace(y0, y1, rows), cols + 1), np.tile(z + hz * np.sin(a), rows)], 1)
    i, j = [k.reshape(-1) for k in np.meshgrid(np.arange(rows - 1), np.arange(cols), indexing='ij')]
    a, b, c, d = [(i + p) * (cols + 1) + j + q for p, q in ((0, 0), (1, 0), (1, 1), (0, 1))]
    UV = np.stack([np.tile(np.arange(cols + 1) / cols, rows), np.repeat(np.linspace(0.1, 0.9, rows), cols + 1)], 1)
    return P, np.concatenate([np.stack([a, b, c], 1), np.stack([a, c, d], 1)]), UV


def lifted(src, names, into):
    """these functions of a source file, and those of its own they call, without importing it (core.py loads the real body)"""
    have = {n.name: n for n in ast.parse(src.read_text(encoding='utf-8')).body if isinstance(n, ast.FunctionDef)}
    need, todo = {}, list(names)
    while todo:
        n = todo.pop()
        if n in have and n not in need and not hasattr(into, n):
            need[n] = have[n]
            todo += [x.id for x in ast.walk(have[n]) if isinstance(x, ast.Name)]
    code = ast.parse('from __future__ import annotations')
    code.body += need.values()
    exec(compile(code, str(src), 'exec'), vars(into))
    return have


def lifted_core():
    """core.py's own functions round a made-up trunk"""
    P, T, _ = tube(0, 0, 0.90, 1.60, 0.16, 0.11, 57, 64)
    x, y, z = P.T
    out = np.stack([x / 0.16, 0 * x, z / 0.11], 1)
    ridges = np.exp(-((np.abs(x) - 0.035) / 0.015) ** 2 - ((y - 1.3) / 0.12) ** 2) * (z < 0)
    D = np.stack([out * (0.05 - 0.06 * (y - 0.9))[:, None],                             # heavy: more at the hips
                  np.stack([0 * x, 0 * x, -0.03 * ridges], 1),                          # strong: a ridge each side of the spine
                  np.stack([0 * x, -0.03 * (y - 0.9), 0.5 * np.maximum(0, y - 1.1) ** 2], 1),     # old: hunched
                  np.stack([0 * x, 0.15 * y, 0 * x], 1)]).astype(np.float32)             # tall
    n = np.arange(len(P))
    core = types.SimpleNamespace(np=np, math=math, cKDTree=cKDTree, BP_GL=P, BASE_VIDX=n, TRUNK_IDX=n, BASE_TREE_GL=cKDTree(P), BASE_MORPH_D=D, MHCLO_POOL_ARM=None,
                                 part_facts=lambda part, gid: {part.kind})
    have = lifted(TOOLS / 'garments' / 'core.py', ['compute_mhclo_morph_deltas', '_build_mhclo_tri_pool', '_build_body_morph_vnormals', '_pack_parts', '_seat_small_parts', '_space_held', '_shut_tip'], core)
    core.asks = {x.func.id for x in ast.walk(have['assemble_garment']) if isinstance(x, ast.Call) and isinstance(x.func, ast.Name)}
    core.BASE_VN0_VID, core.BASE_MORPH_DVN = core._build_body_morph_vnormals(P, T, n, D)
    core.MHCLO_POOL_ALL = core.MHCLO_POOL_TRUNK = core._build_mhclo_tri_pool(P, T)
    return core


def pack(core, y):
    """a pad on the back at height y, a basket on it, its lid, a bottle at one side, and a cape: (P, T, UV, each part's range)"""
    B = core.BP_GL[core.TRUNK_IDX]
    z = B[(np.abs(B[:, 0]) < 0.09) & (np.abs(B[:, 1] - y) < 0.10), 2].min()
    made = [tube(0, z - 0.020, y - 0.10, y + 0.10, 0.09, 0.012), tube(0, z - 0.105, y - 0.13, y + 0.12, 0.10, 0.07, 9),
            tube(0, z - 0.105, y + 0.10, y + 0.15, 0.104, 0.074, 3), tube(0.12, z - 0.07, y - 0.08, y + 0.04, 0.02, 0.02),
            tube(0, z - 0.21, y - 0.30, y + 0.16, 0.16, 0.01, 12)]
    ends = np.cumsum([0] + [len(P) for P, _, _ in made])
    return np.concatenate([P for P, _, _ in made]), np.concatenate([T + e for (_, T, _), e in zip(made, ends)]), np.concatenate([UV for _, _, UV in made]), list(zip(ends[:-1], ends[1:]))


def check_rule(core, who, y):
    """what is wrong with how a pack at height y follows each body shape"""
    P, _, _, parts = pack(core, y)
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


def grid(y, z0, z1, hx, hy, rows=5, cols=14, x=0.0, shut=True, turn=0.0, kind='pack'):
    """a part as a builder makes one (z up): an upright tube, its ends shut"""
    a = 2 * np.pi * np.arange(cols) / cols + turn
    P = np.stack([x + np.tile(hx * np.cos(a), (rows, 1)), y + np.tile(hy * np.sin(a), (rows, 1)), np.tile(np.linspace(z0, z1, rows)[:, None], cols)], 2)
    if shut:
        P = np.concatenate([P[:1] * [0, 0, 1] + [x, y, 0], P, P[-1:] * [0, 0, 1] + [x, y, 0]])
    return types.SimpleNamespace(P=P, closed=True, cloth=None, kind=kind)


def check_small_parts(core):
    """what is wrong with where the assembler leaves the small parts of a pack, and with which way round it says they are"""
    basket = lambda: grid(0.20, 0, 0.22, 0.080, 0.060)
    box = lambda: grid(0.20, 0, 0.30, 0.17, 0.17, 40, 4, turn=math.pi / 4)     # a square one: its back is at y = 0.20 + 0.17 / sqrt(2)
    back = 0.20 + 0.17 / math.sqrt(2)
    bad = []
    for what, big, small, want in (('a lid 4 mm round its basket', basket(), grid(0.20, 0.20, 0.24, 0.084, 0.064, 3), 0),
                                   ('an arrow standing in its quiver', grid(0.20, 0, 0.30, 0.05, 0.05, shut=False), grid(0.18, 0.02, 0.22, 0.004, 0.004, x=0.01), 0),
                                   ('a flame in its lantern', basket(), grid(0.20, 0.09, 0.12, 0.010, 0.010), 0),
                                   ('a bottle 1 mm off the box', box(), grid(back + 0.0205, 0.10, 0.20, 0.02, 0.02, x=0.03), 0),
                                   ('a board across a post, its corners 6 cm out', grid(0.20, 0, 0.30, 0.02, 0.02, 40), grid(0.226, 0.10, 0.14, 0.085, 0.007, 3, 4, turn=math.pi / 4), 0),
                                   ('a knob 10 mm off the box', box(), grid(back + 0.020, 0.12, 0.14, 0.010, 0.010, x=0.02), -0.0115)):
        at = small.P.copy()
        core._seat_small_parts([big, small], [big, small])
        d = small.P - at
        if np.ptp(d.reshape(-1, 3), axis=0).max() > 1e-9 or np.abs(d[0, 0] - [0, want, 0]).max() > (0.002 if want else 1e-9):
            bad.append('the assembler moves %s by %s mm, not %g' % (what, np.round(1000 * d[0, 0], 1), 1000 * want))
    P, T, _ = tube(0, 0, 0, 0.2, 0.05, 0.05)
    flat = P * [1, 0, 1]
    brim = P * [1, 0.05, 1] * np.repeat(np.linspace(1.8, 3.0, 7), 17)[:, None] ** [1, 0, 1]
    ring = P * [1, 0.10, 1]
    pack, cover = basket(), grid(0.20, 0.20, 0.24, 0.084, 0.064, 3)
    hoop, strap, satchel = [grid(0.20, 0.05, z, 0.084, 0.064, kind='band') for z in (0.07, 0.07, 0.40)]
    hoop.rigid_joint = satchel.rigid_joint = 'Spine2'
    cape = grid(0.26, 0, 0.6, 0.2, 0.01)
    cape.closed = False
    for what, parts, goes, depth in (('a basket with a hoop, a lid and a strap', [strap, hoop, pack, cover], [hoop, pack, cover], [pack, cover]), ('a satchel cast as a band, with a lid', [satchel, cover], [satchel, cover], []),
                                     ('a basket under a cape', [cape, pack, cover], [], [])):
        for does, got, want in zip(('takes the wrong things for part of', 'goes by the wrong things for the depth of'), core._pack_parts(parts, 't'), (goes, depth)):
            if [id(p) for p in got] != [id(p) for p in want]:
                bad.append('the assembler %s %s' % (does, what))
    for what, right in {'an open tube that faces out': core._space_held(P, T, (P[:17], P[-17:])) > 0, 'one that faces in': core._space_held(P, T[:, ::-1], (P[:17], P[-17:])) < 0,
                        'a flat one, which has no inside,': core._space_held(flat, T, (flat[:17], flat[-17:])) == 0, "a hat's brim, which has none either,": core._space_held(brim, T, (brim[:17], brim[-17:])) == 0,
                        'a narrow ring round a hose': core._space_held(ring, T, (ring[:17], ring[-17:])) > 0}.items():
        if not right:
            bad.append('the assembler cannot tell which way round %s is' % what)
    return bad + ['the assembler does not ask %s' % f for f in ('_seat_small_parts', '_space_held') if f not in core.asks]


def check_built(core, who, cast=None):
    """what is wrong with a basket, its lid, a hoop round it and a quiver beside it with a bolt in, after the whole compiler, on a real body

    They stand so far off the back that the assembler pulls the pack in; the hoop is called a band, and is no strap. With
    the basket itself `cast` as a band, as a satchel worn over a skirt is, all of it stays at the depth it was given."""
    import compiler
    from garments.paint import P as paint
    B, y = core.BP_GL, float(core.J('Spine2')[2])
    at = 0.125 - B[(np.abs(B[:, 0]) < 0.09) & (np.abs(B[:, 1] - y) < 0.10), 2].min()
    made = {'basket': grid(at, y - 0.110, y + 0.108, 0.080, 0.080, 6), 'lid': grid(at, y + 0.088, y + 0.122, 0.084, 0.084, 5), 'band': grid(at, y + 0.063, y + 0.083, 0.084, 0.084, 3, shut=False),
            'quiver': grid(at, y - 0.10, y + 0.20, 0.035, 0.035, 6, x=0.1155, shut=False), 'bolt': grid(at, y - 0.02, y + 0.14, 0.004, 0.004, 4, x=0.1275)}
    parts = [core.Part('t_pack_' + n, g.P, True, ['body'] * len(g.P), paint((0.5, 0.4, 0.3)), rigid_joint='Spine2') for n, g in made.items()]
    parts[0].role = cast or parts[0].role
    keep = compiler.GODOT_CHAR_DIR
    compiler.CHECK_FLAGS.clear()
    with tempfile.TemporaryDirectory() as tmp:
        compiler.GODOT_CHAR_DIR = Path(tmp)
        try:
            compiler.compile_godot_garment(gid='t_pack', label='a basket', slot='back', culture='islanders', parts=parts)
            j, b = tool.glbio.read_glb((Path(tmp) / 'pieces' / core.BODY_ID / 't_pack.glb').read_bytes())
        finally:
            compiler.GODOT_CHAR_DIR = keep
    p = j['meshes'][0]['primitives'][0]
    P, UV = [tool.glbio.accessor(j, b, p['attributes'][k]).astype(float) for k in ('POSITION', 'TEXCOORD_0')]
    T = tool.glbio.accessor(j, b, p['indices']).reshape(-1, 3).astype(int)
    part = tool.grids(P, T)
    k = dict(zip(made, part[np.sort(np.unique(part, return_index=True)[1])]))
    if len(set(part)) != len(made):
        return ['on %s the compiler makes %d parts of %d' % (who, len(set(part)), len(made))]
    mid = {n: (P[part == k[n]].max(0) + P[part == k[n]].min(0))[[0, 2]] / 2 for n in made}
    off = {n: 1000 * float(np.linalg.norm(mid[n] - mid['basket'] - [made[n].P[..., 0].mean(), 0])) for n in ('lid', 'band', 'bolt')}
    pull = 1000 * float(at + mid['basket'][1])
    turned = [n for n in made if k[n] in tool.inside_out(P, UV, T, part, core)]
    print('%s, a %s through the compiler, pulled in %.0f mm, mm off its place: %s; inside out: %s' % (who, cast or 'pack', pull, ', '.join('the %s %.2f' % x for x in off.items()), ', '.join(turned) or 'nothing'))
    return ((['on %s the assembler moves a satchel cast as a band by %.1f mm' % (who, pull)] * (abs(pull) > 0.5) if cast else ['on %s the pack was not pulled in, so this shows nothing about the hoop' % who] * (pull < 5)) + ['on %s the %s of a pack ends %.1f mm off its place' % (who, *x) for x in off.items() if x[1] > 0.5]
            + ['on %s the %s of a pack is inside out' % (who, n) for n in turned] + ['on %s the compiler finds fault: %s' % (who, f) for f in compiler.CHECK_FLAGS])


def check_gloves(core, who):
    """what is wrong with a pair of gloves after the whole compiler, on a real body: which of its parts are inside out"""
    import compiler
    from garments.paint import P as paint
    parts = []
    for side in ('Left', 'Right'):
        for f in ('Thumb', 'Index', 'Pinky'):
            joints = ['%sHand%s%d' % (side, f, k) for k in (1, 2, 3)]
            at = [core.J(j) for j in joints]
            at = np.array([*at, 2 * at[2] - at[1]], dtype=float)
            along = (at[3] - at[0]) / np.linalg.norm(at[3] - at[0])
            u = np.cross(along, [0, 0, 1.0] if abs(along[2]) < 0.9 else [0, 1.0, 0])
            u /= np.linalg.norm(u)
            a = 2 * np.pi * np.arange(10) / 10
            round_ = np.cos(a)[:, None] * u + np.sin(a)[:, None] * np.cross(along, u)
            P = np.stack([c + r * round_ for c, r in zip([*at, at[3]], (0.014, 0.012, 0.011, 0.010, 0.0024))])
            parts.append(core.Part('t_%s_%s' % (side, f), P, True, ['body'] * len(P), paint((0.5, 0.4, 0.3))))
    keep = compiler.GODOT_CHAR_DIR
    with tempfile.TemporaryDirectory() as tmp:
        compiler.GODOT_CHAR_DIR = Path(tmp)
        try:
            compiler.compile_godot_garment(gid='t_gloves', label='gloves', slot='gloves', culture='islanders', parts=parts)
            j, b = tool.glbio.read_glb((Path(tmp) / 'pieces' / core.BODY_ID / 't_gloves.glb').read_bytes())
        finally:
            compiler.GODOT_CHAR_DIR = keep
    p = j['meshes'][0]['primitives'][0]
    P, UV = [tool.glbio.accessor(j, b, p['attributes'][k]).astype(float) for k in ('POSITION', 'TEXCOORD_0')]
    T = tool.glbio.accessor(j, b, p['indices']).reshape(-1, 3).astype(int)
    part = tool.grids(P, T)
    n = len(tool.inside_out(P, UV, T, part, core))
    ends = [P[(part == k) & (UV[:, 1] == UV[part == k, 1].max())] for k in np.unique(part)]
    hole = 1000 * max(float(np.ptp(e, axis=0).max()) for e in ends)
    print('%s, gloves through the compiler: %d of %d fingers inside out, holes in their tips up to %.2f mm' % (who, n, len(parts), hole))
    return ['on %s %d fingers of a pair of gloves are inside out' % (who, n)] * (n > 0) + ['on %s a fingertip has a hole of %.2f mm' % (who, hole)] * (hole > 0.25 or len(ends) != len(parts))


def write_glb(path, P, T, N, UV, joints, weights):
    """the least of a skinned piece that the tool reads: one mesh on the joints Spine and Spine2"""
    G = np.tile(np.float32([0.8, 0, 0.6, 1]), (len(P), 1))
    arrays = [(P.astype('<f4'), 5126, 'VEC3'), (N.astype('<f4'), 5126, 'VEC3'), (G, 5126, 'VEC4'), (UV.astype('<f4'), 5126, 'VEC2'), (joints.astype('u1'), 5121, 'VEC4'),
              (weights.astype('<f4'), 5126, 'VEC4'), (T.astype('<u4').reshape(-1), 5125, 'SCALAR')]
    blob, views, acc = b'', [], []
    for a, kind, shape in arrays:
        acc.append({'bufferView': len(views), 'componentType': kind, 'count': len(a), 'type': shape})
        views.append({'buffer': 0, 'byteOffset': len(blob), 'byteLength': a.nbytes})
        blob += a.tobytes()
    acc[0].update(min=arrays[0][0].min(0).tolist(), max=arrays[0][0].max(0).tolist())
    at = {k: i for i, k in enumerate(('POSITION', 'NORMAL', 'TANGENT', 'TEXCOORD_0', 'JOINTS_0', 'WEIGHTS_0'))}
    js = json.dumps({'asset': {'version': '2.0'}, 'nodes': [{'name': 'Spine'}, {'name': 'Spine2'}], 'skins': [{'joints': [0, 1]}], 'buffers': [{'byteLength': len(blob)}],
                     'bufferViews': views, 'accessors': acc, 'meshes': [{'primitives': [{'attributes': at, 'indices': 6}]}]}).encode()
    js += b' ' * (-len(js) % 4)
    path.write_bytes(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(blob)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(blob), b'BIN\0') + blob)


def read_piece(glb):
    j, b = tool.glbio.read_glb(glb.read_bytes())
    p = j['meshes'][0]['primitives'][0]
    P, N, G = [tool.glbio.accessor(j, b, p['attributes'][k]) for k in ('POSITION', 'NORMAL', 'TANGENT')]
    head, blob = tool.read_gsh(glb.with_name(glb.stem + '.gshapes.bin'))
    sf = head['meshes']['pack']['surfaces'][0]
    pos, nrm = [np.stack([np.frombuffer(blob, '<f4', 3 * len(P), o).reshape(-1, 3) for o in sf[k]]) for k in ('pos', 'nrm')]
    box = j['accessors'][p['attributes']['POSITION']]
    return types.SimpleNamespace(P=P, N=N, G=G, T=tool.glbio.accessor(j, b, p['indices']).reshape(-1, 3), pos=pos, nrm=nrm, box=np.array([box['min'], box['max']]))


def slide(P, ix, rest):
    """how far the old assembler slid the part ix: its corner nearest to another part's, onto that corner and 1.5 mm on"""
    d, i = cKDTree(P[rest]).query(P[ix])
    k = d.argmin()
    return (P[rest][i[k]] - P[ix][k]) * (d[k] + 0.0015) / d[k]


def check_tool(core):
    """what is wrong with how the tool puts right a pack as it was built before the rules: each part leans its own way,
    the lid and the bottle are slid off their places, and the lid and the cape are inside out"""
    P, T, UV, parts = pack(core, 1.28)
    n, (basket, lid, bottle, cape) = len(P), parts[1:]
    N = np.tile(np.float32([0.6, 0, -0.8]), (n, 1))
    ride = lambda P: P + core.compute_mhclo_morph_deltas(P_arr=P, VI_arr=np.arange(n), slot='back', rigid_overrides=[(a, b, 'Spine2') for a, b in parts[:-1]])
    want, P0, N0, T0 = ride(P), P.copy(), N.copy(), T.copy()
    moves = {'n': n, 'pack': [int(k) for k in basket], 'parts': []}
    for a, b in (lid, bottle):
        ix = np.arange(n)
        d = slide(P0, ix[a:b], ix[(ix < a) | (ix >= b) & (ix < cape[0])])
        P0[a:b] += d
        moves['parts'].append([int(a), int(b), *(P0[a:b].mean(0) - P0[slice(*basket)].mean(0)).tolist(), *(-d).tolist()])
    for a, b in (lid, cape):
        inside = (T[:, 0] >= a) & (T[:, 0] < b)
        T0[inside] = T0[inside][:, [0, 2, 1]]
        N0[a:b] *= -1
    old = ride(P0)
    for k, (a, b) in enumerate(parts[:-1]):
        c, s, mid = math.cos(0.1 * (k + 1)), math.sin(0.1 * (k + 1)), P0[a:b].mean(0)
        old[:, a:b] = (P0[a:b] - mid) @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]]) + mid
    old = old.astype('<f4')
    with tempfile.TemporaryDirectory() as tmp:
        glb, mine = Path(tmp) / 'pack.glb', Path(tmp) / 'pack.gshapes.bin'
        write_glb(glb, P0, T0, N0, UV, np.tile([1, 0, 0, 0], (n, 1)), np.tile([1.0, 0, 0, 0], (n, 1)))
        at = [12 * n * k for k in range(2 * len(old))]
        surface = {'material': 'pack', 'n': n, 'region': None, 'pos': at[:len(old)], 'nrm': at[len(old):]}
        mine.write_bytes(tool.write_shapes({'meshes': {'pack': {'shapes': list(range(len(old))), 'surfaces': [surface]}}, 'whole': True}, [old, np.tile(N0, (len(old), 1, 1))]))
        was = [f.read_bytes() for f in (glb, mine)]
        for f in (glb, mine):
            os.link(f, f.with_name('theirs_' + f.name))
        now = lambda: [f.read_bytes() for f in (glb, mine)]
        builds = [dict(moves, n=n + 1), moves]                      # another builder makes a piece of this name too
        looked, unread = tool.refresh(glb, core, builds, check=True), now() == was
        did, done = tool.refresh(glb, core, builds), now()
        got = read_piece(glb)
        again, still = tool.refresh(glb, core, builds), now() == done
        mine.write_bytes(was[1])                                    # cut short: the .glb is new, its shapes are not
        tool.refresh(glb, core, builds)
        finished = now() == done
        tidy = sorted(p.name for p in Path(tmp).iterdir()) == ['pack.glb', 'pack.gshapes.bin', 'theirs_pack.glb', 'theirs_pack.gshapes.bin']
        kept = [f.with_name('theirs_' + f.name).read_bytes() for f in (glb, mine)] == was
        unknown = []
        for listed, unseen in ((None, True), (builds[:1], False), ([dict(moves, parts=[[*m[:2], m[2] + 0.01, *m[3:]] for m in moves['parts']])], False)):
            glb.write_bytes(was[0]), mine.write_bytes(was[1])
            told = tool.refresh(glb, core, listed, unseen)
            unknown.append('rebuild' in told and np.abs(read_piece(glb).P - P0).max() < 1e-6)
        glb.write_bytes(done[0]), mine.write_bytes(done[1])
        unknown.append('rebuild' not in tool.refresh(glb, core, None, True))
    rigid, cape = slice(0, cape[0]), slice(*cape)
    turned = np.einsum('tij,mj->tmi', tool.stiff_fit(P[rigid], want[:, rigid].astype(float))[0], N[rigid])
    return ['the tool: ' + what for what, ok in {
        'it does not see what is wrong with the pack (%s)' % looked: {k: v for k, v in looked.items() if k != 'off'} == {'slid': 2, 'inside out': 2, 'behind': True} and looked['off'] > 0.005,
        '--check wrote to the piece': unread,
        'it does not do what --check says (%s)' % did: did == looked,
        'a small part ends %.2f mm from where it was built' % (1000 * np.abs(got.P - P).max()): np.abs(got.P - P).max() < 1e-6,
        'the piece says it is another size than it is': np.abs(got.box - [got.P.min(0), got.P.max(0)]).max() < 1e-6,
        'the lid or the cape is still inside out, or another part is now': (got.T == T).all() and (got.N == N).all() and (got.G[:, 3] == np.where(N0[:, 0] == N[:, 0], 1, -1)).all(),
        'a rigid part is %.2f mm from where the rule puts it' % (1000 * np.abs(got.pos - want).max()): np.abs(got.pos - want).max() < 1e-5,
        'the shading of a rigid part does not turn with it': np.abs(got.nrm[:, rigid] - turned).max() < 1e-4,
        'the cape has other shapes than before, or its shading does not look out under them': (got.pos[:, cape] == old[:, cape]).all() and (got.nrm[:, cape] == N[cape]).all(),
        'a second run changes the piece again (%s)' % again: not again and still,
        'a run cut short is not finished by the next': finished,
        'it wrote through a hard link into the other worktree': kept,
        'it left a temporary file behind': tidy,
        'it is silent about a pack it does not know, moves its parts, or complains of one that is right (%s)' % unknown: all(unknown)}.items() if not ok]


def check_tool_elsewhere(core, real=False):
    """what is wrong with what the tool does to a glove: its thumb is inside out and has a hole in its tip, and a pack's shapes are not for it"""
    made = [tube(0, 0, 0, 0.1, 0.05, 0.03), tube(0.07, 0.01, 0, 0.05, 0.012, 0.012), tube(-0.07, 0.01, 0, 0.05, 0.002, 0.002)]     # a hand, its thumb, a wire
    ends = np.cumsum([0] + [len(m[0]) for m in made])
    P, T, UV = np.concatenate([m[0] for m in made]), np.concatenate([m[1] + e for m, e in zip(made, ends)]), np.concatenate([m[2] for m in made])
    n, thumb = len(P), slice(ends[1], ends[2])
    tip, last_two = slice(ends[2] - 17, ends[2]), slice(ends[2] - 34, ends[2])
    P[tip] += 0.8 * (P[tip][:-1].mean(0) - P[tip])                  # a ring of 2.4 mm
    c, s = math.cos(0.2), math.sin(0.2)
    soft = np.stack([P @ np.array([[c, s, 0], [-s, c, 0], [0, 0, 1]]), P + 0.02 * np.sin(40 * P[:, [1, 2, 0]])])
    soft[1, thumb] = soft[0, thumb]                                 # stiff under both shapes, and no pack: it stays as it is
    want = np.stack([P, *soft])
    want[:, tip] += (1 - 1 / 24) * (want[:, tip][:, :-1].mean(1, keepdims=True) - want[:, tip])
    P, soft = P.astype('<f4'), soft.astype('<f4')
    N = np.tile(np.float32([0.6, 0, -0.8]), (n, 1))
    N0, T0 = N.copy(), T.copy()
    N0[thumb] *= -1
    inside = (T[:, 0] >= thumb.start) & (T[:, 0] < thumb.stop)
    T0[inside] = T0[inside][:, [0, 2, 1]]
    with tempfile.TemporaryDirectory() as tmp:
        glb, mine = Path(tmp) / 'glove.glb', Path(tmp) / 'glove.gshapes.bin'
        write_glb(glb, P, T0, N0, UV, np.tile([1, 0, 0, 0], (n, 1)), np.tile([1.0, 0, 0, 0], (n, 1)))
        at = [12 * n * k for k in range(4)]
        head = {'meshes': {'pack': {'shapes': [1, 3], 'surfaces': [{'material': 'pack', 'n': n, 'region': None, 'pos': at[:2], 'nrm': at[2:]}]}}, 'whole': True}
        mine.write_bytes(tool.write_shapes(head, [soft, np.tile(N0, (2, 1, 1))]))
        old, was = glb.read_bytes(), mine.read_bytes()
        did, got = tool.refresh(glb, core, slot='gloves'), read_piece(glb)
        done = [f.read_bytes() for f in (glb, mine)]
        whole = []
        for first in ((old, done[1]), (done[0], done[1])):          # cut short between the two files, and a second run
            glb.write_bytes(first[0]), mine.write_bytes(first[1])
            again = tool.refresh(glb, core, slot='gloves')
            whole.append([f.read_bytes() for f in (glb, mine)] == done)
        order = []
        keep, os.replace = os.replace, lambda a, b: (order.append(Path(b).name), keep(a, b))
        try:
            glb.write_bytes(old), mine.write_bytes(was)
            tool.refresh(glb, core, slot='gloves')
        finally:
            os.replace = keep
        shapes = tool.read_gsh(mine)[0]['meshes']['pack']['shapes']
        runs = []
        if real:                                                    # the whole command, on a kit of this one glove
            home = Path(tmp) / 'characters'
            for d in (home / 'mpfb_male', home / 'pieces' / 'mpfb_male'):
                d.mkdir(parents=True)
            (home / 'mpfb_male' / 'kit.json').write_text(json.dumps({'items': [{'id': 'glove', 'slot': 'gloves', 'glb': 'pieces/mpfb_male/glove.glb'}]}), encoding='utf-8')
            write_glb(home / 'pieces' / 'mpfb_male' / 'glove.glb', P, T0, N0, UV, np.tile([1, 0, 0, 0], (n, 1)), np.tile([1.0, 0, 0, 0], (n, 1)))
            (home / 'pieces' / 'mpfb_male' / 'glove.gshapes.bin').write_bytes(was)
            runs = [tool.main(['--data', tmp, '--workers', '1'] + more) for more in (['--check'], [], ['--check'])]
            runs.append([(home / 'pieces' / 'mpfb_male' / f.name).read_bytes() for f in (glb, mine)] == done)
    return ['the tool, on a glove: ' + what for what, ok in {
        'it says it did %s' % did: did == {'inside out': 1, 'open tips': 1, 'behind': True},
        'the thumb is not turned round, or another part is': (got.T == T).all() and (np.delete(got.N, np.r_[last_two], 0) == N[0]).all() and (np.delete(got.nrm, np.r_[last_two], 1) == N[0]).all(),
        'the hole in the thumb is not shut, or something else moved: %.3f mm' % (1000 * np.abs(np.stack([got.P, *got.pos]) - want).max()): np.abs(np.stack([got.P, *got.pos]) - want).max() < 1e-6 and shapes == [1, 3]
            and (np.delete(got.P, np.r_[tip], 0) == np.delete(P, np.r_[tip], 0)).all() and (np.delete(got.pos, np.r_[tip], 1) == np.delete(soft, np.r_[tip], 1)).all(),
        'the shading of the tip does not look out of it': all(((A[last_two] - A[thumb].mean(0)) * n_[last_two]).sum(1).min() > 0 for A, n_ in ((got.P, got.N), *zip(got.pos, got.nrm))),
        'a run cut short is not finished by the next, or a second one changes it (%s)' % whole: all(whole) and not again,
        'it writes the glove before its shapes, so a run cut short could not be finished (%s)' % order: order == ['glove.gshapes.bin', 'glove.glb'],
        'the command does not find the glove, or does not put it right (%s)' % runs: runs in ([], [1, 0, 0, True])}.items() if not ok]


def check_list():
    """what is wrong with the list of moves the tool reads"""
    bad = []
    for body, pieces in json.loads(tool.MOVES_LIST.read_text(encoding='utf-8'))['moves'].items():
        for gid, m in ((gid, m) for gid, builds in pieces.items() for m in builds):
            spans = sorted([m['pack']] + [q[:2] for q in m['parts']])
            if any(a >= b for a, b in spans) or any(p[1] > q[0] for p, q in zip(spans, spans[1:])) or spans[0][0] < 0 or spans[-1][1] > m['n'] or not all(len(q) == 8 and np.linalg.norm(q[5:]) < 0.14 for q in m['parts']):
                bad.append('the list of moves: %s on %s cannot be so' % (gid, body))
    return bad


def check_compiler(core):
    """what is wrong with what the compiler takes from an older core piece"""
    comp = types.SimpleNamespace(np=np, gcore=core)
    lifted(NATIVE / 'compiler.py', ['_only_what_the_outfit_pass_bent'], comp)
    parts = [grid(0.20, 0, 0.22, 0.080, 0.060), grid(0.20, 0.20, 0.24, 0.084, 0.064, 3), grid(0, 0, 0.3, 0.2, 0.15, kind='strap')]
    new = np.concatenate([p.P.reshape(-1, 3) for p in parts])
    ends = np.cumsum([0] + [p.P[..., 0].size for p in parts])
    ref = new.copy()
    ref[ends[1]:ends[2]] += [0.004, -0.004, 0]                      # the lid, slid
    ref[ends[2]:] += 0.01 * np.sin(new[ends[2]:] * 20)              # the strap, bent round a coat
    got = comp._only_what_the_outfit_pass_bent(ref, new, np.arange(len(new)), parts, 't')
    bad = [] if (got[:ends[2]] == new[:ends[2]]).all() else ['the compiler takes a slid lid back from an older core piece']
    if not (got[ends[2]:] == ref[ends[2]:]).all():
        bad.append('the compiler loses how the outfit pass bent a strap')
    parts[2].kind, parts[2].closed = 'pack', False                  # a cape: the pass carries what rides on it
    if not (comp._only_what_the_outfit_pass_bent(ref, new, np.arange(len(new)), parts, 't') == ref).all():
        bad.append('the compiler loses what the outfit pass did to a cape and the parts on it')
    return bad


def main():
    core = lifted_core()
    bad = check_rule(core, 'a made-up trunk', 1.28) + check_small_parts(core) + check_tool(core) + check_tool_elsewhere(core) + check_list() + check_compiler(core)
    bodies = [b for b in ('mpfb_male', 'mpfb_female', 'mpfb_giant') if (BODIES / b / 'base.glb').exists()]
    if 'mpfb_male' in bodies:                                       # importing the core loads the man
        from garments import core as real
        for body in bodies:
            real.set_body(body)
            bad += check_rule(real, body, float(real.J('Spine2')[2])) + check_built(real, body) + check_gloves(real, body)
            if body == 'mpfb_male':
                bad += check_built(real, body, 'band') + check_tool_elsewhere(real, True)
    else:
        print('SKIP: the real bodies; not here: ' + os.path.relpath(BODIES / 'mpfb_male' / 'base.glb', ROOT))
    for b in bad:
        print('FAIL: ' + b)
    print('%d wrong' % len(bad) if bad else 'ok')
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()
