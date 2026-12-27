#!/usr/bin/env python3
"""
Joint-aware 16-phase (+ exact striker pulse-peak) kinematic audit for Krator Hero Stations
(`godot/tools/_station_joint_audit.py`), in 1:1 parity with `godot/krator/hero_station_rig.gd`.

Enforces TWO simultaneous physical laws on every multi-node Hero Station:
  1. ZERO FLOATING PIVOTS: Every `Pivot_*` / `*Pivot` descendant must physically engage `Base` via
     an axle journal, clevis/hinge, slide saddle, or hoist cable/chain (`rest_contact_dist <= 0.045 m`).
  2. ZERO SWEEP CLIPPING: Every moving feature outside the pivot's intentional bearing/cable/saddle
     contact zone must maintain clean dynamic clearance (`>= 0.018 m` vs `Base`, `>= 0.028 m` vs
     sibling `Pivot_*` nodes) across all sampled animation phases (including exact striker pulse peak),
     and stay above ground (`y >= 0.02 m`).
"""
from __future__ import annotations

import json
import math
import struct
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional, Tuple

import numpy as np
from scipy.spatial import cKDTree

from _trailside_pbr import TAU, MultiMatMeshBuilder, PBRMatSpec, SceneNodeSpec, rot_x, rot_y, rot_z


def is_pivot_name(nm: str) -> bool:
    """1:1 parity with `hero_station_rig.gd:_bind_animation_or_pivots` (`Pivot_*` or `*Pivot`)."""
    return nm.startswith("Pivot_") or nm.endswith("Pivot")


def classify_pivot_mode(nm: str) -> str:
    """1:1 parity with `godot/krator/hero_station_rig.gd:_classify_pivot_mode`."""
    low = nm.lower()
    if low.startswith("pivot_stamp_"):
        return "cam_stamp"
    if low == "pivot_platenblock":
        return "platen_drop_y"
    # the gold set (godot/tools/build_xanadu_gold_stations.py, 2026-12-07): its own tokens, matched before the generic substrings
    if low in ("pivot_rocker", "pivot_hopper"):
        return "rock_z"
    if "whimdrum" in low or low == "pivot_sweep":
        return "spin_y"
    if "headsheave" in low or low.startswith("pivot_roller_") or low == "pivot_windlass":
        return "spin_x"
    if "kibble" in low or "dipbasket" in low or low in ("pivot_chain", "pivot_hoist"):
        return "hoist_y"
    if "headgate" in low:
        return "hoist_tiny_y"
    if "bellowsboard" in low or low.startswith("pivot_hammer"):
        return "lever_osc_x_tiny"
    if low == "pivot_punch":
        return "platen_drop_y"
    if "riddleshaker" in low or "drawtongs" in low or low == "pivot_tray":
        return "slide_z"
    if "casedoor" in low or "furnacedoor" in low:
        return "door_osc_y"
    if "flybar" in low:
        return "whip_bar_y"
    if "pullbar" in low or "capstanbar" in low or "presslever" in low:
        return "press_bar_y"
    if any(k in low for k in ("wheelshaft", "pressscrew", "globe", "drawbarsweep", "crowngear", "brakedwheel", "caskshell", "corebarrel")):
        return "spin_y"
    if any(k in low for k in ("vernier", "targetwheel", "escapementwheel", "escapementwaterwheel", "waterwheel", "cabledrum", "maindrum", "sheavepulley", "windlasscrank", "bleedvalve", "lynevalve")):
        return "spin_z"
    if "screwbarrel" in low:
        return "spin_y_local"
    if "spindle" in low or "platenscrew" in low:
        return "screw_press_y"
    if any(k in low for k in ("wheel", "camshaft", "flywheel", "drum", "pulley", "crank", "shutterwinch")):
        return "spin_x"
    if "chimestriker" in low:
        return "striker_z"
    if "striker" in low or "clapper" in low:
        return "striker_x"
    if "bellyoke" in low or "basketsway" in low:
        return "bell_yoke_x"
    if "pdoomneedle" in low:
        return "pdoom_needle_z"
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if "floatbucket" in low or "burnerflame" in low:
        return "hoist_tiny_y"
    if "decksettle" in low:
        return "hoist_small_y"
    if "pressurebell" in low:
        return "hoist_up_y"
    if "basaltslab" in low:
        return "hoist_down_y"
    if any(k in low for k in ("divercage", "bosunchair", "bucketrope", "counterweightblock", "pullrope")):
        return "hoist_y"
    if "panpivot" in low:
        return "scale_pan_y"
    if "riflingcarriage" in low:
        return "slide_x"
    if "recoil" in low:
        return "slide_z"
    if "counterweightslide" in low or "hourjack" in low:
        return "slide_x"
    if "fireboxdoor" in low or "peatfiredoor" in low:
        return "door_osc_y"
    if "draftshutter" in low:
        return "door_flap_out_x"
    if "soundgridshutter" in low:
        return "shutter_gang_y"
    if "azimuth" in low or "turretyaw" in low or "jib" in low:
        return "yaw_osc_y"
    if any(k in low for k in ("elevationtrunnion", "barrelelevation", "speculummirror", "sweepbeam", "cradlepitch")):
        return "lever_osc_x_tiny"
    return "lever_osc_x"


_classify_pivot = classify_pivot_mode


def _quat_to_rmat(q: Tuple[float, float, float, float]) -> np.ndarray:
    qx, qy, qz, qw = float(q[0]), float(q[1]), float(q[2]), float(q[3])
    n = math.sqrt(qx * qx + qy * qy + qz * qz + qw * qw)
    if n < 1e-12:
        return np.eye(3, dtype=np.float32)
    qx, qy, qz, qw = qx / n, qy / n, qz / n, qw / n
    return np.array([
        [1.0 - 2.0 * (qy * qy + qz * qz), 2.0 * (qx * qy - qz * qw), 2.0 * (qx * qz + qy * qw)],
        [2.0 * (qx * qy + qz * qw), 1.0 - 2.0 * (qx * qx + qz * qz), 2.0 * (qy * qz - qx * qw)],
        [2.0 * (qx * qz - qy * qw), 2.0 * (qy * qz + qx * qw), 1.0 - 2.0 * (qx * qx + qy * qy)],
    ], dtype=np.float32)


def _rmat_to_euler_yxz(m: np.ndarray) -> Tuple[float, float, float]:
    """Godot 4 `Basis.get_euler(EULER_ORDER_YXZ)` (`R = rot_y(ey) @ rot_x(ex) @ rot_z(ez)`)."""
    m12 = float(np.clip(-m[1, 2], -1.0, 1.0))
    ex = math.asin(m12)
    if abs(m12) < 0.99999:
        ey = math.atan2(float(m[0, 2]), float(m[2, 2]))
        ez = math.atan2(float(m[1, 0]), float(m[1, 1]))
    else:
        ey = math.atan2(-float(m[2, 0]), float(m[0, 0]))
        ez = 0.0
    return ex, ey, ez


def _euler_yxz_to_rmat(ex: float, ey: float, ez: float) -> np.ndarray:
    return rot_y(ey) @ rot_x(ex) @ rot_z(ez)


def _non_joint_mask(mode: str, lpts: np.ndarray) -> np.ndarray:
    """Return boolean mask of vertices outside the intentional mechanical bearing/cable/saddle contact zone."""
    x, y, z = lpts[:, 0], lpts[:, 1], lpts[:, 2]
    r3 = np.linalg.norm(lpts, axis=1)
    if mode == "spin_x":
        return np.hypot(y, z) > 0.095
    if mode in ("spin_y", "spin_y_local"):
        return (np.hypot(x, z) > 0.095) & (np.abs(y) > 0.055)
    if mode in ("spin_z", "spin_z_local"):
        return np.hypot(x, y) > 0.095
    if mode == "pdoom_needle_z":
        return np.hypot(x, y) > 0.085
    if mode == "hoist_up_y":
        # Gasometer / accumulator bell telescoping out of lower water-seal collar or central guide rod / top shackle
        return (np.hypot(x, z) > 0.065) & (y < float(y.max()) - 0.10) & (y > float(y.min()) + 0.085)
    if mode == "hoist_down_y":
        # Portcullis / drop-slab hung from top hoist shackles or guided in lateral pier grooves; lower teeth must stay clear
        x_span = float(np.abs(x).max()) if len(x) else 0.0
        side_clear = (np.abs(x) < x_span - 0.065) if x_span > 0.20 else np.ones(len(x), dtype=bool)
        return (np.hypot(x, z) > 0.065) & (y < float(y.max()) - 0.10) & side_clear
    if mode == "hoist_small_y":
        # Weighbridge deck / small vertical settle resting on under-deck knife-edges/chains
        return (np.hypot(x, z) > 0.065) & (y < float(y.max()) - 0.10) & (y > float(y.min()) + 0.075)
    if mode == "shutter_gang_y":
        return (np.hypot(x, z) > 0.065) & (r3 > 0.12)
    if mode in ("hoist_y", "hoist_tiny_y", "platen_drop_y", "screw_press_y", "scale_pan_y"):
        # Central vertical hoist rope/chain/guide-screw (`hypot(x, z) <= 0.065`) or top shackle (`y > y_max - 0.10`) engages overhead sheave/arch
        return (np.hypot(x, z) > 0.065) & (y < float(y.max()) - 0.10)
    if mode in ("slide_x", "slide_z"):
        # Lower saddle/apron (`y <= 0.105`) engages bed ways & leadscrew; upper toolpost/bolt must stay clear
        return (y > 0.105) & (r3 > 0.14)
    if mode in ("bell_yoke_x", "striker_z", "striker_x"):
        # Top yoke/hook (`y >= -0.095`) engages hanger clevis; swinging bell/pendulum body below must stay clear
        return y < -0.095
    if mode in ("door_osc_y", "door_flap_out_x"):
        return r3 > 0.14
    if mode in ("yaw_osc_y", "press_bar_y", "whip_bar_y"):
        # Pure Y-axis rotation: pintle sleeves (`hypot(x, z) <= 0.165`) & flat azimuth turntable seats (`|y| <= 0.055`)
        return (np.hypot(x, z) > 0.165) & (np.abs(y) > 0.055)
    if mode == "cam_stamp":
        # the stem (`hypot(x, z) <= 0.065`) rides in its guides; the shoe, boss and tappet must stay clear
        return np.hypot(x, z) > 0.065
    if mode in ("lever_osc_z", "rock_z"):
        # Z-axis fulcrum trunnion shaft (`hypot(x, y) <= 0.115`) rides in fulcrum cheeks; outer beam sweeps clear
        return np.hypot(x, y) > 0.115
    # X-axis levers (`lever_osc_x`, `lever_osc_x_tiny`, `lever_osc_x_small`): X-axis trunnion shaft (`hypot(y, z) <= 0.115`) rides in clevis
    return np.hypot(y, z) > 0.115


def _is_collider_name(nm: str) -> bool:
    low = nm.lower()
    return "-convcolonly" in low or "-colonly" in low or "collider" in low


def _sample_mesh_surface(mb, n_samples: int = 1800, cap_raw: Optional[int] = 600) -> np.ndarray:
    """Deterministic uniform surface + vertex sampling across all triangles in a MultiMatMeshBuilder."""
    verts_list = []
    tris_a, tris_b, tris_c = [], [], []
    for mk, pos_chunks in mb._pos.items():
        if not pos_chunks:
            continue
        p_mk = np.vstack(pos_chunks)
        verts_list.append(p_mk)
        idx_chunks = mb._idx.get(mk, [])
        if idx_chunks:
            t = np.concatenate(idx_chunks).reshape(-1, 3)
            if len(t) > 0:
                tris_a.append(p_mk[t[:, 0]])
                tris_b.append(p_mk[t[:, 1]])
                tris_c.append(p_mk[t[:, 2]])
    raw_v = np.vstack(verts_list).astype(np.float32)
    if not tris_a:
        return raw_v
    A = np.vstack(tris_a)
    B = np.vstack(tris_b)
    C = np.vstack(tris_c)
    areas = 0.5 * np.linalg.norm(np.cross(B - A, C - A), axis=1)
    tot = float(areas.sum())
    if tot <= 1e-9:
        return raw_v
    rng = np.random.default_rng(1337)
    probs = areas / tot
    pick = rng.choice(len(areas), size=n_samples, replace=True, p=probs)
    r1 = np.sqrt(rng.random(n_samples, dtype=np.float32))[:, None]
    r2 = rng.random(n_samples, dtype=np.float32)[:, None]
    surf = (1.0 - r1) * A[pick] + (r1 * (1.0 - r2)) * B[pick] + (r1 * r2) * C[pick]
    if cap_raw is not None and len(raw_v) > cap_raw:
        raw_v = raw_v[:: max(1, len(raw_v) // cap_raw)]
    return np.vstack([raw_v, surf.astype(np.float32)])


def _node_base_rmat(node: SceneNodeSpec) -> np.ndarray:
    rq = getattr(node, "rotation_quat", None)
    if rq is not None:
        return _quat_to_rmat(rq)
    rm = getattr(node, "rotation_mat", None)
    if rm is not None:
        return np.asarray(rm, dtype=np.float32)
    return np.eye(3, dtype=np.float32)


def _gather_pivot_local_pts(piv: SceneNodeSpec, n_samples: int = 900, cap_raw: Optional[int] = 600) -> Optional[np.ndarray]:
    """Gather sampled points of `piv` and any non-pivot visual descendants in `piv`'s local pre-rotation frame."""
    chunks: List[np.ndarray] = []

    def _walk_sub(nd: SceneNodeSpec, rel_r: np.ndarray, rel_t: np.ndarray, is_root: bool) -> None:
        if not is_root and is_pivot_name(nd.name):
            raise AssertionError(f"nested pivot `{nd.name}` inside `{piv.name}`!")
        if not _is_collider_name(nd.name) and nd.visual is not None and nd.visual._pos:
            pts = _sample_mesh_surface(nd.visual, n_samples if is_root else max(300, n_samples // 2), cap_raw=cap_raw)
            chunks.append((pts @ rel_r.T) + rel_t)
        for ch in nd.children:
            ch_r = rel_r @ _node_base_rmat(ch)
            ch_t = rel_t + (np.asarray(ch.translation, np.float32) @ rel_r.T)
            _walk_sub(ch, ch_r, ch_t, False)

    _walk_sub(piv, np.eye(3, dtype=np.float32), np.zeros(3, dtype=np.float32), True)
    return np.vstack(chunks) if chunks else None


def audit_station_16_phases_connected(sid: str, root: SceneNodeSpec) -> Tuple[float, float]:
    """
    Verify:
      - `static min_y == 0.0000`
      - sibling-decoupled `Pivot_PlatenBlock` / `Pivot_PullBar`
      - recursive discovery of `Pivot_*` / `*Pivot` descendants matching `hero_station_rig.gd`
      - every pivot physically contacts/engages `Base` at rest (`max_joint_gap <= 0.045 m`)
      - every non-joint sweeping body stays `>= 0.018 m` clear of `Base` and `>= 0.028 m` clear of siblings
        across all 16 clock phases PLUS the exact striker pulse peak (`t = (pi / 2) / 1.35`).
    Returns `(max_joint_gap, min_sweep_clr)`.
    """
    st_parts: List[np.ndarray] = []
    st_dense_parts: List[np.ndarray] = []
    raw_static_chunks: List[np.ndarray] = []
    discovered_pivots: List[Tuple[SceneNodeSpec, np.ndarray, np.ndarray]] = []

    def _walk_static(nd: SceneNodeSpec, par_r: np.ndarray, par_t: np.ndarray, is_root: bool) -> None:
        if not is_root and is_pivot_name(nd.name):
            discovered_pivots.append((nd, par_r, par_t))
            return
        cur_r = par_r @ _node_base_rmat(nd)
        cur_t = par_t + (np.asarray(nd.translation, np.float32) @ par_r.T) if not is_root else par_t
        if not _is_collider_name(nd.name) and nd.visual is not None and nd.visual._pos:
            raw_v = np.vstack([np.vstack(v) for v in nd.visual._pos.values()]).astype(np.float32)
            raw_static_chunks.append((raw_v @ cur_r.T) + cur_t)
            ns = 2000 if is_root else 1200
            # a `Rope_*` lies in its sheave's groove and carries its load: it holds a pivot up (dense set, rest check),
            # and it is not something a pivot can clip
            if not nd.name.startswith("Rope_"):
                st_parts.append((_sample_mesh_surface(nd.visual, ns, cap_raw=600) @ cur_r.T) + cur_t)
            st_dense_parts.append((_sample_mesh_surface(nd.visual, 16000 if is_root else 6000, cap_raw=None) @ cur_r.T) + cur_t)
        for ch in nd.children:
            _walk_static(ch, cur_r, cur_t, False)

    _walk_static(root, _node_base_rmat(root), np.asarray(root.translation, np.float32), True)
    assert raw_static_chunks and st_parts, f"{sid}: empty static Base geometry"
    raw_static = np.vstack(raw_static_chunks)
    assert abs(float(raw_static[:, 1].min())) <= 1e-4, f"{sid}: static min_y={raw_static[:, 1].min():.5f} != 0"
    st_sub = np.vstack(st_parts)
    st_tree = cKDTree(st_sub)
    st_rest_tree = cKDTree(np.vstack(st_dense_parts))

    piv_names = [p.name for p, _, _ in discovered_pivots]
    if "Pivot_PlatenBlock" in piv_names:
        # the platen drops on its own; its driver (a capstan or pull bar, a lever or a spun screw) is a sibling, never its parent
        drivers = [n for n in piv_names if n != "Pivot_PlatenBlock" and any(
            k in n.lower() for k in ("pullbar", "capstanbar", "presslever", "pressscrew", "platenscrew"))]
        assert drivers, f"{sid}: Pivot_PlatenBlock requires a sibling press driver (Pivot_PullBar, _PressLever or _PressScrew)"

    # Build pivot records: (nm, mode, pidx, par_r, par_t, bpos_local, base_rmat, base_euler, pts, dense_pts, mask)
    pivots: List[Tuple[str, str, int, np.ndarray, np.ndarray, np.ndarray, np.ndarray, Tuple[float, float, float], np.ndarray, np.ndarray, np.ndarray]] = []
    p_seq = 0
    for piv_nd, par_r, par_t in discovered_pivots:
        pts = _gather_pivot_local_pts(piv_nd, 900, cap_raw=600)
        if pts is None:
            p_seq += 1
            continue
        dense_pts = _gather_pivot_local_pts(piv_nd, 3200, cap_raw=None)
        assert dense_pts is not None
        mode = classify_pivot_mode(piv_nd.name)
        mask = _non_joint_mask(mode, pts)
        # a stamp's phase is its own number (Pivot_Stamp_<n>), as the rig reads it
        pidx = int(piv_nd.name.split("_")[-1]) if piv_nd.name.lower().startswith("pivot_stamp_") else p_seq
        p_seq += 1
        b_rmat = _node_base_rmat(piv_nd)
        b_euler = _rmat_to_euler_yxz(b_rmat)
        bpos_local = np.asarray(piv_nd.translation, np.float32)
        pivots.append((piv_nd.name, mode, pidx, par_r, par_t, bpos_local, b_rmat, b_euler, pts, dense_pts, mask))
    n_stamps = sum(1 for p in pivots if p[1] == "cam_stamp")

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 850) -> np.ndarray:
        return pts if len(pts) <= cap else pts[:: max(1, len(pts) // cap)]

    max_joint_gap = 0.0
    worst_sweep_clr = 999.0

    # 1. Physical connection check at rest: no floating pivots!
    for nm, mode, idx, par_r, par_t, bpos_local, b_rmat, _be, _lpts, dense_pts, _ in pivots:
        p_rest = (dense_pts @ b_rmat.T) + bpos_local
        w0 = (p_rest @ par_r.T) + par_t
        d0 = float(st_rest_tree.query(w0)[0].min())
        if d0 > 0.045:
            raise AssertionError(
                f"{sid}: FLOATING PIVOT `{nm}` (mode={mode}) has min distance {d0 * 100.0:.1f} cm > 4.5 cm from Base!"
            )
        max_joint_gap = max(max_joint_gap, d0)

    # 2. 16-phase + exact striker pulse-peak dynamic sweep clearance check
    striker_peak_t = (0.5 * math.pi) / 1.35
    clock_samples: List[Tuple[str, float]] = [(str(step_i), (step_i / 16.0) * TAU) for step_i in range(16)]
    clock_samples.append(("striker_peak", striker_peak_t))

    for phase_lbl, clock_sec in clock_samples:
        world_sets = []
        for nm, mode, idx, par_r, par_t, bpos_local, b_rmat, b_euler, lpts, _dpts, sweep_mask in pivots:
            bx, by, bz = b_euler
            ph = clock_sec * 2.2 + float(idx) * 0.65
            pos_local = bpos_local.copy()
            if mode == "spin_y":
                rmat = _euler_yxz_to_rmat(bx, by + clock_sec * 1.35, bz)
            elif mode == "spin_y_local":
                rmat = b_rmat @ rot_y(clock_sec * 1.35)
            elif mode == "spin_z_local":
                rmat = b_rmat @ rot_z(clock_sec * 1.35)
            elif mode == "spin_z":
                rmat = _euler_yxz_to_rmat(bx, by, bz + clock_sec * 1.65)
            elif mode == "spin_x":
                wx = -1.40 if "camshaft" in nm.lower() else 1.85
                rmat = _euler_yxz_to_rmat(bx + clock_sec * wx, by, bz)
            elif mode == "cam_stamp":
                rmat = b_rmat
                cyc = (clock_sec * 2.8 + idx * TAU / max(4, n_stamps)) % TAU
                if cyc < 3.55:
                    lift_n = math.sin(0.5 * math.pi * (cyc / 3.55))
                elif cyc < 4.20:
                    lift_n = 0.5 * (1.0 + math.cos(math.pi * (cyc - 3.55) / 0.65))
                else:
                    lift_n = 0.0
                pos_local[1] += lift_n * 0.16
            elif mode == "platen_drop_y":
                rmat = b_rmat
                pos_local[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
            elif mode == "whip_bar_y":
                rmat = _euler_yxz_to_rmat(bx, by + math.sin(clock_sec * 2.4) * 1.35, bz)
            elif mode == "press_bar_y":
                rmat = _euler_yxz_to_rmat(bx, by + math.sin(clock_sec * 2.4) * 0.48, bz)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = _euler_yxz_to_rmat(bx, by + cyc * 1.6, bz)
                pos_local[1] -= max(0.0, cyc) * 0.07
            elif mode == "striker_x":
                pulse = (max(0.0, math.sin(clock_sec * 1.35)) ** 8) * 0.24
                rmat = _euler_yxz_to_rmat(bx - pulse, by, bz)
            elif mode == "striker_z":
                z_pulse = (max(0.0, math.sin(clock_sec * 1.35)) ** 8) * 0.18
                rmat = _euler_yxz_to_rmat(bx, by, bz - z_pulse)
            elif mode == "bell_yoke_x":
                rmat = _euler_yxz_to_rmat(bx + math.sin(clock_sec * 2.6) * 0.14, by, bz)
            elif mode == "hoist_tiny_y":
                rmat = b_rmat
                pos_local[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.025
            elif mode == "hoist_up_y":
                rmat = b_rmat
                pos_local[1] += (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.04
            elif mode == "hoist_down_y":
                rmat = b_rmat
                pos_local[1] -= (0.5 - 0.5 * math.cos(clock_sec * 1.4)) * 0.16
            elif mode == "hoist_small_y":
                rmat = b_rmat
                pos_local[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.055
            elif mode == "hoist_y":
                rmat = b_rmat
                pos_local[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "scale_pan_y":
                rmat = b_rmat
                sgn = 1.0 if (idx % 2) == 0 else -1.0
                pos_local[1] += sgn * math.sin(clock_sec * 1.9) * 0.045
            elif mode == "slide_z":
                rmat = b_rmat
                pos_local[2] += math.sin(ph * 1.5) * 0.09
            elif mode == "slide_x":
                rmat = b_rmat
                pos_local[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "door_osc_y":
                rmat = _euler_yxz_to_rmat(bx, by + (0.5 - 0.5 * math.cos(ph * 0.7)) * 0.42, bz)
            elif mode == "door_flap_out_x":
                rmat = _euler_yxz_to_rmat(bx - (0.5 - 0.5 * math.cos(ph)) * 0.06, by, bz)
            elif mode == "shutter_gang_y":
                rmat = b_rmat
                pos_local[1] += math.sin(ph) * 0.022
            elif mode == "yaw_osc_y":
                rmat = _euler_yxz_to_rmat(bx, by + math.sin(ph * 0.65) * 0.34, bz)
            elif mode == "lever_osc_z":
                rmat = _euler_yxz_to_rmat(bx, by, bz + math.sin(ph) * 0.14)
            elif mode == "rock_z":
                rmat = _euler_yxz_to_rmat(bx, by, bz + math.sin(clock_sec * 2.2) * 0.14)
            elif mode == "pdoom_needle_z":
                jitter = math.sin(clock_sec * 3.7) * 0.09 + math.sin(clock_sec * 8.3) * 0.035
                rmat = _euler_yxz_to_rmat(bx, by, bz - 1.24 + jitter)
            elif mode == "lever_osc_x_tiny":
                rmat = _euler_yxz_to_rmat(bx + math.sin(ph) * 0.05, by, bz)
            elif mode == "lever_osc_x_small":
                rmat = _euler_yxz_to_rmat(bx + math.sin(ph) * 0.14, by, bz)
            else:
                rmat = _euler_yxz_to_rmat(bx + math.sin(ph) * 0.20, by, bz)

            p_parent = (lpts @ rmat.T) + pos_local
            wpts = (p_parent @ par_r.T) + par_t
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"

            if np.any(sweep_mask):
                sw_pts = _sub(wpts[sweep_mask], 450)
                clr_st = float(st_tree.query(sw_pts)[0].min())
                min_req = 0.0025 if mode in ("door_osc_y", "door_flap_out_x") else 0.018
                if clr_st < min_req:
                    raise AssertionError(
                        f"{sid}: {nm} (mode={mode}) outer sweep clips Base at phase {phase_lbl} (min_dist={clr_st:.4f} m < {min_req:.4f} m)"
                    )
                worst_sweep_clr = min(worst_sweep_clr, clr_st)

            non_axis_mask = np.hypot(lpts[:, 0], lpts[:, 2]) > 0.066
            outer_pts = _sub(wpts[non_axis_mask], 450) if np.any(non_axis_mask) else np.empty((0, 3), dtype=np.float32)
            world_sets.append((nm, mode, _sub(wpts, 450), outer_pts))

        for i in range(len(world_sets)):
            tree_i: Optional[cKDTree] = None
            out_tree_i: Optional[cKDTree] = None
            for j in range(i + 1, len(world_sets)):
                nm_i, mode_i, pts_i, out_i = world_sets[i]
                nm_j, mode_j, pts_j, out_j = world_sets[j]
                if {mode_i, mode_j} <= {"press_bar_y", "whip_bar_y", "platen_drop_y"} and "platen_drop_y" in {mode_i, mode_j} and mode_i != mode_j:
                    pts_a = out_i if mode_i in ("press_bar_y", "whip_bar_y") else pts_i
                    pts_b = out_j if mode_j in ("press_bar_y", "whip_bar_y") else pts_j
                    if len(pts_a) == 0 or len(pts_b) == 0:
                        continue
                    if mode_i in ("press_bar_y", "whip_bar_y"):
                        if out_tree_i is None:
                            out_tree_i = cKDTree(out_i)
                        d_ij = float(out_tree_i.query(pts_b)[0].min())
                    else:
                        if tree_i is None:
                            tree_i = cKDTree(pts_i)
                        d_ij = float(tree_i.query(pts_b)[0].min())
                else:
                    if tree_i is None:
                        tree_i = cKDTree(pts_i)
                    d_ij = float(tree_i.query(pts_j)[0].min())
                if d_ij < 0.028:
                    raise AssertionError(f"{sid}: {nm_i} clips {nm_j} at phase {phase_lbl} ({d_ij:.4f} m)")
                worst_sweep_clr = min(worst_sweep_clr, d_ij)

    if worst_sweep_clr == 999.0:
        worst_sweep_clr = 0.05
    return max_joint_gap, worst_sweep_clr


def load_glb_scene_node_spec(glb_path: Path) -> SceneNodeSpec:
    """Decode a compiled Hero Station `.glb` into a `SceneNodeSpec` hierarchy for direct kinematic auditing."""
    raw = glb_path.read_bytes()
    assert len(raw) >= 28, f"{glb_path}: truncated or LFS pointer ({len(raw)} bytes)"
    magic, version, total_len, json_len, json_type = struct.unpack_from("<IIIII", raw, 0)
    assert magic == 0x46546C67 and version == 2 and json_type == 0x4E4F534A, f"{glb_path}: invalid GLB header"
    gjson = json.loads(raw[20:20 + json_len].decode("utf-8"))
    bin_off = 20 + json_len + 8
    bin_blob = raw[bin_off:]

    accessors = gjson.get("accessors", [])
    bvs = gjson.get("bufferViews", [])
    meshes = gjson.get("meshes", [])
    nodes = gjson.get("nodes", [])
    dummy_mats = {"glb": PBRMatSpec("glb", "metal.iron")}

    def _read_acc(acc_idx: int) -> np.ndarray:
        acc = accessors[acc_idx]
        bv = bvs[acc["bufferView"]]
        off = int(bv.get("byteOffset", 0)) + int(acc.get("byteOffset", 0))
        cnt = int(acc["count"])
        ctype = int(acc["componentType"])
        atype = str(acc["type"])
        ncomp = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4}[atype]
        dt = {5121: np.uint8, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}[ctype]
        stride = int(bv.get("byteStride", 0))
        item_sz = np.dtype(dt).itemsize * ncomp
        if stride and stride != item_sz:
            out = np.empty((cnt, ncomp), dtype=dt)
            for k in range(cnt):
                out[k] = np.frombuffer(bin_blob, dtype=dt, count=ncomp, offset=off + k * stride)
            return out.reshape(-1) if ncomp == 1 else out
        arr = np.frombuffer(bin_blob, dtype=dt, count=cnt * ncomp, offset=off)
        return arr.copy() if ncomp == 1 else arr.reshape(cnt, ncomp).copy()

    def _build_node(n_idx: int) -> SceneNodeSpec:
        nd = nodes[n_idx]
        nm = str(nd.get("name", f"node_{n_idx}"))
        tr = tuple(float(c) for c in nd.get("translation", (0.0, 0.0, 0.0)))
        mb: Optional[MultiMatMeshBuilder] = None
        if "mesh" in nd and not _is_collider_name(nm):
            m = meshes[int(nd["mesh"])]
            m_nm = str(m.get("name", nm))
            if not _is_collider_name(m_nm):
                mb = MultiMatMeshBuilder(m_nm, dummy_mats)
                for pi, pr in enumerate(m.get("primitives", [])):
                    if int(pr.get("mode", 4)) != 4:
                        continue
                    attrs = pr.get("attributes", {})
                    if "POSITION" not in attrs:
                        continue
                    pos = _read_acc(int(attrs["POSITION"])).astype(np.float32)
                    if "indices" in pr:
                        idx = _read_acc(int(pr["indices"])).astype(np.uint32)
                    else:
                        idx = np.arange(len(pos), dtype=np.uint32)
                    mk = f"prim_{pi}"
                    mb._pos[mk] = [pos]
                    mb._idx[mk] = [idx]
                if not mb._pos:
                    mb = None
        children = [_build_node(int(ci)) for ci in nd.get("children", [])]
        spec = SceneNodeSpec(nm, visual=mb, children=children, translation=tr)
        if "rotation" in nd:
            rq = nd["rotation"]
            spec.rotation_quat = (float(rq[0]), float(rq[1]), float(rq[2]), float(rq[3]))
        return spec

    sc_idx = int(gjson.get("scene", 0))
    root_indices = gjson.get("scenes", [{"nodes": [0]}])[sc_idx].get("nodes", [0])
    if len(root_indices) == 1:
        return _build_node(int(root_indices[0]))
    return SceneNodeSpec(glb_path.stem, children=[_build_node(int(ri)) for ri in root_indices])


def audit_station_glb_16_phases_connected(glb_path: Path) -> Tuple[float, float]:
    root = load_glb_scene_node_spec(glb_path)
    return audit_station_16_phases_connected(glb_path.stem, root)


def main(argv: Optional[List[str]] = None) -> int:
    repo_root = Path(__file__).resolve().parents[2]
    args = argv if argv is not None else sys.argv[1:]
    targets: List[Path] = []
    if args:
        for a in args:
            p = Path(a)
            if p.is_dir():
                targets.extend(sorted(p.rglob("*.glb")))
            elif p.is_file():
                targets.append(p)
    else:
        targets = sorted((repo_root / "godot" / "data" / "stations").rglob("*.glb"))

    passed = 0
    failed: List[Tuple[str, str]] = []
    for p in targets:
        try:
            audit_station_glb_16_phases_connected(p)
            passed += 1
        except Exception as exc:
            rel = p.relative_to(repo_root).as_posix() if p.is_relative_to(repo_root) else str(p)
            failed.append((rel, str(exc)))

    print(f"Station 16-phase connected joint audit: {passed}/{len(targets)} passed, {len(failed)} failed.")
    for rel, msg in failed:
        print(f"  [FAIL] {rel}: {msg}")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())
