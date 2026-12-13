#!/usr/bin/env python3
"""Punch-up pass for Qiblai's eight Prismatic Order cult statues (kits/xanadu/extra/77a-xa-statue-cast.js).

Fixes the STATUES.md rough spots directly on the packed indexed meshes without
requiring Blender, while preserving each statue's exact 88v-xt-orders.js (w, d, h)
bounding envelope (<= 0.006 m delta) so kits/xanadu/tests/test-temple-hall.js
stays 100% green:
  - Sculpted gilt + enamel + gem twin-shoulder pauldron collars on the three
    four-armed images (flashing-eye, violet-storm, white-lily), turning the
    extra-arm shoulder junction into deliberate sacred iconography.
  - Crisp 3D beveled gilt ridge spines on Violet Storm's 8 halo thunderbolts
    and held bolt, plus sword fuller/quillons/lotus-pommel and bow grip/nocks.
  - Ornate gilt bezels, rays, cabochon gems, and collars on all held attributes
    (Flashing Eye mirrors, History Monks prayer wheel & tablet, Beacon lamp,
    Viridian Thought tea bowl, Iridescent prism cage, Azure Dream lotus core,
    White Lily physic jar & lily stamens).
  - Crisp gilt throne rim bead & base moulding strictly inside the existing
    lotus-throne radius.

Usage:
  python3 settlements/xanadu/statues/punchup_prismatic.py [--from-git]
"""
from __future__ import annotations

import base64
import json
import math
import os
import re
import struct
import subprocess
import sys
from collections import deque

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
TARGET = os.path.join(ROOT, 'kits', 'xanadu', 'extra', '77a-xa-statue-cast.js')
Q = 2000
PARTS = ['skin', 'robe', 'stone', 'accent', 'gem', 'gold']
TAU = 2.0 * math.pi


class PartAdder:
    """Collects triangle lists (in metres, y-up, +z front) per material part."""

    def __init__(self) -> None:
        self.tris: dict[str, list[tuple[np.ndarray, np.ndarray, np.ndarray]]] = {
            p: [] for p in PARTS
        }

    def tri(self, part: str, a, b, c) -> None:
        va = np.asarray(a, dtype=np.float64)
        vb = np.asarray(b, dtype=np.float64)
        vc = np.asarray(c, dtype=np.float64)
        if np.linalg.norm(np.cross(vb - va, vc - va)) > 1e-10:
            self.tris[part].append((va, vb, vc))

    def quad(self, part: str, a, b, c, d) -> None:
        self.tri(part, a, b, c)
        self.tri(part, a, c, d)

    def lathe(
        self,
        part: str,
        origin,
        axis,
        prof: list[tuple[float, float]],
        n: int = 12,
        phase: float = 0.0,
        sx: float = 1.0,
        sz: float = 1.0,
        cap: bool = True,
    ) -> None:
        org = np.asarray(origin, dtype=np.float64)
        u = np.asarray(axis, dtype=np.float64)
        u = u / (np.linalg.norm(u) or 1.0)
        ref = np.array([1.0, 0.0, 0.0]) if abs(u[0]) < 0.85 else np.array([0.0, 0.0, 1.0])
        r_ax = np.cross(u, ref)
        r_ax /= np.linalg.norm(r_ax)
        f_ax = np.cross(u, r_ax)
        rings = []
        for rad, h in prof:
            ring = []
            for k in range(n):
                ang = phase + TAU * k / n
                pt = org + u * h + (r_ax * (math.cos(ang) * sx) + f_ax * (math.sin(ang) * sz)) * rad
                ring.append(pt)
            rings.append(ring)
        for i in range(len(rings) - 1):
            r0, r1 = rings[i], rings[i + 1]
            for k in range(n):
                kn = (k + 1) % n
                self.quad(part, r0[k], r0[kn], r1[kn], r1[k])
        if cap and len(rings) >= 2:
            if prof[0][0] > 1e-5:
                c0 = org + u * prof[0][1]
                for k in range(n):
                    self.tri(part, c0, rings[0][(k + 1) % n], rings[0][k])
            if prof[-1][0] > 1e-5:
                c1 = org + u * prof[-1][1]
                for k in range(n):
                    self.tri(part, c1, rings[-1][k], rings[-1][(k + 1) % n])

    def torus(
        self,
        part: str,
        center,
        normal,
        R: float,
        r: float,
        n_maj: int = 16,
        n_min: int = 6,
    ) -> None:
        c = np.asarray(center, dtype=np.float64)
        u = np.asarray(normal, dtype=np.float64)
        u /= np.linalg.norm(u) or 1.0
        ref = np.array([1.0, 0.0, 0.0]) if abs(u[0]) < 0.85 else np.array([0.0, 1.0, 0.0])
        ax1 = np.cross(u, ref)
        ax1 /= np.linalg.norm(ax1)
        ax2 = np.cross(u, ax1)
        rings = []
        for i in range(n_maj):
            a = TAU * i / n_maj
            rad_dir = ax1 * math.cos(a) + ax2 * math.sin(a)
            rc = c + rad_dir * R
            ring = []
            for j in range(n_min):
                b = TAU * j / n_min
                ring.append(rc + (rad_dir * math.cos(b) + u * math.sin(b)) * r)
            rings.append(ring)
        for i in range(n_maj):
            r0, r1 = rings[i], rings[(i + 1) % n_maj]
            for j in range(n_min):
                jn = (j + 1) % n_min
                self.quad(part, r0[j], r1[j], r1[jn], r0[jn])

    def gem_cabochon(self, part: str, center, normal, rx: float, ry: float, h: float, n: int = 8) -> None:
        self.lathe(
            part,
            center,
            normal,
            [(1.0, 0.0), (0.95, h * 0.45), (0.62, h * 0.82), (0.14, h)],
            n=n,
            sx=rx,
            sz=ry,
            cap=True,
        )

    def box_oriented(self, part: str, center, rx, ry, rz, hx: float, hy: float, hz: float) -> None:
        c = np.asarray(center, dtype=np.float64)
        vx = np.asarray(rx, dtype=np.float64) * hx
        vy = np.asarray(ry, dtype=np.float64) * hy
        vz = np.asarray(rz, dtype=np.float64) * hz
        pts = [
            c + sx * vx + sy * vy + sz * vz
            for sz in (-1, 1)
            for sy in (-1, 1)
            for sx in (-1, 1)
        ]
        # 0:---, 1:+--, 2:-+-, 3:++-, 4:--+, 5:+-+, 6:-++, 7:+++
        faces = [
            (0, 2, 3, 1), (4, 5, 7, 6),
            (0, 1, 5, 4), (2, 6, 7, 3),
            (0, 4, 6, 2), (1, 3, 7, 5),
        ]
        for a, b, c_, d in faces:
            self.quad(part, pts[a], pts[b], pts[c_], pts[d])

    def tube_between(self, part: str, p0, p1, r0: float, r1: float, n: int = 8, cap: bool = True) -> None:
        a = np.asarray(p0, dtype=np.float64)
        b = np.asarray(p1, dtype=np.float64)
        d = b - a
        ln = float(np.linalg.norm(d))
        if ln < 1e-5:
            return
        self.lathe(part, a, d / ln, [(r0, 0.0), (r1, ln)], n=n, cap=cap)



def add_shoulder_pauldron(add: PartAdder, center: tuple[float, float, float], sgn: float) -> None:
    """Sculpted sacred gilt + enamel + gem twin-arm shoulder collar-cap."""
    cx, cy, cz = center
    out = np.array([sgn * 0.88, 0.36, -0.18], dtype=np.float64)
    out /= np.linalg.norm(out)
    # Stepped gilt collar cap bridging upper and lower arm sockets
    add.lathe(
        'gold',
        (cx - sgn * 0.012, cy - 0.008, cz),
        out,
        [(0.068, 0.0), (0.074, 0.016), (0.064, 0.036), (0.048, 0.050), (0.022, 0.056)],
        n=12,
        sx=0.92,
        sz=1.18,
    )
    # Enamel recess band
    add.lathe(
        'accent',
        (cx + sgn * 0.006, cy, cz - 0.002),
        out,
        [(0.058, 0.014), (0.060, 0.030), (0.050, 0.038)],
        n=12,
        sx=0.92,
        sz=1.16,
    )
    # Central gilt rosette bezel + faceted gem boss on the outer deltoid
    boss_c = np.array([cx, cy, cz]) + out * 0.044
    add.torus('gold', boss_c, out, 0.024, 0.006, n_maj=12, n_min=5)
    add.gem_cabochon('gem', boss_c, out, 0.020, 0.024, 0.018, n=8)
    # Lower sleeve cuff rim neatly separating the two arm branches
    add.torus(
        'gold',
        (cx + sgn * 0.018, cy - 0.028, cz - 0.015),
        np.array([sgn * 0.72, -0.52, -0.45]),
        0.052,
        0.007,
        n_maj=12,
        n_min=5,
    )


def add_beveled_bolt_spines(add: PartAdder, V: np.ndarray, I: np.ndarray, t0: int, tc: int) -> None:
    """Add crisp 3D beveled gilt central ridges to Violet Storm's 9 lightning bolts."""
    tris = I[t0:t0 + tc]
    adj: dict[int, list[int]] = {}
    for a, b, c in tris:
        for u, v in ((int(a), int(b)), (int(b), int(c)), (int(c), int(a))):
            adj.setdefault(u, []).append(v)
            adj.setdefault(v, []).append(u)
    seen: set[int] = set()
    for a, b, c in tris:
        a = int(a)
        if a in seen:
            continue
        q = deque([a])
        seen.add(a)
        vs = []
        while q:
            u = q.popleft()
            vs.append(u)
            for v in adj.get(u, ()):
                if v not in seen:
                    seen.add(v)
                    q.append(v)
        if len(vs) != 22:
            continue
        pts = V[vs]
        zc = float(pts[:, 2].mean())
        # Principal axis in XY plane using SVD
        xy = pts[:, :2]
        mu = xy.mean(0)
        centered = xy - mu
        _, _, vt = np.linalg.svd(centered, full_matrices=False)
        ax = vt[0]  # long axis along bolt
        perp = vt[1]
        # Compute 4 spine waypoints along the bolt's zigzag centerline
        proj = centered @ ax
        pmin, pmax = float(proj.min()), float(proj.max())
        bins = 5
        spine = []
        for bi in range(bins):
            lo = pmin + (pmax - pmin) * (bi / bins)
            hi = pmin + (pmax - pmin) * ((bi + 1) / bins)
            mask = (proj >= lo - 0.01) & (proj <= hi + 0.01)
            sub = xy[mask] if np.any(mask) else xy
            spine.append(sub.mean(0))
        # Build crisp raised 3D gilt prism ridge along front (+z) and back (-z) faces
        for sgn in (1.0, -1.0):
            z_base = zc + sgn * 0.009
            z_peak = zc + sgn * 0.019
            for k in range(len(spine) - 1):
                p0, p1 = spine[k], spine[k + 1]
                d = p1 - p0
                ln = float(np.linalg.norm(d))
                if ln < 1e-4:
                    continue
                n2 = np.array([-d[1], d[0]]) / ln
                w = 0.011 if k < len(spine) - 2 else 0.007
                a0 = np.array([p0[0] - n2[0] * w, p0[1] - n2[1] * w, z_base])
                a1 = np.array([p0[0] + n2[0] * w, p0[1] + n2[1] * w, z_base])
                b0 = np.array([p1[0] - n2[0] * w * 0.78, p1[1] - n2[1] * w * 0.78, z_base])
                b1 = np.array([p1[0] + n2[0] * w * 0.78, p1[1] + n2[1] * w * 0.78, z_base])
                c0 = np.array([p0[0], p0[1], z_peak])
                c1 = np.array([p1[0], p1[1], z_peak])
                if sgn > 0:
                    add.quad('gold', a0, b0, c1, c0)
                    add.quad('gold', c0, c1, b1, a1)
                else:
                    add.quad('gold', b0, a0, c0, c1)
                    add.quad('gold', c1, c0, a1, b1)
            # Tip cap
            pt_end = spine[-1]
            add.gem_cabochon('gem', (pt_end[0], pt_end[1], z_base), (0, 0, sgn), 0.009, 0.009, 0.011, n=6)


def add_throne_moulding(add: PartAdder, V: np.ndarray, s_vert_stone: tuple[int, int]) -> None:
    """Add crisp gilt torus bead & lower step ring inside the existing lotus throne radius."""
    sv = V[s_vert_stone[0]:s_vert_stone[1]]
    if len(sv) == 0:
        return
    r_max = float(np.sqrt(sv[:, 0] ** 2 + sv[:, 2] ** 2).max())
    y_top = float(sv[:, 1].max())
    # Stay strictly inside existing footprint (r <= r_max - 0.03)
    add.torus('gold', (0.0, y_top - 0.008, 0.0), (0.0, 1.0, 0.0), r_max * 0.87, 0.009, n_maj=24, n_min=6)
    add.torus('gold', (0.0, 0.044, 0.0), (0.0, 1.0, 0.0), r_max * 0.96, 0.008, n_maj=24, n_min=6)


def punchup_statue(s: dict, V: np.ndarray, I: np.ndarray) -> PartAdder:
    add = PartAdder()
    sid = s['id']
    add_throne_moulding(add, V, (s['vert'][2], s['vert'][3]))

    if sid == 'flashing-eye':
        # 1. Sculpted twin-shoulder pauldron collars
        for sgn in (-1.0, 1.0):
            add_shoulder_pauldron(add, (sgn * 0.186, 1.615, -0.074), sgn)
        # 2. Ornate heliograph mirror bezels, inner rays, cardinal gems, lotus handle collars
        for sgn in (-1.0, 1.0):
            mc = np.array([sgn * 0.522, 2.063, -0.040])
            add.torus('gold', mc, (0, 0, 1), 0.098, 0.012, n_maj=16, n_min=6)
            add.torus('gold', mc, (0, 0, 1), 0.076, 0.006, n_maj=16, n_min=5)
            # Central faceted crystal lens boss on front & back
            for fz in (1.0, -1.0):
                add.gem_cabochon('gem', mc + np.array([0, 0, fz * 0.004]), (0, 0, fz), 0.034, 0.034, 0.016, n=10)
            # 4 cardinal cabochon gems around the mirror rim
            for k in range(4):
                ang = k * TAU / 4.0
                gc = mc + np.array([math.cos(ang) * 0.102, math.sin(ang) * 0.102, 0.009])
                add.gem_cabochon('gem', gc, (0, 0, 1), 0.013, 0.013, 0.012, n=6)
            # Lotus cup collar at base of mirror handle
            add.lathe(
                'gold',
                (sgn * 0.522, 1.925, -0.040),
                (0, 1, 0),
                [(0.014, 0.0), (0.028, 0.022), (0.018, 0.036)],
                n=10,
            )

    elif sid == 'history-monks':
        # 1. Prayer wheel: sculpted lotus flanges, vertical mantra ribs, gem studs, flywheel weight
        pw = np.array([-0.293, 0.902, 0.225])
        add.torus('gold', pw + np.array([0, 0.062, 0]), (0, 1, 0), 0.058, 0.009, n_maj=14, n_min=6)
        add.torus('gold', pw + np.array([0, -0.062, 0]), (0, 1, 0), 0.058, 0.009, n_maj=14, n_min=6)
        for k in range(6):
            ang = TAU * k / 6.0
            rx, rz = math.cos(ang) * 0.056, math.sin(ang) * 0.056
            add.box_oriented('gold', pw + np.array([rx, 0, rz]), (math.cos(ang), 0, math.sin(ang)), (0, 1, 0), (-math.sin(ang), 0, math.cos(ang)), 0.006, 0.055, 0.006)
            if k % 2 == 0:
                add.gem_cabochon('gem', pw + np.array([math.cos(ang) * 0.058, 0, math.sin(ang) * 0.058]), (math.cos(ang), 0, math.sin(ang)), 0.010, 0.014, 0.009, n=6)
        # Flywheel weight on short gold chain-bar
        add.box_oriented('gold', pw + np.array([-0.075, 0.01, 0.0]), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.022, 0.004, 0.004)
        add.gem_cabochon('gold', pw + np.array([-0.098, 0.01, 0.0]), (-1, 0, 0), 0.013, 0.013, 0.018, n=8)
        # 2. Chronicle tablet: raised gilt rim, corner studs, central enamel seal
        tb = np.array([0.130, 0.608, 0.257])
        for sx in (-0.066, 0.066):
            add.box_oriented('gold', tb + np.array([sx, 0.004, 0]), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.007, 0.008, 0.098)
        for sz in (-0.094, 0.094):
            add.box_oriented('gold', tb + np.array([0, 0.004, sz]), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.068, 0.008, 0.007)
        add.gem_cabochon('accent', tb + np.array([0, 0.004, 0]), (0, 1, 0), 0.032, 0.044, 0.008, n=8)
        add.gem_cabochon('gem', tb + np.array([0, 0.011, 0]), (0, 1, 0), 0.014, 0.018, 0.009, n=6)
        # 3. Anchor the 9 orbiting outer chronicle tablets to the Dharmachakra wheel halo
        #    (continuous gilt outer mandorla arch through all 9 tablet centers + 9 stepped radial struts)
        tab_ring = [
            np.array([-0.3874, 0.9125, -0.114], dtype=np.float64),
            np.array([-0.4155, 1.1128, -0.114], dtype=np.float64),
            np.array([-0.3465, 1.3028, -0.114], dtype=np.float64),
            np.array([-0.1961, 1.4381, -0.114], dtype=np.float64),
            np.array([ 0.0000, 1.4870, -0.114], dtype=np.float64),
            np.array([ 0.1961, 1.4381, -0.114], dtype=np.float64),
            np.array([ 0.3465, 1.3028, -0.114], dtype=np.float64),
            np.array([ 0.4155, 1.1128, -0.114], dtype=np.float64),
            np.array([ 0.3874, 0.9125, -0.114], dtype=np.float64),
        ]
        wheel_anchors = [
            np.array([-0.265, 0.960, -0.176], dtype=np.float64),
            np.array([-0.282, 1.070, -0.176], dtype=np.float64),
            np.array([-0.218, 1.235, -0.176], dtype=np.float64),
            np.array([-0.115, 1.298, -0.176], dtype=np.float64),
            np.array([ 0.000, 1.155, -0.176], dtype=np.float64),
            np.array([ 0.115, 1.298, -0.176], dtype=np.float64),
            np.array([ 0.218, 1.235, -0.176], dtype=np.float64),
            np.array([ 0.282, 1.070, -0.176], dtype=np.float64),
            np.array([ 0.265, 0.960, -0.176], dtype=np.float64),
        ]
        # Continuous curved gilt outer halo arch linking all 9 tablets smoothly
        arc_c = np.array([0.0, 1.063, -0.114], dtype=np.float64)
        for idx_t in range(len(tab_ring) - 1):
            p_a, p_b = tab_ring[idx_t], tab_ring[idx_t + 1]
            ra = math.hypot(p_a[0] - arc_c[0], p_a[1] - arc_c[1])
            rb = math.hypot(p_b[0] - arc_c[0], p_b[1] - arc_c[1])
            aa = math.atan2(p_a[1] - arc_c[1], p_a[0] - arc_c[0])
            ab = math.atan2(p_b[1] - arc_c[1], p_b[0] - arc_c[0])
            da = ab - aa
            if da > math.pi:
                da -= TAU
            elif da < -math.pi:
                da += TAU
            sub_pts = []
            for s_i in range(5):
                f = s_i / 4.0
                ang = aa + da * f
                rad = ra + (rb - ra) * f
                sub_pts.append(np.array([arc_c[0] + math.cos(ang) * rad, arc_c[1] + math.sin(ang) * rad, -0.114]))
            for s_i in range(len(sub_pts) - 1):
                add.tube_between('gold', sub_pts[s_i], sub_pts[s_i + 1], 0.011, 0.011, n=8, cap=True)
        # 9 radial gilt struts anchoring every tablet solidly into the Dharmachakra wheel rim/spoke
        for p_tab, p_wh in zip(tab_ring, wheel_anchors):
            add.tube_between('gold', p_wh, p_tab, 0.013, 0.009, n=8, cap=True)
            d_st = p_tab - p_wh
            d_st /= max(1e-6, float(np.linalg.norm(d_st)))
            add.torus('gold', p_wh + d_st * 0.012, d_st, 0.015, 0.005, n_maj=10, n_min=5)

    elif sid == 'beacon':
        # Held flame lamp: scalloped gilt bowl collar, bead drops, glowing inner jewel core
        fl = np.array([-0.269, 2.345, 0.006])
        add.torus('gold', fl, (0, 1, 0), 0.078, 0.010, n_maj=16, n_min=6)
        add.torus('gold', fl + np.array([0, -0.095, 0]), (0, 1, 0), 0.026, 0.008, n_maj=10, n_min=5)
        for k in range(6):
            ang = TAU * k / 6.0
            drop = fl + np.array([math.cos(ang) * 0.072, -0.016, math.sin(ang) * 0.072])
            add.gem_cabochon('gem', drop, (0, -1, 0), 0.009, 0.009, 0.018, n=6)
        add.gem_cabochon('gem', fl + np.array([0, 0.045, 0.025]), (0, 0.3, 0.95), 0.022, 0.034, 0.018, n=8)

    elif sid == 'viridian-thought':
        # Held tea bowl: gilt rim, foot collar, emerald/ruby lotus medallion on front
        bw = np.array([0.0, 0.521, 0.168])
        add.torus('gold', bw + np.array([0, 0.026, 0]), (0, 1, 0), 0.063, 0.006, n_maj=16, n_min=5)
        add.torus('gold', bw + np.array([0, -0.026, 0]), (0, 1, 0), 0.032, 0.006, n_maj=12, n_min=5)
        add.gem_cabochon('gem', bw + np.array([0, 0.002, 0.056]), (0, 0.2, 0.98), 0.014, 0.014, 0.011, n=8)
        add.torus('gold', bw + np.array([0, 0.002, 0.054]), (0, 0.2, 0.98), 0.017, 0.004, n_maj=10, n_min=5)

    elif sid == 'iridescent':
        # Held prism: delicate open gilt cage (top/bottom triangular bezels + 3 mullions + finial gems)
        pr = np.array([0.0, 1.341, 0.258])
        for dy in (-0.115, 0.115):
            add.torus('gold', pr + np.array([0, dy, 0]), (0, 1, 0), 0.074, 0.008, n_maj=3, n_min=6)
        for k in range(3):
            ang = math.radians(90) + TAU * k / 3.0
            rx, rz = math.cos(ang) * 0.072, math.sin(ang) * 0.072
            add.box_oriented('gold', pr + np.array([rx, 0, rz]), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.006, 0.125, 0.006)
        add.gem_cabochon('gem', pr + np.array([0, 0.220, 0]), (0, 1, 0), 0.016, 0.016, 0.024, n=6)
        add.gem_cabochon('gem', pr + np.array([0, -0.220, 0]), (0, -1, 0), 0.016, 0.016, 0.024, n=6)

    elif sid == 'azure-dream':
        # Held lotus: golden seed-pod core, amber gem heart, stem collar
        lt = np.array([0.0, 0.502, 0.136])
        add.lathe('gold', lt + np.array([0, -0.025, 0]), (0, 1, 0), [(0.016, 0.0), (0.028, 0.022), (0.022, 0.038)], n=10)
        add.gem_cabochon('gem', lt + np.array([0, 0.012, 0]), (0, 1, 0), 0.018, 0.018, 0.020, n=8)
        for k in range(6):
            ang = TAU * k / 6.0
            add.gem_cabochon('gold', lt + np.array([math.cos(ang) * 0.024, 0.014, math.sin(ang) * 0.024]), (math.cos(ang) * 0.4, 0.9, math.sin(ang) * 0.4), 0.005, 0.005, 0.012, n=5)

    elif sid == 'violet-storm':
        # 1. Twin-shoulder pauldron collars
        for sgn in (-1.0, 1.0):
            add_shoulder_pauldron(add, (sgn * 0.184, 1.588, -0.070), sgn)
        # 2. Crisp 3D beveled ridges on all 8 halo bolts + held bolt
        add_beveled_bolt_spines(add, V, I, s['tri'][3][0], s['tri'][3][1])
        # 3. Sword punch-up: central gilt fuller ridge, scrolled crossguard quillons + cabochons, grip collars, lotus pommel
        sw_z = 0.257
        # Blade central beveled fuller spine front & back
        for fz in (1.0, -1.0):
            add.box_oriented('gold', (0.0, 0.690, sw_z + fz * 0.007), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.008, 0.410, 0.005)
        # Crossguard scrolled quillons + center cabochon gem
        add.gem_cabochon('gem', (0.0, 1.210, sw_z + 0.018), (0, 0, 1), 0.020, 0.015, 0.014, n=8)
        for sx in (-1.0, 1.0):
            add.torus('gold', (sx * 0.132, 1.210, sw_z), (0, 0, 1), 0.022, 0.008, n_maj=10, n_min=5)
            add.gem_cabochon('gem', (sx * 0.132, 1.210, sw_z + 0.008), (0, 0, 1), 0.012, 0.012, 0.010, n=6)
        # Ribbed grip rings + lotus pommel finial
        for gy in (1.255, 1.315, 1.375):
            add.torus('gold', (0.0, gy, sw_z), (0, 1, 0), 0.021, 0.005, n_maj=10, n_min=5)
        add.torus('gold', (0.0, 1.440, sw_z), (0, 1, 0), 0.032, 0.007, n_maj=12, n_min=5)
        add.gem_cabochon('gem', (0.0, 1.472, sw_z), (0, 1, 0), 0.016, 0.016, 0.018, n=8)
        # 4. Bow punch-up: grip wrap, ferrules, and horn/gilt tip nocks
        bw = np.array([0.509, 1.859, 0.030])
        add.lathe('accent', bw + np.array([0, -0.055, 0]), (0, 1, 0), [(0.016, 0.0), (0.018, 0.055), (0.016, 0.110)], n=8)
        for dy in (-0.055, 0.055):
            add.torus('gold', bw + np.array([0, dy, 0]), (0, 1, 0), 0.018, 0.005, n_maj=10, n_min=5)
        for dy in (-0.375, 0.375):
            add.gem_cabochon('gold', (0.509, 1.859 + dy, -0.072), (0, 1 if dy > 0 else -1, -0.6), 0.012, 0.012, 0.028, n=6)

    elif sid == 'white-lily':
        # 1. Twin-shoulder pauldron collars
        add_shoulder_pauldron(add, (0.168, 1.535, -0.052), 1.0)
        add_shoulder_pauldron(add, (-0.188, 1.555, -0.020), -1.0)
        # 2. Physic jar: gilt shoulder girdle, neck collar, twin scrolled handles, lid finial gem
        jr = np.array([0.444, 1.819, -0.020])
        add.torus('gold', jr + np.array([0, 0.012, 0]), (0, 1, 0), 0.060, 0.007, n_maj=14, n_min=5)
        add.torus('gold', jr + np.array([0, 0.072, 0]), (0, 1, 0), 0.034, 0.006, n_maj=12, n_min=5)
        for sx in (-1.0, 1.0):
            add.torus('gold', jr + np.array([sx * 0.056, 0.025, 0]), (0, 0, 1), 0.022, 0.006, n_maj=10, n_min=5)
        add.gem_cabochon('gem', jr + np.array([0, 0.118, 0]), (0, 1, 0), 0.014, 0.014, 0.020, n=8)
        # 3. Held lily: sepal cup collar, gilt stamens & central pistil gem
        ly = np.array([-0.444, 1.815, -0.020])
        add.lathe('gold', ly + np.array([0, -0.030, 0]), (0, 1, 0), [(0.012, 0.0), (0.026, 0.028), (0.018, 0.042)], n=8)
        add.gem_cabochon('gem', ly + np.array([0, 0.045, 0]), (0, 1, 0), 0.013, 0.013, 0.022, n=6)
        for k in range(5):
            ang = TAU * k / 5.0
            add.box_oriented('gold', ly + np.array([math.cos(ang) * 0.016, 0.040, math.sin(ang) * 0.016]), (1, 0, 0), (0, 1, 0), (0, 0, 1), 0.003, 0.028, 0.003)

    return add


def clamp_to_bounds(pt: np.ndarray, mn: np.ndarray, mx: np.ndarray) -> np.ndarray:
    """Strictly clamp added detail vertices within existing statue (w, d, h) box."""
    return np.minimum(np.maximum(pt, mn + 1e-4), mx - 1e-4)


def repack_statue(s: dict, add: PartAdder, V: np.ndarray, I: np.ndarray) -> dict:
    mn, mx = V.min(0), V.max(0)
    vs: dict[tuple[int, int, int, int], int] = {}
    idx_out: list[int] = []
    groups: list[list[int]] = []

    def emit_tri(pi: int, p0: np.ndarray, p1: np.ndarray, p2: np.ndarray) -> None:
        tri = []
        for p in (p0, p1, p2):
            q = (pi, int(round(p[0] * Q)), int(round(p[1] * Q)), int(round(p[2] * Q)))
            if q not in vs:
                vs[q] = len(vs)
            tri.append(vs[q])
        if len(set(tri)) == 3:
            idx_out.extend(tri)

    for pi, pname in enumerate(PARTS):
        t_start = len(idx_out) // 3
        orig_t0, orig_tc = s['tri'][pi]
        for a, b, c in I[orig_t0:orig_t0 + orig_tc]:
            emit_tri(pi, V[a], V[b], V[c])
        for p0, p1, p2 in add.tris[pname]:
            emit_tri(
                pi,
                clamp_to_bounds(p0, mn, mx),
                clamp_to_bounds(p1, mn, mx),
                clamp_to_bounds(p2, mn, mx),
            )
        groups.append([t_start, len(idx_out) // 3 - t_start])

    assert len(vs) < 65536, f'{s["id"]} exceeded uint16 vertex cap: {len(vs)}'
    coords = [c for k in vs for c in k[1:]]
    assert max(abs(c) for c in coords) < 32767, f'{s["id"]} exceeded int16 coord range'
    pv = [0] * (len(PARTS) + 1)
    for k in vs:
        pv[k[0] + 1] += 1
    for i in range(len(PARTS)):
        pv[i + 1] += pv[i]

    v_b64 = base64.b64encode(struct.pack(f'<{len(coords)}h', *coords)).decode('ascii')
    i_b64 = base64.b64encode(struct.pack(f'<{len(idx_out)}H', *idx_out)).decode('ascii')
    out = dict(s)
    out['n'] = len(idx_out) // 3
    out['tri'] = groups
    out['vert'] = pv
    out['v'] = v_b64
    out['i'] = i_b64
    return out


def main() -> None:
    if '--from-git' in sys.argv:
        txt = subprocess.check_output(
            ['git', 'show', 'HEAD:kits/xanadu/extra/77a-xa-statue-cast.js'],
            cwd=ROOT,
            text=True,
            encoding='utf-8',
        )
    else:
        with open(TARGET, 'r', encoding='utf-8') as f:
            txt = f.read()
        if '// punched-up by settlements/xanadu/statues/punchup_prismatic.py' in txt:
            txt = subprocess.check_output(
                ['git', 'show', 'HEAD:kits/xanadu/extra/77a-xa-statue-cast.js'],
                cwd=ROOT,
                text=True,
                encoding='utf-8',
            )

    m = re.search(r'const XA_STATUES=\[\n(.*?)\n\];', txt, re.S)
    assert m, 'Could not locate XA_STATUES block in 77a-xa-statue-cast.js'
    rows = [json.loads(line.strip().rstrip(',')) for line in m.group(1).splitlines() if line.strip()]

    repacked = []
    for s in rows:
        V = np.frombuffer(base64.b64decode(s['v']), dtype='<i2').reshape(-1, 3).astype(np.float64) / Q
        I = np.frombuffer(base64.b64decode(s['i']), dtype='<u2').reshape(-1, 3)
        add = punchup_statue(s, V, I)
        ns = repack_statue(s, add, V, I)
        repacked.append(ns)
        print(f"  {ns['id']:18s} tris {s['n']:5d} -> {ns['n']:5d} (+{ns['n']-s['n']:4d})  verts {s['vert'][-1]:5d} -> {ns['vert'][-1]:5d}")

    body = '\n'.join(' ' + json.dumps(s, separators=(',', ':')) + ',' for s in repacked)
    new_txt = txt[:m.start(1)] + body + txt[m.end(1):]
    marker = '// punched-up by settlements/xanadu/statues/punchup_prismatic.py\n'
    if marker not in new_txt:
        new_txt = new_txt.replace('// prefix: xa\n', '// prefix: xa\n' + marker, 1)

    with open(TARGET, 'w', encoding='utf-8', newline='\n') as f:
        f.write(new_txt)
    print(f'Wrote {TARGET} ({os.path.getsize(TARGET) / 1024:.1f} KB)')


if __name__ == '__main__':
    main()
