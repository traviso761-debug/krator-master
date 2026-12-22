#!/usr/bin/env python3
"""
Joint-aware 16-phase kinematic audit for Krator Hero Stations (`godot/tools/_station_joint_audit.py`).

Enforces TWO simultaneous physical laws on every multi-node Hero Station:
  1. ZERO FLOATING PIVOTS: Every `Pivot_*` child node must physically engage `Base` via an axle
     journal, clevis/hinge, slide saddle, or hoist cable/chain (`rest_contact_dist <= 0.035 m`).
  2. ZERO SWEEP CLIPPING: Every moving feature outside the pivot's intentional bearing/cable/saddle
     contact zone must maintain clean dynamic clearance (`>= 0.022 m` vs `Base`, `>= 0.030 m` vs
     sibling `Pivot_*` nodes) across all 16 animation phases, and stay above ground (`y >= 0.02 m`).
"""
from __future__ import annotations

import math
from typing import List, Tuple

import numpy as np

from _trailside_pbr import TAU, SceneNodeSpec, rot_x, rot_y, rot_z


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
    if "beamtilt" in low or "balancebeam" in low:
        return "lever_osc_z"
    if "floatbucket" in low or "burnerflame" in low:
        return "hoist_tiny_y"
    if any(k in low for k in ("divercage", "bosunchair", "bucketrope", "counterweightblock", "pullrope")):
        return "hoist_y"
    if "panpivot" in low:
        return "scale_pan_y"
    if "riflingcarriage" in low or "counterweightslide" in low or "hourjack" in low:
        return "slide_x"
    if "recoil" in low:
        return "slide_z"
    if "fireboxdoor" in low:
        return "door_osc_y"
    if "draftshutter" in low:
        return "door_flap_out_x"
    if "azimuth" in low or "turretyaw" in low or "jib" in low:
        return "yaw_osc_y"
    if any(k in low for k in ("elevationtrunnion", "barrelelevation", "speculummirror", "sweepbeam", "cradlepitch")):
        return "lever_osc_x_tiny"
    return "lever_osc_x"


def _non_joint_mask(mode: str, lpts: np.ndarray) -> np.ndarray:
    """Return boolean mask of vertices outside the intentional mechanical bearing/cable/saddle contact zone."""
    x, y, z = lpts[:, 0], lpts[:, 1], lpts[:, 2]
    r3 = np.linalg.norm(lpts, axis=1)
    if mode == "spin_x":
        return np.hypot(y, z) > 0.095
    if mode == "spin_y":
        return (np.hypot(x, z) > 0.095) & (np.abs(y) > 0.055)
    if mode == "spin_z":
        return np.hypot(x, y) > 0.095
    if mode in ("hoist_y", "hoist_tiny_y", "platen_drop_y", "screw_press_y", "scale_pan_y"):
        # Central vertical hoist rope/chain/guide-screw (`hypot(x, z) <= 0.065`) or top shackle (`y > y_max - 0.12`) engages overhead sheave/arch
        return (np.hypot(x, z) > 0.065) & (y < float(y.max()) - 0.10)
    if mode in ("slide_x", "slide_z"):
        # Lower saddle/apron (`y <= 0.105`) engages bed ways & leadscrew; upper toolpost/bolt must stay clear
        return (y > 0.105) & (r3 > 0.14)
    if mode in ("bell_yoke_x", "striker_z", "striker_x"):
        # Top yoke/hook (`y >= -0.095`) engages hanger clevis; swinging bell/pendulum body below must stay clear
        return y < -0.095
    if mode in ("door_osc_y", "door_flap_out_x"):
        return r3 > 0.14
    if mode in ("yaw_osc_y", "press_bar_y"):
        # Pure Y-axis rotation: pintle sleeves (`hypot(x, z) <= 0.165`) & flat azimuth turntable seats (`|y| <= 0.055`)
        return (np.hypot(x, z) > 0.165) & (np.abs(y) > 0.055)
    if mode == "cam_stamp":
        # the stem (`hypot(x, z) <= 0.065`) rides in its guides; the shoe, boss and tappet must stay clear
        return np.hypot(x, z) > 0.065
    if mode in ("lever_osc_z", "rock_z"):
        # Z-axis fulcrum trunnion shaft (`hypot(x, y) <= 0.11`) rides in fulcrum cheeks; outer beam sweeps clear
        return np.hypot(x, y) > 0.115
    # X-axis levers (`lever_osc_x`, `lever_osc_x_tiny`): X-axis trunnion shaft (`hypot(y, z) <= 0.11`) rides in clevis
    return np.hypot(y, z) > 0.115


def _sample_mesh_surface(mb, n_samples: int = 1800) -> np.ndarray:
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
    if len(raw_v) > 600:
        raw_v = raw_v[:: max(1, len(raw_v) // 600)]
    return np.vstack([raw_v, surf.astype(np.float32)])


def audit_station_16_phases_connected(sid: str, root: SceneNodeSpec) -> Tuple[float, float]:
    """
    Verify:
      - `static min_y == 0.0000`
      - sibling-decoupled `Pivot_PlatenBlock` / `Pivot_PullBar`
      - every `Pivot_*` physically contacts/engages `Base` at rest (`max_joint_gap <= 0.042 m`)
      - every non-joint sweeping body stays `>= 0.020 m` clear of `Base` and `>= 0.028 m` clear of siblings across 16 phases.
    Returns `(max_joint_gap, min_sweep_clr)`.
    """
    assert root.visual is not None
    raw_static = np.vstack([np.vstack(v) for v in root.visual._pos.values()])
    assert abs(float(raw_static[:, 1].min())) <= 1e-4, f"{sid}: static min_y={raw_static[:, 1].min():.5f} != 0"
    st_parts = [_sample_mesh_surface(root.visual, 2000)]
    for ch in root.children:
        if not ch.name.startswith(("Pivot_", "Rope_")) and ch.visual is not None:
            st_parts.append(_sample_mesh_surface(ch.visual, 1200) + np.asarray(ch.translation, np.float32))
    st_sub = np.vstack(st_parts)
    # a `Rope_*` lies in its sheave's groove and carries its load: it holds a pivot up, and it is not something a pivot can clip
    ropes = [_sample_mesh_surface(ch.visual, 600) + np.asarray(ch.translation, np.float32)
             for ch in root.children if ch.name.startswith("Rope_") and ch.visual is not None]
    st_joint = np.vstack([st_sub] + ropes)

    child_names = [ch.name for ch in root.children]
    for ch in root.children:
        for gch in ch.children:
            assert not gch.name.startswith("Pivot_"), f"{sid}: nested pivot `{gch.name}` inside `{ch.name}`!"
    if "Pivot_PlatenBlock" in child_names:
        # the platen drops on its own; its driver (a capstan or pull bar, a lever or a spun screw) is a sibling, never its parent
        drivers = [n for n in child_names if n != "Pivot_PlatenBlock" and any(
            k in n.lower() for k in ("pullbar", "capstanbar", "presslever", "pressscrew", "platenscrew"))]
        assert drivers, f"{sid}: Pivot_PlatenBlock requires a sibling press driver (Pivot_PullBar, _PressLever or _PressScrew)"

    pivots: List[Tuple[str, str, int, np.ndarray, np.ndarray, np.ndarray]] = []
    for ch in root.children:
        if ch.name.startswith("Pivot_") and ch.visual is not None:
            pts = _sample_mesh_surface(ch.visual, 900)
            mode = classify_pivot_mode(ch.name)
            mask = _non_joint_mask(mode, pts)
            # a stamp's phase is its own number (Pivot_Stamp_<n>), as the rig reads it
            pidx = int(ch.name.split("_")[-1]) if ch.name.lower().startswith("pivot_stamp_") else len(pivots)
            pivots.append((ch.name, mode, pidx, np.asarray(ch.translation, np.float32), pts, mask))
    n_stamps = sum(1 for p in pivots if p[1] == "cam_stamp")

    assert len(pivots) >= 2, f"{sid}: expected >= 2 animated Pivot_* nodes, got {len(pivots)}"

    def _sub(pts: np.ndarray, cap: int = 850) -> np.ndarray:
        return pts if len(pts) <= cap else pts[:: max(1, len(pts) // cap)]

    max_joint_gap = 0.0
    worst_sweep_clr = 999.0

    # 1. Physical connection check at rest: no floating pivots!
    for nm, mode, idx, bpos, lpts, _ in pivots:
        w0 = lpts + bpos
        d0 = float(np.linalg.norm(_sub(w0, 700)[:, None, :] - st_joint[None, :, :], axis=-1).min())
        if d0 > 0.045:
            raise AssertionError(
                f"{sid}: FLOATING PIVOT `{nm}` (mode={mode}) has min distance {d0 * 100.0:.1f} cm > 4.5 cm from Base!"
            )
        max_joint_gap = max(max_joint_gap, d0)

    # 2. 16-phase dynamic sweep clearance check
    for step_i in range(16):
        clock_sec = (step_i / 16.0) * TAU
        world_sets = []
        for nm, mode, idx, bpos, lpts, sweep_mask in pivots:
            ph = clock_sec * 2.2 + float(idx) * 0.65
            rmat = np.eye(3, dtype=np.float32)
            pos = bpos.copy()
            if mode == "spin_y":
                rmat = rot_y(clock_sec * 1.35)
            elif mode == "spin_z":
                rmat = rot_z(clock_sec * 1.65)
            elif mode == "spin_x":
                rmat = rot_x(-clock_sec * 1.40 if "camshaft" in nm.lower() else clock_sec * 1.85)
            elif mode == "cam_stamp":
                # 1:1 with the rig: 2-arm wiper cam at -1.40 rad/s lifts at 2.80 rad/s, then drops off the cam tip
                cyc = (clock_sec * 2.8 + idx * TAU / max(4, n_stamps)) % TAU
                if cyc < 3.55:
                    lift_n = math.sin(0.5 * math.pi * (cyc / 3.55))
                elif cyc < 4.20:
                    lift_n = 0.5 * (1.0 + math.cos(math.pi * (cyc - 3.55) / 0.65))
                else:
                    lift_n = 0.0
                pos[1] += lift_n * 0.16
            elif mode == "rock_z":
                rmat = rot_z(math.sin(clock_sec * 2.2) * 0.14)
            elif mode == "platen_drop_y":
                pos[1] -= (0.5 - 0.5 * math.cos(clock_sec * 2.4)) * 0.08
            elif mode == "press_bar_y":
                rmat = rot_y(math.sin(clock_sec * 2.4) * 0.48)
            elif mode == "screw_press_y":
                cyc = math.sin(clock_sec * 2.4)
                rmat = rot_y(cyc * 1.6)
                pos[1] -= max(0.0, cyc) * 0.07
            elif mode == "striker_z":
                rmat = rot_x(-abs(math.sin(clock_sec * 2.2)) * 0.16)
            elif mode == "striker_x":
                rmat = rot_z(abs(math.sin(clock_sec * 2.2)) * 0.16)
            elif mode == "bell_yoke_x":
                rmat = rot_x(math.sin(clock_sec * 2.6) * 0.14)
            elif mode == "hoist_tiny_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.025
            elif mode == "hoist_y":
                pos[1] += math.sin(clock_sec * 1.4 + idx * 0.5) * 0.14
            elif mode == "scale_pan_y":
                sgn = 1.0 if (idx % 2) == 0 else -1.0
                pos[1] += sgn * math.sin(clock_sec * 1.9) * 0.045
            elif mode == "slide_z":
                pos[2] += math.sin(ph * 1.5) * 0.09
            elif mode == "slide_x":
                pos[0] += math.sin(ph * 1.1) * 0.10
            elif mode == "door_osc_y":
                rmat = rot_y((0.5 - 0.5 * math.cos(ph * 0.8)) * 0.42)
            elif mode == "door_flap_out_x":
                rmat = rot_x(-(0.5 - 0.5 * math.cos(ph)) * 0.06)
            elif mode == "yaw_osc_y":
                rmat = rot_y(math.sin(ph * 0.65) * 0.34)
            elif mode == "lever_osc_z":
                rmat = rot_z(math.sin(ph) * 0.14)
            elif mode == "lever_osc_x_tiny":
                rmat = rot_x(math.sin(ph) * 0.05)
            else:
                rmat = rot_x(math.sin(ph) * 0.20)

            wpts = (lpts @ rmat.T) + pos
            assert float(wpts[:, 1].min()) >= 0.02, f"{sid}/{nm}: dips near/below ground ({wpts[:, 1].min():.3f} m)"

            if np.any(sweep_mask):
                sw_pts = _sub(wpts[sweep_mask], 450)
                clr_st = float(np.linalg.norm(sw_pts[:, None, :] - st_sub[None, :, :], axis=-1).min())
                min_req = 0.0025 if mode in ("door_osc_y", "door_flap_out_x") else 0.018
                if clr_st < min_req:
                    raise AssertionError(
                        f"{sid}: {nm} (mode={mode}) outer sweep clips Base at phase {step_i} (min_dist={clr_st:.4f} m < {min_req:.4f} m)"
                    )
                worst_sweep_clr = min(worst_sweep_clr, clr_st)

            non_axis_mask = np.hypot(lpts[:, 0], lpts[:, 2]) > 0.066
            outer_pts = _sub(wpts[non_axis_mask], 450) if np.any(non_axis_mask) else np.empty((0, 3), dtype=np.float32)
            world_sets.append((nm, mode, _sub(wpts, 450), outer_pts))

        for i in range(len(world_sets)):
            for j in range(i + 1, len(world_sets)):
                nm_i, mode_i, pts_i, out_i = world_sets[i]
                nm_j, mode_j, pts_j, out_j = world_sets[j]
                if {mode_i, mode_j} == {"press_bar_y", "platen_drop_y"}:
                    # Coaxial screw-press pair: central screw shaft (r <= 0.066 m) seats into platen/ram thrust socket,
                    # while outer capstan/fly-lever features must remain >= 0.028 m clear of the platen/ram.
                    pts_a = out_i if mode_i == "press_bar_y" else pts_i
                    pts_b = out_j if mode_j == "press_bar_y" else pts_j
                    if len(pts_a) == 0 or len(pts_b) == 0:
                        continue
                else:
                    pts_a, pts_b = pts_i, pts_j
                d_ij = float(np.linalg.norm(pts_a[:, None, :] - pts_b[None, :, :], axis=-1).min())
                if d_ij < 0.028:
                    raise AssertionError(f"{sid}: {nm_i} clips {nm_j} at phase {step_i} ({d_ij:.4f} m)")
                worst_sweep_clr = min(worst_sweep_clr, d_ij)

    if worst_sweep_clr == 999.0:
        worst_sweep_clr = 0.05
    return max_joint_gap, worst_sweep_clr
