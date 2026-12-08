"""Hub 01's worker robot: a machine of the Ancients' mad AI that works the mines and docks in charging racks, drawn on
the shared skeleton so it takes every clip, prop grip and lower-arm controller the people have.

It is a body mod that replaces the whole body (kit item replaces_body, group 'frame'): rigid plates, each on one bone,
over a body whose skin, face, hair and clothes are all left out (hide: every skin triangle; hide_parts: every other base
material; KCHAR.fits refuses every worn item while it is on). Two finishes of the same frame:

  mod_robot_hub        intact: pale grey painted steel, gunmetal trim, warm white eye slits
  mod_robot_hub_ruin   ruined: rust over flaking grey paint, cold cyan eye slits

It wears the cybernetic pairs (mods.py) as a second pair of arms: 'Hub 01 robot, four-armed' in the Animation Lab is
the frame with the loader arms (hydraulic, claws) below.

The frame follows the skeleton, not the skin: each vertex's morph delta is a joint's (Recipe f = 1), the bone it sits
on, or for a segment's far end the child joint, so the plates keep their size under the weight and muscle sliders and
stretch with the limbs under height and proportions (a robot does not get fat). The torso and head are sized from the
body's own skin (an octagon fitted round each band), so the frame stands where the body does on the man, the woman
and the giant and the clips' hands land where they did (on the belly, the face, the hips).

  python3 tools/robot.py [male female giant]     # pieces/mpfb_<body>/mod_robot_hub*.{glb,morph.bin,gshapes.bin}
                                                 # and their entries in data/mpfb_<body>/kit.json
"""
import io
import json
import math
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mods as M          # noqa: E402

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(HERE, '..', 'materials', 'library')
REF_H = 1.503             # the man's Head joint over his LeftFoot joint: the design's sizes are for him
PX = 512

# the two finishes: names, the eye slits' colour and glow. Palette (Hub 01, kits/ancients/targets/hub01): grey
# industrial steel intact, rust in the ruin; the robots' eyes warm white intact, cyan in the ruin
FINISH = {
    'mod_robot_hub': {'name': 'Worker robot (Hub 01)', 'ruin': False, 'eye': '#fff1d8', 'emissive': [1.0, 0.86, 0.62]},
    'mod_robot_hub_ruin': {'name': 'Worker robot, ruined (Hub 01)', 'ruin': True, 'eye': '#9ff6ff', 'emissive': [0.22, 0.86, 1.0]},
}
TORSO_BONES = ('Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'LeftShoulder', 'RightShoulder')


# ---------------------------------------------------------------- textures (from the material library)

def _lib(lib_id, px=PX):
    """a library set as (albedo rgb 0..1, roughness 0..1, normal xyz), each px x px; None for a set this checkout lacks
    (Git LFS pointers)"""
    d = os.path.join(LIB, lib_id)

    def img(names, mode):
        for n in names:
            p = os.path.join(d, n)
            if os.path.exists(p) and os.path.getsize(p) > 2500:
                return np.asarray(Image.open(p).convert(mode).resize((px, px), Image.LANCZOS), np.float64) / 255.0
        return None
    alb = img(('albedo.jpg', 'albedo.png'), 'RGB')
    if alb is None:
        return None
    rgh = img(('roughness.png', 'roughness.jpg'), 'L')
    nrm = img(('normal.jpg', 'normal.png'), 'RGB')
    nrm = None if nrm is None else nrm * 2.0 - 1.0
    return alb, (np.full((px, px), 0.5) if rgh is None else rgh), nrm


def _fallback(px, seed):
    """a periodic stand-in grain when a set is missing: the build still runs, and says so"""
    yy, xx = np.mgrid[0:px, 0:px] / float(px)
    rs = np.random.RandomState(seed)
    g = np.zeros((px, px))
    for fx, fy, a in ((3, 2, 0.05), (7, 9, 0.035), (17, 13, 0.02), (31, 29, 0.012)):
        g += a * np.cos(2 * math.pi * (fx * xx + fy * yy) + rs.uniform(0, 2 * math.pi))
    return g


def _surface(lib_id, px, seed, missing):
    s = _lib(lib_id, px)
    if s is None:
        missing.append(lib_id)
        g = _fallback(px, seed)
        return np.dstack([0.5 + g] * 3), 0.5 - g, None
    return s


def _panels(u, v, nu, nv, seam_w=0.016):
    """seams of a panel grid nu x nv across the tile, a bevel beside them, and bolts at the panels' corners"""
    pu, pv = (u * nu) % 1.0, (v * nv) % 1.0
    du, dv = np.minimum(pu, 1 - pu), np.minimum(pv, 1 - pv)
    seam = np.maximum(1 - M._sstep(seam_w, seam_w * 2.2, du), 1 - M._sstep(seam_w, seam_w * 2.2, dv))
    bevel = np.maximum((1 - M._sstep(seam_w * 2.2, seam_w * 4.5, du)) * M._sstep(seam_w, seam_w * 2.2, du),
                       (1 - M._sstep(seam_w * 2.2, seam_w * 4.5, dv)) * M._sstep(seam_w, seam_w * 2.2, dv))
    bu, bv = np.abs(du - 0.075) / nu, np.abs(dv - 0.075) / nv
    rb = np.hypot(bu, bv)
    bolt = (1 - M._sstep(0.0085, 0.0115, rb)) * (1 - seam)
    dome = np.sqrt(np.clip(1 - (rb / 0.0115) ** 2, 0, 1)) * bolt
    return seam, bevel, bolt, dome, du, dv


def robot_maps(ruin, px=PX):
    """the frame's three PBR sets (plate, trim, joint), each {'image', 'mr', 'normal'}, and the library sets it lacked"""
    missing = []
    yy, xx = np.mgrid[0:px, 0:px]
    u, v = (xx + 0.5) / px, (yy + 0.5) / px
    paint_a, paint_r, paint_n = _surface('metal.painted.chipped', px, 3, missing)
    steel_a, steel_r, steel_n = _surface('metal.steel.brushed', px, 5, missing)
    rust_a, rust_r, rust_n = _surface('metal.rust.heavy', px, 7, missing)
    rplate_a, rplate_r, rplate_n = _surface('metal.rust.plate', px, 9, missing)
    grease_a, grease_r, grease_n = _surface('metal.joint.greasy', px, 11, missing)
    lum = lambda a: a.mean(2) - a.mean()
    out = {}

    # plate: pale grey industrial paint over steel, 3 x 2 panels with bolts; the ruin: the same panels rusted through,
    # grey paint left in flakes where the rust has not eaten it
    seam, bevel, bolt, dome, du, dv = _panels(u, v, 3, 2)
    grime = np.clip((1 - M._sstep(0.02, 0.10, np.minimum(du, dv))) * (0.5 + 2.0 * np.clip(-lum(paint_a), 0, 0.25)), 0, 0.7)
    grey = M._hex_rgb('#b8bcbf')[None, None, :] * (1.0 + 0.9 * lum(paint_a)[:, :, None] + 0.10 * bevel[:, :, None])
    # the library's chips (its bright bare-metal flecks) show as steel through the grey
    chip = M._sstep(0.16, 0.26, lum(paint_a))
    bare = M._hex_rgb('#8e949a')[None, None, :] * (1.0 + 0.6 * lum(steel_a)[:, :, None])
    alb = grey * (1 - chip[:, :, None]) + bare * chip[:, :, None]
    alb = alb * (1 - 0.45 * grime[:, :, None]) + M._hex_rgb('#3a3835')[None, None, :] * 0.45 * grime[:, :, None]
    met = 0.25 + 0.6 * chip
    rgh = 0.48 + 0.25 * (paint_r - paint_r.mean()) - 0.15 * chip + 0.2 * grime
    nl = paint_n
    if ruin:
        # rust where a slow field (the rust set's own value, and the seams) says so; paint in islands between
        field = lum(rust_a) * 3.0 + 0.55 * (1 - M._sstep(0.0, 0.16, np.minimum(du, dv))) + 0.18 * np.sin(2 * math.pi * (2 * u + 3 * v))
        rusted = M._sstep(-0.12, 0.05, field)
        ra = rust_a * 0.55 + rplate_a * 0.45
        alb = alb * (1 - rusted[:, :, None]) + ra * rusted[:, :, None]
        met = met * (1 - rusted) + 0.08 * rusted
        rgh = rgh * (1 - rusted) + (0.78 + 0.15 * (rust_r - rust_r.mean())) * rusted
        nl = rust_n if rust_n is not None else paint_n
    alb = alb * (1 - seam[:, :, None]) + M._hex_rgb('#2a2622' if ruin else '#3a3e42')[None, None, :] * seam[:, :, None]
    boltc = M._hex_rgb('#6e4a30' if ruin else '#9aa0a6')[None, None, :]
    alb = alb * (1 - bolt[:, :, None]) + boltc * bolt[:, :, None]
    met = met - 0.2 * seam + 0.4 * bolt
    rgh = rgh + 0.2 * seam
    hgt = 0.5 - 0.45 * seam + 0.08 * bevel + 0.35 * dome + 0.06 * lum(paint_a)
    out['plate'] = M._pack_pbr_maps(alb, met, rgh, hgt, nl, lib_w=0.3, h_strength=3.4)

    # trim: gunmetal frames and bands, ribbed; the ruin: dark rust
    rib = 0.5 + 0.5 * np.cos(2 * math.pi * 10 * v)
    band = np.maximum(1 - M._sstep(0.03, 0.06, v), M._sstep(0.94, 0.97, v))
    alb = M._hex_rgb('#5b6065')[None, None, :] * (0.9 + 0.8 * lum(steel_a)[:, :, None] + 0.12 * rib[:, :, None])
    met, rgh = 0.75 + 0.1 * rib, 0.38 + 0.2 * (steel_r - steel_r.mean()) + 0.1 * band
    if ruin:
        rusted = M._sstep(-0.18, 0.02, lum(rplate_a) * 3.0 + 0.1 * np.sin(2 * math.pi * 3 * u))
        alb = alb * (1 - rusted[:, :, None]) + rplate_a * 0.8 * rusted[:, :, None]
        met, rgh = met * (1 - rusted) + 0.1 * rusted, rgh * (1 - rusted) + 0.8 * rusted
    alb = alb * (1 - 0.6 * band[:, :, None]) + M._hex_rgb('#1d1f22')[None, None, :] * 0.6 * band[:, :, None]
    out['trim'] = M._pack_pbr_maps(alb, met, rgh, 0.5 + 0.2 * rib - 0.3 * band, steel_n, lib_w=0.25, h_strength=2.6)

    # joint: dark oiled steel with bearing grooves; the ruin: the oil gone to rust and grit
    bv = (v * 8.0) % 1.0
    groove = 1 - M._sstep(0.08, 0.18, np.minimum(bv, 1 - bv))
    base = grease_a * 0.45 + M._hex_rgb('#2c2f33')[None, None, :] * 0.55
    if ruin:
        base = base * 0.5 + rust_a * 0.5
    alb = base * (1 - 0.7 * groove[:, :, None]) + M._hex_rgb('#111315')[None, None, :] * 0.7 * groove[:, :, None]
    met = (0.55 if ruin else 0.85) - 0.3 * groove
    rgh = (0.7 if ruin else 0.35) + 0.15 * (grease_r - grease_r.mean()) + 0.2 * groove
    out['joint'] = M._pack_pbr_maps(alb, met, rgh, 0.55 - 0.4 * groove, grease_n, lib_w=0.25, h_strength=2.8)
    return out, sorted(set(missing))


# ---------------------------------------------------------------- the frame's geometry

class RMesh(M._Mesh):
    """the frame's parts: each on one bone (on()), each vertex following a joint (the bone's, or the child's for a
    segment's far half). The meshes of one frame share a cursor: on() on any of them sets the bone for all"""
    def __init__(self, rec, body, cursor):
        M._Mesh.__init__(self, rec)
        self.body, self.cur = body, cursor

    def on(self, bone, child=None):
        self.cur[:] = [bone, child]
        return self.body.jidx[bone]

    def _new_vid(self, p, vid):
        bone, child = self.cur
        j = bone
        if child:
            a, b = self.body.P(bone), self.body.P(child)
            if np.dot(np.asarray(p) - a, b - a) / np.dot(b - a, b - a) > 0.5:
                j = child
        return self.rec.add(0, 1.0, j, 0.0, p, p)


def _ring(c, u, w, ru, rw, n=8):
    """an n-gon round c in the plane of u and w (unit), radii ru along u and rw along w, a flat face toward +u"""
    return [np.asarray(c, float) + ru * math.cos(2 * math.pi * (k + 0.5) / n) * u + rw * math.sin(2 * math.pi * (k + 0.5) / n) * w
            for k in range(n)]


def _loft(m, rings, bone, caps=(True, True)):
    """faceted walls between rings (lists of the same length), and flat caps at the ends"""
    n = len(rings[0])
    centres = [np.mean(r, 0) for r in rings]
    v = 0.0
    for i in range(len(rings) - 1):
        A, B = rings[i], rings[i + 1]
        c = (centres[i] + centres[i + 1]) / 2
        h = float(np.linalg.norm(centres[i + 1] - centres[i])) / M.UV_METRES
        s = 0.0
        for k in range(n):
            e = float(np.linalg.norm(A[(k + 1) % n] - A[k])) / M.UV_METRES
            M._qout(m, A[k], A[(k + 1) % n], B[(k + 1) % n], B[k], c, bone, 0,
                    uvs=((s, v), (s + e, v), (s + e, v + h), (s, v + h)))
            s += e
        v += h
    axis = centres[-1] - centres[0]
    for end, ring, sgn in ((0, rings[0], -1.0), (1, rings[-1], 1.0)):
        if not caps[end]:
            continue
        c = centres[0] if end == 0 else centres[-1]
        out = sgn * axis / max(np.linalg.norm(axis), 1e-9)
        for k in range(n):
            a, b = ring[k], ring[(k + 1) % n]
            if np.dot(np.cross(a - c, b - c), out) < 0:
                a, b = b, a
            uv = lambda p: (0.5 + float(np.dot(p - c, ring[0] - c)) / M.UV_METRES, 0.5 + float(np.linalg.norm(np.cross(p - c, ring[0] - c))) / M.UV_METRES)
            m.tri(c, a, b, bone, 0, uv(c), uv(a), uv(b))


def _limb(m, a, b, r0, r1, bone, n=8, caps=(True, True), up=None):
    """an octagonal segment from a to b"""
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = (b - a) / np.linalg.norm(b - a)
    u = M._perp(d, up if up is not None else ([1.0, 0, 0] if abs(d[0]) < 0.9 else [0, 0, 1.0]))
    w = np.cross(d, u)
    _loft(m, [_ring(a, u, w, r0, r0, n), _ring(b, u, w, r1, r1, n)], bone, caps)


def _skin_bands(body, ys, bones):
    """per height in ys: (centre z, half width, half depth) of the skin weighted mostly to bones, in a 1.5 cm band"""
    B = body.prims['Human.body']
    P, Jx, W = B['POSITION'].astype(float), B['J'], B['W']
    ids = [body.jidx[n] for n in bones if n in body.jidx]
    own = np.where(np.isin(Jx, ids), W, 0).sum(1) > 0.6
    out = []
    for y in ys:
        sel = own & (np.abs(P[:, 1] - y) < 0.015)
        Q = P[sel] if sel.sum() > 8 else P[own & (np.abs(P[:, 1] - y) < 0.04)]
        out.append(((Q[:, 2].max() + Q[:, 2].min()) / 2, np.abs(Q[:, 0]).max(), (Q[:, 2].max() - Q[:, 2].min()) / 2))
    return out


def _torso_ring(band, y, gx, gz, n=8, dz=0.0):
    cz, hx, hz = band
    return _ring([0.0, y, cz + dz], np.array([1.0, 0, 0]), np.array([0, 0, 1.0]), hx * gx, hz * gz, n)


def frame(body, out, mid, maps):
    """the frame's GLB at out (its plates, trim, joints and eyes); returns its Recipe"""
    st = FINISH[mid]
    rec = M.Recipe()
    cur = [None, None]
    plate, trim, joint, eye = (RMesh(rec, body, cur) for _ in range(4))
    P = body.P
    k = (P('Head')[1] - P('LeftFoot')[1]) / REF_H
    X, Y, Z = np.array([1.0, 0, 0]), np.array([0, 1.0, 0]), np.array([0, 0, 1.0])
    hips, sp1, sp2, neck, head = P('Hips'), P('Spine1'), P('Spine2'), P('Neck'), P('Head')

    # -- the trunk: a hip block, a bellows waist, an abdomen plate and the chest shell, each fitted round the skin
    y0, y1 = hips[1] - 0.085 * k, hips[1] + 0.05 * k
    b = _skin_bands(body, [y0 + 0.02 * k, y1], ('Hips',))
    bh = plate.on('Hips')
    _loft(plate, [_torso_ring(b[0], y0, 1.0, 1.05), _torso_ring(b[1], y1, 1.0, 1.05)], bh)
    # the groin plate between the hip joints
    _box(trim, [0.0, y0 - 0.025 * k, b[0][0] + 0.02 * k], X * 0.05 * k, Y * 0.03 * k, Z * 0.06 * k, bh)
    ws = _skin_bands(body, np.linspace(y1, sp1[1], 5), ('Spine', 'Hips', 'Spine1'))
    bs = joint.on('Spine', 'Spine1')
    ys = np.linspace(y1 - 0.01 * k, sp1[1] + 0.01 * k, 5)
    _loft(joint, [_torso_ring(ws[i], ys[i], g, g * 0.95) for i, g in enumerate((0.74, 0.86, 0.74, 0.86, 0.74))], bs)
    # the spine column behind the bellows
    _limb(joint, [0.0, y1, ws[0][0] - ws[0][2] * 0.55], [0.0, sp1[1] + 0.02 * k, ws[-1][0] - ws[-1][2] * 0.55],
          0.025 * k, 0.025 * k, bs, n=6)
    ya, yb = sp1[1] - 0.005 * k, sp2[1] - 0.01 * k
    ab = _skin_bands(body, [ya, yb], ('Spine1', 'Spine', 'Spine2'))
    b1 = plate.on('Spine1')
    _loft(plate, [_torso_ring(ab[0], ya, 0.95, 1.0), _torso_ring(ab[1], yb, 1.0, 1.04)], b1)
    # the chest: from below the ribs to the collar, widest under the shoulders, its top sloping in to the neck
    yc = [sp2[1] - 0.04 * k, sp2[1] + 0.06 * k, neck[1] - 0.09 * k, neck[1] - 0.035 * k]
    cb = _skin_bands(body, yc[:3], ('Spine2', 'Spine1', 'LeftShoulder', 'RightShoulder'))
    cb.append((cb[2][0], cb[2][1] * 0.78, cb[2][2] * 0.85))
    b2 = plate.on('Spine2')
    chest = [_torso_ring(cb[0], yc[0], 1.02, 1.06), _torso_ring(cb[1], yc[1], 1.08, 1.1), _torso_ring(cb[2], yc[2], 1.06, 1.08),
             _torso_ring(cb[3], yc[3], 1.0, 1.0)]
    _loft(plate, chest, b2)
    front, back = cb[1][0] + cb[1][2] * 1.1, cb[1][0] - cb[1][2] * 1.1
    # a raised breast plate, a lamp strip under it, and the back pack with the charging socket the racks plug into
    _box(trim, [0.0, (yc[1] + yc[2]) / 2, front - 0.004 * k], X * cb[1][1] * 0.55, Y * 0.06 * k, Z * 0.016 * k, b2)
    eye.on('Spine2')
    _box(eye, [0.0, yc[1] - 0.012 * k, front + 0.006 * k], X * 0.035 * k, Y * 0.004 * k, Z * 0.004 * k, b2)
    pc = np.array([0.0, (yc[0] + yc[2]) / 2 + 0.01 * k, back - 0.045 * k])
    _box(plate, pc, X * 0.12 * k, Y * 0.13 * k, Z * 0.05 * k, b2)
    _limb(trim, pc - Z * 0.05 * k, pc - Z * 0.08 * k, 0.03 * k, 0.026 * k, b2, n=8)
    _box(joint, pc - Z * 0.081 * k, X * 0.008 * k, Y * 0.014 * k, Z * 0.003 * k, b2)
    for sx in (1, -1):
        _box(joint, pc + np.array([sx * 0.07 * k, -0.07 * k, -0.051 * k]), X * 0.03 * k, Y * 0.035 * k, Z * 0.003 * k, b2)

    # -- the neck: a jointed column and a collar
    bn = joint.on('Neck', 'Head')
    _limb(joint, neck - Y * 0.03 * k, head + Y * 0.03 * k, 0.042 * k, 0.038 * k, bn, n=8)
    trim.on('Neck')
    _limb(trim, neck - Y * 0.035 * k, neck + Y * 0.0 * k, cb[3][1] * 0.55, 0.05 * k, bn, n=8)

    # -- the head: an octagonal helm round the skull, a dark visor band, two lit eye slits, sensor pods at the ears
    Bv = body.prims['Human.body']
    hv = np.where(np.isin(Bv['J'], [body.jidx['Head']]), Bv['W'], 0).sum(1) > 0.8
    HP = Bv['POSITION'][hv].astype(float)
    hy0, hy1 = max(HP[:, 1].min(), head[1] + 0.005 * k), HP[:, 1].max()
    hcz, hhx, hhz = (HP[:, 2].max() + HP[:, 2].min()) / 2 - 0.005 * k, np.abs(HP[:, 0]).max(), (HP[:, 2].max() - HP[:, 2].min()) / 2
    ear = body.prims['Human.ears']['POSITION'].astype(float)
    ey = ear[:, 1].mean() + 0.012 * k
    hb = plate.on('Head')
    hr = lambda y, gx, gz, dz=0.0: _ring([0.0, y, hcz + dz], X, Z, hhx * gx, hhz * gz, 8)
    _loft(plate, [hr(hy0, 0.72, 0.78, 0.01 * k), hr(ey - 0.03 * k, 1.0, 0.98), hr(ey + 0.05 * k, 1.02, 1.0), hr(hy1 + 0.012 * k, 0.72, 0.8)], hb)
    hf = hcz + hhz * 0.98
    trim.on('Head')
    _box(trim, [0.0, ey, hf - 0.002 * k], X * hhx * 0.78, Y * 0.022 * k, Z * 0.012 * k, hb)
    eye.on('Head')
    for sx in (1, -1):
        _box(eye, [sx * 0.032 * k, ey + 0.002 * k, hf + 0.011 * k], X * 0.022 * k, Y * 0.0055 * k, Z * 0.003 * k, hb)
    # a jaw grille, a crest along the crown, and the sensor pods
    _box(trim, [0.0, hy0 + 0.035 * k, hf - 0.012 * k], X * hhx * 0.45, Y * 0.022 * k, Z * 0.01 * k, hb)
    plate.on('Head')
    _box(plate, [0.0, hy1 + 0.006 * k, hcz], X * 0.012 * k, Y * 0.012 * k, Z * hhz * 0.7, hb)
    joint.on('Head')
    for sx in (1, -1):
        _limb(joint, [sx * hhx * 0.98, ey, hcz], [sx * (hhx + 0.025 * k), ey, hcz], 0.026 * k, 0.022 * k, hb, n=8)
        _limb(trim, [sx * (hhx + 0.025 * k), ey + 0.01 * k, hcz - 0.01 * k], [sx * (hhx + 0.02 * k), hy1 + 0.02 * k, hcz - 0.03 * k],
              0.004 * k, 0.003 * k, hb, n=5)

    # -- the arms: a pauldron over each shoulder, plated segments, ball joints, a palm and five jointed fingers
    into = lambda R, r: math.sqrt(max(R * R - r * r, 0.0)) * 0.85
    for sx, S in zip((1, -1), M.SIDES):
        sh, el, wr = P(S + 'Arm'), P(S + 'ForeArm'), P(S + 'Hand')
        ka = np.linalg.norm(el - sh) / M.ARM_REF
        d1, d2 = (el - sh) / np.linalg.norm(el - sh), (wr - el) / np.linalg.norm(wr - el)
        joint.ball(sh, 0.058 * ka, joint.on(S + 'Shoulder'), 0, n=14, m=9)
        ba = plate.on(S + 'Arm', S + 'ForeArm')
        _limb(plate, sh - d1 * 0.06 * ka, sh + d1 * 0.085 * ka, 0.078 * ka, 0.07 * ka, ba, up=Y)
        trim.on(S + 'Arm', S + 'ForeArm')
        _limb(trim, sh + d1 * 0.085 * ka, sh + d1 * 0.1 * ka, 0.07 * ka, 0.05 * ka, ba, up=Y, caps=(False, True))
        Re = 0.046 * ka
        plate.on(S + 'Arm', S + 'ForeArm')
        _limb(plate, sh + d1 * 0.09 * ka, el - d1 * into(Re, 0.04 * ka), 0.044 * ka, 0.04 * ka, ba)
        joint.ball(el, Re, joint.on(S + 'ForeArm'), 0, n=14, m=9)
        bf = plate.on(S + 'ForeArm', S + 'Hand')
        Rw = 0.033 * ka
        f0, f2 = el + d2 * into(Re, 0.036 * ka), wr - d2 * into(Rw, 0.03 * ka)
        fm = f0 + (f2 - f0) * 0.35
        _limb(plate, f0, fm, 0.036 * ka, 0.046 * ka, bf, caps=(True, False))
        _limb(plate, fm, f2 - d2 * 0.014 * ka, 0.046 * ka, 0.032 * ka, bf, caps=(False, True))
        trim.on(S + 'ForeArm', S + 'Hand')
        _limb(trim, f2 - d2 * 0.016 * ka, f2, 0.034 * ka, 0.034 * ka, bf)
        # a ram along the forearm's back, cylinder and rod (the clips' grip strength, shown)
        o = M._perp(d2, -Z) * 0.05 * ka
        joint.on(S + 'ForeArm', S + 'Hand')
        _limb(joint, f0 + o, f0 + o + (f2 - f0) * 0.55, 0.011 * ka, 0.011 * ka, bf, n=6)
        trim.on(S + 'ForeArm', S + 'Hand')
        _limb(trim, f0 + o + (f2 - f0) * 0.55, f2 + o * 0.6, 0.006 * ka, 0.006 * ka, bf, n=6)
        bw = joint.on(S + 'Hand')
        joint.ball(wr, Rw, bw, 0, n=12, m=8)
        Ph = lambda n: P(S + n)
        knuck = np.mean([Ph('Hand%s1' % f) for f in ('Index', 'Middle', 'Ring', 'Pinky')], 0)
        ax = (knuck - wr) * 0.45
        across = M._perp(ax / np.linalg.norm(ax), Ph('HandIndex1') - Ph('HandPinky1'))
        thick = np.cross(ax / np.linalg.norm(ax), across)
        half = max(0.017, np.linalg.norm(Ph('HandIndex1') - Ph('HandPinky1')) * 0.5) * ka
        plate.on(S + 'Hand')
        _box(plate, wr + (knuck - wr) * 0.55, ax, across * half, thick * 0.016 * ka, bw)
        trim.on(S + 'Hand')
        _limb(trim, wr, wr + (knuck - wr) * 0.22, Rw * 0.85, half * 0.8, bw)
        for f in ('Index', 'Middle', 'Ring', 'Pinky', 'Thumb'):
            js = [S + 'Hand%s%d' % (f, q) for q in (1, 2, 3) if S + 'Hand%s%d' % (f, q) in body.jidx]
            pts = [P(n) for n in js]
            pts.append(pts[-1] + (pts[-1] - pts[-2]) * 0.85)
            r = (0.0125 if f == 'Thumb' else 0.0105) * ka
            for q, n in enumerate(js):
                bj = joint.on(n)
                joint.ball(pts[q], r * 1.1, bj, 0, n=8, m=5)
                plate.on(n, js[q + 1] if q + 1 < len(js) else None)
                _limb(plate, pts[q], pts[q + 1], r, r * 0.85, bj, n=6)

    # -- the legs: hip balls, plated thighs with a front plate, knee balls and caps, shins with a ram behind, feet
    for sx, S in zip((1, -1), M.SIDES):
        hp, kn, an, toe = P(S + 'UpLeg'), P(S + 'Leg'), P(S + 'Foot'), P(S + 'ToeBase')
        kl = np.linalg.norm(kn - hp) / 0.44
        d1, d2 = (kn - hp) / np.linalg.norm(kn - hp), (an - kn) / np.linalg.norm(an - kn)
        joint.ball(hp, 0.072 * kl, joint.on('Hips'), 0, n=14, m=9)
        bt = plate.on(S + 'UpLeg', S + 'Leg')
        Rk = 0.058 * kl
        _limb(plate, hp + d1 * 0.04 * kl, kn - d1 * into(Rk, 0.056 * kl), 0.082 * kl, 0.06 * kl, bt, up=X)
        trim.on(S + 'UpLeg', S + 'Leg')
        fz = M._perp(d1, Z)
        tm = hp + (kn - hp) * 0.45
        _box(trim, tm + fz * 0.07 * kl, d1 * 0.11 * kl, M._perp(d1, X) * 0.045 * kl, fz * 0.014 * kl, bt)
        bl = joint.on(S + 'Leg')
        joint.ball(kn, Rk, bl, 0, n=14, m=9)
        trim.on(S + 'Leg')
        _box(trim, kn + M._perp(d2, Z) * 0.055 * kl, d2 * 0.04 * kl, M._perp(d2, X) * 0.04 * kl, M._perp(d2, Z) * 0.014 * kl, bl)
        Ra = 0.042 * kl
        plate.on(S + 'Leg', S + 'Foot')
        _limb(plate, kn + d2 * into(Rk, 0.054 * kl), an - d2 * into(Ra, 0.04 * kl), 0.054 * kl, 0.04 * kl, bl, up=X)
        bz = M._perp(d2, -Z) * 0.055 * kl
        joint.on(S + 'Leg', S + 'Foot')
        _limb(joint, kn + d2 * 0.06 * kl + bz, kn + (an - kn) * 0.55 + bz, 0.013 * kl, 0.013 * kl, bl, n=6)
        trim.on(S + 'Leg', S + 'Foot')
        _limb(trim, kn + (an - kn) * 0.55 + bz, an - d2 * 0.05 * kl + bz * 0.6, 0.007 * kl, 0.007 * kl, bl, n=6)
        bf = joint.on(S + 'Foot')
        joint.ball(an, Ra, bf, 0, n=12, m=8)
        # the foot: a sole block from the heel to the toe joint, standing on the ground (y 0), and a toe cap
        fw = 0.052 * kl
        heel, ball_z = an[2] - 0.075 * kl, toe[2]
        top = an[1] - 0.005 * kl
        plate.on(S + 'Foot')
        _box(plate, [an[0], top / 2, (heel + ball_z) / 2], X * fw, Y * top / 2, Z * (ball_z - heel) / 2, bf)
        trim.on(S + 'Foot')
        _box(trim, [an[0], 0.008 * kl, (heel + ball_z) / 2 + 0.005 * kl], X * fw * 1.06, Y * 0.008 * kl, Z * ((ball_z - heel) / 2 + 0.008 * kl), bf)
        btt = plate.on(S + 'ToeBase')
        tl = 0.075 * kl
        _box(plate, [toe[0], 0.026 * kl, toe[2] + tl / 2], X * fw * 0.95, Y * 0.026 * kl, Z * tl / 2, btt)

    prims = []
    for m, key in ((plate, 'plate'), (trim, 'trim'), (joint, 'joint')):
        mp = maps[key]
        prims.append(m.prim({'name': 'Mod.robot_hub_%s%s' % (key, '_ruin' if st['ruin'] else ''), 'normal_scale': 1.0},
                            mp['image'], mr=mp['mr'], normal=mp['normal']))
    prims.append(eye.prim({'name': 'Mod.robot_hub_eye%s' % ('_ruin' if st['ruin'] else ''), 'metallic': 0.0, 'rough': 0.3,
                           'emissive': st['emissive']}, M.flat(st['eye'])))
    M.write_piece(body, out, mid, prims)
    return rec


def _box(m, c, ax, ay, az, bone):
    M._box(m, np.asarray(c, float), np.asarray(ax, float), np.asarray(ay, float), np.asarray(az, float), bone, 0)


# ---------------------------------------------------------------- the pieces and their kit entries

def base_materials(path):
    """every material of the base GLB but the skin: what the frame leaves out (hide_parts)"""
    import glbio
    j, _ = glbio.read_glb(open(path, 'rb').read())
    return sorted(m['name'] for m in j.get('materials', []) if m.get('name') and m['name'] != 'Human.body')


def joint_deltas(kit, skel):
    """d_joint(name) -> targets x 3: a joint's rest move per morph target (kit.morph.morph_joints, and 'follow' joints
    their parent's), as KCHAR.morphJoints sums them"""
    names = [j['name'] for j in skel['joints']]
    T = len(kit['morph']['targets'])
    D = np.zeros((T, len(names), 3))
    for t, rows in kit['morph']['morph_joints'].items():
        for r in rows:
            D[int(t), int(r[0])] = r[1:4]
    for i in kit['morph'].get('follow', []):
        p = skel['joints'][i]['parent']
        if p >= 0:
            D[:, i] = D[:, p]
    ix = {n: i for i, n in enumerate(names)}
    return lambda n: D[:, ix[n]]


def entry(mid, body_name, hide_b64, n_hide, parts):
    st = FINISH[mid]
    return {'id': mid, 'name': st['name'], 'slot': 'mods', 'glb': 'pieces/%s/%s.glb' % (body_name, mid),
            'grants': {'robot': 'hub01'}, 'group': 'frame', 'kind': 'machine', 'replaces_body': True,
            'hide': hide_b64, 'hides': n_hide, 'hide_parts': parts, 'made_by': 'robot',
            'finish': 'ruin' if st['ruin'] else 'intact'}


def build(bodies=('male', 'female', 'giant')):
    import make_mpfb as mm
    maps = {False: None, True: None}
    for ruin in maps:
        maps[ruin], missing = robot_maps(ruin)
        if missing:
            print('robot.py: no library images for %s here (git lfs pull them): stand-in grain used' % ', '.join(missing))
    for bd in bodies:
        bname = bd if bd.startswith('mpfb_') else 'mpfb_' + bd
        pieces = os.path.join(HERE, 'pieces', bname)
        kit_path = os.path.join(HERE, 'data', bname, 'kit.json')
        with open(kit_path, encoding='utf-8') as f:
            kit = json.load(f)
        with open(os.path.join(HERE, 'data', bname, 'skeleton.json'), encoding='utf-8') as f:
            skel = json.load(f)
        base = os.path.join(pieces, 'base.glb')
        body = M.Body(base)
        n_bt = len(body.prims['Human.body']['T'])
        assert n_bt == kit['base_tris'], '%s: base_tris %d != kit %d' % (bname, n_bt, kit['base_tris'])
        hide_b64 = mm.bits(n_bt, np.arange(n_bt))
        parts = base_materials(base)
        d_joint = joint_deltas(kit, skel)
        T = len(kit['morph']['targets'])
        d_base = np.zeros((T, 1, 3))
        items = [it for it in kit['items'] if it['id'] not in FINISH]
        at = next((i for i, it in enumerate(items) if it['slot'] == 'mods' and it['id'] == 'mod_gills'), None)
        new = []
        for mid in FINISH:
            glb = os.path.join(pieces, mid + '.glb')
            rec = frame(body, glb, mid, maps[FINISH[mid]['ruin']])
            D = rec.deltas(d_base, d_joint, np.zeros(T))
            npz = {'d_' + mid: D}
            ents = mm.mesh_entries(glb, lambda n, _m=mid: _m)
            with open(os.path.join(pieces, mid + '.morph.bin'), 'wb') as f:
                f.write(mm.pack_morphs(ents, npz))
            with open(os.path.join(pieces, mid + '.gshapes.bin'), 'wb') as f:
                f.write(mm.godot_shapes(glb, lambda n, _m=mid: _m, npz))
            new.append(entry(mid, bname, hide_b64, n_bt, parts))
            print('%-12s %-20s %7.1f KB, %d vertices' % (bname, mid, os.path.getsize(glb) / 1024.0, len(rec.b)))
        at = len(items) if at is None else at + 1
        kit['items'] = items[:at] + new + items[at:]
        with open(kit_path, 'w', encoding='utf-8', newline='\n') as f:
            json.dump(kit, f, indent=1, ensure_ascii=False)
            f.write('\n')


if __name__ == '__main__':
    build(tuple(sys.argv[1:]) or ('male', 'female', 'giant'))
