#!/usr/bin/env python3
"""
godot/tools/build_rift_war_fauna_tack.py
The Rift war's tack on the rigged fauna (`settlements/marches/RIFT-WAR-PROPS-SCOPE.md` sections 3.5 and 2.3).

Patches two rigged packs in place, idempotently (its own nodes and materials are dropped and rebuilt on every run;
every other species, skeleton, clip and `Slot_Tack_*` is kept byte for byte):

  godot/data/vehicles/fauna_rigged.glb, species `horse`:
    `Slot_Tack_XanaduRiding`      the Sultanate's riding set: a crimson-lacquered horned saddle with gilt arches over a
                                  felt pad and a wheel-brocade saddle cloth, girth, breastplate and crupper, steel
                                  stirrups, and a bridle (crownpiece, browband, noseband, cheekpieces, snaffle) with reins.
    `Slot_Tack_XanaduCataphract`  the round cataphract's horse (tier `xnn_shishpar_round_cataphract`, whose rider's
                                  pieces are `xnn_m_mace_*`): dark-steel lamellar barding in shingled rows round the
                                  trunk, peytral and rump (a gap left for the tail), a lamellar crinet on the neck, a
                                  gilt-rimmed steel chanfron with the eight-spoked wheel on the brow, a lapis haft-rangi
                                  caparison over the back, the same saddle, stirrups and bridle.
  godot/data/vehicles/rift_labyrinth_fauna_rigged.glb, species `rift-pack-hexapod`:
    `Slot_Tack_LizWarSledgeDraught`  the Lizardmen war-sledge team's draught harness: bronze and rawhide only (no iron,
                                  no plant cloth). A rawhide breast collar with five cast-bronze bosses (one cast wrong:
                                  the Lie), a backband with three bronze terrets, plaited rawhide traces along both
                                  flanks to a hexapod-rib spreader bar with bronze end caps behind the tail, and a
                                  rawhide nose halter with a bronze ring. Adds `HitchSocket_SledgeTrace` at the
                                  spreader's ring, where `lzw_war_sledge`'s drawbar couples.

Every piece is built on the animal's own surface: rays against the bind-pose body give each vertex its place, its
normal and the hit triangle's blend of joints and weights, so the tack moves with the skin in every clip. Run with
`--audit` to sample the walk (and trot) clips and report vertices of tack inside the body and body poking through the
barding.

    python3 godot/tools/build_rift_war_fauna_tack.py [--audit]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path
from typing import Callable, Dict, List, Optional, Sequence, Tuple

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _rift_war_glb import (REPO_ROOT, TAU, LibMat, Part, Rig, box, emit_materials, emit_part, frame_from,  # noqa: E402
                           lathe, lerp_weights, patch_pack, read_glb, rot_x, rot_y, rot_z, sweep_tube, top4, torus)

FAUNA_CORE = REPO_ROOT / "godot" / "data" / "vehicles" / "fauna_rigged.glb"
FAUNA_RIFT = REPO_ROOT / "godot" / "data" / "vehicles" / "rift_labyrinth_fauna_rigged.glb"
GEN = "godot/tools/build_rift_war_fauna_tack.py"

HORSE_SLOTS = {"Slot_Tack_XanaduRiding", "Slot_Tack_XanaduCataphract"}
HEX_SLOTS = {"Slot_Tack_LizWarSledgeDraught", "HitchSocket_SledgeTrace"}
XAN_MAT_PREFIX = "RiftWarXan_"
LIZ_MAT_PREFIX = "RiftWarLiz_"


def xan_mats() -> List[LibMat]:
    p = XAN_MAT_PREFIX
    return [
        LibMat(p + "LamellarSteel", "armor.lamellar.iron", tint=(0.36, 0.37, 0.40), rough_bias=-0.04),
        LibMat(p + "Gilt", "metal.gold.sheet.beaten", scale=(0.35, 0.35)),
        LibMat(p + "Caparison", "patterns/xanadu/haft-rangi", scale=(0.60, 0.60), double_sided=True),
        LibMat(p + "WheelBrocade", "patterns/xanadu/khalat-wheel-brocade", scale=(0.36, 0.36), double_sided=True),
        LibMat(p + "Leather", "leather.polished", tint=(0.30, 0.16, 0.09)),
        LibMat(p + "Lacquer", "wood.lacquer.crimson", scale=(0.6, 0.6)),
        LibMat(p + "Felt", "cloth.felt", tint=(0.42, 0.33, 0.24)),
        LibMat(p + "Steel", "metal.steel.hammered", tint=(0.55, 0.56, 0.60), scale=(0.3, 0.3)),
    ]


def liz_mats() -> List[LibMat]:
    p = LIZ_MAT_PREFIX
    return [
        LibMat(p + "Bronze", "metal.bronze.cast", tint=(0.62, 0.42, 0.20), scale=(0.4, 0.4)),
        LibMat(p + "Rawhide", "leather.buckskin", tint=(0.74, 0.62, 0.44), rough_bias=-0.10),
        LibMat(p + "Plait", "hide.gut", scale=(0.12, 0.12)),
        LibMat(p + "Bone", "bone.ivory", scale=(0.5, 0.5)),
    ]


# materials an earlier run of this builder wrote and this one no longer does: dropped from the pack on a rebuild
LIZ_MAT_RETIRED = {LIZ_MAT_PREFIX + "BlackLacquer"}


# ==============================================================================
# SURFACE BANDS: tack laid on the body by rays
# ==============================================================================

class Hits:
    """Ray hits in order along an edge: point, normal, joints, weights, and which rays hit."""

    def __init__(self, rig: Rig, origins: np.ndarray, dirs: np.ndarray) -> None:
        self.ok, self.p, self.n, self.J, self.W, _ = rig.cast(origins, dirs)


def runs(mask: np.ndarray, min_len: int = 2) -> List[Tuple[int, int]]:
    out, i, n = [], 0, len(mask)
    while i < n:
        if mask[i]:
            k = i
            while k < n and mask[k]:
                k += 1
            if k - i >= min_len:
                out.append((i, k))
            i = k
        else:
            i += 1
    return out


def add_band(part: Part, mat: str, A: Hits, B: Hits, off_a, off_b, thick: float, keep: Optional[np.ndarray] = None,
             closed: bool = False, v_span: Optional[float] = None, lip_out: float = 0.0) -> int:
    """A thick band between two edges of hits (same sample count). Front at the offsets (metres along each hit's
    normal), back face `thick` inward, edge faces all round. `v_span` fixes the UV height of the band in metres (a
    lamellar band takes two texture rows whatever its true height). Returns the number of samples used."""
    n = len(A.p)
    ok = A.ok & B.ok
    if keep is not None:
        ok &= keep
    oa = np.broadcast_to(np.asarray(off_a, np.float64), (n,))
    ob = np.broadcast_to(np.asarray(off_b, np.float64), (n,))
    used = 0
    spans = [(0, n)] if (closed and ok.all()) else runs(ok)
    for (s0, s1) in spans:
        idx = np.arange(s0, s1)
        if closed and ok.all():
            idx = np.concatenate([idx, idx[:1]])
        m = len(idx)
        fa = A.p[idx] + A.n[idx] * oa[idx, None]
        fb = B.p[idx] + B.n[idx] * ob[idx, None]
        if lip_out:
            fb = fb + B.n[idx] * lip_out
        # geometric normal of the front face, oriented to the body normal
        along = np.gradient(0.5 * (fa + fb), axis=0)
        across = fb - fa
        gn = np.cross(along, across)
        gn /= np.maximum(np.linalg.norm(gn, axis=1, keepdims=True), 1e-12)
        ref = A.n[idx] + B.n[idx]
        gn *= np.where(np.einsum("ij,ij->i", gn, ref) < 0, -1.0, 1.0)[:, None]
        ba = fa - gn * thick
        bb = fb - gn * thick
        u = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(0.5 * (fa + fb), axis=0), axis=1))])
        hgt = float(np.mean(np.linalg.norm(across, axis=1)))
        vs = hgt if v_span is None else v_span
        Ja, Wa, Jb, Wb = A.J[idx], A.W[idx], B.J[idx], B.W[idx]
        tri = []
        for k in range(m - 1):
            a, b, c, d = k, k + 1, m + k + 1, m + k
            tri += [a, b, c, a, c, d]
        tri = np.asarray(tri)
        lm = part.mats[mat]
        # front
        P = np.vstack([fa, fb])
        UV = lm.uv(np.concatenate([u, u]), np.concatenate([np.zeros(m), np.full(m, vs)]))
        part.add(mat, P, np.vstack([gn, gn]), UV, tri, np.vstack([Ja, Jb]), np.vstack([Wa, Wb]))
        # back
        part.add(mat, np.vstack([ba, bb]), -np.vstack([gn, gn]), UV, tri, np.vstack([Ja, Jb]),
                 np.vstack([Wa, Wb]))
        # edges: A (top), B (lip)
        for (f, bk, J_, W_, sgn) in ((fa, ba, Ja, Wa, -1.0), (fb, bb, Jb, Wb, 1.0)):
            en = across / np.maximum(np.linalg.norm(across, axis=1, keepdims=True), 1e-12) * sgn
            part.add(mat, np.vstack([f, bk]), np.vstack([en, en]),
                     lm.uv(np.concatenate([u, u]), np.concatenate([np.zeros(m), np.full(m, thick)])), tri,
                     np.vstack([J_, J_]), np.vstack([W_, W_]))
        if not (closed and ok.all()):
            for e, sgn in ((0, -1.0), (m - 1, 1.0)):
                cn = along[e] / max(np.linalg.norm(along[e]), 1e-12) * sgn
                q = np.array([fa[e], fb[e], bb[e], ba[e]])
                Jq = np.array([Ja[e], Jb[e], Jb[e], Ja[e]])
                Wq = np.array([Wa[e], Wb[e], Wb[e], Wa[e]])
                part.add(mat, q, np.tile(cn, (4, 1)), lm.uv([0, hgt, hgt, 0], [0, 0, thick, thick]),
                         [0, 1, 2, 0, 2, 3], Jq, Wq)
        used += m
    return used


def clear_offsets(rig: Rig, A: Hits, B: Hits, off_a, off_b, thick: float, step: float = 0.006,
                  iters: int = 30, closed: bool = False) -> Tuple[np.ndarray, np.ndarray]:
    """Inflate a band's columns until, in the bind pose, none of its quads (front and back) cuts the body or lies
    inside it: each pass lifts every column touching a cut by `step` along its normal, and smooths the lift so the
    band stays fair. Returns the per-column offsets for add_band."""
    n = len(A.p)
    oa = np.array(np.broadcast_to(np.asarray(off_a, np.float64), (n,)))
    ob = np.array(np.broadcast_to(np.asarray(off_b, np.float64), (n,)))
    ok = A.ok & B.ok
    T = rig.P[rig.I]
    BE = np.unique(np.sort(np.vstack([rig.I[:, [0, 1]], rig.I[:, [1, 2]], rig.I[:, [2, 0]]]), axis=1), axis=0)
    BE0, BE1 = rig.P[BE[:, 0]], rig.P[BE[:, 1]]
    near = np.zeros(len(BE), bool)
    if ok.any():
        lo = np.minimum(A.p[ok].min(0), B.p[ok].min(0)) - 0.25
        hi = np.maximum(A.p[ok].max(0), B.p[ok].max(0)) + 0.25
        mid = 0.5 * (BE0 + BE1)
        near = ((mid >= lo) & (mid <= hi)).all(axis=1)
    BE0, BE1 = BE0[near], BE1[near]
    nxt = [(k + 1) % n if closed else k + 1 for k in range(n)]
    for _ in range(iters):
        fa = A.p + A.n * oa[:, None]
        fb = B.p + B.n * ob[:, None]
        ba = fa - A.n * thick
        bb = fb - B.n * thick
        bad = np.zeros(n, bool)
        bad[ok] |= _inside(np.vstack([fa[ok], fb[ok], ba[ok], bb[ok]]), T).reshape(4, -1).any(axis=0)
        segs, cols, tris, tcols = [], [], [], []
        for k in range(n):
            k1 = nxt[k]
            if k1 >= n or not (ok[k] and ok[k1]):
                continue
            for X, Y in ((fa, fb), (ba, bb)):
                segs += [(X[k], X[k1]), (Y[k], Y[k1]), (X[k], Y[k])]
                cols += [(k, k1)] * 3
                tris += [(X[k], X[k1], Y[k1]), (X[k], Y[k1], Y[k])]
                tcols += [(k, k1)] * 2
        if not segs:
            break
        S = np.array(segs)
        hit = _seg_tri_hits(S[:, 0], S[:, 1], T)
        TT = np.array(tris)
        cut_t = np.zeros(len(TT), bool)
        if len(BE0):
            for t0 in range(0, len(TT), 64):
                tt = TT[t0:t0 + 64]
                cut_t[t0:t0 + 64] = [bool(_seg_tri_hits(BE0, BE1, tt[i:i + 1]).any()) for i in range(len(tt))]
        for i in np.nonzero(hit)[0]:
            bad[list(cols[i])] = True
        for i in np.nonzero(cut_t)[0]:
            bad[list(tcols[i])] = True
        if not bad.any():
            break
        lift = bad.astype(np.float64) * step
        lift = np.maximum(lift, 0.5 * (np.roll(lift, 1) + np.roll(lift, -1)))
        oa += lift
        ob += lift
    return oa, ob


def clear_tube(rig: Rig, pts: np.ndarray, side: float, radius: float, n_movable: int, step: float = 0.006,
               iters: int = 30, first: int = 0) -> np.ndarray:
    """Push a strap's points outward along x (towards `side`; or along `side` when it is a vector) until, in the bind pose, neither its centreline nor its
    inner, upper and lower edges cross the body. Only the first `n_movable` points move (the free end is left where it hangs)."""
    pts = np.array(pts, np.float64)
    T = rig.P[rig.I]
    out = np.array([side, 0.0, 0.0]) if np.isscalar(side) else np.asarray(side, np.float64) / np.linalg.norm(side)
    for _ in range(iters):
        bad = np.zeros(len(pts), bool)
        for shift in (np.zeros(3), out * radius, np.array([0.0, radius, 0.0]), np.array([0.0, -radius, 0.0])):
            q = pts - shift
            hit = _seg_tri_hits(q[:-1], q[1:], T)
            bad[:-1] |= hit
            bad[1:] |= hit
        bad[n_movable:] = False
        bad[:first] = False
        if not bad.any():
            break
        pts[bad] += out * step
    return pts


def add_tube_skinned(part: Part, mat: str, pts, radii, J, W, n_seg: int = 8, caps: bool = True, ellipse=None,
                     up_hint=(0.0, 1.0, 0.0)) -> None:
    P, N, UVm, TRI, RI = sweep_tube(pts, radii, n_seg=n_seg, caps=caps, up_hint=up_hint)
    lm = part.mats[mat]
    part.add(mat, P, N, lm.uv(UVm[:, 0], UVm[:, 1]), TRI, np.asarray(J)[RI], np.asarray(W)[RI])


def add_rigid(part: Part, mat: str, geo, J1: np.ndarray, W1: np.ndarray) -> None:
    P, N, UVm, TRI = geo
    lm = part.mats[mat]
    part.add(mat, P, N, lm.uv(UVm[:, 0], UVm[:, 1]), TRI, np.tile(J1, (len(P), 1)), np.tile(W1, (len(P), 1)))


def smooth(e0: float, e1: float, x):
    t = np.clip((np.asarray(x, np.float64) - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def ring_rays(c: np.ndarray, axis: np.ndarray, zero_dir: np.ndarray, thetas: np.ndarray, far: float = 1.2,
              inside: bool = False):
    """Rays at angles about `axis` measured from `zero_dir`: from the axis outward (`inside`, the first surface the
    ray leaves), or aimed at the axis from `far` outside (the outermost surface: the default, as the horse's neck is a
    shell overlapping the trunk's, so a ray from inside can stop on a hidden surface)."""
    a = axis / np.linalg.norm(axis)
    z0 = zero_dir - a * np.dot(zero_dir, a)
    z0 /= np.linalg.norm(z0)
    x0 = np.cross(a, z0)
    d = np.cos(thetas)[:, None] * z0[None] + np.sin(thetas)[:, None] * x0[None]
    if inside:
        return np.repeat(c[None], len(d), axis=0), d
    return c[None] + d * far, -d


def polyline_at(pts: np.ndarray, s: np.ndarray):
    """Points and tangents at arc fractions s (0..1) of a polyline."""
    seg = np.linalg.norm(np.diff(pts, axis=0), axis=1)
    cum = np.concatenate([[0.0], np.cumsum(seg)])
    L = cum[-1]
    out_p, out_t = [], []
    for f in np.atleast_1d(s):
        d = float(np.clip(f, 0, 1)) * L
        k = min(int(np.searchsorted(cum, d, side="right") - 1), len(seg) - 1)
        u = (d - cum[k]) / max(seg[k], 1e-12)
        out_p.append(pts[k] * (1 - u) + pts[k + 1] * u)
        out_t.append((pts[k + 1] - pts[k]) / max(seg[k], 1e-12))
    return np.asarray(out_p), np.asarray(out_t)


# ==============================================================================
# XANADU HORSE
# ==============================================================================

NECK_AXIS = np.array([[0.0, 1.16, 0.40], [0.0, 1.48, 0.70], [0.0, 1.80, 0.95]])
HEAD_AXIS = np.array([[0.0, 1.80, 0.97], [0.0, 1.54, 1.33]])
SADDLE_Z = (-0.30, 0.20)


def saddle(rig: Rig, part: Part, on_barding: bool) -> Dict[str, np.ndarray]:
    """The Sultanate's horned saddle: a seat conforming to the back over a pad, a gilt-bound crimson pommel arch and a
    higher swept cantle, side bars; returns anchor points (pommel top, side-bar ends)."""
    lift = 0.045 if on_barding else 0.0
    z0, z1 = SADDLE_Z
    # pad / seat: rays straight down onto the back, a grid over x and z
    xs = np.linspace(-0.26, 0.26, 15)
    zs = np.linspace(z0, z1, 13)
    O = np.array([[x, 2.4, z] for z in zs for x in xs])
    D = np.tile([0.0, -1.0, 0.0], (len(O), 1))
    hit, p, nrm, J, W, _ = rig.cast(O, D)
    assert hit.all(), "saddle pad rays missed the back"
    p = p.reshape(len(zs), len(xs), 3)
    nrm = nrm.reshape(len(zs), len(xs), 3)
    J = J.reshape(len(zs), len(xs), 4)
    W = W.reshape(len(zs), len(xs), 4)
    nx, nz = len(xs), len(zs)

    def sheet(mat: str, off: float, thick: float, inset: int = 0, rise=None) -> None:
        sl = (slice(inset, nz - inset), slice(inset, nx - inset))
        pp, nn, jj, ww = p[sl], nrm[sl], J[sl], W[sl]
        a, b = pp.shape[0], pp.shape[1]
        r = np.zeros((a, b)) if rise is None else rise(pp)
        front = pp + nn * (off + lift + r)[..., None]
        back = front - nn * thick
        tri = []
        for i in range(a - 1):
            for k in range(b - 1):
                q = i * b + k
                tri += [q, q + 1, q + b + 1, q, q + b + 1, q + b]
        tri = np.asarray(tri)
        lm = part.mats[mat]
        uv = lm.uv(pp[..., 0].reshape(-1) + 0.3, pp[..., 2].reshape(-1))
        part.add(mat, front.reshape(-1, 3), nn.reshape(-1, 3), uv, tri, jj.reshape(-1, 4), ww.reshape(-1, 4))
        part.add(mat, back.reshape(-1, 3), -nn.reshape(-1, 3), uv, tri, jj.reshape(-1, 4), ww.reshape(-1, 4))
        # rim
        ring = [(0, k) for k in range(b)] + [(i, b - 1) for i in range(1, a)] + \
               [(a - 1, k) for k in range(b - 2, -1, -1)] + [(i, 0) for i in range(a - 2, 0, -1)]
        ring.append(ring[0])
        F = np.array([front[i, k] for i, k in ring])
        Bk = np.array([back[i, k] for i, k in ring])
        Jr = np.array([jj[i, k] for i, k in ring])
        Wr = np.array([ww[i, k] for i, k in ring])
        c = front.reshape(-1, 3).mean(axis=0)
        en = F - c
        en -= nn.reshape(-1, 3).mean(axis=0)[None] * np.einsum("ij,j->i", en, nn.reshape(-1, 3).mean(axis=0))[:, None]
        m = len(ring)
        t2 = []
        for k in range(m - 1):
            t2 += [k, k + 1, m + k + 1, k, m + k + 1, m + k]
        part.add(mat, np.vstack([F, Bk]), np.vstack([en, en]),
                 lm.uv(np.concatenate([np.arange(m) * 0.03] * 2), np.concatenate([np.zeros(m), np.full(m, thick)])),
                 t2, np.vstack([Jr, Jr]), np.vstack([Wr, Wr]))

    if not on_barding:
        sheet("RiftWarXan_WheelBrocade", 0.012, 0.006)           # the saddle cloth, widest
    sheet("RiftWarXan_Felt", 0.026, 0.014, inset=1)              # felt pad
    # the seat: dished between pommel and cantle
    sheet("RiftWarXan_Leather", 0.052, 0.020, inset=3,
          rise=lambda pp: 0.035 * smooth(z0 + 0.10, z0 + 0.02, pp[..., 2]) + 0.02 * smooth(z1 - 0.12, z1 - 0.02, pp[..., 2]))

    def arch(zc: float, h: float, lean: float, r: float) -> np.ndarray:
        """A solid saddle-tree board over the back at z = zc: from the pad up to a rounded edge rising h above the
        back's top, leaning by `lean` metres along z; crimson lacquer with a gilt binding on the edge."""
        th = np.linspace(-0.95, 0.95, 17)
        O2, D2 = ring_rays(np.array([0.0, 1.20, zc]), np.array([0.0, 0.0, 1.0]), np.array([0.0, 1.0, 0.0]), th)
        hh, pp, nn, jj, ww, _ = rig.cast(O2, D2)
        assert hh.all()
        prof = smooth(0.0, 1.0, 1.0 - np.abs(th) / 0.95)
        base = pp + nn * (0.040 + lift)
        pts = pp + nn * (0.058 + lift)
        pts[:, 1] += prof * h
        pts[:, 2] += prof * lean
        Jr, Wr = jj, ww
        # the board: front and back faces (half thickness r along z), the base hidden in the pad
        n = len(pts)
        lm = part.mats["RiftWarXan_Lacquer"]
        for sgn in (1.0, -1.0):
            P = np.vstack([base + [0, 0, sgn * r], pts + [0, 0, sgn * r]])
            N = np.tile([0.0, 0.0, sgn], (2 * n, 1))
            tri = []
            for k in range(n - 1):
                tri += [k, k + 1, n + k + 1, k, n + k + 1, n + k]
            uv = lm.uv(np.concatenate([th * 0.3] * 2), np.concatenate([np.zeros(n), np.linalg.norm(pts - base, axis=1)]))
            part.add("RiftWarXan_Lacquer", P, N, uv, tri, np.vstack([Jr, Jr]), np.vstack([Wr, Wr]))
        add_tube_skinned(part, "RiftWarXan_Lacquer", pts, np.full(n, r), Jr, Wr, n_seg=10)
        add_tube_skinned(part, "RiftWarXan_Gilt", pts + nn * 0.004 + np.array([0, 0.012, 0]) * prof[:, None],
                         np.full(n, r * 0.55), Jr, Wr, n_seg=8)
        # the horn finial at the top
        k = n // 2
        top = pts[k]
        add_rigid(part, "RiftWarXan_Gilt", lathe([(0.0, 0.0), (r * 1.2, 0.01), (r * 0.8, 0.05), (r * 1.1, 0.07),
                                                  (0.0, 0.10)], 12, center=top), Jr[k], Wr[k])
        return top

    pommel = arch(z1 - 0.03, 0.07, 0.03, 0.026)
    cantle = arch(z0 + 0.03, 0.10, -0.05, 0.028)
    # side bars and the stirrup bar
    bars = {}
    for s in (1.0, -1.0):
        O3 = np.array([[s * 0.9, 1.43, z] for z in np.linspace(z0 + 0.04, z1 - 0.04, 9)])
        D3 = np.tile([-s, 0.0, 0.0], (len(O3), 1))
        hh, pp, nn, jj, ww, _ = rig.cast(O3, D3)
        assert hh.all()
        pts = pp + nn * (0.035 + lift)
        add_tube_skinned(part, "RiftWarXan_Lacquer", pts, np.column_stack([np.full(9, 0.020), np.full(9, 0.034)]),
                         jj, ww, n_seg=8)
        bars[s] = (pts[4], jj[4], ww[4], nn[4])
    return {"pommel": pommel, "cantle": cantle, "bar_L": bars[1.0], "bar_R": bars[-1.0]}


def stirrups(rig: Rig, part: Part, anchors, flank_off: float) -> None:
    for side in ("bar_L", "bar_R"):
        p0, J0, W0, n0 = anchors[side]
        s = 1.0 if p0[0] > 0 else -1.0
        ys = np.linspace(p0[1] - 0.02, 1.00, 9)
        O = np.array([[s * 0.9, y, p0[2]] for y in ys])
        hh, pp, nn, jj, ww, _ = rig.cast(O, np.tile([-s, 0, 0], (len(O), 1)))
        pts = []
        Js, Ws = [], []
        for k, y in enumerate(ys):
            if hh[k]:
                q = pp[k] + nn[k] * flank_off
                pts.append(q)
                Js.append(jj[k])
                Ws.append(ww[k])
            else:
                q = pts[-1] + np.array([0.0, -(ys[k - 1] - y), 0.0])
                pts.append(q)
                Js.append(Js[-1])
                Ws.append(Ws[-1])
        pts = np.array(pts)
        add_tube_skinned(part, "RiftWarXan_Leather", pts, np.column_stack([np.full(9, 0.016), np.full(9, 0.004)]),
                         np.array(Js), np.array(Ws), n_seg=6, up_hint=(s, 0, 0))
        bottom = pts[-1] + np.array([0.0, -0.035, 0.0])
        Jb, Wb = Js[-1], Ws[-1]
        # a plain arched steel stirrup in the horse's y-z plane: the hoop through the leather's end, a flat tread
        th = np.linspace(-1.3, 1.3, 11)
        hoop = np.array([bottom + np.array([0.0, -0.11 + 0.11 * (math.cos(a) - math.cos(1.3)) / (1 - math.cos(1.3)),
                                            0.07 * math.sin(a) / math.sin(1.3)]) for a in th])
        add_tube_skinned(part, "RiftWarXan_Steel", hoop, np.full(11, 0.008), np.tile(Jb, (11, 1)),
                         np.tile(Wb, (11, 1)), n_seg=6)
        tread_c = np.array([bottom[0], bottom[1] - 0.115, bottom[2]])
        add_rigid(part, "RiftWarXan_Steel", box(tread_c, (0.045, 0.006, 0.075)), Jb, Wb)


def bridle(rig: Rig, part: Part, pommel: np.ndarray, on_barding: bool) -> None:
    """Crownpiece, browband, noseband, cheekpieces, snaffle rings and the reins to the pommel."""
    a0, a1 = HEAD_AXIS
    ax = a1 - a0
    face_up = np.array([0.0, 0.81, 0.58])     # the forehead's side of the head axis

    def ring_band(s: float, th_lo: float, th_hi: float, width: float, off: float, mat: str, n: int = 25,
                  axis_tilt=None) -> Hits:
        c0 = a0 + ax * (s - width / np.linalg.norm(ax) / 2)
        c1 = a0 + ax * (s + width / np.linalg.norm(ax) / 2)
        th = np.linspace(th_lo, th_hi, n)
        OA, DA = ring_rays(c0, ax, face_up, th, far=0.30)
        OB, DB = ring_rays(c1, ax, face_up, th, far=0.30)
        A, B = Hits(rig, OA, DA), Hits(rig, OB, DB)
        closed = (th_hi - th_lo) > 6.2
        oa, ob = clear_offsets(rig, A, B, off, off, 0.005, step=0.003, closed=closed)
        add_band(part, mat, A, B, oa, ob, 0.005, closed=closed)
        return A

    leather = "RiftWarXan_Leather"
    ring_band(0.03, -1.95, 1.95, 0.028, 0.008, leather, n=29)                              # crownpiece
    ring_band(0.10, -1.35, 1.35, 0.022, 0.010, "RiftWarXan_Gilt", n=21)                    # gilt browband
    nose = ring_band(0.70, -TAU / 2, TAU / 2 - 0.001, 0.034, 0.010, leather, n=33)          # noseband
    # cheekpieces: down each side from the crownpiece to the bit
    for s in (1.0, -1.0):
        ss = np.linspace(0.02, 0.86, 13)
        th = np.full(len(ss), s * 1.62)
        cs = a0[None] + ax[None] * ss[:, None]
        O, D = [], []
        for c, t in zip(cs, th):
            o, d = ring_rays(c, ax, face_up, np.array([t]), far=0.30)
            O.append(o[0])
            D.append(d[0])
        O, D = np.array(O), np.array(D)
        # two parallel edges for a flat strap
        side = np.cross(ax / np.linalg.norm(ax), -D[0])
        A = Hits(rig, O + ax * 0.0 + side * 0.012, D)
        B = Hits(rig, O - side * 0.012, D)
        add_band(part, leather, A, B, 0.012, 0.012, 0.005)
        # snaffle ring at the mouth corner
        o, d = ring_rays(a0 + ax * 0.90, ax, face_up, np.array([s * 1.75]), far=0.30)
        hh, pp, nn, jj, ww, _ = rig.cast(o, d)
        if hh[0]:
            c = pp[0] + nn[0] * 0.012
            add_rigid(part, "RiftWarXan_Steel", torus(0.032, 0.0055, 16, 6, center=c, rot=frame_from(nn[0])),
                      jj[0], ww[0])
            if s > 0:
                bitL = (c, jj[0], ww[0])
            else:
                bitR = (c, jj[0], ww[0])
    # the bit bar through the mouth
    add_tube_skinned(part, "RiftWarXan_Steel", np.array([bitL[0], bitR[0]]), np.full(2, 0.006),
                     np.array([bitL[1], bitR[1]]), np.array([bitL[2], bitR[2]]), n_seg=6)
    # reins: from each bit ring, sagging past the neck, to the pommel
    nj = len(rig.joints)
    for (c, Jc, Wc), s in ((bitL, 1.0), (bitR, -1.0)):
        # where the rein passes the neck: off its side at mid-length, clear of the crinet
        nc, nt = polyline_at(NECK_AXIS, np.array([0.55]))
        o_, d_ = ring_rays(nc[0], nt[0], np.array([0.0, 0.58, -0.81]), np.array([s * 1.25]), far=0.5)
        hh_, pp_, nn_, _, _, _ = rig.cast(o_, d_)
        mid_p = pp_[0] + nn_[0] * (0.085 if on_barding else 0.05)
        sx = float(np.sign(c[0]))                 # the side of the head this rein's bit ring is on (+x or -x)
        # in front of the pommel the rein lies along the withers' side, below the crest
        hw = rig.cast(np.array([[sx * 0.8, 1.50, 0.45]]), np.array([[-sx, 0.0, 0.0]]))
        wp = hw[1][0] + hw[2][0] * (0.075 if on_barding else 0.035)
        ctrl = np.array([c, c + np.array([sx * 0.05, -0.08, -0.22]), mid_p, wp,
                         pommel + np.array([sx * 0.06, -0.01, 0.08]),
                         pommel + np.array([sx * 0.02, -0.04, -0.02])])
        t = np.linspace(0, 1, 24)
        pts = _catmull(ctrl, 24)
        # clear of the crest and withers: the free length is pushed out to its own side where it would cut the body
        pts = clear_tube(rig, pts, np.array([sx, 0.6, 0.0]), 0.010, 22, step=0.004, first=3)
        Jp, Wp = rig.nearest_weights(pommel[None], k=4, allow_joints=["Spine", "Chest", "Pelvis"])
        u = smooth(0.0, 1.0, t)
        Jr, Wr = lerp_weights(np.tile(Jc, (24, 1)), np.tile(Wc, (24, 1)), np.tile(Jp[0], (24, 1)),
                              np.tile(Wp[0], (24, 1)), u, nj)
        # mid-rein rides the neck: blend in Neck2 where it passes it
        Jn, Wn = rig.fixed_weights(24, {"Neck2": 0.6, "Neck1": 0.4})
        mid = np.exp(-((t - 0.45) / 0.18) ** 2) * 0.6
        Jr, Wr = lerp_weights(Jr, Wr, Jn, Wn, mid, nj)
        add_tube_skinned(part, "RiftWarXan_Leather", pts, np.column_stack([np.full(24, 0.010), np.full(24, 0.004)]),
                         Jr, Wr, n_seg=6)


def _catmull(ctrl: np.ndarray, n: int) -> np.ndarray:
    P = np.vstack([2 * ctrl[0] - ctrl[1], ctrl, 2 * ctrl[-1] - ctrl[-2]])
    out = []
    segs = len(ctrl) - 1
    for i in range(n):
        f = i / (n - 1) * segs
        k = min(int(f), segs - 1)
        u = f - k
        p0, p1, p2, p3 = P[k], P[k + 1], P[k + 2], P[k + 3]
        out.append(0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u
                          + (-p0 + 3 * p1 - 3 * p2 + p3) * u ** 3))
    return np.array(out)


# ---- the lamellar trunk ------------------------------------------------------------------------------------------

TRUNK_CORE = (-0.66, 0.22)    # the stadium's straight core along z (its caps round the rump and the chest)
BAND_H = 0.090
BAND_STEP = 0.074


def hem_y(z: np.ndarray) -> np.ndarray:
    """Lowest edge of the barding along the body: down to the belly between the legs, higher over the shoulder and
    the stifle so the legs swing clear beneath."""
    z = np.asarray(z, np.float64)
    front = smooth(0.12, 0.34, z) * 0.16
    rear = smooth(-0.22, -0.50, z) * 0.16
    return 1.005 + front + rear


def stadium(y: float, step: float = 0.024):
    """Rays round a horizontal stadium about the trunk's core at height y. Returns origins, dirs, z of the core point,
    lateral |x| of the direction (for the tail gap)."""
    za, zb = TRUNK_CORE
    L = zb - za
    r_far = 1.4
    pts, dirs, zc = [], [], []
    # left side (+x) from rear to front, front cap, right side front to rear, rear cap
    n_side = int(L / step)
    for k in range(n_side + 1):
        z = za + L * k / n_side
        pts.append((0.0, y, z)); dirs.append((1.0, 0.0, 0.0)); zc.append(z)
    for a in np.linspace(0, math.pi, int(math.pi * 0.32 / step) + 1)[1:-1]:
        pts.append((0.0, y, zb)); dirs.append((math.cos(a), 0.0, math.sin(a))); zc.append(zb + 0.3 * math.sin(a))
    for k in range(n_side + 1):
        z = zb - L * k / n_side
        pts.append((0.0, y, z)); dirs.append((-1.0, 0.0, 0.0)); zc.append(z)
    for a in np.linspace(math.pi, TAU, int(math.pi * 0.32 / step) + 1)[1:-1]:
        pts.append((0.0, y, za)); dirs.append((math.cos(a), 0.0, math.sin(a))); zc.append(za + 0.3 * math.sin(a))
    pts, dirs = np.array(pts), np.array(dirs)
    return pts + dirs * r_far, -dirs, np.array(zc), np.abs(dirs[:, 0])


def lamellar_trunk(rig: Rig, part: Part, off0: float = 0.020) -> List[float]:
    """Shingled lamellar rows round the trunk from under the caparison down to the hem. Returns row tops."""
    tops = []
    y_top = 1.41
    k = 0
    while True:
        yt = y_top - k * BAND_STEP
        yb = yt - BAND_H
        if yb < 0.99:
            break
        OA, D, zc, lat = stadium(yt)
        OB = OA - np.array([0.0, BAND_H, 0.0])
        A, B = Hits(rig, OA, D), Hits(rig, OB, D)
        keep = (yb >= hem_y(zc) - 1e-6)
        # the tail's gap: no lamellae at the rump's centre line
        keep &= ~((zc < TRUNK_CORE[0] - 0.12) & (lat < 0.42))
        # each row sits a little further out than the one below it is tucked, so rows shingle
        o_top = off0 + 0.004 * k
        o_bot = o_top + 0.016
        add_band(part, "RiftWarXan_LamellarSteel", A, B, o_top, o_bot, 0.004, keep=keep, v_span=0.08)
        tops.append(yt)
        k += 1
    return tops


def gilt_hem(rig: Rig, part: Part, tops: List[float]) -> None:
    """A gilt cord along each band's lowest visible edge where it is the hem."""
    for k, yt in enumerate(tops):
        yb = yt - BAND_H
        O, D, zc, lat = stadium(yb + 0.004, step=0.03)
        h = Hits(rig, O, D)
        keep = h.ok & (yb >= hem_y(zc) - 1e-6) & ~((zc < TRUNK_CORE[0] - 0.12) & (lat < 0.42))
        nxt = yb - BAND_STEP
        keep &= (nxt < hem_y(zc))     # the next row down is cut here: this edge is the hem
        for s0, s1 in runs(keep, 3):
            pts = h.p[s0:s1] + h.n[s0:s1] * (0.020 + 0.004 * k + 0.019)
            add_tube_skinned(part, "RiftWarXan_Gilt", pts, np.full(s1 - s0, 0.0065), h.J[s0:s1], h.W[s0:s1],
                             n_seg=6)


def caparison(rig: Rig, part: Part) -> None:
    """The lapis haft-rangi caparison over the back, from the withers to the croup, its sides falling over the top
    lamellar row, with a gilt edge."""
    zs = np.linspace(-0.80, 0.30, 29)
    th = np.linspace(-1.32, 1.32, 27)
    grid_p, grid_n, grid_j, grid_w, ok = [], [], [], [], []
    for z in zs:
        O, D = ring_rays(np.array([0.0, 1.10, z]), np.array([0.0, 0.0, 1.0]), np.array([0.0, 1.0, 0.0]), th)
        h = Hits(rig, O, D)
        grid_p.append(h.p); grid_n.append(h.n); grid_j.append(h.J); grid_w.append(h.W); ok.append(h.ok)
    P = np.array(grid_p); N = np.array(grid_n); J = np.array(grid_j); W = np.array(grid_w); OK = np.array(ok)
    assert OK.all(), "caparison rays missed"
    # stop the sides at y = 1.335 (over the first lamellar row's top 1.41): clamp each column's reach by height
    nz, nt = P.shape[:2]
    off = 0.024 + 0.030 * smooth(1.46, 1.38, P[..., 1])
    front = P + N * off[..., None]
    # the cloth hangs: below the clamp height it falls straight down (no more following the body inward)
    cut = 1.335
    for i in range(nz):
        for k in range(nt):
            if front[i, k, 1] < cut:
                front[i, k, 1] = cut
    thick = 0.006
    back = front - N * thick
    tri = []
    for i in range(nz - 1):
        for k in range(nt - 1):
            q = i * nt + k
            tri += [q, q + 1, q + nt + 1, q, q + nt + 1, q + nt]
    tri = np.asarray(tri)
    lm = part.mats["RiftWarXan_Caparison"]
    arc = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(front[nz // 2], axis=0), axis=1))])
    uv = lm.uv(np.tile(arc, nz), np.repeat(zs - zs[0], nt))
    part.add("RiftWarXan_Caparison", front.reshape(-1, 3), N.reshape(-1, 3), uv, tri, J.reshape(-1, 4), W.reshape(-1, 4))
    part.add("RiftWarXan_Caparison", back.reshape(-1, 3), -N.reshape(-1, 3), uv, tri, J.reshape(-1, 4),
             W.reshape(-1, 4))
    # gilt edge round the cloth
    edge = [(0, k) for k in range(nt)] + [(i, nt - 1) for i in range(1, nz)] + \
           [(nz - 1, k) for k in range(nt - 2, -1, -1)] + [(i, 0) for i in range(nz - 2, -1, -1)]
    pts = np.array([front[i, k] + N[i, k] * 0.002 for i, k in edge])
    add_tube_skinned(part, "RiftWarXan_Gilt", pts, np.full(len(pts), 0.0075), np.array([J[i, k] for i, k in edge]),
                     np.array([W[i, k] for i, k in edge]), n_seg=6, caps=False)


def crinet(rig: Rig, part: Part) -> None:
    """Lamellar rings on the neck from the poll down to the withers, each overlapping the ring below."""
    ss = np.arange(0.86, 0.14, -0.105)
    for k, s in enumerate(ss):
        c_hi, t_hi = polyline_at(NECK_AXIS, np.array([s]))
        c_lo, t_lo = polyline_at(NECK_AXIS, np.array([s - 0.135]))
        mane = np.array([0.0, 0.58, -0.81])
        span = 1.95 - 0.25 * smooth(0.6, 1.0, s) - 0.45 * smooth(0.40, 0.15, s)
        th = np.linspace(-span, span, 31)
        OA, DA = ring_rays(c_hi[0], t_hi[0], mane, th, far=0.5)
        OB, DB = ring_rays(c_lo[0], t_lo[0], mane, th, far=0.5)
        A, B = Hits(rig, OA, DA), Hits(rig, OB, DB)
        add_band(part, "RiftWarXan_LamellarSteel", A, B, 0.028 + 0.002 * k, 0.042 + 0.002 * k, 0.004, v_span=0.08)
        if k == 0:
            # a gilt cord along the top ring's upper edge, behind the ears
            keep = A.ok
            for s0, s1 in runs(keep, 3):
                add_tube_skinned(part, "RiftWarXan_Gilt", A.p[s0:s1] + A.n[s0:s1] * 0.031, np.full(s1 - s0, 0.006),
                                 A.J[s0:s1], A.W[s0:s1], n_seg=6)


def chanfron(rig: Rig, part: Part) -> None:
    """A steel face plate over the forehead and nose, a gilt rim, a gilt ridge and the eight-spoked wheel on the brow."""
    a0, a1 = HEAD_AXIS
    ax = a1 - a0
    face_up = np.array([0.0, 0.81, 0.58])
    ss = np.linspace(0.05, 0.80, 18)
    th = np.linspace(-0.95, 0.95, 17)
    P, N, J, W = [], [], [], []
    for s in ss:
        width = 0.95 - 0.30 * smooth(0.45, 0.80, s)
        O, D = ring_rays(a0 + ax * s, ax, face_up, th * width / 0.95, far=0.35)
        h = Hits(rig, O, D)
        assert h.ok.all(), "chanfron rays missed the face"
        P.append(h.p); N.append(h.n); J.append(h.J); W.append(h.W)
    P, N, J, W = map(np.array, (P, N, J, W))
    ns, nt = P.shape[:2]
    front = P + N * 0.013
    back = front - N * 0.004
    tri = []
    for i in range(ns - 1):
        for k in range(nt - 1):
            q = i * nt + k
            tri += [q, q + 1, q + nt + 1, q, q + nt + 1, q + nt]
    tri = np.asarray(tri)
    lm = part.mats["RiftWarXan_Steel"]
    uv = lm.uv(np.tile(np.linspace(0, 0.24, nt), ns), np.repeat(ss * 0.45, nt))
    part.add("RiftWarXan_Steel", front.reshape(-1, 3), N.reshape(-1, 3), uv, tri, J.reshape(-1, 4), W.reshape(-1, 4))
    part.add("RiftWarXan_Steel", back.reshape(-1, 3), -N.reshape(-1, 3), uv, tri, J.reshape(-1, 4),
             W.reshape(-1, 4))
    edge = [(0, k) for k in range(nt)] + [(i, nt - 1) for i in range(1, ns)] + \
           [(ns - 1, k) for k in range(nt - 2, -1, -1)] + [(i, 0) for i in range(ns - 2, -1, -1)]
    pts = np.array([front[i, k] for i, k in edge])
    add_tube_skinned(part, "RiftWarXan_Gilt", pts, np.full(len(pts), 0.006), np.array([J[i, k] for i, k in edge]),
                     np.array([W[i, k] for i, k in edge]), n_seg=6, caps=False)
    mid = nt // 2
    ridge = front[3:, mid] + N[3:, mid] * 0.004
    add_tube_skinned(part, "RiftWarXan_Gilt", ridge, np.full(len(ridge), 0.007), J[3:, mid], W[3:, mid], n_seg=6)
    # the wheel on the brow: hub, rim and eight spokes
    c = front[2, mid] + N[2, mid] * 0.006
    fr = frame_from(N[2, mid], up_hint=ax)
    Jc, Wc = J[2, mid], W[2, mid]
    add_rigid(part, "RiftWarXan_Gilt", torus(0.050, 0.006, 20, 6, center=c, rot=fr), Jc, Wc)
    add_rigid(part, "RiftWarXan_Gilt", lathe([(0, 0.012), (0.014, 0.010), (0.016, 0.0)], 12, center=c, rot=fr), Jc, Wc)
    for k in range(8):
        a = TAU * k / 8
        d = fr[:, 0] * math.cos(a) + fr[:, 2] * math.sin(a)
        add_tube_skinned(part, "RiftWarXan_Gilt", np.array([c + d * 0.012, c + d * 0.047]), np.full(2, 0.0035),
                         np.tile(Jc, (2, 1)), np.tile(Wc, (2, 1)), n_seg=5)


def build_horse(rig: Rig, mats: Dict[str, LibMat]) -> Dict[str, Part]:
    riding = Part(mats, skinned=True)
    anc = saddle(rig, riding, on_barding=False)
    stirrups(rig, riding, anc, 0.030)
    bridle(rig, riding, anc["pommel"], on_barding=False)
    # girth under the belly, behind the elbow
    for zc in (0.10,):
        th = np.linspace(1.10, TAU - 1.10, 45)
        OA, DA = ring_rays(np.array([0.0, 1.22, zc - 0.03]), np.array([0, 0, 1.0]), np.array([0, 1.0, 0]), th, far=0.6)
        OB, DB = ring_rays(np.array([0.0, 1.22, zc + 0.03]), np.array([0, 0, 1.0]), np.array([0, 1.0, 0]), th, far=0.6)
        add_band(riding, "RiftWarXan_Leather", Hits(rig, OA, DA), Hits(rig, OB, DB), 0.013, 0.013, 0.006)
    # breastplate: round the chest's front at y 1.30 from side to side, a gilt boss at the centre
    O, D, zc, lat = stadium(1.32, step=0.02)
    O2 = O - np.array([0.0, 0.035, 0.0])
    keep = zc > 0.10
    add_band(riding, "RiftWarXan_Leather", Hits(rig, O, D), Hits(rig, O2, D), 0.015, 0.015, 0.006, keep=keep)
    h = Hits(rig, np.array([[0.0, 1.30, 1.6]]), np.array([[0.0, 0.0, -1.0]]))
    if h.ok[0]:
        add_rigid(riding, "RiftWarXan_Gilt", lathe([(0, 0.022), (0.030, 0.012), (0.040, 0.0)], 16,
                                                    center=h.p[0] + h.n[0] * 0.008, rot=frame_from(h.n[0])),
                  h.J[0], h.W[0])
    # crupper: along the spine from the cantle to the dock
    zs = np.linspace(SADDLE_Z[0] - 0.02, -0.84, 15)
    OA = np.array([[0.022, 2.4, z] for z in zs])
    OB = np.array([[-0.022, 2.4, z] for z in zs])
    Dd = np.tile([0.0, -1.0, 0.0], (len(zs), 1))
    add_band(riding, "RiftWarXan_Leather", Hits(rig, OA, Dd), Hits(rig, OB, Dd), 0.026, 0.026, 0.006)

    cata = Part(mats, skinned=True)
    tops = lamellar_trunk(rig, cata)
    gilt_hem(rig, cata, tops)
    caparison(rig, cata)
    crinet(rig, cata)
    chanfron(rig, cata)
    anc2 = saddle(rig, cata, on_barding=True)
    stirrups(rig, cata, anc2, 0.062)
    bridle(rig, cata, anc2["pommel"], on_barding=True)
    return {"Slot_Tack_XanaduRiding": riding, "Slot_Tack_XanaduCataphract": cata}


# ==============================================================================
# LIZARDMEN DRAUGHT HEXAPOD
# ==============================================================================

SPREADER = np.array([0.0, 0.80, -1.78])
SPREADER_HALF = 0.86


def build_hexapod(rig: Rig, mats: Dict[str, LibMat]) -> Tuple[Part, np.ndarray]:
    part = Part(mats, skinned=True)
    nj = len(rig.joints)
    J_pel, W_pel = rig.fixed_weights(1, {"Pelvis": 1.0})
    # 1. breast collar round the chest's front (the body narrows to its neck there), wide rawhide
    #    across the breast over the neck's root, below the carapace's front lip, and along the sides under its rim
    def collar_rays(y_front: float, y_side: float):
        th = np.linspace(-0.40, 0.40, 17)       # 0 = straight ahead; the ends stop short of the fore legs' roots
        dirs = np.column_stack([np.sin(th), np.zeros_like(th), np.cos(th)])
        y = y_side + (y_front - y_side) * np.cos(np.clip(th, -1.5, 1.5)) ** 2
        c = np.column_stack([np.zeros_like(th), y, np.full_like(th, 0.30)])
        return c + dirs * 1.6, -dirs, th
    OA, D, th = collar_rays(1.045, 0.985)
    OB, _, _ = collar_rays(0.975, 0.915)
    A, B = Hits(rig, OA, D), Hits(rig, OB, D)
    coa, cob = clear_offsets(rig, A, B, 0.014, 0.018, 0.008)
    add_band(part, "RiftWarLiz_Rawhide", A, B, coa, cob, 0.008)
    # five bronze bosses on the collar; the fourth is cast wrong (the Lie): smaller and off its line
    bosses = [-0.34, -0.17, 0.0, 0.17, 0.34]
    for k, t in enumerate(bosses):
        i = int(np.argmin(np.abs(th - t)))
        if not (A.ok[i] and B.ok[i]):
            continue
        n = A.n[i] + B.n[i]
        n /= np.linalg.norm(n)
        p = 0.5 * (A.p[i] + B.p[i]) + n * (0.5 * (coa[i] + cob[i]) - 0.016)
        lie = (k == 3)
        r = 0.030 if lie else 0.042
        if lie:
            p = p + np.array([0.0, 0.016, 0.0])
        prof = [(0, 0.020), (r * 0.5, 0.017), (r, 0.006), (r * 1.05, 0.0)]
        add_rigid(part, "RiftWarLiz_Bronze", lathe(prof, 14 if not lie else 9, center=p + n * 0.020,
                                                    rot=frame_from(n)), A.J[i], A.W[i])
        # the squared spiral is cast into each boss: a raised square ring at two thirds out
        add_rigid(part, "RiftWarLiz_Bronze", torus(r * 0.62, 0.0035, 4, 4, center=p + n * 0.034,
                                                    rot=frame_from(n) @ rot_y(math.pi / 4)), A.J[i], A.W[i])
    # 2. backband over the mid-thorax, with three bronze terrets (top and the two sides)
    #    (over the carapace to its rim, where the terrets stand on the rim's edge)
    th2 = np.linspace(-1.25, 1.25, 25)
    O1, D1 = ring_rays(np.array([0.0, 1.0, -0.06]), np.array([0, 0, 1.0]), np.array([0, 1.0, 0]), th2)
    O2, D2 = ring_rays(np.array([0.0, 1.0, 0.06]), np.array([0, 0, 1.0]), np.array([0, 1.0, 0]), th2)
    BA, BB = Hits(rig, O1, D1), Hits(rig, O2, D2)
    boa, bob = clear_offsets(rig, BA, BB, 0.012, 0.012, 0.008)
    add_band(part, "RiftWarLiz_Rawhide", BA, BB, boa, bob, 0.008)
    terrets = {}
    for name, t in (("top", 0.0), ("L", 1.20), ("R", -1.20)):
        i = int(np.argmin(np.abs(th2 - t)))
        n = BA.n[i] + BB.n[i]
        n /= np.linalg.norm(n)
        p = 0.5 * (BA.p[i] + BB.p[i]) + n * (0.5 * (boa[i] + bob[i]) - 0.012)
        ring_c = p + n * 0.060
        # the ring stands across the body so a trace runs fore and aft through it
        add_rigid(part, "RiftWarLiz_Bronze", torus(0.034, 0.007, 14, 6, center=ring_c, rot=frame_from(np.array([0, 0, 1.0]))),
                  BA.J[i], BA.W[i])
        add_rigid(part, "RiftWarLiz_Bronze", box(p + n * 0.020, (0.020, 0.018, 0.030), rot=frame_from(n)),
                  BA.J[i], BA.W[i])
        terrets[name] = (ring_c, BA.J[i], BA.W[i])
    # 3. traces: from each end of the collar, through the side terret, along the flank and off the body to the
    #    spreader's ends behind the tail
    for s, key, ci in ((1.0, "L", -1), (-1.0, "R", 0)):
        i_end = int(np.argmin(np.abs(th - s * 0.40)))
        c_end = 0.5 * (A.p[i_end] + B.p[i_end]) + (A.n[i_end] + B.n[i_end]) * (0.5 * (coa[i_end] + cob[i_end]) + 0.012)
        tr_c, tr_J, tr_W = terrets[key]
        zs = np.linspace(c_end[2] - 0.10, -0.70, 9)
        O = np.array([[s * 1.6, 1.0 - 0.04 * smooth(-0.2, -0.7, z), z] for z in zs])
        h = Hits(rig, O, np.tile([-s, 0.0, 0.0], (len(O), 1)))
        flank = [h.p[k] + h.n[k] * 0.045 for k in range(len(zs)) if h.ok[k]]
        fJ = [h.J[k] for k in range(len(zs)) if h.ok[k]]
        fW = [h.W[k] for k in range(len(zs)) if h.ok[k]]
        end = SPREADER + np.array([s * SPREADER_HALF * 0.94, 0.0, 0.0])
        free = [flank[-1] * (1 - u) + end * u for u in (0.35, 0.7, 1.0)]
        pts = np.array([c_end] + flank + free)
        pts = clear_tube(rig, pts, s, 0.016, len(flank) + 1)
        Js = np.array([A.J[i_end]] + fJ + [fJ[-1]] * 3)
        Ws = np.array([A.W[i_end]] + fW + [fW[-1]] * 3)
        # the free end hangs from the pelvis: blend its weights to the pelvis as it leaves the body
        u = np.concatenate([np.zeros(1 + len(fJ)), [0.5, 0.85, 1.0]])
        Js, Ws = lerp_weights(Js, Ws, np.tile(J_pel[0], (len(u), 1)), np.tile(W_pel[0], (len(u), 1)), u, nj)
        add_tube_skinned(part, "RiftWarLiz_Plait", pts, np.column_stack([np.full(len(pts), 0.016),
                                                                         np.full(len(pts), 0.010)]), Js, Ws, n_seg=8)
    # 4. the spreader: a hexapod rib, bronze-capped, with a bronze ring at its centre for the sledge's drawbar
    rib = np.array([SPREADER + np.array([x, 0.035 * (1 - (x / SPREADER_HALF) ** 2), 0.0])
                    for x in np.linspace(-SPREADER_HALF, SPREADER_HALF, 15)])
    add_tube_skinned(part, "RiftWarLiz_Bone", rib, np.column_stack([np.full(15, 0.030), np.full(15, 0.022)]),
                     np.tile(J_pel[0], (15, 1)), np.tile(W_pel[0], (15, 1)), n_seg=10)
    for s in (1.0, -1.0):
        cap_c = SPREADER + np.array([s * (SPREADER_HALF + 0.02), 0.0, 0.0])
        add_rigid(part, "RiftWarLiz_Bronze", lathe([(0, -0.06), (0.036, -0.05), (0.040, 0.02), (0.026, 0.05),
                                                     (0, 0.06)], 12, center=cap_c, rot=rot_z(-s * math.pi / 2)),
                  J_pel[0], W_pel[0])
    hitch = SPREADER + np.array([0.0, 0.0, -0.055])
    add_rigid(part, "RiftWarLiz_Bronze", torus(0.045, 0.010, 16, 6, center=hitch, rot=rot_z(math.pi / 2)),
              J_pel[0], W_pel[0])
    # 5. nose halter: a rawhide ring round the snout, a bronze ring under the chin, and a lead to the backband
    a_head = np.array([0.0, 0.86, 1.02])
    a_nose = np.array([0.0, 0.80, 1.40])
    hax = a_nose - a_head
    ths = np.linspace(-math.pi, math.pi - 1e-3, 29)
    OA, DA = ring_rays(a_head + hax * 0.62, hax, np.array([0, 1.0, 0]), ths)
    OB, DB = ring_rays(a_head + hax * 0.70, hax, np.array([0, 1.0, 0]), ths)
    HA, HB = Hits(rig, OA, DA), Hits(rig, OB, DB)
    hoa, hob = clear_offsets(rig, HA, HB, 0.008, 0.008, 0.006, closed=True)
    add_band(part, "RiftWarLiz_Rawhide", HA, HB, hoa, hob, 0.006, closed=True)
    ib = int(np.argmin(np.abs(np.abs(ths) - math.pi)))
    if HA.ok[ib]:
        rc = HA.p[ib] + HA.n[ib] * (hoa[ib] + 0.032)
        add_rigid(part, "RiftWarLiz_Bronze", torus(0.032, 0.007, 14, 6, center=rc, rot=rot_z(math.pi / 2)),
                  HA.J[ib], HA.W[ib])
    return part, hitch


# ==============================================================================
# AUDIT
# ==============================================================================

def _seg_tri_hits(S0: np.ndarray, S1: np.ndarray, T: np.ndarray) -> np.ndarray:
    """For each segment (S0->S1), whether it crosses any triangle of T (n,3,3). Chunked Moller-Trumbore."""
    out = np.zeros(len(S0), bool)
    v0, e1, e2 = T[:, 0], T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
    for s0 in range(0, len(S0), 384):
        o = S0[s0:s0 + 384][:, None]
        d = (S1[s0:s0 + 384] - S0[s0:s0 + 384])[:, None]
        pv = np.cross(d, e2[None])
        det = np.einsum("rfk,fk->rf", pv, e1)
        ok = np.abs(det) > 1e-14
        inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
        tv = o - v0[None]
        u = np.einsum("rfk,rfk->rf", tv, pv) * inv
        qv = np.cross(tv, e1[None])
        v = np.einsum("rfk,rfk->rf", np.broadcast_to(d, qv.shape), qv) * inv
        t = np.einsum("fk,rfk->rf", e2, qv) * inv
        hit = ok & (u > 1e-6) & (v > 1e-6) & (u + v < 1 - 1e-6) & (t > 1e-6) & (t < 1 - 1e-6)
        out[s0:s0 + 384] = hit.any(axis=1)
    return out


def _inside(points: np.ndarray, T: np.ndarray) -> np.ndarray:
    """Parity test against a closed body (majority of three ray directions)."""
    votes = np.zeros(len(points), int)
    for d in (np.array([0.31, 0.93, 0.17]), np.array([-0.62, 0.21, 0.75]), np.array([0.13, -0.40, -0.91])):
        far = points + d[None] * 8.0
        v0, e1, e2 = T[:, 0], T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
        cnt = np.zeros(len(points), int)
        for s0 in range(0, len(points), 384):
            o = points[s0:s0 + 384][:, None]
            dd = (far[s0:s0 + 384] - points[s0:s0 + 384])[:, None]
            pv = np.cross(dd, e2[None])
            det = np.einsum("rfk,fk->rf", pv, e1)
            ok = np.abs(det) > 1e-14
            inv = np.where(ok, 1.0 / np.where(ok, det, 1.0), 0.0)
            tv = o - v0[None]
            u = np.einsum("rfk,rfk->rf", tv, pv) * inv
            qv = np.cross(tv, e1[None])
            v = np.einsum("rfk,rfk->rf", np.broadcast_to(dd, qv.shape), qv) * inv
            t = np.einsum("fk,rfk->rf", e2, qv) * inv
            cnt[s0:s0 + 384] = (ok & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0) & (t < 1)).sum(axis=1)
        votes += cnt % 2
    return votes >= 2


def audit(rig: Rig, part: Part, clips: Sequence[str], frames: int = 6) -> Dict[str, object]:
    """Posed in each clip at `frames` evenly spaced times (and in the bind pose): how many tack vertices lie inside the
    animal's closed body, and how many tack edges cross a body triangle or body edges cross a tack triangle (the tack
    and the body cutting through each other: the clipping a viewer sees)."""
    comp = part.compile()
    TP = np.vstack([r["P"] for r in comp.values()]).astype(np.float64)
    TJ = np.vstack([r["J"] for r in comp.values()]).astype(np.int64)
    TW = np.vstack([r["W"] for r in comp.values()]).astype(np.float64) / 255.0
    TI, off = [], 0
    for r in comp.values():
        TI.append(r["I"].reshape(-1, 3).astype(np.int64) + off)
        off += len(r["P"])
    TI = np.vstack(TI)
    BI = rig.I
    tk_e = np.unique(np.sort(np.vstack([TI[:, [0, 1]], TI[:, [1, 2]], TI[:, [2, 0]]]), axis=1), axis=0)
    bd_e = np.unique(np.sort(np.vstack([BI[:, [0, 1]], BI[:, [1, 2]], BI[:, [2, 0]]]), axis=1), axis=0)
    rows = []
    poses = [("bind", None, 0.0)] + [(c, c, rig.clip_length(c) * f / frames) for c in clips for f in range(frames)]
    for label, clip, t in poses:
        M = rig.pose(clip, t)
        bp = Rig.skin(rig.P, rig.J, rig.W, M)
        tp = Rig.skin(TP, TJ, TW, M)
        ins = _inside(tp, bp[BI])
        cut = int(_seg_tri_hits(tp[tk_e[:, 0]], tp[tk_e[:, 1]], bp[BI]).sum()
                  + _seg_tri_hits(bp[bd_e[:, 0]], bp[bd_e[:, 1]], tp[TI]).sum())
        rows.append((label, round(t, 3), int(ins.sum()), cut))
    return {"verts": len(TP), "rows": rows}


# ==============================================================================
# MAIN
# ==============================================================================

def main() -> None:
    do_audit = "--audit" in sys.argv
    print("=== Rift war fauna tack ===")
    # --- horse
    rig = Rig(FAUNA_CORE, "horse")
    xm = xan_mats()
    xmd = {m.name: m for m in xm}
    parts = build_horse(rig, xmd)
    for nm, p in parts.items():
        print(f"  horse <- {nm:<28} {p.tris():6d} tris")
    if do_audit:
        for nm, p in parts.items():
            print(f"    audit {nm}: {audit(rig, p, ['walk', 'trot'], 6)}")

    def add_horse(j: dict, w) -> None:
        midx = emit_materials(w, j, xm, 0)
        root = next(r for r in j["scenes"][0]["nodes"] if j["nodes"][r]["name"] == "horse")
        skin = next(i for i, s in enumerate(j["skins"]) if s.get("name") == "horse_Skeleton")
        for nm, p in parts.items():
            mi = emit_part(w, j, p, midx, nm)
            j["nodes"].append({"name": nm, "mesh": mi, "skin": skin,
                               "extras": {"tack_slot": True, "species": "horse", "culture": "xanadu",
                                          "builder": GEN}})
            j["nodes"][root].setdefault("children", []).append(len(j["nodes"]) - 1)

    sz = patch_pack(FAUNA_CORE, HORSE_SLOTS, {m.name for m in xm}, add_horse,
                    read_glb(FAUNA_CORE)[0]["asset"].get("generator", "Krator") .split(" + ")[0] + " + " + GEN)
    print(f"[OK] {FAUNA_CORE.relative_to(REPO_ROOT).as_posix()} {sz / 1048576:.2f} MiB")

    # --- hexapod
    hr = Rig(FAUNA_RIFT, "rift-pack-hexapod")
    lm = liz_mats()
    lmd = {m.name: m for m in lm}
    hpart, hitch = build_hexapod(hr, lmd)
    print(f"  rift-pack-hexapod <- Slot_Tack_LizWarSledgeDraught {hpart.tris():6d} tris")
    if do_audit:
        print(f"    audit: {audit(hr, hpart, ['walk'], 6)}")

    def add_hex(j: dict, w) -> None:
        midx = emit_materials(w, j, lm, 0)
        root = next(r for r in j["scenes"][0]["nodes"] if j["nodes"][r]["name"] == "rift-pack-hexapod")
        skin = next(i for i, s in enumerate(j["skins"]) if s.get("name") == "rift-pack-hexapod_Skeleton")
        mi = emit_part(w, j, hpart, midx, "Slot_Tack_LizWarSledgeDraught")
        j["nodes"].append({"name": "Slot_Tack_LizWarSledgeDraught", "mesh": mi, "skin": skin,
                           "extras": {"tack_slot": True, "species": "rift-pack-hexapod", "culture": "lizardmen",
                                      "zero_iron": True, "builder": GEN}})
        j["nodes"][root].setdefault("children", []).append(len(j["nodes"]) - 1)
        # the sledge's coupling, at the spreader's ring (bind pose; it rides the pelvis: parented to the Pelvis joint)
        pel = next(c for c in j["nodes"][root]["children"] if j["nodes"][c]["name"] == "Pelvis")
        pt = j["nodes"][pel].get("translation", [0, 0, 0])
        j["nodes"].append({"name": "HitchSocket_SledgeTrace",
                           "translation": [round(float(hitch[0] - pt[0]), 4), round(float(hitch[1] - pt[1]), 4),
                                           round(float(hitch[2] - pt[2]), 4)],
                           "extras": {"hitch_socket": True, "species": "rift-pack-hexapod", "for": "lzw_war_sledge"}})
        j["nodes"][pel].setdefault("children", []).append(len(j["nodes"]) - 1)

    gen0 = read_glb(FAUNA_RIFT)[0]["asset"].get("generator", "Krator").split(" + ")[0]
    sz = patch_pack(FAUNA_RIFT, HEX_SLOTS, {m.name for m in lm} | LIZ_MAT_RETIRED, add_hex, gen0 + " + " + GEN)
    print(f"[OK] {FAUNA_RIFT.relative_to(REPO_ROOT).as_posix()} {sz / 1048576:.2f} MiB")


if __name__ == "__main__":
    main()
