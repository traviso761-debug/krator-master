#!/usr/bin/env python3
"""
godot/tools/build_eternian_character_clips.py
Deterministic 100%-Procedural Character Clip, Activity & Fighter Profile Builder for Subagent E6:

  1. Synthesizes 16 procedural character clips across `mpfb_male` & `mpfb_female` (`mpfb_giant` inherits male):
     - `eternian_closed_eye_reverence_bow`
     - `eternian_proxy_behind_screen_edict`
     - `eternian_calling_visor_commune`
     - `eternian_brush_register_scroll`
     - `eternian_load_pneumatic_capsule`
     - `eternian_tea_ceremony_sip`         (`face.at = "sip"`)
     - `lux_turn_celadon_wheel`
     - `farside_gaff_lung_octopus`
     - `hayrant_inau_shaving_prayer`
     - `hayrant_repeating_crossbow_burst`
     - `battered_chisel_door_lintel`
     - `battered_pull_tsunami_hoist_lever`
     - `valley_ghoul_shambling_lunge`
     - `cyberlich_float_manifold_cast`
     - `yusar_surgical_arm_calibration`
     - `farport_visitor_click_salute`

  2. Appends/updates all 16 binary glTF animations (`0` broken tracks, exact quaternion continuity & loop closure)
     in `godot/data/characters/pieces/mpfb_{male,female}/anims.glb`, updates `skeleton.json` (`mpfb_male`,
     `mpfb_female`, `mpfb_giant`), and appends metadata into `godot/data/characters/clips.json`.

  3. Wires `by_people` overrides for `eternian`, `battered_isle`, `hayrant`, `yusar`, `ancients_valley`,
     `valley_mutants`, `cyberliches`, and `cyber_liches` in `godot/data/characters/activities.json` using
     `etn_celadon_tea_cup`, `etn_tone_champagne_flute`, `etn_steamed_rice_bun`, `farside_dried_wineweed_kelp_roll`,
     `hayrant_millet_garlic_skewer`, `hayrant_buckwheat_beer_kaen_mug`.

  4. Appends 6 fighter profiles (`eternian_sanctum_jian_paladin`, `eternian_censor_halberdier`,
     `hayrant_crossbow_warden`, `battered_lugger_corsair`, `yusar_carcosa_shock_monk`, and
     `wheel_fourarm_cyberlich` using `fourarm_choreography`) + combat exchange links in
     `godot/data/characters/combat-links.json`.
"""

from __future__ import annotations

import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Any, Callable, Dict, List, Tuple

os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
os.environ.setdefault("OMP_NUM_THREADS", "1")

import numpy as np

REPO_ROOT = Path(__file__).resolve().parents[2]
CM_TOOLS = REPO_ROOT / "core" / "charactermodels" / "tools"
if str(CM_TOOLS) not in sys.path:
    sys.path.insert(0, str(CM_TOOLS))

import glbio
import make_pieces as mp
import trade_clips as tc

CHARS_DIR = REPO_ROOT / "godot" / "data" / "characters"
CLIPS_JSON = CHARS_DIR / "clips.json"
ACTIVITIES_JSON = CHARS_DIR / "activities.json"
COMBAT_LINKS_JSON = CHARS_DIR / "combat-links.json"


# ==============================================================================
# 1. Math, Grounding & Snout-Safe IK Helpers
# ==============================================================================

def _sm(x: float) -> float:
    x = max(0.0, min(1.0, float(x)))
    return x * x * (3.0 - 2.0 * x)


def _solve_legs_to(p: tc._Pose, loc: list, L_foot, R_foot, L_pole, R_pole, keep_foot_level: float = 0.85) -> None:
    J = p.J
    Rw0, _ = p.rig.fk(loc)
    for S, T, pole in (("Left", L_foot, L_pole), ("Right", R_foot, R_pole)):
        p.rig.reach(loc, J[S + "UpLeg"], J[S + "Leg"], J[S + "Foot"], np.asarray(T, float), np.asarray(pole, float))
        if keep_foot_level > 0.0:
            Rw, _ = p.rig.fk(loc)
            qa = np.array(mp.glbio.mat_quat(loc[J[S + "Foot"]]))
            qb = np.array(mp.glbio.mat_quat(Rw[J[S + "Leg"]].T @ Rw0[J[S + "Foot"]]))
            loc[J[S + "Foot"]] = mp._qm(mp._slerp(qa, qb, keep_foot_level))


def _finalize_clip(
    p: tc._Pose, times: np.ndarray, out: Dict[str, list], hs: List[np.ndarray] | None = None,
    loop: bool = True, floor_lock: bool = True,
) -> Tuple[np.ndarray, Dict[str, np.ndarray], np.ndarray]:
    hips = np.repeat(p.clip[2][:1], len(times), 0).astype(float) if hs is None else np.array(hs, dtype=float)
    rots: Dict[str, np.ndarray] = {}
    for nm, qlist in out.items():
        arr = np.array(qlist, dtype=np.float64)
        nrm = np.linalg.norm(arr, axis=-1, keepdims=True)
        arr = arr / np.maximum(nrm, 1e-12)
        for i in range(1, len(arr)):
            if float(np.dot(arr[i - 1], arr[i])) < 0.0:
                arr[i] = -arr[i]
        if loop and len(arr) > 1:
            arr[-1] = arr[0].copy() if float(np.dot(arr[-2], arr[0])) >= 0.0 else -arr[0].copy()
        rots[nm] = arr

    if floor_lock:
        J = p.c.J
        foot_rest_y = 0.5 * (float(p.c.jpos[J["LeftFoot"]][1]) + float(p.c.jpos[J["RightFoot"]][1]))
        toe_rest_y = 0.5 * (float(p.c.jpos[J["LeftToeBase"]][1]) + float(p.c.jpos[J["RightToeBase"]][1]))
        raw_c = (times, rots, hips)
        for f in range(len(times)):
            rig = mp._Rig(p.c, raw_c, f)
            _, P = rig.fk(rig.loc0)
            fy = min(float(P[J["LeftFoot"]][1]), float(P[J["RightFoot"]][1]))
            ty = min(float(P[J["LeftToeBase"]][1]), float(P[J["RightToeBase"]][1]))
            under = max(foot_rest_y * 0.86 - fy, toe_rest_y * 0.65 - ty, 0.0)
            if under > 0.0:
                hips[f, 1] += under
        if loop and len(hips) > 1 and np.linalg.norm(hips[-1] - hips[0]) < 0.05:
            hips[-1] = hips[0].copy()

    return times, rots, hips


# ==============================================================================
# 2. The 16 Procedural Eternia / Farside / Hayrant / Battered / Yusar / Valley Clips
# ==============================================================================

def eternian_closed_eye_reverence_bow(c, clip, cycle: float = 4.4):
    """1. Formal Eternal State closed-eye reverence bow: hands cupped in court gongshou mudra before solar plexus,
    serene lowered gaze & deep measured waist bow."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    T = lambda f: f * cycle
    keys = [
        (0.0,     [0.0, 0.02], ""),
        (T(0.22), [1.0, 0.14], "io"),
        (T(0.50), [1.0, 0.44], "io"),
        (T(0.72), [1.0, 0.44], "io"),
        (cycle,   [0.0, 0.02], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        mudra_w, bow_rx = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -0.025 * bow_rx * k_h, -0.055 * bow_rx * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.1, 1.0], [sd * 0.24, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine", mp._Rx(bow_rx * 0.58))
        p.turn(loc, "Spine1", mp._Rx(bow_rx * 0.42))
        p.turn(loc, "Head", mp._Rx(0.24 * mudra_w + 0.18 * bow_rx))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([ sd * (0.14 - 0.08 * mudra_w) * k_arm, (-0.12 + 0.10 * mudra_w) * k_arm, (0.20 + 0.12 * mudra_w) * k_arm])
        L_pos = sp2 + np.array([-sd * (0.14 - 0.08 * mudra_w) * k_arm, (-0.12 + 0.11 * mudra_w) * k_arm, (0.20 + 0.14 * mudra_w) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.88, 0.44, 0.15], [0.0, -0.32, 0.94], p.poleR(0.85, -0.55, -0.20), max_frac=0.94)
        p.grip_clamped(loc, "Left",  L_pos, [ sd * 0.88, -0.44, 0.15], [0.0, 0.32, 0.94], p.poleL(0.85, -0.55, -0.20), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.58)
        tc._apply_curl(c, loc, curlL, 0.52)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def eternian_proxy_behind_screen_edict(c, clip, cycle: float = 4.2):
    """2. Withdrawn Proxy / Minister issuing decree from behind a celadon/urushi screen:
    Left hand holds edict scroll upright while Right hand sweeps a measured courtly mandate gesture."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        decree = _sm((u - 0.12) / 0.18) * (1.0 - _sm((u - 0.68) / 0.20))
        sweep = math.sin(a) * decree
        p.rig.hips = hips0 + np.array([0.0, 0.006 * math.sin(a) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.1, 1.0], [sd * 0.24, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Ry(-sd * 0.08 * sweep) @ mp._Rx(-0.04 * decree))
        p.turn(loc, "Head", mp._Rx(0.10 - 0.06 * decree) @ mp._Ry(sd * 0.08 * sweep))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        L_pos = sp2 + np.array([-sd * 0.13 * k_arm, -0.02 * k_arm, 0.30 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.96, 0.28], [sd * 0.68, 0.20, 0.70], p.poleL(0.85, -0.75, -0.20))
        R_pos = sp2 + np.array([sd * (0.14 + 0.14 * sweep) * k_arm, (-0.06 + 0.20 * decree) * k_arm, (0.26 + 0.10 * decree) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.94, 0.34], [-sd * 0.62, -0.26, 0.74], p.poleR(0.85, -0.65, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.42 + 0.25 * (1.0 - decree))
        tc._apply_curl(c, loc, curlL, 0.88)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def eternian_calling_visor_commune(c, clip, cycle: float = 4.0):
    """3. Eternian Calling-Visor / Heir neural-helm communion: Right fingertips press lightly to right temple/visor
    band while Left hand cradles focus vessel at solar plexus; head tilts subtly in telemetry reception."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        w_com = _sm((u - 0.14) / 0.16) * (1.0 - _sm((u - 0.72) / 0.18))
        pulse = math.sin(2.0 * math.pi * 2.0 * u) * w_com
        p.rig.hips = hips0 + np.array([0.0, 0.006 * math.sin(2.0 * math.pi * u) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(-0.04 * w_com))
        p.turn(loc, "Head", mp._Rx(-0.10 * w_com + 0.03 * pulse) @ mp._Ry(sd * 0.08 * pulse))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        R_rest = sp2 + np.array([sd * 0.16 * k_arm, -0.10 * k_arm, 0.24 * k_arm])
        R_visor = hd + Rw[J["Head"]] @ np.array([sd * 0.125 * k_arm, 0.06 * k_h, 0.11 * k_arm])
        R_pos = (1.0 - w_com) * R_rest + w_com * R_visor
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.92, -0.38], [-sd * 0.88, 0.18, 0.44], p.poleR(0.95, -0.35, -0.10), max_frac=0.95)
        L_pos = sp2 + np.array([-sd * 0.08 * k_arm, -0.10 * k_arm, 0.26 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.98, 0.18], [sd * 0.70, 0.12, 0.70], p.poleL(0.85, -0.80, -0.20))
        tc._apply_curl(c, loc, curlR, 0.48)
        tc._apply_curl(c, loc, curlL, 0.68)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def eternian_brush_register_scroll(c, clip, cycle: float = 3.6):
    """4. Censorate / Archivist clerk brushing 72-sign characters onto a register scroll held in Left hand,
    dipping brush to right-side inkwell, and executing crisp vertical & horizontal strokes."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        dip_w = _sm(u / 0.12) * (1.0 - _sm((u - 0.20) / 0.10))
        stroke_y = 0.055 * math.cos(3.0 * a) * (1.0 - dip_w)
        stroke_x = 0.040 * math.sin(2.0 * a) * (1.0 - dip_w)
        p.rig.hips = hips0 + np.array([0.0, -0.015 * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine", mp._Rx(0.10))
        p.turn(loc, "Head", mp._Rx(0.32) @ mp._Ry(-sd * 0.08 * (1.0 - 2.0 * dip_w)))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        L_pos = sp2 + np.array([-sd * 0.08 * k_arm, -0.10 * k_arm, 0.32 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [sd * 0.35, -0.68, 0.64], [sd * 0.85, 0.45, 0.26], p.poleL(0.85, -0.80, -0.15))
        R_write = sp2 + np.array([(sd * 0.04 + stroke_x) * k_arm, (-0.05 + stroke_y) * k_arm, 0.34 * k_arm])
        R_dip = sp2 + np.array([sd * 0.22 * k_arm, -0.18 * k_arm, 0.24 * k_arm])
        R_pos = (1.0 - dip_w) * R_write + dip_w * R_dip
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.20, 0.88, -0.42], [-sd * 0.72, -0.36, -0.58], p.poleR(0.90, -0.75, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.84)
        tc._apply_curl(c, loc, curlL, 0.82)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def eternian_load_pneumatic_capsule(c, clip, cycle: float = 3.4):
    """5. Tube-runner / dispatch clerk loading a brass-celadon capsule into an upright pneumatic dispatch tube:
    lift capsule with both hands to head/chest receiver, slide upward into breach, twist-lock latch."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.13 * k_h, p.P0[J["LeftFoot"]][1],  0.08 * k_h])
    R_ft0 = np.array([ sd * 0.13 * k_h, p.P0[J["RightFoot"]][1], -0.06 * k_h])
    T = lambda f: f * cycle
    # [lift_y, push_z, latch_twist]
    keys = [
        (0.0,     [-0.14, 0.26, 0.0], ""),
        (T(0.28), [ 0.18, 0.36, 0.0], "io"),
        (T(0.48), [ 0.34, 0.38, 0.0], "io"),  # slide capsule up into pneumatic breach!
        (T(0.68), [ 0.26, 0.38, 1.0], "io"),  # twist-lock breach collar!
        (cycle,   [-0.14, 0.26, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ly, pz, twist = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, 0.02 * max(0.0, ly) * k_h, 0.03 * max(0.0, ly) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.26, 0.15, 1.0], [sd * 0.26, 0.15, 1.0], keep_foot_level=0.90)
        p.turn(loc, "Spine1", mp._Rx(-0.10 * max(0.0, ly)))
        p.turn(loc, "Head", mp._Rx(-0.34 * max(0.0, ly) + 0.12))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([ sd * (0.07 + 0.09 * twist) * k_arm, ly * k_arm, pz * k_arm])
        L_pos = sp2 + np.array([-sd * 0.07 * k_arm, (ly - 0.08 * twist) * k_arm, pz * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 1.0, 0.08], [-sd * 0.72, 0.0, 0.69], p.poleR(0.85, -0.60, -0.20), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -1.0, 0.08], [ sd * 0.72, 0.0, 0.69], p.poleL(0.85, -0.60, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def eternian_tea_ceremony_sip(c, clip, cycle: float = 4.2):
    """6. Formal Eternian / Lux celadon tea & Tōne champagne ceremony sip (`face.at = 'sip'`):
    Snout/chin-safe forward-clear arc (`+7 cm` Z bow mid-raise) bringing `etn_celadon_tea_cup` / `etn_tone_champagne_flute`
    rim (`point: [0.0, 0.065, 0.02]`) cleanly to `sip` (`when: [[1.35, 2.85]]`), Left hand politely cradling below."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        w_sip = _sm((u - 0.22) / 0.14) * (1.0 - _sm((u - 0.66) / 0.15))
        arc_clear = 4.0 * w_sip * (1.0 - w_sip)
        p.rig.hips = hips0 + np.array([0.0, 0.005 * math.sin(2.0 * math.pi * u) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.1, 1.0], [sd * 0.24, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(-0.04 * w_sip))
        p.turn(loc, "Head", mp._Rx(-0.16 * w_sip))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        sip_world = hd + Rw[J["Head"]] @ np.array([0.0, 0.01 * k_h, 0.185 * k_arm])
        R_rest = np.array([sd * 0.09 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.28 * k_arm])
        R_sip = sip_world + np.array([sd * 0.02 * k_arm, -0.055 * k_arm, 0.015 * k_arm])
        R_pos = (1.0 - w_sip) * R_rest + w_sip * R_sip + np.array([0.0, 0.0, 0.07 * arc_clear * k_arm])
        tilt = 0.52 * w_sip
        YR = np.array([0.0, math.cos(tilt), -math.sin(tilt)])
        ZR = np.array([-sd * 0.68, math.sin(tilt) * 0.73, math.cos(tilt) * 0.73])
        p.grip_clamped(loc, "Right", R_pos, YR, ZR, p.poleR(0.85, -0.75, -0.15), max_frac=0.95)
        # Left hand supports gracefully beneath cup base (`two-hand tea ceremony etiquette`, well clear of jaw!)
        L_pos = R_pos + np.array([-sd * 0.065 * k_arm, -0.065 * k_arm, 0.02 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.25, 0.96], [sd * 0.88, 0.45, 0.12], p.poleL(0.85, -0.80, -0.15), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.76)
        tc._apply_curl(c, loc, curlL, 0.52)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def lux_turn_celadon_wheel(c, clip, cycle: float = 3.0):
    """7. Lux porcelain kiln-master seated at a kick-wheel (`from: 'sit'`): Right foot kicks the lower stone
    flywheel rhythmically while both moistened hands cup & draw a rising celadon vessel wall upward!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.642 if hips0[1] > 0.3 else 1.0
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1], 0.32 * k_h])
    R_ft0 = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], 0.30 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        kick_x = 0.08 * math.sin(a)
        kick_z = 0.09 * math.cos(a)
        kick_y = 0.03 * max(0.0, math.sin(a))
        pull_up = 0.5 + 0.5 * math.sin(a - 0.8)
        p.rig.hips = hips0.copy()
        R_ft = R_ft0 + np.array([sd * kick_x * k_h, kick_y * k_h, kick_z * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft, [-sd * 0.26, 0.45, 1.0], [sd * 0.28, 0.45, 1.0], keep_foot_level=0.75)
        p.turn(loc, "Spine", mp._Rx(0.24))
        p.turn(loc, "Spine1", mp._Rx(0.12))
        p.turn(loc, "Head", mp._Rx(0.38))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Both hands cup & pull rising celadon vase wall symmetrically on the wheelhead
        vessel_r = (0.075 - 0.020 * pull_up) * k_arm
        vessel_y = sp2[1] + (-0.20 + 0.12 * pull_up) * k_arm
        vessel_z = sp2[2] + 0.36 * k_arm
        p.grip_clamped(loc, "Right", [ sd * vessel_r, vessel_y, vessel_z], [0.0, 0.96, 0.28], [-sd * 0.92, 0.0, 0.38], p.poleR(0.85, -0.75, -0.20))
        p.grip_clamped(loc, "Left",  [-sd * vessel_r, vessel_y, vessel_z], [0.0, -0.96, 0.28], [ sd * 0.92, 0.0, 0.38], p.poleL(0.85, -0.75, -0.20))
        tc._apply_curl(c, loc, curlR, 0.56)
        tc._apply_curl(c, loc, curlL, 0.56)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True, floor_lock=False)


def farside_gaff_lung_octopus(c, clip, cycle: float = 3.2):
    """8. Farside kelper / strand-hunter gaffing a lung-octopus among wet tide-rocks:
    coiled coastal stance -> sharp downward-forward harpoon/gaff lunge -> wrench & hoist catch clear!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.16 * k_h])
    R_ft0 = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    T = lambda f: f * cycle
    # [strike_w, hoist_w]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.24), [1.0, 0.0], "in"),   # downward tide-pool gaff thrust!
        (T(0.54), [0.2, 1.0], "io"),   # wrench & hoist writhing octopus high!
        (T(0.76), [0.0, 0.8], "io"),
        (cycle,   [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        str_w, hst_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.16 * str_w + 0.02 * hst_w) * k_h, (0.14 * str_w - 0.04 * hst_w) * k_h])
        L_f = L_ft0 + np.array([0.0, 0.0, 0.14 * str_w * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.34, 0.2, 1.0], [sd * 0.34, 0.15, 1.0], keep_foot_level=0.85)
        lean = 0.36 * str_w - 0.12 * hst_w
        p.turn(loc, "Spine", mp._Rx(lean * 0.6) @ mp._Ry(-sd * 0.18 * str_w))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.4))
        p.turn(loc, "Head", mp._Rx(0.32 * str_w - 0.16 * hst_w + 0.10))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([sd * (0.20 - 0.06 * str_w) * k_arm, (0.08 - 0.24 * str_w + 0.16 * hst_w) * k_arm, (0.16 + 0.22 * str_w) * k_arm])
        L_pos = sp2 + np.array([-sd * 0.04 * k_arm, (-0.08 - 0.28 * str_w + 0.24 * hst_w) * k_arm, (0.38 + 0.14 * str_w) * k_arm])
        shaft = L_pos - R_pos
        p.grip_clamped(loc, "Right", R_pos, shaft, [0.0, -1.0, 0.2], p.poleR(0.90, -0.65, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, -shaft, [0.0, -1.0, 0.2], p.poleL(0.85, -0.75, -0.10), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.94)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def hayrant_inau_shaving_prayer(c, clip, cycle: float = 4.2):
    """9. Hayrant *Utari* elder shaving delicate willow *inau* prayer-wand curls (`msh_hayrant_makiri_sword` / knife)
    with two crisp upward draw-strokes, then lifting both hands in highland *kamuy* prayer."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        shave_env = _sm(u / 0.08) * (1.0 - _sm((u - 0.52) / 0.10))
        shave_str = (float((u * 3.8) % 1.0)) * shave_env
        pray_w = _sm((u - 0.56) / 0.14) * (1.0 - _sm((u - 0.86) / 0.12))
        p.rig.hips = hips0 + np.array([0.0, -0.02 * shave_env * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine", mp._Rx(0.12 * shave_env + 0.14 * pray_w))
        p.turn(loc, "Head", mp._Rx(0.28 * shave_env + 0.18 * pray_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        L_pos = sp2 + np.array([-sd * 0.08 * k_arm, (-0.12 + 0.16 * pray_w) * k_arm, (0.30 + 0.06 * pray_w) * k_arm])
        R_shave = sp2 + np.array([sd * 0.06 * k_arm, (-0.18 + 0.16 * shave_str) * k_arm, (0.28 + 0.12 * shave_str) * k_arm])
        R_pray = sp2 + np.array([sd * 0.08 * k_arm, 0.04 * k_arm, 0.36 * k_arm])
        R_pos = (1.0 - pray_w) * R_shave + pray_w * R_pray
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.88, 0.46], [sd * 0.72, 0.30, 0.62], p.poleL(0.85, -0.75, -0.20))
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.68, 0.58, 0.44], [0.0, -0.58, 0.81], p.poleR(0.90, -0.70, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.92 * (1.0 - 0.45 * pray_w))
        tc._apply_curl(c, loc, curlL, 0.88 * (1.0 - 0.40 * pray_w))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def hayrant_repeating_crossbow_burst(c, clip, dur: float = 2.5):
    """10. Hayrant pass-warden firing a 3-bolt burst from a repeating crossbow (`msh_hist_longsong_repeating_crossbow`,
    `crossbow`): braced hip/shoulder stance, Left hand steadying fore-stock while Right hand rocks the top magazine
    lever 3 rapid cycles (`loop: False`, combat-ready!)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.16 * k_h])
    R_ft = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / dur
        aim_w = _sm(u / 0.16) * (1.0 - _sm((u - 0.82) / 0.16))
        burst_u = float(np.clip((u - 0.18) / 0.60, 0.0, 1.0))
        lever_rock = math.sin(2.0 * math.pi * 3.0 * burst_u) * aim_w if (0.18 <= u <= 0.78) else 0.0
        kick = max(0.0, -lever_rock) * 0.035
        p.rig.hips = hips0 + np.array([0.0, -0.05 * aim_w * k_h, -kick * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.30, 0.2, 1.0], [sd * 0.30, 0.15, 1.0], keep_foot_level=0.88)
        p.turn(loc, "Spine", mp._Ry(sd * 0.28 * aim_w) @ mp._Rx(0.06 * aim_w - kick))
        p.turn(loc, "Head", mp._Ry(-sd * 0.28 * aim_w) @ mp._Rx(0.04 * aim_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([sd * 0.12 * k_arm, (0.02 + 0.07 * max(0.0, lever_rock)) * k_arm, (0.22 + 0.08 * lever_rock - kick) * k_arm])
        L_pos = sp2 + np.array([sd * 0.01 * k_arm, 0.01 * k_arm, (0.46 - kick) * k_arm])
        barrel = np.array([0.0, 0.02, 1.0])
        barrel /= float(np.linalg.norm(barrel))
        YR = np.cross(barrel, np.array([-sd * 1.0, 0.12, 0.0]))
        p.grip_clamped(loc, "Right", R_pos, YR, barrel, p.poleR(0.88, -0.70, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, np.cross(barrel, np.array([0.0, 1.0, 0.0])), barrel, p.poleL(0.68, -0.88, 0.12), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def battered_chisel_door_lintel(c, clip, cycle: float = 2.8):
    """11. Battered Isle (`Bè-tõ-pò`) carver chiseling an open-eye protective lintel high on a doorway beam:
    Left hand holds chisel steady at eye/forehead height while Right hand taps 3 rhythmic mallet blows."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.14 * k_h, p.P0[J["LeftFoot"]][1],  0.10 * k_h])
    R_ft0 = np.array([ sd * 0.14 * k_h, p.P0[J["RightFoot"]][1], -0.08 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        tap = abs(math.sin(math.pi * 3.0 * u)) ** 2.2
        p.rig.hips = hips0 + np.array([0.0, 0.01 * tap * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.15, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.90)
        p.turn(loc, "Spine1", mp._Rx(-0.10))
        p.turn(loc, "Head", mp._Rx(-0.28 + 0.04 * tap))
        _, P = p.rig.fk(loc)
        hd = P[J["Head"]]
        L_pos = hd + np.array([-sd * 0.08 * k_arm, 0.08 * k_arm, 0.34 * k_arm])
        R_pos = hd + np.array([ sd * (0.20 - 0.11 * tap) * k_arm, (0.14 - 0.06 * tap) * k_arm, (0.20 + 0.12 * tap) * k_arm])
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.45, 0.89], [sd * 0.85, 0.45, 0.26], p.poleL(0.85, -0.55, -0.15), max_frac=0.95)
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.35, 0.88, 0.32], [-sd * 0.68, -0.45, 0.58], p.poleR(0.90, -0.50, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.94)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def battered_pull_tsunami_hoist_lever(c, clip, cycle: float = 3.2):
    """12. Battered Isle cliff-hoist rigger hauling back a heavy ratcheting tsunami boat-hoist brake lever:
    reach forward-up onto lever bar with both hands -> sink hips & haul full body weight backward-downward!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.18 * k_h])
    R_ft = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.18 * k_h])
    T = lambda f: f * cycle
    # [haul_w]
    keys = [
        (0.0,     [0.0], ""),
        (T(0.44), [1.0], "in"),
        (T(0.62), [0.92], "io"),
        (cycle,   [0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        (hw,) = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.04 - 0.16 * hw) * k_h, (0.08 - 0.24 * hw) * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.32, 0.2, 1.0], [sd * 0.32, 0.2, 1.0], keep_foot_level=0.88)
        lean = 0.28 * (1.0 - hw) - 0.28 * hw
        p.turn(loc, "Spine", mp._Rx(lean * 0.6))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.4))
        p.turn(loc, "Head", mp._Rx(-0.14 * lean))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        ly = sp2[1] + (0.24 - 0.34 * hw) * k_arm
        lz = sp2[2] + (0.44 - 0.24 * hw) * k_arm
        p.grip_clamped(loc, "Right", [ sd * 0.11 * k_arm, ly, lz], [sd * 1.0, 0.0, 0.0], [0.0, -0.70, 0.71], p.poleR(0.90, -0.75, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  [-sd * 0.11 * k_arm, ly, lz], [-sd * 1.0, 0.0, 0.0], [0.0, -0.70, 0.71], p.poleL(0.90, -0.75, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def valley_ghoul_shambling_lunge(c, clip, dur: float = 1.85):
    """13. Valley of the Ancients mutant / feral ghoul shambling claw lunge (`from: 'combat_idle'`, `loop: False`):
    twitching hunched coil -> explosive lunging double-claw rake -> feral hunched recovery!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.18 * k_h, p.P0[J["LeftFoot"]][1],  0.12 * k_h])
    R_ft0 = np.array([ sd * 0.18 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / dur
        coil = _sm(u / 0.24) * (1.0 - _sm((u - 0.28) / 0.14))
        lunge = _sm((u - 0.24) / 0.18) * (1.0 - _sm((u - 0.64) / 0.30))
        twitch = math.sin(2.0 * math.pi * 5.0 * u) * (1.0 - lunge) * 0.08
        p.rig.hips = hips0 + np.array([0.0, (-0.12 - 0.08 * coil - 0.06 * lunge) * k_h, (-0.06 * coil + 0.24 * lunge) * k_h])
        L_f = L_ft0 + np.array([0.0, 0.05 * math.sin(math.pi * float(np.clip((u - 0.20) / 0.22, 0.0, 1.0))) * k_h, 0.24 * lunge * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.38, 0.2, 1.0], [sd * 0.38, 0.2, 1.0], keep_foot_level=0.80)
        p.turn(loc, "Spine", mp._Rx(0.28 + 0.18 * lunge - 0.10 * coil) @ mp._Ry(sd * (0.22 * coil - 0.26 * lunge)))
        p.turn(loc, "Spine1", mp._Rx(0.18 + 0.12 * lunge))
        p.turn(loc, "Head", mp._Rx(-0.24 - 0.12 * lunge) @ mp._Ry(twitch))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([ sd * (0.26 + 0.12 * coil - 0.18 * lunge) * k_arm, (-0.06 + 0.22 * coil - 0.08 * lunge) * k_arm, (0.22 - 0.10 * coil + 0.28 * lunge) * k_arm])
        L_pos = sp2 + np.array([-sd * (0.24 + 0.10 * coil - 0.14 * lunge) * k_arm, (-0.08 + 0.18 * coil - 0.04 * lunge) * k_arm, (0.24 - 0.08 * coil + 0.26 * lunge) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.45, 0.78, 0.42], [0.0, -0.45, 0.89], p.poleR(0.95, -0.50, -0.30), max_frac=0.96)
        p.grip_clamped(loc, "Left",  L_pos, [ sd * 0.45, -0.78, 0.42], [0.0, 0.45, 0.89], p.poleL(0.95, -0.50, -0.30), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.68)
        tc._apply_curl(c, loc, curlL, 0.68)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def cyberlich_float_manifold_cast(c, clip, cycle: float = 3.8):
    """14. Cyber-Lich / Wheel Hierophant levitating manifold invocation: body floats smoothly `+9 cm` above ground
    with relaxed trailing toes, hands trace an arcane-voltaic 4D torus manifold & thrust a Ley-discharge forward!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.10 * k_h, p.P0[J["LeftFoot"]][1] + 0.05 * k_h, -0.04 * k_h])
    R_ft0 = np.array([ sd * 0.10 * k_h, p.P0[J["RightFoot"]][1] + 0.08 * k_h, -0.08 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        hover_w = _sm(u / 0.18) * (1.0 - _sm((u - 0.80) / 0.18))
        cast_burst = _sm((u - 0.44) / 0.12) * (1.0 - _sm((u - 0.68) / 0.14))
        bob = (0.095 + 0.025 * math.sin(a)) * hover_w
        p.rig.hips = hips0 + np.array([0.0, bob * k_h, -0.03 * cast_burst * k_h])
        L_f = (1.0 - hover_w) * p.P0[J["LeftFoot"]] + hover_w * L_ft0
        R_f = (1.0 - hover_w) * p.P0[J["RightFoot"]] + hover_w * R_ft0
        _solve_legs_to(p, loc, L_f, R_f, [-sd * 0.22, 0.25, 1.0], [sd * 0.22, 0.25, 1.0], keep_foot_level=1.0 - 0.75 * hover_w)
        p.turn(loc, "Spine1", mp._Rx(-0.10 * hover_w - 0.08 * cast_burst))
        p.turn(loc, "Head", mp._Rx(-0.08 * hover_w + 0.06 * cast_burst))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        orb_x = 0.16 * math.cos(2.0 * a) * (1.0 - cast_burst)
        orb_y = 0.12 * math.sin(2.0 * a) * (1.0 - cast_burst)
        R_pos = sp2 + np.array([( sd * 0.16 + sd * 0.5 * orb_x) * k_arm, (0.06 + orb_y) * k_arm, (0.30 + 0.18 * cast_burst) * k_arm])
        L_pos = sp2 + np.array([(-sd * 0.16 - sd * 0.5 * orb_x) * k_arm, (0.06 - orb_y) * k_arm, (0.30 + 0.18 * cast_burst) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.94, 0.34], [-sd * 0.35, -0.32, 0.88], p.poleR(0.90, -0.55, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.94, 0.34], [ sd * 0.35, 0.32, 0.88], p.poleL(0.90, -0.55, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.35 * (1.0 - cast_burst))
        tc._apply_curl(c, loc, curlL, 0.35 * (1.0 - cast_burst))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True, floor_lock=True)


def yusar_surgical_arm_calibration(c, clip, cycle: float = 3.6):
    """15. Yusar Carcosa cyber-surgeon / electromonk calibrating prosthetic servo-actuators:
    Left arm presented horizontally across chest while Right hand makes fine micro-spanner calibrations,
    followed by crisp diagnostic flex of Left wrist & fingers."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        tune_w = _sm(u / 0.14) * (1.0 - _sm((u - 0.54) / 0.12))
        flex_w = _sm((u - 0.58) / 0.12) * (1.0 - _sm((u - 0.88) / 0.10))
        twist = math.sin(2.0 * math.pi * 4.0 * u) * tune_w
        p.rig.hips = hips0 + np.array([0.0, -0.01 * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(0.08 * tune_w))
        p.turn(loc, "Head", mp._Rx(0.28 * tune_w + 0.14 * flex_w) @ mp._Ry(sd * 0.10 * flex_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        L_pos = sp2 + np.array([-sd * (0.04 + 0.10 * flex_w) * k_arm, (-0.06 + 0.14 * flex_w) * k_arm, 0.31 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [sd * 0.85, -0.35 + 0.55 * flex_w, 0.38], [0.0, 0.65, 0.76], p.poleL(0.85, -0.70, -0.15))
        R_tune = L_pos + np.array([sd * 0.10 * k_arm, (0.06 + 0.025 * twist) * k_arm, 0.02 * k_arm])
        R_watch = sp2 + np.array([sd * 0.18 * k_arm, -0.12 * k_arm, 0.24 * k_arm])
        R_pos = tune_w * R_tune + (1.0 - tune_w) * R_watch
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.55, 0.72, -0.42], [-sd * 0.65, -0.58, -0.48], p.poleR(0.90, -0.65, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.88)
        tc._apply_curl(c, loc, curlL, 0.25 + 0.70 * abs(math.sin(2.0 * math.pi * 3.0 * u)) * flex_w)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def farport_visitor_click_salute(c, clip, cycle: float = 3.4):
    """16. Farport (`ma-gè`) overseas trader / docker click-salute: upright poised greeting, Right hand touches
    collarbone then sweeps outward-upward palm-open while Left hand taps sternum twice with a crisp double nod!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    T = lambda f: f * cycle
    # [touch_w, flare_w]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.22), [1.0, 0.0], "io"),
        (T(0.48), [0.2, 1.0], "io"),
        (T(0.72), [0.0, 0.8], "io"),
        (cycle,   [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        tch_w, flr_w = tc._k(keys, t)
        u = float(t) / cycle
        dbl_click = abs(math.sin(math.pi * 2.0 * float(np.clip((u - 0.16) / 0.28, 0.0, 1.0)))) * tch_w
        p.rig.hips = hips0 + np.array([0.0, 0.01 * flr_w * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.1, 1.0], [sd * 0.24, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(-0.06 * flr_w) @ mp._Ry(-sd * 0.08 * flr_w))
        p.turn(loc, "Head", mp._Rx(0.18 * dbl_click - 0.06 * flr_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        w_rest = max(0.0, 1.0 - tch_w - flr_w)
        R_pos = (
            w_rest * (sp2 + np.array([sd * 0.16 * k_arm, -0.14 * k_arm, 0.22 * k_arm]))
            + tch_w * (sp2 + np.array([sd * 0.04 * k_arm, 0.10 * k_arm, 0.22 * k_arm]))
            + flr_w * (sp2 + np.array([sd * 0.28 * k_arm, 0.22 * k_arm, 0.32 * k_arm]))
        )
        L_pos = sp2 + np.array([-sd * (0.14 - 0.10 * tch_w) * k_arm, (-0.12 + 0.14 * tch_w - 0.03 * dbl_click) * k_arm, (0.24 - 0.03 * dbl_click) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.94, 0.34], [-sd * 0.45, -0.30, 0.84], p.poleR(0.90, -0.55, -0.20), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [sd * 0.75, -0.62, 0.22], [0.0, 0.34, 0.94], p.poleL(0.85, -0.70, -0.20), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.55 * (1.0 - 0.65 * flr_w))
        tc._apply_curl(c, loc, curlL, 0.50)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


ETERNIAN_CLIP_SPECS: List[Tuple[str, str, Callable, Dict[str, Any]]] = [
    (
        "eternian_closed_eye_reverence_bow", "idle", eternian_closed_eye_reverence_bow,
        {
            "key": "eternian_closed_eye_reverence_bow",
            "derive": {"trade": "eternian_closed_eye_reverence_bow", "from": "idle"},
            "label": "Eternian closed-eye court reverence bow",
            "group": "social",
            "loop": True,
        },
    ),
    (
        "eternian_proxy_behind_screen_edict", "idle", eternian_proxy_behind_screen_edict,
        {
            "key": "eternian_proxy_behind_screen_edict",
            "derive": {"trade": "eternian_proxy_behind_screen_edict", "from": "idle"},
            "label": "Withdrawn Proxy screen edict decree",
            "group": "social",
            "loop": True,
            "hold": {"L": ["scroll"]},
        },
    ),
    (
        "eternian_calling_visor_commune", "idle", eternian_calling_visor_commune,
        {
            "key": "eternian_calling_visor_commune",
            "derive": {"trade": "eternian_calling_visor_commune", "from": "idle"},
            "label": "Eternian Calling-Visor neural commune",
            "group": "social",
            "loop": True,
        },
    ),
    (
        "eternian_brush_register_scroll", "idle", eternian_brush_register_scroll,
        {
            "key": "eternian_brush_register_scroll",
            "derive": {"trade": "eternian_brush_register_scroll", "from": "idle"},
            "label": "Censorate clerk brush 72-sign register scroll",
            "group": "work",
            "loop": True,
            "hold": {"R": ["soundgrid_stylus"], "L": ["scroll"]},
        },
    ),
    (
        "eternian_load_pneumatic_capsule", "idle", eternian_load_pneumatic_capsule,
        {
            "key": "eternian_load_pneumatic_capsule",
            "derive": {"trade": "eternian_load_pneumatic_capsule", "from": "idle"},
            "label": "Load dispatch capsule into pneumatic tube",
            "group": "work",
            "loop": True,
            "fist": ["R", "L"],
        },
    ),
    (
        "eternian_tea_ceremony_sip", "idle", eternian_tea_ceremony_sip,
        {
            "key": "eternian_tea_ceremony_sip",
            "derive": {"trade": "eternian_tea_ceremony_sip", "from": "idle"},
            "label": "Eternian celadon tea & champagne ceremony sip",
            "group": "life",
            "loop": True,
            "hold": {
                "R": [
                    "etn_celadon_tea_cup",
                    "etn_tone_champagne_flute",
                    "hayrant_buckwheat_beer_kaen_mug",
                    "celadon_tea_bowl",
                    "cup",
                ],
            },
            "face": {"hand": "R", "at": "sip", "point": [0.0, 0.065, 0.02], "when": [[1.35, 2.85]], "ease": 0.35},
        },
    ),
    (
        "lux_turn_celadon_wheel", "sit", lux_turn_celadon_wheel,
        {
            "key": "lux_turn_celadon_wheel",
            "derive": {"trade": "lux_turn_celadon_wheel", "from": "sit"},
            "label": "Lux kiln-master kick & throw celadon wheel",
            "group": "work",
            "loop": True,
        },
    ),
    (
        "farside_gaff_lung_octopus", "idle", farside_gaff_lung_octopus,
        {
            "key": "farside_gaff_lung_octopus",
            "derive": {"trade": "farside_gaff_lung_octopus", "from": "idle"},
            "label": "Farside strand-hunter gaff lung-octopus",
            "group": "work",
            "loop": True,
            "hold": {"R": ["msh_hueru_toggle_harpoon", "liz_barbed_bronze_harpoon", "spear"]},
            "two_hands": ["msh_hueru_toggle_harpoon", "liz_barbed_bronze_harpoon", "spear"],
        },
    ),
    (
        "hayrant_inau_shaving_prayer", "idle", hayrant_inau_shaving_prayer,
        {
            "key": "hayrant_inau_shaving_prayer",
            "derive": {"trade": "hayrant_inau_shaving_prayer", "from": "idle"},
            "label": "Hayrant Utari shave willow inau & kamuy prayer",
            "group": "social",
            "loop": True,
            "hold": {"R": ["msh_hayrant_makiri_sword", "dagger"]},
        },
    ),
    (
        "hayrant_repeating_crossbow_burst", "combat_idle", hayrant_repeating_crossbow_burst,
        {
            "key": "hayrant_repeating_crossbow_burst",
            "derive": {"trade": "hayrant_repeating_crossbow_burst", "from": "combat_idle"},
            "label": "Hayrant warden repeating-crossbow 3-bolt burst",
            "group": "ranged",
            "loop": False,
            "hold": {"R": ["msh_hist_longsong_repeating_crossbow", "crossbow"]},
            "two_hands": ["msh_hist_longsong_repeating_crossbow", "crossbow"],
        },
    ),
    (
        "battered_chisel_door_lintel", "idle", battered_chisel_door_lintel,
        {
            "key": "battered_chisel_door_lintel",
            "derive": {"trade": "battered_chisel_door_lintel", "from": "idle"},
            "label": "Battered Isle carve open-eye doorway lintel",
            "group": "work",
            "loop": True,
            "hold": {"R": ["hammer"]},
            "fist": ["R", "L"],
        },
    ),
    (
        "battered_pull_tsunami_hoist_lever", "idle", battered_pull_tsunami_hoist_lever,
        {
            "key": "battered_pull_tsunami_hoist_lever",
            "derive": {"trade": "battered_pull_tsunami_hoist_lever", "from": "idle"},
            "label": "Battered Isle haul cliff tsunami boat-hoist lever",
            "group": "work",
            "loop": True,
            "fist": ["R", "L"],
        },
    ),
    (
        "valley_ghoul_shambling_lunge", "combat_idle", valley_ghoul_shambling_lunge,
        {
            "key": "valley_ghoul_shambling_lunge",
            "derive": {"trade": "valley_ghoul_shambling_lunge", "from": "combat_idle"},
            "label": "Valley mutant ghoul shambling claw lunge",
            "group": "melee",
            "loop": False,
        },
    ),
    (
        "cyberlich_float_manifold_cast", "combat_idle", cyberlich_float_manifold_cast,
        {
            "key": "cyberlich_float_manifold_cast",
            "derive": {"trade": "cyberlich_float_manifold_cast", "from": "combat_idle"},
            "label": "Cyber-Lich levitating 4D manifold cast",
            "group": "melee",
            "loop": True,
            "hold": {"R": ["msh_lich_voltaic_phylactery_crozier"]},
        },
    ),
    (
        "yusar_surgical_arm_calibration", "idle", yusar_surgical_arm_calibration,
        {
            "key": "yusar_surgical_arm_calibration",
            "derive": {"trade": "yusar_surgical_arm_calibration", "from": "idle"},
            "label": "Yusar Carcosa prosthetic surgical arm calibration",
            "group": "work",
            "loop": True,
            "hold": {"R": ["msh_yusar_surgical_bone_saw_whip", "dagger"]},
        },
    ),
    (
        "farport_visitor_click_salute", "idle", farport_visitor_click_salute,
        {
            "key": "farport_visitor_click_salute",
            "derive": {"trade": "farport_visitor_click_salute", "from": "idle"},
            "label": "Farport pelagic trader click-salute",
            "group": "social",
            "loop": True,
        },
    ),
]


# ==============================================================================
# 3. Direct Binary `anims.glb` Updater & `skeleton.json` / `clips.json` Writer
# ==============================================================================

def _read_clip_from_anims_glb(j_glb: Dict, b_glb: bytes, anim_name: str) -> Tuple[np.ndarray, Dict[str, np.ndarray], np.ndarray]:
    nodes = j_glb["nodes"]
    anim = next(a for a in j_glb["animations"] if a["name"] == anim_name)
    samps = anim["samplers"]
    times = None
    rots: Dict[str, np.ndarray] = {}
    hips = None
    for ch in anim["channels"]:
        s = samps[ch["sampler"]]
        if times is None:
            times = glbio.accessor(j_glb, b_glb, s["input"]).astype(np.float64).reshape(-1)
        val = glbio.accessor(j_glb, b_glb, s["output"]).astype(np.float64)
        nd_name = nodes[ch["target"]["node"]]["name"]
        if ch["target"]["path"] == "rotation":
            rots[nd_name] = val
        elif ch["target"]["path"] == "translation" and nd_name == "Hips":
            hips = val
    assert times is not None and hips is not None, f"Broken base clip {anim_name}"
    return times, rots, hips


def _update_body_anims_glb(body: str) -> List[Dict[str, Any]]:
    body_name = f"mpfb_{body}"
    pieces_dir = CHARS_DIR / "pieces" / body_name
    base_glb = pieces_dir / "base.glb"
    anims_glb = pieces_dir / "anims.glb"
    assert base_glb.is_file() and anims_glb.is_file(), f"Missing {base_glb} or {anims_glb}"

    c = mp.load(str(base_glb))
    j_old, b_old = glbio.read_glb(anims_glb.read_bytes())

    base_clips: Dict[str, Tuple[np.ndarray, Dict[str, np.ndarray], np.ndarray]] = {}
    for bkey in ("idle", "walk", "sit", "combat_idle"):
        base_clips[bkey] = _read_clip_from_anims_glb(j_old, b_old, bkey)

    new_keys = {spec[0] for spec in ETERNIAN_CLIP_SPECS}
    g = glbio.GlbWriter()
    nodes = j_old["nodes"]
    by_node = {n.get("name", ""): idx for idx, n in enumerate(nodes) if idx > 0}
    out_anims: List[Dict[str, Any]] = []

    for a in j_old["animations"]:
        if a["name"] in new_keys:
            continue
        samps_old = a["samplers"]
        chans_new, samps_new = [], []
        in_map: Dict[int, int] = {}
        for ch in a["channels"]:
            so = samps_old[ch["sampler"]]
            if so["input"] not in in_map:
                t_arr = glbio.accessor(j_old, b_old, so["input"]).astype(np.float32).reshape(-1)
                in_map[so["input"]] = g.acc(t_arr, "SCALAR", minmax=True)
            v_arr = glbio.accessor(j_old, b_old, so["output"]).astype(np.float32)
            v_kind = "VEC4" if ch["target"]["path"] == "rotation" else "VEC3"
            samps_new.append({"input": in_map[so["input"]], "output": g.acc(v_arr, v_kind), "interpolation": so.get("interpolation", "LINEAR")})
            chans_new.append({"sampler": len(samps_new) - 1, "target": dict(ch["target"])})
        out_anims.append({"name": a["name"], "channels": chans_new, "samplers": samps_new})

    new_skel_meta: List[Dict[str, Any]] = []
    for clip_key, from_key, fn, meta_dict in ETERNIAN_CLIP_SPECS:
        times, rots, hips = fn(c, base_clips[from_key])
        loop = bool(meta_dict["loop"])
        speed = None
        if loop and len(times) > 1 and times[-1] > 0:
            drift = hips[-1] - hips[0]
            if float(np.linalg.norm(drift)) > 0.02:
                hips = hips - np.outer(times / times[-1], drift)
                speed = [round(float(x), 3) for x in drift / times[-1]]

        assert len(times) >= 12 and np.all(np.diff(times) > 0.0), f"{clip_key}: invalid timestamps"
        assert np.all(np.isfinite(hips)) and len(hips) == len(times), f"{clip_key}: invalid Hips track"
        ia = g.acc(times.astype(np.float32), "SCALAR", minmax=True)
        chans, samps = [], []
        for jname, q in rots.items():
            assert jname in by_node, f"{clip_key}: unknown bone {jname!r}"
            assert len(q) == len(times) and np.all(np.isfinite(q)), f"{clip_key}: broken rotation on {jname}"
            q_nrm = np.linalg.norm(q, axis=-1)
            assert np.all(np.abs(q_nrm - 1.0) < 1e-3), f"{clip_key}: non-unit quaternion on {jname}"
            samps.append({"input": ia, "output": g.acc(q.astype(np.float32), "VEC4"), "interpolation": "LINEAR"})
            chans.append({"sampler": len(samps) - 1, "target": {"node": by_node[jname], "path": "rotation"}})
        samps.append({"input": ia, "output": g.acc(hips.astype(np.float32), "VEC3"), "interpolation": "LINEAR"})
        chans.append({"sampler": len(samps) - 1, "target": {"node": by_node["Hips"], "path": "translation"}})
        out_anims.append({"name": clip_key, "channels": chans, "samplers": samps})

        s_entry: Dict[str, Any] = {
            "name": clip_key,
            "label": meta_dict["label"],
            "group": meta_dict["group"],
            "seconds": round(float(times[-1]), 2),
            "loop": loop,
        }
        if speed is not None:
            s_entry["root_speed"] = speed
        new_skel_meta.append(s_entry)

    g.j["nodes"] = nodes
    g.j["animations"] = out_anims
    g.j["scenes"] = [{"nodes": [0]}]
    g.j["scene"] = 0
    raw_bytes = g.bytes()
    magic, ver, tot_len = struct.unpack_from("<III", raw_bytes, 0)
    assert magic == 0x46546C67 and ver == 2 and tot_len == len(raw_bytes)
    anims_glb.write_bytes(raw_bytes)

    target_bodies = [body_name, "mpfb_giant"] if body == "male" else [body_name]
    for tb in target_bodies:
        sk_path = CHARS_DIR / tb / "skeleton.json"
        sk = json.loads(sk_path.read_text(encoding="utf-8"))
        kept_clips = [ce for ce in sk["clips"] if ce["name"] not in new_keys]
        sk["clips"] = kept_clips + new_skel_meta
        sk_path.write_text(json.dumps(sk, indent=1) + "\n", encoding="utf-8", newline="\n")

    print(f"  [ANIMS] Updated {body_name}/anims.glb ({len(raw_bytes) / (1024 * 1024):.2f} MiB, {len(out_anims)} total clips)")
    return new_skel_meta


def update_clips_json() -> None:
    cj = json.loads(CLIPS_JSON.read_text(encoding="utf-8"))
    new_keys = {spec[0] for spec in ETERNIAN_CLIP_SPECS}
    cj["clips"] = [entry for entry in cj["clips"] if entry["key"] not in new_keys] + [spec[3] for spec in ETERNIAN_CLIP_SPECS]
    CLIPS_JSON.write_text(json.dumps(cj, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"  [CLIPS] Updated clips.json ({len(cj['clips'])} total entries; +16 Eternia/Farside/Hayrant/Battered/Yusar/Valley clips)")


# ==============================================================================
# 4. `activities.json` `by_people` Wiring & `combat-links.json` 6 Fighter Profiles
# ==============================================================================

def update_activities_json() -> None:
    """Wires `by_people` tables for `eternian`, `battered_isle`, `hayrant`, `yusar`, `ancients_valley`,
    `valley_mutants`, `cyberliches`, and `cyber_liches` without touching top-level `clips` or golden peoples."""
    act_doc = json.loads(ACTIVITIES_JSON.read_text(encoding="utf-8"))
    acts = act_doc["activities"]

    def set_people(act_id: str, people_map: Dict[str, Any]) -> None:
        assert act_id in acts and "alias" not in acts[act_id], f"Activity {act_id} missing or alias"
        bp = acts[act_id].setdefault("by_people", {})
        bp.update(people_map)

    # 1. TEA & DRINK (`etn_celadon_tea_cup`, `etn_tone_champagne_flute`, `hayrant_buckwheat_beer_kaen_mug`)
    set_people("TEA", {
        "eternian":      {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_celadon_tea_cup"}, "enter": None, "exit": None},
        "battered_isle": {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_celadon_tea_cup"}, "enter": None, "exit": None},
        "hayrant":       {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "hayrant_buckwheat_beer_kaen_mug"}, "enter": None, "exit": None},
        "yusar":         {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_tone_champagne_flute"}, "enter": None, "exit": None},
    })
    set_people("DRINK", {
        "eternian":      {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_tone_champagne_flute"}},
        "battered_isle": {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_celadon_tea_cup"}},
        "hayrant":       {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "hayrant_buckwheat_beer_kaen_mug"}},
        "yusar":         {"clips": ["eternian_tea_ceremony_sip"], "prop": {"R": "etn_tone_champagne_flute"}},
    })

    # 2. EAT (`etn_steamed_rice_bun`, `farside_dried_wineweed_kelp_roll`, `hayrant_millet_garlic_skewer`)
    set_people("EAT", {
        "eternian": {
            "clips": ["ual_consume"],
            "prop": {"L": "etn_steamed_rice_bun", "R": "etn_celadon_tea_cup"},
        },
        "battered_isle": {
            "clips": ["ual_consume"],
            "prop": {"L": "farside_dried_wineweed_kelp_roll", "R": "etn_celadon_tea_cup"},
        },
        "hayrant": {
            "clips": ["ual_consume"],
            "prop": {"L": "hayrant_millet_garlic_skewer", "R": "hayrant_buckwheat_beer_kaen_mug"},
        },
        "yusar": {
            "clips": ["ual_consume"],
            "prop": {"L": "farside_dried_wineweed_kelp_roll", "R": "etn_tone_champagne_flute"},
        },
        "ancients_valley": {
            "clips": ["ual_consume"],
            "prop": {"L": "etn_steamed_rice_bun"},
        },
    })

    # 3. GREET, HONOUR, WORSHIP, PRIEST, RULE & RADIO_WATCH
    set_people("GREET", {
        "eternian":      {"clips": ["eternian_closed_eye_reverence_bow", "farport_visitor_click_salute"]},
        "battered_isle": {"clips": ["farport_visitor_click_salute", "wave"]},
        "hayrant":       {"clips": ["hayrant_inau_shaving_prayer", "eternian_closed_eye_reverence_bow"]},
        "yusar":         {"clips": ["farport_visitor_click_salute"]},
    })
    set_people("HONOUR", {
        "eternian":      {"clips": ["eternian_closed_eye_reverence_bow"]},
        "hayrant":       {"clips": ["hayrant_inau_shaving_prayer"], "prop": {"R": "msh_hayrant_makiri_sword"}},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("WORSHIP", {
        "eternian":      {"clips": ["eternian_closed_eye_reverence_bow", "eternian_calling_visor_commune"]},
        "hayrant":       {"clips": ["hayrant_inau_shaving_prayer"], "prop": {"R": "msh_hayrant_makiri_sword"}},
        "yusar":         {"clips": ["yusar_surgical_arm_calibration"]},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("PRIEST", {
        "eternian":      {"clips": ["eternian_proxy_behind_screen_edict", "eternian_calling_visor_commune"], "prop": {"L": "scroll"}},
        "hayrant":       {"clips": ["hayrant_inau_shaving_prayer"], "prop": {"R": "msh_hayrant_makiri_sword"}},
        "yusar":         {"clips": ["yusar_surgical_arm_calibration"]},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("RULE", {
        "eternian":      {"clips": ["eternian_proxy_behind_screen_edict"], "prop": {"L": "scroll"}, "enter": None, "exit": None},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}, "enter": None, "exit": None},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}, "enter": None, "exit": None},
    })
    set_people("RADIO_WATCH", {
        "eternian":      {"clips": ["eternian_calling_visor_commune"]},
        "yusar":         {"clips": ["eternian_calling_visor_commune", "yusar_surgical_arm_calibration"]},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"]},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"]},
    })

    # 4. STUDY, LOAD, CRAFT, TEND_KILN, REPAIR, HEAL, FISH_SHORE & TURN_WHEEL
    set_people("STUDY", {
        "eternian":      {"clips": ["eternian_brush_register_scroll"], "prop": {"R": "soundgrid_stylus", "L": "scroll"}},
        "cyberliches":   {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":  {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("LOAD", {
        "eternian":      {"clips": ["eternian_load_pneumatic_capsule", "ual_carry"]},
        "battered_isle": {"clips": ["battered_pull_tsunami_hoist_lever", "ual_carry"]},
    })
    set_people("CRAFT", {
        "eternian":      {"clips": ["lux_turn_celadon_wheel", "eternian_brush_register_scroll"]},
        "battered_isle": {"clips": ["battered_chisel_door_lintel"], "prop": {"R": "hammer"}},
        "hayrant":       {"clips": ["hayrant_inau_shaving_prayer"], "prop": {"R": "msh_hayrant_makiri_sword"}},
        "yusar":         {"clips": ["yusar_surgical_arm_calibration"]},
    })
    set_people("TEND_KILN", {
        "eternian":      {"clips": ["lux_turn_celadon_wheel"]},
    })
    set_people("HEAL", {
        "yusar":         {"clips": ["yusar_surgical_arm_calibration"], "prop": {"R": "msh_yusar_surgical_bone_saw_whip"}},
        "eternian":      {"clips": ["eternian_calling_visor_commune"]},
    })
    set_people("REPAIR", {
        "battered_isle": {"clips": ["battered_chisel_door_lintel"], "prop": {"R": "hammer"}},
        "yusar":         {"clips": ["yusar_surgical_arm_calibration"]},
    })
    set_people("FISH_SHORE", {
        "eternian":      {"clips": ["farside_gaff_lung_octopus"], "prop": {"R": "msh_hueru_toggle_harpoon"}},
        "battered_isle": {"clips": ["farside_gaff_lung_octopus"], "prop": {"R": "msh_hueru_toggle_harpoon"}},
    })
    set_people("TURN_WHEEL", {
        "eternian":      {"clips": ["eternian_load_pneumatic_capsule"]},
        "battered_isle": {"clips": ["battered_pull_tsunami_hoist_lever"]},
    })

    # 5. GUARD, FIGHT & BRAWL across Eternia, Hayrant, Battered Isle, Yusar, Valley Mutants & Cyber-Liches!
    set_people("GUARD", {
        "eternian":        {"clips": ["ual_sword_idle"], "prop": {"R": "msh_lizardman_jian_sword", "L": "msh_eternian_crest_tate"}},
        "hayrant":         {"clips": ["walk_shoot"], "prop": {"R": "msh_hist_longsong_repeating_crossbow"}},
        "battered_isle":   {"clips": ["ual_sword_idle"], "prop": {"R": "msh_mariner_boarding_cutlass"}},
        "yusar":           {"clips": ["combat_idle"], "prop": {"R": "msh_hayrant_insulator_staff"}},
        "ancients_valley": {"clips": ["valley_ghoul_shambling_lunge", "combat_idle"]},
        "valley_mutants":  {"clips": ["valley_ghoul_shambling_lunge", "combat_idle"]},
        "cyberliches":     {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":    {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("FIGHT", {
        "eternian":        {"clips": ["ual_sword_a", "ual_sword_b"], "prop": {"R": "msh_eternian_naginata"}},
        "hayrant":         {"clips": ["hayrant_repeating_crossbow_burst"], "prop": {"R": "msh_hist_longsong_repeating_crossbow"}},
        "battered_isle":   {"clips": ["ual_sword_a", "farside_gaff_lung_octopus"], "prop": {"R": "msh_mariner_boarding_cutlass"}},
        "yusar":           {"clips": ["ual_sword_combo", "punch_combo_1"], "prop": {"R": "msh_hayrant_insulator_staff"}},
        "ancients_valley": {"clips": ["valley_ghoul_shambling_lunge"]},
        "valley_mutants":  {"clips": ["valley_ghoul_shambling_lunge"]},
        "cyberliches":     {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
        "cyber_liches":    {"clips": ["cyberlich_float_manifold_cast"], "prop": {"R": "msh_lich_voltaic_phylactery_crozier"}},
    })
    set_people("BRAWL", {
        "valley_mutants":  {"clips": ["valley_ghoul_shambling_lunge", "punch_combo_1"]},
        "ancients_valley": {"clips": ["valley_ghoul_shambling_lunge", "unarmed_guard"]},
        "battered_isle":   {"clips": ["punch_combo_1", "unarmed_guard"]},
    })

    ACTIVITIES_JSON.write_text(json.dumps(act_doc, indent=1) + "\n", encoding="utf-8", newline="\n")
    print("  [ACTIVITIES] Updated activities.json (`by_people` wired for eternian, battered_isle, hayrant, yusar, ancients_valley, valley_mutants, cyberliches, cyber_liches)")


def update_combat_links_json() -> None:
    cl = json.loads(COMBAT_LINKS_JSON.read_text(encoding="utf-8"))

    new_links = [
        {
            "attack": "hayrant_repeating_crossbow_burst",
            "clip": "hayrant_repeating_crossbow_burst",
            "label": "Hayrant Pass-Warden 3-Bolt Repeating Crossbow Burst",
            "short": "3-Bolt Burst",
            "style": "ranged",
            "ranged": True,
            "skill_min": 20,
            "base_dmg": 52,
            "poise_dmg": 36,
            "dmg_type": "pierce",
            "target_zone": "chest",
            "hit_t": 0.72,
            "hit_y": 1.24,
            "dist_m": 3.4,
            "outcomes": {
                "parry": {"clips": ["ual_shield_up", "dodge_step"], "lead_s": 0.12, "riposte": None, "counter": None},
                "dodge": {"clips": ["ual_roll", "dodge_step"], "lead_s": 0.16, "counter": None},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_hit_chest", "ual_knockback"], "lead_s": 0.02, "followup": None},
            },
        },
        {
            "attack": "valley_ghoul_shambling_lunge",
            "clip": "valley_ghoul_shambling_lunge",
            "label": "Valley Feral Ghoul Shambling Double-Claw Lunge",
            "short": "Ghoul Lunge",
            "style": "unarmed",
            "skill_min": 15,
            "base_dmg": 48,
            "poise_dmg": 44,
            "dmg_type": "cut",
            "target_zone": "chest",
            "hit_t": 0.68,
            "hit_y": 1.22,
            "dist_m": 1.45,
            "outcomes": {
                "parry": {"clips": ["parry", "dodge_step"], "lead_s": 0.14, "riposte": "ual_sword_a", "counter": "ual_sword_a"},
                "dodge": {"clips": ["dodge_back", "ual_roll"], "lead_s": 0.16, "counter": "slash_right"},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_hit_chest", "ual_knockback"], "lead_s": 0.03, "followup": None},
            },
        },
        {
            "attack": "cyberlich_float_manifold_cast",
            "clip": "cyberlich_float_manifold_cast",
            "label": "Wheel Cyber-Lich Levitating 4D Manifold Ley-Pulse",
            "short": "Manifold Cast",
            "style": "arcane",
            "ranged": True,
            "skill_min": 35,
            "base_dmg": 68,
            "poise_dmg": 58,
            "dmg_type": "shock",
            "target_zone": "chest",
            "hit_t": 1.85,
            "hit_y": 1.32,
            "dist_m": 2.8,
            "outcomes": {
                "parry": {"clips": ["ual_shield_up", "dodge_roll"], "lead_s": 0.14, "riposte": None, "counter": None},
                "dodge": {"clips": ["ual_roll", "dodge_step"], "lead_s": 0.16, "counter": None},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_knockback", "ual_hit_chest"], "lead_s": 0.03, "followup": None},
            },
        },
    ]
    new_link_ids = {lk["attack"] for lk in new_links}
    cl["links"] = [lk for lk in cl["links"] if lk.get("attack") not in new_link_ids] + new_links

    # 6 Required Fighter Profiles (`wheel_fourarm_cyberlich` uses `dorsal_4arm` + `fourarm_choreography`!)
    assert len(cl.get("fourarm_choreography", [])) == 8, "fourarm_choreography must remain 8 steps!"
    new_fighters = [
        {
            "id": "eternian_sanctum_jian_paladin",
            "label": "Eternal State Sanctum Jian & Tate Paladin",
            "short": "Sanctum Paladin",
            "style": "shield",
            "idle_clip": "ual_sword_idle",
            "hold": {
                "R": "msh_lizardman_jian_sword",
                "L": "msh_eternian_crest_tate",
            },
            "stats": {
                "melee_atk": 76,
                "melee_def": 78,
                "martial_arts": 52,
                "dodge": 58,
                "toughness": 74,
                "strength": 68,
                "dexterity": 74,
            },
            "people": "eternian",
            "tier": "heir_sentinel",
            "body": "mpfb_male",
            "skin": "#d6b89e",
            "hair": "bun01",
            "hair_color": "#161618",
            "eye_color": "#3d2e22",
            "morph": {"height": 0.10, "muscle": 0.44, "weight": -0.04},
        },
        {
            "id": "eternian_censor_halberdier",
            "label": "Eternal State Censorate Naginata Halberdier",
            "short": "Censor Halberdier",
            "style": "polearm",
            "hold": {
                "R": "msh_eternian_naginata",
            },
            "stats": {
                "melee_atk": 74,
                "melee_def": 72,
                "martial_arts": 48,
                "dodge": 56,
                "toughness": 70,
                "strength": 70,
                "dexterity": 72,
            },
            "people": "eternian",
            "tier": "censor",
            "body": "mpfb_male",
            "skin": "#cfa98c",
            "hair": "short02",
            "hair_color": "#18181a",
            "eye_color": "#3a2b1e",
            "morph": {"height": 0.08, "muscle": 0.46, "weight": 0.0},
        },
        {
            "id": "hayrant_crossbow_warden",
            "label": "Hayrant Pass Repeating-Crossbow Warden",
            "short": "Hayrant Warden",
            "style": "ranged",
            "hold": {
                "R": "msh_hist_longsong_repeating_crossbow",
            },
            "stats": {
                "melee_atk": 60,
                "melee_def": 62,
                "martial_arts": 42,
                "dodge": 64,
                "toughness": 70,
                "strength": 66,
                "dexterity": 78,
            },
            "people": "hayrant",
            "tier": "censorate_pass_picket",
            "body": "mpfb_male",
            "skin": "#c89e7e",
            "hair": "braid01",
            "hair_color": "#1c1816",
            "eye_color": "#483422",
            "morph": {"height": 0.06, "muscle": 0.48, "weight": 0.04},
        },
        {
            "id": "battered_lugger_corsair",
            "label": "Battered Isle Blockade-Lugger Cutlass Corsair",
            "short": "Lugger Corsair",
            "style": "sword",
            "hold": {
                "R": "msh_mariner_boarding_cutlass",
            },
            "stats": {
                "melee_atk": 72,
                "melee_def": 66,
                "martial_arts": 56,
                "dodge": 74,
                "toughness": 68,
                "strength": 68,
                "dexterity": 78,
            },
            "people": "ring_sea_mariners",
            "tier": "pir_ark_corsair",
            "body": "mpfb_male",
            "skin": "#b68868",
            "hair": "short04",
            "hair_color": "#221c18",
            "eye_color": "#4c3824",
            "morph": {"height": 0.04, "muscle": 0.50, "weight": 0.02},
        },
        {
            "id": "yusar_carcosa_shock_monk",
            "label": "Yusar Carcosa Faraday Insulator Shock-Monk",
            "short": "Carcosa Shock-Monk",
            "style": "polearm",
            "hold": {
                "R": "msh_hayrant_insulator_staff",
            },
            "mods": ["mod_arms_cyber"],
            "cyber_arms": True,
            "four_arms": True,
            "stats": {
                "melee_atk": 74,
                "melee_def": 70,
                "martial_arts": 80,
                "dodge": 70,
                "toughness": 74,
                "strength": 72,
                "dexterity": 76,
            },
            "people": "yusar",
            "tier": "electromonk",
            "body": "mpfb_male",
            "skin": "#9c7864",
            "hair": "short02",
            "hair_color": "#1a1e24",
            "eye_color": "#5ad4e6",
            "morph": {"height": 0.08, "muscle": 0.48, "weight": -0.02},
        },
        {
            "id": "wheel_fourarm_cyberlich",
            "label": "Wheel of Heaven Four-Arm Manifold Cyber-Lich",
            "short": "Wheel Cyber-Lich",
            "style": "dorsal_4arm",
            "choreography": "fourarm_choreography",
            "idle_clip": "cyberlich_float_manifold_cast",
            "hold": {
                "R": "msh_lich_voltaic_phylactery_crozier",
                "L": "msh_yusar_pallid_aegis",
            },
            "mods": ["mod_arms_cyber"],
            "bonus_slots": 1,
            "dorsal_4arm": True,
            "cyber_arms": True,
            "four_arms": True,
            "stats": {
                "melee_atk": 82,
                "melee_def": 80,
                "martial_arts": 78,
                "dodge": 62,
                "toughness": 90,
                "strength": 80,
                "dexterity": 78,
            },
            "people": "cyber_liches",
            "tier": "voltaic_lich",
            "body": "mpfb_male",
            "skin": "#868480",
            "hair": None,
            "hair_color": "#181a1c",
            "eye_color": "#6ff2ff",
            "morph": {"height": 0.20, "muscle": 0.28, "weight": -0.18},
        },
    ]
    new_fighter_ids = {f["id"] for f in new_fighters}
    cl["fighters"] = [f for f in cl["fighters"] if f.get("id") not in new_fighter_ids] + new_fighters

    COMBAT_LINKS_JSON.write_text(json.dumps(cl, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"  [COMBAT] Updated combat-links.json ({len(cl['links'])} links, {len(cl['fighters'])} fighters; +6 Eternia/Hayrant/Battered/Yusar/Wheel-Cyberlich profiles)")


def main() -> None:
    print("\n=== Building 16 Procedural Eternia/Farside/Hayrant/Battered/Yusar/Valley Clips + Activities + 6 Fighter Profiles ===")
    for b in ("male", "female"):
        _update_body_anims_glb(b)
    update_clips_json()
    update_activities_json()
    update_combat_links_json()
    print("  [OK] All 16 procedural clips, activity overrides & 6 fighter profiles compiled cleanly!")


if __name__ == "__main__":
    main()
