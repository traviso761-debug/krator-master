#!/usr/bin/env python3
"""
godot/tools/build_voth_character_clips.py
Deterministic 100%-Procedural Character Clip, Activity & Fighter Profile Builder for Subagent V6:

  1. Synthesizes 14 procedural character clips across `mpfb_male` & `mpfb_female` (`mpfb_giant` inherits male):
     - `voth_solstice_heart_offering`
     - `voth_ordinator_inquisition_stance`
     - `voth_tufek_kneel_aim_fire`
     - `voth_macahuitl_twohand_cleave`
     - `shim_cut_bundle_blitrit_reeds`
     - `shim_stir_blitrit_dye_vat`
     - `voth_silt_strider_handler_pole`
     - `bireme_chained_oar_stroke`
     - `cauldron_pitfighter_taunt_roar`
     - `retiarius_cast_net_sweep`
     - `slave_chaingang_trudge_haul`
     - `drum_sky_gate_hoist_pull`
     - `voth_sip_cacao_xocolatl`   (snout/mouth-safe IK + `face.at = "sip"`)
     - `voth_eat_tamale_flatbread` (snout/mouth-safe IK + `face.at = "sip"`)

  2. Appends/updates all 14 binary glTF animations (`0` broken tracks, exact quaternion continuity & loop closure)
     in `godot/data/characters/pieces/mpfb_{male,female}/anims.glb`, updates `skeleton.json` (`mpfb_male`,
     `mpfb_female`, `mpfb_giant`), and appends metadata into `godot/data/characters/clips.json`.

  3. Wires `by_people` overrides for `chichani`, `arcology_drum`, `arcology_torus`, `voth_arcologies`, and
     `captives_and_arena` in `godot/data/characters/activities.json` (using `vth_spiced_xocolatl_gourd`,
     `vth_tamale_maize_wrap`, `arc_drum_roasted_alecap_skewer`, `arc_torus_cider_flask`).

  4. Appends 4 fighter profiles (`voth_ordinator_inquisitor`, `voth_cuauhocelotl_jaguar`,
     `voth_janissary_tufekchi`, `drum_cauldron_gladiator`) + combat exchange links in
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

def _Rz(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]])


def _sm(x: float) -> float:
    x = max(0.0, min(1.0, float(x)))
    return x * x * (3.0 - 2.0 * x)


def _solve_legs_to(p: tc._Pose, loc: list, L_foot, R_foot, L_pole, R_pole, keep_foot_level: float = 0.85) -> None:
    """Two-bone leg IK from current `p.rig.hips` to `L_foot` and `R_foot` in figure frame."""
    J = p.J
    Rw0, _ = p.rig.fk(loc)
    for S, T, pole in (("Left", L_foot, L_pole), ("Right", R_foot, R_pole)):
        p.rig.reach(loc, J[S + "UpLeg"], J[S + "Leg"], J[S + "Foot"], np.asarray(T, float), np.asarray(pole, float))
        if keep_foot_level > 0.0:
            Rw, _ = p.rig.fk(loc)
            qa = np.array(mp.glbio.mat_quat(loc[J[S + "Foot"]]))
            qb = np.array(mp.glbio.mat_quat(Rw[J[S + "Leg"]].T @ Rw0[J[S + "Foot"]]))
            loc[J[S + "Foot"]] = mp._qm(mp._slerp(qa, qb, keep_foot_level))


def _finalize_clip(p: tc._Pose, times: np.ndarray, out: Dict[str, list], hs: List[np.ndarray] | None = None,
                   loop: bool = True, floor_lock: bool = True) -> Tuple[np.ndarray, Dict[str, np.ndarray], np.ndarray]:
    """Enforces sign-continuous unit quaternions, floor-penetration safety, and exact loop wrap."""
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
# 2. The 14 Procedural Voth / Shim / Arcology / Cauldron Clips
# ==============================================================================

def voth_solstice_heart_offering(c, clip, cycle: float = 4.6):
    """1. Voth Solstice sun-priest raising sacrificial heart/solar-knife skyward over the temple altar,
    tilting gaze to the zenith sun, holding in awe, then bowing in solemn invocation."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    L_ft0[0] -= sd * 0.05 * k_h
    R_ft0[0] += sd * 0.05 * k_h
    T = lambda f: f * cycle
    # [sky_w, bow_rx, chest_arch]
    keys = [
        (0.0,     [0.0,  0.06,  0.00], ""),
        (T(0.24), [1.0, -0.14, -0.16], "io"),
        (T(0.52), [1.0, -0.16, -0.18], "io"),
        (T(0.76), [0.2,  0.30,  0.12], "io"),
        (cycle,   [0.0,  0.06,  0.00], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        sky_w, bow_rx, arch = tc._k(keys, t)
        a = 2.0 * math.pi * t / cycle
        p.rig.hips = hips0 + np.array([0.0, (0.018 * sky_w - 0.025 * max(0.0, bow_rx)) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.1, 1.0], [sd * 0.30, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Rx(bow_rx * 0.55))
        p.turn(loc, "Spine1", mp._Rx(arch * 0.65 + bow_rx * 0.35))
        p.turn(loc, "Head", mp._Rx(-0.46 * sky_w + 0.35 * max(0.0, bow_rx)))
        _, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        # Right hand thrusts offering/solar-blade high toward zenith; Left hand open invocation beside it
        R_altar = np.array([sd * 0.10 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.30 * k_arm])
        R_zenith = np.array([sd * 0.08 * k_arm, hd[1] + (0.36 + 0.015 * math.sin(2.0 * a)) * k_arm, hd[2] + 0.18 * k_arm])
        R_pos = (1.0 - sky_w) * R_altar + sky_w * R_zenith
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.92, 0.38], [-sd * 0.65, -0.28, 0.70],
                       p.poleR(0.85, -0.5 + 0.6 * sky_w, -0.2), max_frac=0.95)
        L_altar = np.array([-sd * 0.12 * k_arm, sp2[1] - 0.06 * k_arm, sp2[2] + 0.28 * k_arm])
        L_zenith = np.array([-sd * 0.18 * k_arm, hd[1] + 0.26 * k_arm, hd[2] + 0.20 * k_arm])
        L_pos = (1.0 - sky_w) * L_altar + sky_w * L_zenith
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.90, 0.42], [sd * 0.65, 0.28, 0.70],
                       p.poleL(0.85, -0.5 + 0.5 * sky_w, -0.2), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.45 * (1.0 - 0.6 * sky_w))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def voth_ordinator_inquisition_stance(c, clip, cycle: float = 3.8):
    """2. Stern Ordinator Inquisitor watch/guard stance: golden mask-shield braced across left chest,
    solar mace / glaive held upright in authoritative readiness on right, measured inquisitorial scan."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = [-sd * 0.14 * k_h, p.P0[J["LeftFoot"]][1],  0.10 * k_h]
    R_ft = [ sd * 0.15 * k_h, p.P0[J["RightFoot"]][1], -0.10 * k_h]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        breath = math.sin(a)
        scan = 0.26 * math.sin(a) * (0.65 + 0.35 * math.cos(a))
        p.rig.hips = hips0 + np.array([0.0, (-0.02 + 0.008 * breath) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.28, 0.15, 1.0], [sd * 0.30, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Ry(sd * 0.16) @ mp._Rx(-0.04))
        p.turn(loc, "Spine1", mp._Rx(-0.03 + 0.015 * breath))
        p.turn(loc, "Head", mp._Ry(-sd * 0.12 + scan) @ mp._Rx(-0.04))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Left hand holds third-eye mask shield (`-X` boss forward `+Z`, `-Y` thumb up)
        L_pos = [-sd * 0.11 * k_arm, sp2[1] + (0.01 + 0.008 * breath) * k_arm, sp2[2] + 0.30 * k_arm]
        XL = np.array([-sd * 0.16, -0.06, -0.98])
        YL = np.array([0.0, -1.0, 0.06])
        p.grip_clamped(loc, "Left", L_pos, YL, np.cross(XL, YL), p.poleL(0.85, -0.75, -0.18))
        # Right hand holds solar mace / glaive haft upright at right rib/shoulder height
        R_pos = [sd * 0.26 * k_arm, sp2[1] + (0.04 + 0.010 * breath) * k_arm, sp2[2] + 0.18 * k_arm]
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.98, 0.18], [-sd * 0.25, -0.18, 0.95], p.poleR(0.90, -0.75, -0.25))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def voth_tufek_kneel_aim_fire(c, clip, cycle: float = 2.8):
    """3. Voth Janissary tufekchi kneeling rifle volley: drop cleanly onto right knee, shoulder & sight
    `msh_voth_janissary_solar_tufek` (`+Z` barrel forward, `grip: 'trigger'`), crisp recoil kick at `t=0.68s`, recover."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    L_kn = np.array([-sd * 0.13 * k_h, 0.085 * k_h,  0.30 * k_h])
    R_kn = np.array([ sd * 0.12 * k_h, 0.115 * k_h, -0.36 * k_h])
    hips_kn = np.array([0.0, 0.54 * k_h, -0.05 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        # Kneel in (0..0.18), aim & fire at u=0.24..0.68, rise back at u=0.80..1.00 for clean loop/combat link!
        w_kn = _sm(u / 0.18) * (1.0 - _sm((u - 0.78) / 0.20))
        kick = math.sin(math.pi * float(np.clip((u - 0.24) / 0.14, 0.0, 1.0))) ** 1.6 * w_kn
        p.rig.hips = (1.0 - w_kn) * hips0 + w_kn * (hips_kn + np.array([0.0, 0.012 * kick * k_h, -0.035 * kick * k_h]))
        L_f = (1.0 - w_kn) * L_ft0 + w_kn * L_kn
        R_f = (1.0 - w_kn) * R_ft0 + w_kn * R_kn
        _solve_legs_to(p, loc, L_f, R_f, [-sd * 0.24, 0.35, 1.0], [sd * 0.22, -0.45 * w_kn + 0.15, 1.0], keep_foot_level=0.65)

        p.turn(loc, "Spine", mp._Ry(sd * 0.34 * w_kn) @ mp._Rx(0.08 * w_kn - 0.10 * kick))
        p.turn(loc, "Spine1", mp._Ry(sd * 0.16 * w_kn) @ mp._Rx(-0.06 * kick))
        p.turn(loc, "Head", mp._Ry(-sd * 0.44 * w_kn) @ mp._Rx(0.08 * w_kn - 0.08 * kick))
        _, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        # Trigger grip on RightHand (`+Z` forward along barrel, `-Y` buttstock down/in), LeftHand cradling forestock ahead!
        aim_y = (1.0 - w_kn) * (sp2[1] - 0.04 * k_arm) + w_kn * (0.5 * (sp2[1] + hd[1]) + (0.02 + 0.03 * kick) * k_arm)
        R_pos = np.array([sd * (0.14 - 0.03 * w_kn) * k_arm, aim_y, sp2[2] + (0.20 - 0.05 * kick) * k_arm])
        L_pos = np.array([sd * 0.02 * k_arm, aim_y + (0.02 + 0.05 * kick) * k_arm, sp2[2] + (0.46 - 0.05 * kick) * k_arm])
        barrel = L_pos - R_pos
        barrel /= max(1e-8, float(np.linalg.norm(barrel)))
        YR = np.cross(barrel, np.array([-sd * 1.0, 0.15, 0.0]))
        p.grip_clamped(loc, "Right", R_pos, YR, barrel, p.poleR(0.85, -0.75, -0.25), max_frac=0.95)
        # Left palm up under solar-tufek barrel forestock
        XL = np.array([0.0, 1.0, 0.0])
        p.grip_clamped(loc, "Left", L_pos, np.cross(barrel, XL), barrel, p.poleL(0.65, -0.90, 0.15), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def voth_macahuitl_twohand_cleave(c, clip, dur: float = 1.65):
    """4. Cuauhocelotl Jaguar warrior explosive two-handed obsidian macahuitl cleave: high right-shoulder
    coiled windup (clear of skull/jaw!) -> lunging diagonal cleave across ribcage -> crisp guard recovery."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.14 * k_h])
    R_ft0 = np.array([ sd * 0.17 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / dur
        w_wind = _sm(u / 0.28) * (1.0 - _sm((u - 0.30) / 0.14))
        w_cleave = _sm((u - 0.26) / 0.18) * (1.0 - _sm((u - 0.62) / 0.32))
        step_arc = math.sin(math.pi * float(np.clip((u - 0.18) / 0.24, 0.0, 1.0)))
        p.rig.hips = hips0 + np.array([0.0, (-0.06 - 0.08 * w_cleave + 0.03 * w_wind) * k_h, (0.16 * w_cleave - 0.05 * w_wind) * k_h])
        L_f = L_ft0 + np.array([0.0, 0.06 * step_arc * k_h, 0.22 * w_cleave * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.35, 0.2, 1.0], [sd * 0.38, 0.15, 1.0], keep_foot_level=0.8)

        yaw_torso = sd * (0.36 * w_wind - 0.44 * w_cleave)
        lean_torso = -0.10 * w_wind + 0.24 * w_cleave
        p.turn(loc, "Spine", mp._Ry(yaw_torso * 0.6) @ mp._Rx(lean_torso * 0.6))
        p.turn(loc, "Spine1", mp._Ry(yaw_torso * 0.4) @ mp._Rx(lean_torso * 0.4))
        p.turn(loc, "Head", mp._Ry(-yaw_torso * 0.65) @ mp._Rx(-0.08 * w_cleave))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Two-handed grip kept well lateral/ahead so left support arm NEVER crosses jaw/throat (`clear_jaw`)!
        R_grd = np.array([ sd * 0.16 * k_arm, sp2[1] + 0.02 * k_arm, sp2[2] + 0.30 * k_arm])
        R_wnd = np.array([ sd * 0.34 * k_arm, sp2[1] + 0.34 * k_arm, sp2[2] + 0.10 * k_arm])
        R_hit = np.array([-sd * 0.16 * k_arm, sp2[1] - 0.16 * k_arm, sp2[2] + 0.42 * k_arm])
        w_grd = max(0.0, 1.0 - w_wind - w_cleave)
        R_pos = w_grd * R_grd + w_wind * R_wnd + w_cleave * R_hit
        YR = w_grd * np.array([-sd * 0.18, 0.92, 0.34]) + w_wind * np.array([sd * 0.28, 0.84, -0.46]) + w_cleave * np.array([-sd * 0.64, -0.32, 0.70])
        YR /= max(1e-8, float(np.linalg.norm(YR)))
        ZR = w_grd * np.array([0.0, -0.34, 0.94]) + w_wind * np.array([-sd * 0.40, 0.45, 0.80]) + w_cleave * np.array([-sd * 0.52, -0.58, -0.62])
        p.grip_clamped(loc, "Right", R_pos, YR, ZR, p.poleR(0.95, -0.45, -0.30), max_frac=0.95)
        L_pos = R_pos - YR * (0.13 * k_arm)
        p.grip_clamped(loc, "Left", L_pos, -YR, ZR, p.poleL(0.85, -0.65, 0.15), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def shim_cut_bundle_blitrit_reeds(c, clip, cycle: float = 3.2):
    """5. Lake of Shim marsh reed-cutter: stooping low, Left hand gathering upright Blitrit purple stalks
    while Right hand sweeps `reed_harvesting_sickle` across their bases, then lifting to bundle."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.15 * k_h, p.P0[J["LeftFoot"]][1],  0.12 * k_h])
    R_ft0 = np.array([ sd * 0.15 * k_h, p.P0[J["RightFoot"]][1], -0.08 * k_h])
    T = lambda f: f * cycle
    # [h_drop, lean, sweep_x, lift_bundle]
    keys = [
        (0.0,     [0.22, 0.44,  0.28, 0.0], ""),
        (T(0.28), [0.26, 0.48, -0.14, 0.0], "io"),  # crisp horizontal sickle cut!
        (T(0.58), [0.06, 0.16,  0.12, 1.0], "io"),  # lift gathered Blitrit reed bundle to waist
        (T(0.78), [0.08, 0.18,  0.16, 0.8], "io"),
        (cycle,   [0.22, 0.44,  0.28, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, sw_x, lift_b = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.05 * h_drop * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.15, 1.0], [sd * 0.30, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Rx(lean * 0.62) @ mp._Ry(-sd * 0.16 * sw_x))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.38))
        p.turn(loc, "Head", mp._Rx(0.28 + 0.20 * (1.0 - lift_b)))
        # Left hand grasps reed stalks at knee height, lifting to waist during bundle phase
        L_pos = np.array([-sd * 0.10 * k_arm, (0.48 + 0.38 * lift_b) * k_h, (0.42 - 0.08 * lift_b) * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -1.0, 0.15], [sd * 0.75, 0.1, 0.65], p.poleL(0.85, -0.85, -0.20))
        # Right hand sweeps sickle horizontally below Left hand, then tucks bundle tie
        R_pos = np.array([sd * sw_x * k_arm, (0.34 + 0.48 * lift_b) * k_h, (0.44 - 0.08 * lift_b) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.72, 0.25 + 0.45 * lift_b, 0.64], [0.0, -0.65, 0.76], p.poleR(0.90, -0.80, -0.25))
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def shim_stir_blitrit_dye_vat(c, clip, cycle: float = 3.0):
    """6. Lake of Shim / Canton dye-worker stirring a steaming Blitrit purple vat with a two-handed
    wooden dye-paddle in a smooth Figure-8 plunge & swirl."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.06 * k_h])
    R_ft0 = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.06 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        sx_fig8 = 0.14 * math.sin(a)
        sz_fig8 = 0.09 * math.sin(2.0 * a)
        plunge = 0.04 * math.cos(a)
        p.rig.hips = hips0 + np.array([sd * 0.025 * math.sin(a) * k_h, (-0.04 + 0.015 * math.cos(2.0 * a)) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.12, 1.0], [sd * 0.30, 0.12, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Rx(0.20 + 0.04 * math.cos(a)) @ mp._Ry(-sd * 0.14 * math.sin(a)))
        p.turn(loc, "Spine1", mp._Rx(0.10))
        p.turn(loc, "Head", mp._Rx(0.36) @ mp._Ry(-sd * 0.10 * math.sin(a)))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Lower Right hand guides shaft over vat rim; upper Left hand caps top T-handle
        R_pos = np.array([(sd * 0.08 + sx_fig8) * k_arm, sp2[1] + (-0.24 + plunge) * k_arm, sp2[2] + (0.38 + sz_fig8) * k_arm])
        L_pos = np.array([(-sd * 0.04 + 0.55 * sx_fig8) * k_arm, sp2[1] + (0.04 + plunge) * k_arm, sp2[2] + (0.30 + 0.55 * sz_fig8) * k_arm])
        shaft = L_pos - R_pos
        p.grip_clamped(loc, "Right", R_pos, shaft, [-sd * 0.85, 0.0, 0.52], p.poleR(0.90, -0.80, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left", L_pos, -shaft, [sd * 0.85, 0.0, 0.52], p.poleL(0.85, -0.75, 0.10), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.94)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def voth_silt_strider_handler_pole(c, clip, cycle: float = 3.4):
    """7. Silt-Strider guild mahout standing wide on the swaying neck-pulpit, working a long chitin
    steering pole forward and down toward the strider's ganglia while knees absorb the hexapod stride."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.19 * k_h, p.P0[J["LeftFoot"]][1],  0.10 * k_h])
    R_ft0 = np.array([ sd * 0.19 * k_h, p.P0[J["RightFoot"]][1], -0.10 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        sway = 0.032 * math.sin(a)
        bob = 0.028 * math.cos(2.0 * a)
        prod = max(0.0, math.sin(a)) ** 1.5
        p.rig.hips = hips0 + np.array([sd * sway * k_h, (-0.06 + bob) * k_h, 0.02 * prod * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.36, 0.18, 1.0], [sd * 0.36, 0.18, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Ry(sd * 0.18) @ mp._Rx(0.08 + 0.06 * prod))
        p.turn(loc, "Head", mp._Ry(-sd * 0.14) @ mp._Rx(0.14 + 0.08 * prod))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Long handler pole slanted forward & slightly down (`+Y` shaft forward-down from Right rear hand through Left front hand!)
        R_pos = np.array([sd * 0.20 * k_arm, sp2[1] - (0.08 - 0.03 * prod) * k_arm, sp2[2] + (0.14 + 0.10 * prod) * k_arm])
        L_pos = np.array([-sd * 0.02 * k_arm, sp2[1] - (0.18 + 0.05 * prod) * k_arm, sp2[2] + (0.40 + 0.12 * prod) * k_arm])
        pole_dir = L_pos - R_pos
        p.grip_clamped(loc, "Right", R_pos, pole_dir, [0.0, -1.0, 0.2], p.poleR(0.90, -0.80, -0.30), max_frac=0.95)
        p.grip_clamped(loc, "Left", L_pos, -pole_dir, [0.0, -1.0, 0.2], p.poleL(0.80, -0.85, -0.10), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def bireme_chained_oar_stroke(c, clip, cycle: float = 2.4):
    """8. Seated Almua chitin-bireme chained galley rower (`from: 'sit'`): deep forward reach over shins ->
    full-back power haul pulling heavy sweep oar handle to solar plexus -> exhausted drop & feathered return."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.642 if hips0[1] > 0.3 else 1.0
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = np.array([-sd * 0.14 * k_h, p.P0[J["LeftFoot"]][1],  0.34 * k_h])
    R_ft = np.array([ sd * 0.14 * k_h, p.P0[J["RightFoot"]][1], 0.34 * k_h])
    T = lambda f: f * cycle
    # [oar_z, oar_y, spine_lean, head_rx]
    keys = [
        (0.0,     [0.54, -0.16,  0.44,  0.22], ""),
        (T(0.42), [0.14,  0.04, -0.26, -0.18], "io"),  # heavy chained lean-back finish
        (T(0.56), [0.14, -0.06, -0.22,  0.10], "io"),  # push oar butt down to feather blade
        (cycle,   [0.54, -0.16,  0.44,  0.22], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        oz, oy, lean, h_rx = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, 0.0, -0.04 * lean * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.22, 0.45, 1.0], [sd * 0.22, 0.45, 1.0], keep_foot_level=0.8)
        p.turn(loc, "Spine", mp._Rx(lean * 0.58))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.42))
        p.turn(loc, "Head", mp._Rx(h_rx))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Both chained wrists haul heavy single bireme sweep loom (`x = +0.16` & `-0.10`, shaft angling out port/starboard)
        R_pos = np.array([ sd * 0.16 * k_arm, sp2[1] + oy * k_arm, sp2[2] + oz * k_arm])
        L_pos = np.array([-sd * 0.12 * k_arm, sp2[1] + (oy + 0.03) * k_arm, sp2[2] + oz * k_arm])
        oar_ax = np.array([sd * 0.94, -0.28, 0.18])
        p.grip_clamped(loc, "Right", R_pos, oar_ax, [0.0, -0.75, 0.66], p.poleR(0.95, -0.60, -0.35), max_frac=0.95)
        p.grip_clamped(loc, "Left", L_pos, -oar_ax, [0.0, -0.75, 0.66], p.poleL(0.95, -0.60, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True, floor_lock=False)


def cauldron_pitfighter_taunt_roar(c, clip, cycle: float = 3.0):
    """9. Drum Cauldron arena gladiator taunt: two fierce right-fist chest/shield thumps -> wide-flung
    eagle-spread arms & arched chest roaring up at the tiered arena galleries!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = np.array([-sd * 0.18 * k_h, p.P0[J["LeftFoot"]][1],  0.08 * k_h])
    R_ft = np.array([ sd * 0.18 * k_h, p.P0[J["RightFoot"]][1], -0.08 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        # Phase 1 (0.06..0.38): two chest thumps; Phase 2 (0.42..0.84): wide arena roar!
        thump_env = _sm(u / 0.08) * (1.0 - _sm((u - 0.34) / 0.08))
        thump_hit = abs(math.sin(math.pi * 2.0 * min(1.0, max(0.0, (u - 0.06) / 0.30)))) * thump_env
        roar_w = _sm((u - 0.40) / 0.14) * (1.0 - _sm((u - 0.80) / 0.16))
        p.rig.hips = hips0 + np.array([0.0, (-0.05 - 0.04 * roar_w) * k_h, 0.03 * roar_w * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.36, 0.18, 1.0], [sd * 0.36, 0.18, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Rx(-0.16 * roar_w + 0.05 * thump_hit))
        p.turn(loc, "Spine1", mp._Rx(-0.18 * roar_w))
        p.turn(loc, "Head", mp._Rx(-0.38 * roar_w) @ mp._Ry(0.18 * math.sin(4.0 * math.pi * u) * roar_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_grd = np.array([sd * 0.24 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.22 * k_arm])
        R_thp = np.array([sd * (0.18 - 0.14 * thump_hit) * k_arm, sp2[1] + 0.02 * k_arm, sp2[2] + (0.34 - 0.12 * thump_hit) * k_arm])
        R_ror = np.array([sd * 0.44 * k_arm, sp2[1] + 0.24 * k_arm, sp2[2] - 0.04 * k_arm])
        w_base = max(0.0, 1.0 - thump_env - roar_w)
        R_pos = w_base * R_grd + thump_env * R_thp + roar_w * R_ror
        L_pos = (1.0 - roar_w) * np.array([-sd * 0.20 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.26 * k_arm]) + roar_w * np.array([-sd * 0.44 * k_arm, sp2[1] + 0.24 * k_arm, sp2[2] - 0.04 * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [sd * 0.35, 0.90, 0.25], [0.0, -0.25, 0.96], p.poleR(0.95, -0.55, -0.30), max_frac=0.95)
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.92, 0.38], [sd * 0.55, 0.30, 0.78], p.poleL(0.95, -0.55, -0.30), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def retiarius_cast_net_sweep(c, clip, dur: float = 1.9):
    """10. Arena retiarius gladiator net-cast sweep: Left arm coils weighted net back across left hip while
    Right hand poises trident guard, then explosive torso rotation hurling the net forward-right!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.14 * k_h])
    R_ft0 = np.array([ sd * 0.17 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / dur
        w_coil = _sm(u / 0.28) * (1.0 - _sm((u - 0.32) / 0.14))
        w_cast = _sm((u - 0.28) / 0.20) * (1.0 - _sm((u - 0.68) / 0.28))
        p.rig.hips = hips0 + np.array([0.0, (-0.06 - 0.06 * w_cast) * k_h, 0.14 * w_cast * k_h])
        L_f = L_ft0 + np.array([0.0, 0.0, 0.18 * w_cast * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.34, 0.2, 1.0], [sd * 0.36, 0.15, 1.0], keep_foot_level=0.82)
        yaw = sd * (-0.42 * w_coil + 0.52 * w_cast)
        p.turn(loc, "Spine", mp._Ry(yaw * 0.62) @ mp._Rx(0.14 * w_cast))
        p.turn(loc, "Spine1", mp._Ry(yaw * 0.38) @ mp._Rx(0.08 * w_cast))
        p.turn(loc, "Head", mp._Ry(-yaw * 0.72))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Left hand sweeps net from coiled left hip out & across front!
        w_grd = max(0.0, 1.0 - w_coil - w_cast)
        L_pos = (
            w_grd * np.array([-sd * 0.20 * k_arm, sp2[1] - 0.06 * k_arm, sp2[2] + 0.26 * k_arm])
            + w_coil * np.array([-sd * 0.36 * k_arm, sp2[1] - 0.14 * k_arm, sp2[2] - 0.12 * k_arm])
            + w_cast * np.array([ sd * 0.12 * k_arm, sp2[1] + 0.10 * k_arm, sp2[2] + 0.48 * k_arm])
        )
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.85, 0.52], [sd * 0.35, 0.48, 0.80], p.poleL(0.90, -0.65, -0.25), max_frac=0.96)
        # Right hand poises trident ready beside right hip/ribs
        R_pos = np.array([sd * (0.28 + 0.06 * w_cast) * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + (0.14 - 0.12 * w_cast) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.38, 0.92], [-sd * 0.25, -0.90, 0.36], p.poleR(0.95, -0.70, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92 * (1.0 - 0.65 * w_cast))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def slave_chaingang_trudge_haul(c, clip):
    """11. Heavy bowed-back Nazar salvage / quarry chain-gang trudge walk (`from: 'walk'`, 1.55x slower cadence):
    both hands gripping heavy iron haul-chain / tow-hawser over right shoulder, trudging forward at 0.88 m/s."""
    times0, rots0, hips0 = clip
    times = times0 * 1.55
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips0[:, 1])) / 0.942
    k_arm = p0.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    out = tc._with_curls(c, rots0.keys(), curlR, curlL)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        a = 2.0 * math.pi * float(times[f]) / dur
        strain = 0.04 * math.sin(2.0 * a)
        p.turn(loc, "Spine", mp._Rx(0.32 + strain) @ mp._Ry(-sd * 0.08))
        p.turn(loc, "Spine1", mp._Rx(0.20))
        p.turn(loc, "Head", mp._Rx(0.28 - 0.5 * strain) @ mp._Ry(sd * 0.10 * math.sin(a)))
        _, P = p.rig.fk(loc)
        shR = P[J["RightArm"]]
        # Both hands grip haul-hawser / shoulder chain in front of right clavicle
        R_pos = shR + np.array([-sd * 0.03 * k_arm, 0.04 * k_arm, 0.14 * k_arm])
        L_pos = shR + np.array([-sd * 0.12 * k_arm, -0.04 * k_arm, 0.22 * k_arm])
        hawser = np.array([sd * 0.15, 0.35, -0.92])
        p.grip_clamped(loc, "Right", R_pos, hawser, [0.0, -0.92, -0.38], p.poleR(0.85, -0.85, -0.20), max_frac=0.94)
        p.grip_clamped(loc, "Left", L_pos, -hawser, [0.0, -0.92, -0.38], p.poleL(0.85, -0.85, 0.10), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        # Linear forward trudge progression (stripped into `root_speed` on export!)
        hs.append(hips0[f] + np.array([0.0, -0.04 * k_h, 0.88 * k_h * float(times[f])]))
    return _finalize_clip(p0, times, out, hs, loop=True, floor_lock=True)


def drum_sky_gate_hoist_pull(c, clip, cycle: float = 2.8):
    """12. Arcology Drum Sky-Gate counterweight chain-hoist pull: reach high overhead on vertical hoist chain,
    sink hips into a deep full-weight downward haul, hand-over-hand re-grip."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.08 * k_h])
    R_ft0 = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.08 * k_h])
    T = lambda f: f * cycle
    # [h_drop, lean, ry_f, ly_f]
    keys = [
        (0.0,     [0.00, -0.08, 1.56, 1.34], ""),
        (T(0.42), [0.22,  0.22, 0.94, 0.78], "in"),   # heavy full-body downward chain haul!
        (T(0.58), [0.20,  0.20, 0.92, 1.18], "io"),   # Left hand reaches back up first
        (T(0.80), [0.06,  0.02, 1.38, 1.36], "io"),   # Right hand climbs above Left
        (cycle,   [0.00, -0.08, 1.56, 1.34], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, ry_f, ly_f = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.05 * h_drop * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.32, 0.15, 1.0], [sd * 0.32, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, "Spine", mp._Rx(lean * 0.60))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.40))
        p.turn(loc, "Head", mp._Rx(-0.32 + 0.38 * max(0.0, lean)))
        p.grip_clamped(loc, "Right", [ sd * 0.04 * k_arm, ry_f * k_h, 0.34 * k_arm],
                       [0.0, 1.0, 0.05], [-sd * 0.75, 0.0, 0.66], p.poleR(0.85, -0.55, -0.20), max_frac=0.96)
        p.grip_clamped(loc, "Left",  [-sd * 0.04 * k_arm, ly_f * k_h, 0.34 * k_arm],
                       [0.0, -1.0, -0.05], [sd * 0.75, 0.0, 0.66], p.poleL(0.85, -0.55, -0.20), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def voth_sip_cacao_xocolatl(c, clip, cycle: float = 4.2):
    """13. Snout/mouth-safe ceremonial/canton sip of spiced cacao xocolatl (`vth_spiced_xocolatl_gourd`,
    `arc_torus_cider_flask`): Right hand raises gourd along a generous forward-clear arc (`z >= hd[2] + 0.20`)
    so rim (`point: [0.0, 0.065, 0.02]`) meets `Head` `sip` cleanly with zero chin/snout collision!"""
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
        # Smooth sip window matching `when: [[1.35, 2.85]]` on 4.2s loop (`u in [0.32, 0.68]`)
        w_sip = _sm((u - 0.22) / 0.14) * (1.0 - _sm((u - 0.66) / 0.15))
        # Mid-journey forward clearance bow so gourd sweeps well outside chin/snout (`+7 cm` extra Z!)
        arc_clear = 4.0 * w_sip * (1.0 - w_sip)
        p.rig.hips = hips0 + np.array([0.0, 0.005 * math.sin(2.0 * math.pi * u) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(-0.05 * w_sip))
        R_head_tilt = mp._Rx(-0.18 * w_sip)
        p.turn(loc, "Head", R_head_tilt)
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        # Exact `sip` point in figure frame (`[0, 0.01, 0.18]` rotated by Head) minus gourd rim offset `[0, 0.065, 0.02]`
        sip_world = hd + Rw[J["Head"]] @ np.array([0.0, 0.01 * k_h, 0.185 * k_arm])
        R_rest = np.array([sd * 0.11 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.28 * k_arm])
        R_sip = sip_world + np.array([sd * 0.02 * k_arm, -0.055 * k_arm, 0.015 * k_arm])
        R_pos = (1.0 - w_sip) * R_rest + w_sip * R_sip + np.array([0.0, 0.0, 0.07 * arc_clear * k_arm])
        tilt = 0.56 * w_sip
        YR = np.array([0.0, math.cos(tilt), -math.sin(tilt)])
        ZR = np.array([-sd * 0.68, math.sin(tilt) * 0.73, math.cos(tilt) * 0.73])
        p.grip_clamped(loc, "Right", R_pos, YR, ZR, p.poleR(0.85, -0.75, -0.15), max_frac=0.95)
        # Left hand rests gracefully at waist / supports gourd base slightly below
        L_pos = np.array([-sd * 0.12 * k_arm, sp2[1] - 0.16 * k_arm, sp2[2] + 0.24 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -1.0, 0.15], [sd * 0.68, 0.1, 0.72], p.poleL(0.85, -0.85, -0.20))
        tc._apply_curl(c, loc, curlR, 0.78)
        tc._apply_curl(c, loc, curlL, 0.62)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def voth_eat_tamale_flatbread(c, clip, cycle: float = 4.0):
    """14. Snout/mouth-safe eating of Vothic maize-husk tamale / Drum roasted alecap skewer
    (`vth_tamale_maize_wrap`, `arc_drum_roasted_alecap_skewer` in Left hand; optional cup/gourd in Right):
    Left hand brings bite cleanly along a snout-safe forward arc to `sip` (`when: [[1.15, 2.45]]`), followed by subtle chew."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Left") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        # Bite window matching `when: [[1.15, 2.45]]` on 4.0s loop (`u in [0.29, 0.61]`)
        w_bite = _sm((u - 0.19) / 0.13) * (1.0 - _sm((u - 0.59) / 0.14))
        w_chew = _sm((u - 0.55) / 0.10) * (1.0 - _sm((u - 0.88) / 0.10))
        arc_clear = 4.0 * w_bite * (1.0 - w_bite)
        p.rig.hips = hips0 + np.array([0.0, 0.005 * math.sin(2.0 * math.pi * u) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)
        chew_nod = 0.035 * math.sin(2.0 * math.pi * 3.0 * u) * w_chew
        p.turn(loc, "Spine", mp._Rx(0.04 * w_bite))
        p.turn(loc, "Head", mp._Rx(0.08 * w_bite + chew_nod))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        sip_world = hd + Rw[J["Head"]] @ np.array([0.0, 0.01 * k_h, 0.185 * k_arm])
        L_rest = np.array([-sd * 0.12 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.29 * k_arm])
        L_mouth = sip_world + np.array([-sd * 0.025 * k_arm, -0.02 * k_arm, 0.02 * k_arm])
        L_pos = (1.0 - w_bite) * L_rest + w_bite * L_mouth + np.array([0.0, 0.0, 0.07 * arc_clear * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [sd * 0.25, -0.92, 0.30], [sd * 0.68, 0.22, 0.70],
                       p.poleL(0.85, -0.75, -0.15), max_frac=0.95)
        # Right hand holds accompanying cup/bowl level at solar plexus
        R_pos = np.array([sd * 0.13 * k_arm, sp2[1] - 0.14 * k_arm, sp2[2] + 0.26 * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 1.0, 0.05], [-sd * 0.68, 0.0, 0.73], p.poleR(0.85, -0.85, -0.20))
        tc._apply_curl(c, loc, curlR, 0.75)
        tc._apply_curl(c, loc, curlL, 0.86)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


VOTH_CLIP_SPECS: List[Tuple[str, str, Callable, Dict[str, Any]]] = [
    (
        "voth_solstice_heart_offering", "idle", voth_solstice_heart_offering,
        {
            "key": "voth_solstice_heart_offering",
            "derive": {"trade": "voth_solstice_heart_offering", "from": "idle"},
            "label": "Voth Solstice zenith heart & knife offering",
            "group": "social",
            "loop": True,
            "hold": {"R": ["msh_voth_obsidian_moonblade", "msh_voth_solar_mace"]},
        },
    ),
    (
        "voth_ordinator_inquisition_stance", "combat_idle", voth_ordinator_inquisition_stance,
        {
            "key": "voth_ordinator_inquisition_stance",
            "derive": {"trade": "voth_ordinator_inquisition_stance", "from": "combat_idle"},
            "label": "Voth Ordinator Inquisitor watch stance",
            "group": "melee",
            "loop": True,
            "hold": {
                "R": ["msh_voth_solar_mace", "msh_voth_sun_eater_glaive", "msh_voth_elegant_kilij"],
                "L": ["msh_voth_golden_third_eye_mask_shield", "msh_voth_eclipse_carapace_shield"],
            },
        },
    ),
    (
        "voth_tufek_kneel_aim_fire", "combat_idle", voth_tufek_kneel_aim_fire,
        {
            "key": "voth_tufek_kneel_aim_fire",
            "derive": {"trade": "voth_tufek_kneel_aim_fire", "from": "combat_idle"},
            "label": "Voth Janissary kneel, aim & fire solar tufek",
            "group": "ranged",
            "loop": False,
            "hold": {"R": ["msh_voth_janissary_solar_tufek", "msh_voth_drum_boiler_blunderbuss"]},
            "two_hands": ["msh_voth_janissary_solar_tufek", "msh_voth_drum_boiler_blunderbuss"],
        },
    ),
    (
        "voth_macahuitl_twohand_cleave", "combat_idle", voth_macahuitl_twohand_cleave,
        {
            "key": "voth_macahuitl_twohand_cleave",
            "derive": {"trade": "voth_macahuitl_twohand_cleave", "from": "combat_idle"},
            "label": "Cuauhocelotl two-handed macahuitl cleave",
            "group": "melee",
            "loop": False,
            "clear_jaw": True,
            "hold": {"R": ["msh_voth_obsidian_moonblade", "msh_voth_drum_rail_sword"]},
            "two_hands": ["msh_voth_obsidian_moonblade", "msh_voth_drum_rail_sword"],
        },
    ),
    (
        "shim_cut_bundle_blitrit_reeds", "idle", shim_cut_bundle_blitrit_reeds,
        {
            "key": "shim_cut_bundle_blitrit_reeds",
            "derive": {"trade": "shim_cut_bundle_blitrit_reeds", "from": "idle"},
            "label": "Lake of Shim cut & bundle Blitrit reeds",
            "group": "work",
            "loop": True,
            "hold": {"R": ["reed_harvesting_sickle", "sickle"]},
            "fist": ["R", "L"],
        },
    ),
    (
        "shim_stir_blitrit_dye_vat", "idle", shim_stir_blitrit_dye_vat,
        {
            "key": "shim_stir_blitrit_dye_vat",
            "derive": {"trade": "shim_stir_blitrit_dye_vat", "from": "idle"},
            "label": "Stir steaming Blitrit purple dye vat",
            "group": "work",
            "loop": True,
            "hold": {"R": ["paddle", "reed_totora_punt_pole"]},
            "two_hands": ["paddle", "reed_totora_punt_pole"],
        },
    ),
    (
        "voth_silt_strider_handler_pole", "idle", voth_silt_strider_handler_pole,
        {
            "key": "voth_silt_strider_handler_pole",
            "derive": {"trade": "voth_silt_strider_handler_pole", "from": "idle"},
            "label": "Silt-Strider guild handler steering pole",
            "group": "work",
            "loop": True,
            "hold": {"R": ["reed_totora_punt_pole", "goad"]},
            "two_hands": ["reed_totora_punt_pole", "goad"],
        },
    ),
    (
        "bireme_chained_oar_stroke", "sit", bireme_chained_oar_stroke,
        {
            "key": "bireme_chained_oar_stroke",
            "derive": {"trade": "bireme_chained_oar_stroke", "from": "sit"},
            "label": "Almua chitin-bireme chained oar stroke",
            "group": "work",
            "loop": True,
            "hold": {"R": ["oar"]},
            "two_hands": ["oar"],
        },
    ),
    (
        "cauldron_pitfighter_taunt_roar", "combat_idle", cauldron_pitfighter_taunt_roar,
        {
            "key": "cauldron_pitfighter_taunt_roar",
            "derive": {"trade": "cauldron_pitfighter_taunt_roar", "from": "combat_idle"},
            "label": "Drum Cauldron pitfighter chest-beat & roar",
            "group": "melee",
            "loop": True,
            "hold": {
                "R": ["msh_voth_drum_rail_sword", "msh_arena_retiarius_trident"],
                "L": ["msh_voth_drum_barrel_shield", "net"],
            },
        },
    ),
    (
        "retiarius_cast_net_sweep", "combat_idle", retiarius_cast_net_sweep,
        {
            "key": "retiarius_cast_net_sweep",
            "derive": {"trade": "retiarius_cast_net_sweep", "from": "combat_idle"},
            "label": "Arena retiarius weighted net-cast sweep",
            "group": "melee",
            "loop": False,
            "hold": {
                "R": ["msh_arena_retiarius_trident", "msh_yonni_trident"],
                "L": ["net"],
            },
        },
    ),
    (
        "slave_chaingang_trudge_haul", "walk", slave_chaingang_trudge_haul,
        {
            "key": "slave_chaingang_trudge_haul",
            "derive": {"trade": "slave_chaingang_trudge_haul", "from": "walk"},
            "label": "Captive chain-gang bowed trudge & haul",
            "group": "move",
            "loop": True,
            "fist": ["R", "L"],
        },
    ),
    (
        "drum_sky_gate_hoist_pull", "idle", drum_sky_gate_hoist_pull,
        {
            "key": "drum_sky_gate_hoist_pull",
            "derive": {"trade": "drum_sky_gate_hoist_pull", "from": "idle"},
            "label": "Drum Sky-Gate overhead chain-hoist pull",
            "group": "work",
            "loop": True,
            "fist": ["R", "L"],
        },
    ),
    (
        "voth_sip_cacao_xocolatl", "idle", voth_sip_cacao_xocolatl,
        {
            "key": "voth_sip_cacao_xocolatl",
            "derive": {"trade": "voth_sip_cacao_xocolatl", "from": "idle"},
            "label": "Sip spiced Vothic cacao xocolatl gourd",
            "group": "life",
            "loop": True,
            "hold": {"R": ["vth_spiced_xocolatl_gourd", "arc_torus_cider_flask", "pher_spiced_cacao_cup", "cup"]},
            "face": {"hand": "R", "at": "sip", "point": [0.0, 0.065, 0.02], "when": [[1.35, 2.85]], "ease": 0.35},
        },
    ),
    (
        "voth_eat_tamale_flatbread", "idle", voth_eat_tamale_flatbread,
        {
            "key": "voth_eat_tamale_flatbread",
            "derive": {"trade": "voth_eat_tamale_flatbread", "from": "idle"},
            "label": "Eat Vothic maize tamale / alecap skewer",
            "group": "life",
            "loop": True,
            "hold": {
                "L": ["vth_tamale_maize_wrap", "arc_drum_roasted_alecap_skewer", "bread"],
                "R": ["vth_spiced_xocolatl_gourd", "arc_torus_cider_flask", "cup"],
            },
            "face": {"hand": "L", "at": "sip", "point": [0.035, 0.02, 0.025], "when": [[1.15, 2.45]], "ease": 0.35},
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

    # Extract the 4 clean base clips (`idle`, `walk`, `sit`, `combat_idle`) directly from `anims.glb`
    base_clips: Dict[str, Tuple[np.ndarray, Dict[str, np.ndarray], np.ndarray]] = {}
    for bkey in ("idle", "walk", "sit", "combat_idle"):
        base_clips[bkey] = _read_clip_from_anims_glb(j_old, b_old, bkey)

    # Rebuild a compact, zero-orphan binary glTF preserving all non-V6 animations byte-for-byte + appending our 14 V6 clips!
    new_keys = {spec[0] for spec in VOTH_CLIP_SPECS}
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
    for clip_key, from_key, fn, meta_dict in VOTH_CLIP_SPECS:
        times, rots, hips = fn(c, base_clips[from_key])
        loop = bool(meta_dict["loop"])
        speed = None
        if loop and len(times) > 1 and times[-1] > 0:
            drift = hips[-1] - hips[0]
            if float(np.linalg.norm(drift)) > 0.02:
                hips = hips - np.outer(times / times[-1], drift)
                speed = [round(float(x), 3) for x in drift / times[-1]]

        # Strict track health assertions (`0` broken tracks, `0` NaNs, unit quaternions!)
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
    # Quick binary header sanity check
    magic, ver, tot_len = struct.unpack_from("<III", raw_bytes, 0)
    assert magic == 0x46546C67 and ver == 2 and tot_len == len(raw_bytes)
    anims_glb.write_bytes(raw_bytes)

    # Update `skeleton.json` (`mpfb_male` + `mpfb_giant`, or `mpfb_female`)
    target_bodies = [body_name, "mpfb_giant"] if body == "male" else [body_name]
    for tb in target_bodies:
        sk_path = CHARS_DIR / tb / "skeleton.json"
        sk = json.loads(sk_path.read_text(encoding="utf-8"))
        kept_clips = [ce for ce in sk["clips"] if ce["name"] not in new_keys]
        sk["clips"] = kept_clips + new_skel_meta
        sk_path.write_text(json.dumps(sk, indent=1) + "\n", encoding="utf-8", newline="\n")

    print(f"  [ANIMS] Updated {body_name}/anims.glb ({len(raw_bytes)/(1024*1024):.2f} MiB, {len(out_anims)} total clips)")
    return new_skel_meta


def update_clips_json() -> None:
    cj = json.loads(CLIPS_JSON.read_text(encoding="utf-8"))
    new_keys = {spec[0] for spec in VOTH_CLIP_SPECS}
    cj["clips"] = [entry for entry in cj["clips"] if entry["key"] not in new_keys] + [spec[3] for spec in VOTH_CLIP_SPECS]
    CLIPS_JSON.write_text(json.dumps(cj, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"  [CLIPS] Updated clips.json ({len(cj['clips'])} total entries; +14 Voth/Shim/Arcology/Arena clips)")


# ==============================================================================
# 4. `activities.json` `by_people` Wiring & `combat-links.json` 4 Fighter Profiles
# ==============================================================================

def update_activities_json() -> None:
    """Wires `by_people` overrides for `chichani`, `arcology_drum`, `arcology_torus`, `voth_arcologies`,
    and `captives_and_arena` without modifying top-level base `clips` arrays (preserving 100% golden parity!)."""
    act_doc = json.loads(ACTIVITIES_JSON.read_text(encoding="utf-8"))
    acts = act_doc["activities"]

    def set_people(act_id: str, people_map: Dict[str, Any]) -> None:
        assert act_id in acts and "alias" not in acts[act_id], f"Activity {act_id} missing or alias"
        bp = acts[act_id].setdefault("by_people", {})
        bp.update(people_map)

    # 1. DRINK & TEA (`vth_spiced_xocolatl_gourd`, `arc_torus_cider_flask`)
    set_people("DRINK", {
        "chichani":        {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "vth_spiced_xocolatl_gourd"}},
        "arcology_drum":   {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}},
        "arcology_torus":  {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}},
        "voth_arcologies": {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}},
    })
    set_people("TEA", {
        "chichani":        {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "vth_spiced_xocolatl_gourd"}, "enter": None, "exit": None},
        "arcology_drum":   {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}, "enter": None, "exit": None},
        "arcology_torus":  {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}, "enter": None, "exit": None},
        "voth_arcologies": {"clips": ["voth_sip_cacao_xocolatl"], "prop": {"R": "arc_torus_cider_flask"}, "enter": None, "exit": None},
    })

    # 2. EAT (`vth_tamale_maize_wrap`, `arc_drum_roasted_alecap_skewer`, `vth_spiced_xocolatl_gourd`, `arc_torus_cider_flask`)
    set_people("EAT", {
        "chichani": {
            "clips": ["voth_eat_tamale_flatbread"],
            "prop": {"L": "vth_tamale_maize_wrap", "R": "vth_spiced_xocolatl_gourd"},
        },
        "arcology_drum": {
            "clips": ["voth_eat_tamale_flatbread"],
            "prop": {"L": "arc_drum_roasted_alecap_skewer", "R": "arc_torus_cider_flask"},
        },
        "arcology_torus": {
            "clips": ["voth_eat_tamale_flatbread"],
            "prop": {"L": "vth_tamale_maize_wrap", "R": "arc_torus_cider_flask"},
        },
        "voth_arcologies": {
            "clips": ["voth_eat_tamale_flatbread"],
            "prop": {"L": "arc_drum_roasted_alecap_skewer", "R": "arc_torus_cider_flask"},
        },
        "captives_and_arena": {
            "clips": ["voth_eat_tamale_flatbread"],
            "prop": {"L": "vth_tamale_maize_wrap"},
        },
    })

    # 3. PRIEST & WORSHIP (`voth_solstice_heart_offering`)
    set_people("PRIEST", {
        "chichani": {
            "clips": ["voth_solstice_heart_offering"],
            "prop": {"R": "msh_voth_obsidian_moonblade"},
        },
    })
    set_people("WORSHIP", {
        "chichani": {
            "clips": ["voth_solstice_heart_offering", "kneel_pray"],
            "prop": {"R": "vth_spiced_xocolatl_gourd"},
        },
    })

    # 4. GUARD, DRILL, FIGHT & BRAWL (`voth_ordinator_inquisition_stance`, `voth_macahuitl_twohand_cleave`, `voth_tufek_kneel_aim_fire`, `cauldron_pitfighter_taunt_roar`, `retiarius_cast_net_sweep`)
    set_people("GUARD", {
        "chichani": {
            "clips": ["voth_ordinator_inquisition_stance"],
            "prop": {"R": "msh_voth_solar_mace", "L": "msh_voth_golden_third_eye_mask_shield"},
        },
        "arcology_drum": {
            "clips": ["voth_ordinator_inquisition_stance"],
            "prop": {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_barrel_shield"},
        },
        "voth_arcologies": {
            "clips": ["voth_ordinator_inquisition_stance"],
            "prop": {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_barrel_shield"},
        },
    })
    set_people("FIGHT", {
        "chichani": {
            "clips": ["voth_macahuitl_twohand_cleave", "voth_ordinator_inquisition_stance", "voth_tufek_kneel_aim_fire"],
            "prop": {"R": "msh_voth_obsidian_moonblade"},
        },
        "arcology_drum": {
            "clips": ["cauldron_pitfighter_taunt_roar", "voth_macahuitl_twohand_cleave"],
            "prop": {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_barrel_shield"},
        },
        "voth_arcologies": {
            "clips": ["cauldron_pitfighter_taunt_roar", "voth_macahuitl_twohand_cleave"],
            "prop": {"R": "msh_voth_drum_rail_sword", "L": "msh_voth_drum_barrel_shield"},
        },
        "captives_and_arena": {
            "clips": ["retiarius_cast_net_sweep", "cauldron_pitfighter_taunt_roar"],
            "prop": {"R": "msh_arena_retiarius_trident", "L": "net"},
        },
    })
    set_people("BRAWL", {
        "arcology_drum":      {"clips": ["cauldron_pitfighter_taunt_roar", "unarmed_guard", "punch_combo_1"]},
        "captives_and_arena": {"clips": ["cauldron_pitfighter_taunt_roar", "retiarius_cast_net_sweep"], "prop": {"R": "msh_arena_retiarius_trident", "L": "net"}},
    })

    # 5. CUT_REED, BREW, ALCHEMY, HERD, ROW, HAUL & TURN_WHEEL (`shim_cut_bundle_blitrit_reeds`, `shim_stir_blitrit_dye_vat`, `voth_silt_strider_handler_pole`, `bireme_chained_oar_stroke`, `slave_chaingang_trudge_haul`, `drum_sky_gate_hoist_pull`)
    set_people("CUT_REED", {
        "chichani":           {"clips": ["shim_cut_bundle_blitrit_reeds"], "prop": {"R": "reed_harvesting_sickle"}},
        "arcology_torus":     {"clips": ["shim_cut_bundle_blitrit_reeds"], "prop": {"R": "reed_harvesting_sickle"}},
        "captives_and_arena": {"clips": ["shim_cut_bundle_blitrit_reeds"], "prop": {"R": "reed_harvesting_sickle"}},
    })
    set_people("BREW", {
        "chichani":           {"clips": ["shim_stir_blitrit_dye_vat"], "prop": {"R": "paddle"}},
        "arcology_torus":     {"clips": ["shim_stir_blitrit_dye_vat"], "prop": {"R": "paddle"}},
        "captives_and_arena": {"clips": ["shim_stir_blitrit_dye_vat"], "prop": {"R": "paddle"}},
    })
    set_people("ALCHEMY", {
        "chichani": {"clips": ["shim_stir_blitrit_dye_vat"], "prop": {"R": "paddle"}},
    })
    set_people("HERD", {
        "chichani":        {"clips": ["voth_silt_strider_handler_pole"], "prop": {"R": "reed_totora_punt_pole"}},
        "arcology_torus":  {"clips": ["voth_silt_strider_handler_pole"], "prop": {"R": "goad"}},
        "voth_arcologies": {"clips": ["voth_silt_strider_handler_pole"], "prop": {"R": "goad"}},
    })
    set_people("ROW", {
        "chichani":           {"clips": ["bireme_chained_oar_stroke", "row"], "prop": {"R": "oar"}},
        "captives_and_arena": {"clips": ["bireme_chained_oar_stroke"], "prop": {"R": "oar"}},
    })
    set_people("HAUL", {
        "chichani":           {"clips": ["walk_carry", "walk_sack"], "prop": {"L": "vth_tamale_maize_wrap"}},
        "arcology_drum":      {"clips": ["drum_sky_gate_hoist_pull", "walk_carry"]},
        "arcology_torus":     {"clips": ["walk_carry", "walk_sack"], "prop": {"R": "arc_torus_cider_flask"}},
        "voth_arcologies":    {"clips": ["drum_sky_gate_hoist_pull", "walk_carry"]},
        "captives_and_arena": {"clips": ["slave_chaingang_trudge_haul"]},
    })
    set_people("TURN_WHEEL", {
        "arcology_drum":      {"clips": ["drum_sky_gate_hoist_pull"]},
        "voth_arcologies":    {"clips": ["drum_sky_gate_hoist_pull"]},
        "captives_and_arena": {"clips": ["drum_sky_gate_hoist_pull"]},
    })

    ACTIVITIES_JSON.write_text(json.dumps(act_doc, indent=1) + "\n", encoding="utf-8", newline="\n")
    print("  [ACTIVITIES] Updated activities.json (`by_people` wired for chichani, arcology_drum, arcology_torus, voth_arcologies, captives_and_arena)")


def update_combat_links_json() -> None:
    cl = json.loads(COMBAT_LINKS_JSON.read_text(encoding="utf-8"))

    new_links = [
        {
            "attack": "voth_macahuitl_twohand_cleave",
            "clip": "voth_macahuitl_twohand_cleave",
            "label": "Cuauhocelotl Obsidian Macahuitl Cleave",
            "short": "Macahuitl Cleave",
            "style": "heavy",
            "skill_min": 25,
            "base_dmg": 62,
            "poise_dmg": 54,
            "dmg_type": "cut",
            "target_zone": "chest",
            "hit_t": 0.56,
            "hit_y": 1.24,
            "dist_m": 1.46,
            "outcomes": {
                "parry": {"clips": ["parry_2h", "parry"], "lead_s": 0.14, "riposte": "ual_sword_a", "counter": "ual_sword_a"},
                "dodge": {"clips": ["dodge_step", "ual_roll"], "lead_s": 0.16, "counter": "slash_right"},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_hit_chest", "ual_knockback"], "lead_s": 0.03, "followup": None},
            },
        },
        {
            "attack": "voth_tufek_kneel_aim_fire",
            "clip": "voth_tufek_kneel_aim_fire",
            "label": "Voth Janissary Kneeling Solar-Tufek Volley",
            "short": "Tufek Volley",
            "style": "ranged",
            "ranged": True,
            "skill_min": 20,
            "base_dmg": 56,
            "poise_dmg": 38,
            "dmg_type": "pierce",
            "target_zone": "chest",
            "hit_t": 0.68,
            "hit_y": 1.26,
            "dist_m": 3.6,
            "attacker_followup": "reload_kneel",
            "vuln_window_s": 1.7,
            "outcomes": {
                "parry": {"clips": ["ual_shield_up", "dodge_roll"], "lead_s": 0.12, "riposte": None, "counter": None},
                "dodge": {"clips": ["ual_roll", "dodge_roll", "dodge_step"], "lead_s": 0.16, "counter": None},
                "block": {"clips": ["ual_shield_up", "block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_knockback", "ual_hit_chest"], "lead_s": 0.02, "followup": None},
            },
        },
        {
            "attack": "retiarius_cast_net_sweep",
            "clip": "retiarius_cast_net_sweep",
            "label": "Cauldron Retiarius Weighted Net Sweep",
            "short": "Net Sweep",
            "style": "polearm",
            "skill_min": 20,
            "base_dmg": 34,
            "poise_dmg": 52,
            "dmg_type": "pierce",
            "target_zone": "left_leg",
            "hit_t": 0.62,
            "hit_y": 1.10,
            "dist_m": 2.15,
            "outcomes": {
                "parry": {"clips": ["parry", "dodge_step"], "lead_s": 0.14, "riposte": "thrust", "counter": "thrust"},
                "dodge": {"clips": ["dodge_back", "ual_roll"], "lead_s": 0.16, "counter": None},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_knockback", "hit_body"], "lead_s": 0.04, "followup": "spear_thrust"},
            },
        },
    ]
    new_link_ids = {lk["attack"] for lk in new_links}
    cl["links"] = [lk for lk in cl["links"] if lk.get("attack") not in new_link_ids] + new_links

    new_fighters = [
        {
            "id": "voth_ordinator_inquisitor",
            "label": "Voth Temple Ordinator Inquisitor",
            "short": "Ordinator",
            "style": "shield",
            "idle_clip": "voth_ordinator_inquisition_stance",
            "hold": {
                "R": "msh_voth_solar_mace",
                "L": "msh_voth_golden_third_eye_mask_shield",
            },
            "stats": {
                "melee_atk": 72,
                "melee_def": 76,
                "martial_arts": 42,
                "dodge": 46,
                "toughness": 74,
                "strength": 70,
                "dexterity": 62,
            },
            "people": "chichani",
            "tier": "temple_ordinator",
            "body": "mpfb_male",
            "skin": "#a67856",
            "hair": "short02",
            "hair_color": "#1c1614",
            "eye_color": "#6b3e22",
            "morph": {"height": 0.12, "muscle": 0.48, "weight": 0.04},
        },
        {
            "id": "voth_cuauhocelotl_jaguar",
            "label": "Voth Cuauhocelotl Jaguar Knight",
            "short": "Jaguar Knight",
            "style": "heavy",
            "hold": {
                "R": "msh_voth_obsidian_moonblade",
            },
            "stats": {
                "melee_atk": 78,
                "melee_def": 64,
                "martial_arts": 54,
                "dodge": 66,
                "toughness": 68,
                "strength": 76,
                "dexterity": 72,
            },
            "people": "chichani",
            "tier": "voth_jaguar_claw_cuauhocelotl",
            "body": "mpfb_male",
            "skin": "#9c6d4c",
            "hair": "braid01",
            "hair_color": "#181311",
            "eye_color": "#5c341c",
            "morph": {"height": 0.10, "muscle": 0.56, "weight": 0.02},
        },
        {
            "id": "voth_janissary_tufekchi",
            "label": "Voth Chosen Janissary Tufekchi",
            "short": "Janissary",
            "style": "ranged",
            "hold": {
                "R": "msh_voth_janissary_solar_tufek",
            },
            "stats": {
                "melee_atk": 58,
                "melee_def": 60,
                "martial_arts": 38,
                "dodge": 58,
                "toughness": 66,
                "strength": 62,
                "dexterity": 80,
            },
            "people": "chichani",
            "tier": "chosen_janissary",
            "body": "mpfb_male",
            "skin": "#b48664",
            "hair": "short04",
            "hair_color": "#201814",
            "eye_color": "#543822",
            "morph": {"height": 0.08, "muscle": 0.42, "weight": 0.0},
        },
        {
            "id": "drum_cauldron_gladiator",
            "label": "Drum Cauldron Retiarius Pit-Gladiator",
            "short": "Cauldron Gladiator",
            "style": "polearm",
            "idle_clip": "cauldron_pitfighter_taunt_roar",
            "hold": {
                "R": "msh_arena_retiarius_trident",
                "L": "net",
            },
            "stats": {
                "melee_atk": 74,
                "melee_def": 66,
                "martial_arts": 58,
                "dodge": 72,
                "toughness": 76,
                "strength": 72,
                "dexterity": 76,
            },
            "people": "captives_and_arena",
            "tier": "drum_cauldron_pitfighter",
            "body": "mpfb_male",
            "skin": "#9e7254",
            "hair": "short02",
            "hair_color": "#1e1714",
            "eye_color": "#644024",
            "morph": {"height": 0.14, "muscle": 0.62, "weight": 0.06},
        },
    ]
    new_fighter_ids = {f["id"] for f in new_fighters}
    cl["fighters"] = [f for f in cl["fighters"] if f.get("id") not in new_fighter_ids] + new_fighters

    COMBAT_LINKS_JSON.write_text(json.dumps(cl, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"  [COMBAT] Updated combat-links.json ({len(cl['links'])} links, {len(cl['fighters'])} fighters; +4 Voth/Drum fighter profiles)")


def main() -> None:
    print("\n=== Building 14 Procedural Voth Character Clips + Activities + 4 Fighter Profiles ===")
    for b in ("male", "female"):
        _update_body_anims_glb(b)
    update_clips_json()
    update_activities_json()
    update_combat_links_json()
    print("  [OK] All 14 procedural clips, activity overrides & 4 fighter profiles compiled cleanly!")


if __name__ == "__main__":
    main()
