#!/usr/bin/env python3
"""
godot/tools/build_fleetborn_character_clips.py
Deterministic 100%-Procedural Character Clip, Activity & Non-Ferrous Combat Profile Builder for Lane FB3
(without touching `core/charactermodels/` or `peoples.json`):

  1. Synthesizes 14 procedural Fleet-Born (`cflit_qbon`) & Shore-Kin (`shore_kin`) character clips across
     `mpfb_male` & `mpfb_female` (`mpfb_giant` inherits male):
       1. `cflit_rib_fold_equalize`       (barrel-chest compression exhale + hand-to-nose valved-nostril dive prep)
       2. `cflit_moonpool_jackknife_dive` (arms-streamlined vertical free-dive entry)
       3. `cflit_trench_breaststroke_glide` (slow 25-min deep-water streamlined breaststroke/kick loop)
       4. `cflit_vent_coral_pry`          (submerged vent-wall prying w/ `fb_abalone_diving_knife` + lantern hold)
       5. `cflit_hydrophone_listen_kneel` (kneeling ear-to-horn 260 Hz tsunami-watch listening loop)
       6. `cflit_lithophone_duet_strike`  (rhythmic two-hand mallet playing on 7-bar nephrite lithophone)
       7. `cflit_semaphore_wave`          (twin-arm `fb_semaphore_signal_paddles` deck signaling)
       8. `cflit_paktong_bellows_pump`    (foundry rocker-bellows & crucible tend)
       9. `cflit_harpoon_toggle_cast`     (high-shoulder toggle-harpoon throw & line-pay)
      10. `cflit_trident_thrust_sweep`    (2H `fb_trench_trident_gaff` thrust & low hook)
      11. `cflit_deck_roll_parry`         (sea-legs wide-stance buckler parry & cutlass riposte)
      12. `cflit_unshackled_chain_hook_pull` (boarding gaff hook-and-yank strike)
      13. `sk_byssus_spindle_twist`       (Shore-Kin drop-spindle & carding loop)
      14. `sk_kauri_peavey_heave`         (Shore-Kin 2H log-chute cant-hook lever heave)

  2. Appends/updates all 14 binary glTF animations in `godot/data/characters/pieces/mpfb_{male,female}/anims.glb`,
     updates `skeleton.json` (`mpfb_male`, `mpfb_female`, `mpfb_giant`), and appends metadata into
     `godot/data/characters/clips.json`.

  3. Wires `cflit_qbon` and `shore_kin` into `godot/data/characters/activities.json` (`by_people` across
     eat, drink, work, guard, pray/worship & pelagic trades, referencing all 6 pelagic/coastal edibles:
     `fb_smoked_pelagic_roe_skewer`, `fb_cured_blubber_kelp_roll`, `fb_kelp_bladder_freshwater_flask`,
     `fb_nacre_shell_lime_broth_cup`, `sk_salted_sill_mullet_cake`, `sk_fermented_palm_brine_gourd`).

  4. Adds 4 non-ferrous combat profiles (`cflit_harpoon_marine`, `cflit_chain_ward_boarder`,
     `cflit_trench_trident`, `shore_kin_chute_guard`) + companion combat attack links into
     `godot/data/characters/combat-links.json` (preserving 100% of existing entries).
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
# 1. Math, Grounding & IK Helpers
# ==============================================================================

def _sm(x: float) -> float:
    x = max(0.0, min(1.0, float(x)))
    return x * x * (3.0 - 2.0 * x)


def _Rz(a: float) -> np.ndarray:
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]], dtype=np.float64)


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
# 2. The 14 Procedural Fleet-Born (`cflit_*`) & Shore-Kin (`sk_*`) Character Clips
# ==============================================================================

def cflit_rib_fold_equalize(c, clip, cycle: float = 4.2):
    """1. Barrel-chest compression exhale + hand-to-nose valved-nostril dive prep:
    broad lung packing inhale -> Right hand pinches nasal bridge/valved nostrils to equalize ears while
    Left palm compresses collapsible costal arch in a deep controlled dive-prep exhale."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.14 * k_h, p.P0[J["LeftFoot"]][1], 0.03 * k_h])
    R_ft0 = np.array([ sd * 0.14 * k_h, p.P0[J["RightFoot"]][1], -0.02 * k_h])
    T = lambda f: f * cycle
    # [inhale_pack, rib_fold_exhale, nose_pinch]
    keys = [
        (0.0,     [0.0, 0.0, 0.0], ""),
        (T(0.24), [1.0, 0.0, 0.2], "io"),
        (T(0.52), [0.1, 1.0, 1.0], "io"),
        (T(0.76), [0.0, 0.85, 0.9], "io"),
        (cycle,   [0.0, 0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        inh, exh, pinch = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (0.018 * inh - 0.038 * exh) * k_h, -0.025 * exh * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.26, 0.12, 1.0], [sd * 0.26, 0.12, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine", mp._Rx(-0.10 * inh + 0.22 * exh))
        p.turn(loc, "Spine1", mp._Rx(-0.14 * inh + 0.20 * exh))
        p.turn(loc, "Head", mp._Rx(-0.12 * inh + 0.16 * exh))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        R_rest = sp2 + np.array([sd * 0.18 * k_arm, -0.10 * k_arm + 0.08 * inh * k_arm, 0.22 * k_arm])
        R_nose = hd + Rw[J["Head"]] @ np.array([sd * 0.025 * k_arm, 0.02 * k_h, 0.175 * k_arm])
        R_pos = (1.0 - pinch) * R_rest + pinch * R_nose
        L_pos = sp2 + np.array([-sd * (0.18 - 0.14 * exh) * k_arm, (-0.06 + 0.06 * inh - 0.04 * exh) * k_arm, (0.24 - 0.04 * exh) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.92, -0.38], [-sd * 0.78, 0.16, 0.60], p.poleR(0.88, -0.45, -0.15), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [sd * 0.72, -0.64, 0.26], [0.0, 0.34, 0.94], p.poleL(0.85, -0.70, -0.20), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.78 * pinch + 0.20)
        tc._apply_curl(c, loc, curlL, 0.35)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_moonpool_jackknife_dive(c, clip, dur: float = 2.6):
    """2. Arms-streamlined vertical free-dive entry into 5x4 m moon-pool (`loop: False`):
    poised toes-at-coaming crouch -> upward spring -> crisp 90-deg waist pike jackknife with hands locked
    in overhead arrow streamline -> recovery."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J["LeftFoot"]].copy(), p.P0[J["RightFoot"]].copy()
    T = lambda f: f * dur
    # [crouch_w, spring_y, pike_w, arrow_w]
    keys = [
        (0.0,     [0.0, 0.00, 0.0, 0.0], ""),
        (T(0.22), [1.0, 0.00, 0.0, 0.4], "io"),
        (T(0.44), [0.0, 0.24, 0.3, 1.0], "out"),
        (T(0.68), [0.0, 0.14, 1.0, 1.0], "io"),
        (dur,     [0.0, 0.00, 0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        cr_w, spr_y, pk_w, ar_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.14 * cr_w + spr_y) * k_h, (0.04 * cr_w + 0.16 * pk_w) * k_h])
        air = max(spr_y / 0.24, pk_w)
        L_f = L_ft0 + np.array([0.0, (0.18 * pk_w + 0.08 * spr_y) * k_h, -0.16 * pk_w * k_h])
        R_f = R_ft0 + np.array([0.0, (0.18 * pk_w + 0.08 * spr_y) * k_h, -0.16 * pk_w * k_h])
        _solve_legs_to(p, loc, L_f, R_f, [-sd * 0.22, 0.25, 1.0], [sd * 0.22, 0.25, 1.0], keep_foot_level=1.0 - 0.8 * air)
        pike_rx = 0.22 * cr_w + 0.92 * pk_w
        p.turn(loc, "Spine", mp._Rx(pike_rx * 0.58))
        p.turn(loc, "Spine1", mp._Rx(pike_rx * 0.42))
        p.turn(loc, "Head", mp._Rx(0.18 * pk_w - 0.12 * cr_w))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        up_dir = Rw[J["Spine2"]] @ np.array([0.0, 0.52 * k_arm, 0.20 * k_arm])
        R_arrow = hd + up_dir + np.array([ sd * 0.03 * k_arm, 0.0, 0.0])
        L_arrow = hd + up_dir + np.array([-sd * 0.03 * k_arm, 0.0, 0.0])
        R_rest = sp2 + np.array([ sd * 0.18 * k_arm, -0.12 * k_arm, 0.18 * k_arm])
        L_rest = sp2 + np.array([-sd * 0.18 * k_arm, -0.12 * k_arm, 0.18 * k_arm])
        p.grip_clamped(loc, "Right", (1.0 - ar_w) * R_rest + ar_w * R_arrow, [0.0, 1.0, 0.15], [-sd * 0.85, 0.0, 0.52], p.poleR(0.80, -0.35, -0.25), max_frac=0.96)
        p.grip_clamped(loc, "Left",  (1.0 - ar_w) * L_rest + ar_w * L_arrow, [0.0, -1.0, 0.15], [ sd * 0.85, 0.0, 0.52], p.poleL(0.80, -0.35, -0.25), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.18)
        tc._apply_curl(c, loc, curlL, 0.18)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False, floor_lock=True)


def cflit_trench_breaststroke_glide(c, clip, cycle: float = 4.6):
    """3. Slow 25-min deep-water streamlined breaststroke/kick loop (`floor_lock=False` neutral buoyancy):
    inclined forward body trim, oxygen-conserving keyhole arm pull -> long arrow-streamlined hydro-glide
    paired with synchronous frog-kick."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right", "wide"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        pull_w = _sm(u / 0.22) * (1.0 - _sm((u - 0.36) / 0.20))
        kick_w = _sm((u - 0.34) / 0.16) * (1.0 - _sm((u - 0.62) / 0.20))
        p.rig.hips = hips0 + np.array([0.0, (0.12 + 0.045 * math.sin(a)) * k_h, 0.05 * math.cos(a) * k_h])
        L_ft = np.array([-sd * (0.11 + 0.18 * kick_w) * k_h, p.P0[J["LeftFoot"]][1] + (0.28 + 0.14 * kick_w) * k_h, (-0.34 + 0.22 * kick_w) * k_h])
        R_ft = np.array([ sd * (0.11 + 0.18 * kick_w) * k_h, p.P0[J["RightFoot"]][1] + (0.28 + 0.14 * kick_w) * k_h, (-0.34 + 0.22 * kick_w) * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.35, 0.8], [sd * 0.35, 0.35, 0.8], keep_foot_level=0.30)
        p.turn(loc, "Hips", mp._Rx(0.52 - 0.06 * pull_w))
        p.turn(loc, "Spine", mp._Rx(0.16 - 0.08 * pull_w))
        p.turn(loc, "Head", mp._Rx(-0.38 + 0.08 * pull_w))
        Rw, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Streamlined overhead reach -> wide keyhole sweep -> chest tuck recovery
        reach_z = (0.44 - 0.28 * pull_w) * k_arm
        reach_y = (0.34 - 0.38 * pull_w) * k_arm
        span_x = (0.06 + 0.32 * pull_w) * k_arm
        R_pos = sp2 + Rw[J["Spine2"]] @ np.array([ sd * span_x, reach_y, reach_z])
        L_pos = sp2 + Rw[J["Spine2"]] @ np.array([-sd * span_x, reach_y, reach_z])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.85, 0.52], [-sd * 0.82, -0.25, 0.50], p.poleR(0.90, -0.45, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.85, 0.52], [ sd * 0.82, 0.25, 0.50], p.poleL(0.90, -0.45, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.22)
        tc._apply_curl(c, loc, curlL, 0.22)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True, floor_lock=False)


def cflit_vent_coral_pry(c, clip, cycle: float = 3.6):
    """4. Submerged brucite-vent wall prying with `fb_abalone_diving_knife` (R) + `fb_frost_coral_cage_lantern` (L):
    Left hand holds cage lantern high & steady to light the chimney while Right hand wedges pry-blade and levers
    crystalline frost-coral free."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.15 * k_h, p.P0[J["LeftFoot"]][1],  0.12 * k_h])
    R_ft0 = np.array([ sd * 0.15 * k_h, p.P0[J["RightFoot"]][1], -0.10 * k_h])
    T = lambda f: f * cycle
    # [wedge_in, lever_pry]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.28), [1.0, 0.0], "in"),
        (T(0.56), [0.8, 1.0], "io"),
        (T(0.78), [0.2, 0.6], "io"),
        (cycle,   [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        wdg, pry = tc._k(keys, t)
        u = float(t) / cycle
        sway = math.sin(2.0 * math.pi * u) * 0.015
        p.rig.hips = hips0 + np.array([sway * k_h, (-0.04 - 0.04 * wdg) * k_h, (0.06 * wdg - 0.04 * pry) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.15, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.88)
        p.turn(loc, "Spine", mp._Rx(0.14 * wdg - 0.06 * pry) @ mp._Ry(-sd * 0.14 * wdg + sd * 0.10 * pry))
        p.turn(loc, "Head", mp._Rx(-0.08 + 0.12 * wdg) @ mp._Ry(-sd * 0.08))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Left hand holds `fb_frost_coral_cage_lantern` high & forward-left
        L_pos = sp2 + np.array([-sd * 0.20 * k_arm, (0.24 + 0.02 * math.sin(2.0 * math.pi * u)) * k_arm, 0.34 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.25, 0.96], [sd * 0.72, 0.68, 0.14], p.poleL(0.85, -0.60, -0.15), max_frac=0.95)
        # Right hand wedges `fb_abalone_diving_knife` forward into vent crust then levers sideways-back
        R_pos = sp2 + np.array([sd * (0.12 - 0.06 * wdg + 0.14 * pry) * k_arm, (0.04 + 0.06 * wdg - 0.10 * pry) * k_arm, (0.26 + 0.18 * wdg - 0.08 * pry) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [-sd * (0.35 + 0.45 * pry), 0.78, 0.42], [0.0, -0.42, 0.90], p.poleR(0.90, -0.65, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_hydrophone_listen_kneel(c, clip, cycle: float = 4.4):
    """5. Kneeling ear-to-horn 260 Hz Ghost-Tsunami watch listening loop:
    deep deck crouch/kneel, head inclined so Right ear presses against `fb_hydrophone_ear_horn` while Left hand
    touches deck / sounding line to feel P-wave hull vibration."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left", "wide")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.15 * k_h, p.P0[J["LeftFoot"]][1],  0.18 * k_h])
    R_ft0 = np.array([ sd * 0.14 * k_h, p.P0[J["RightFoot"]][1], -0.20 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        listen_w = 0.82 + 0.18 * math.sin(a)
        p.rig.hips = hips0 + np.array([0.0, (-0.28 - 0.02 * math.sin(a)) * k_h, -0.04 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.35, 1.0], [sd * 0.28, 0.10, 1.0], keep_foot_level=0.82)
        p.turn(loc, "Spine", mp._Rx(0.24))
        p.turn(loc, "Spine1", mp._Rx(0.12))
        p.turn(loc, "Head", _Rz(-sd * 0.24 * listen_w) @ mp._Ry(sd * 0.18 * listen_w) @ mp._Rx(0.10))
        Rw, P = p.rig.fk(loc)
        sp2, hd = P[J["Spine2"]], P[J["Head"]]
        R_ear = hd + Rw[J["Head"]] @ np.array([sd * 0.145 * k_arm, 0.01 * k_h, 0.06 * k_arm])
        p.grip_clamped(loc, "Right", R_ear, [-sd * 0.86, -0.42, 0.28], [0.0, -0.52, -0.85], p.poleR(0.92, -0.45, -0.15), max_frac=0.95)
        L_pos = sp2 + np.array([-sd * 0.16 * k_arm, -0.28 * k_arm, 0.28 * k_arm])
        p.grip_clamped(loc, "Left", L_pos, [0.0, -0.92, 0.38], [sd * 0.65, 0.28, 0.70], p.poleL(0.85, -0.75, -0.15), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.90)
        tc._apply_curl(c, loc, curlL, 0.45)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_lithophone_duet_strike(c, clip, cycle: float = 3.2):
    """6. Rhythmic two-hand mallet playing on the 7-bar sawn-nephrite & phonolite syzygy lithophone:
    alternating Right & Left `fb_phonolite_lithophone_mallet` strikes sweeping laterally across 7 stone bars."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.15 * k_h, p.P0[J["LeftFoot"]][1], 0.02 * k_h])
    R_ft0 = np.array([ sd * 0.15 * k_h, p.P0[J["RightFoot"]][1], 0.02 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        hit_R = abs(math.sin(2.0 * a)) ** 2.0
        hit_L = abs(math.cos(2.0 * a)) ** 2.0
        pan_x = 0.14 * math.sin(a)
        p.rig.hips = hips0 + np.array([0.03 * math.sin(a) * k_h, -0.025 * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.12, 1.0], [sd * 0.25, 0.12, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine", mp._Rx(0.14) @ mp._Ry(-0.12 * math.sin(a)))
        p.turn(loc, "Head", mp._Rx(0.26) @ mp._Ry(-0.14 * math.sin(a)))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([( sd * 0.14 + pan_x) * k_arm, (0.04 - 0.18 * hit_R) * k_arm, 0.34 * k_arm])
        L_pos = sp2 + np.array([(-sd * 0.14 + pan_x) * k_arm, (0.04 - 0.18 * hit_L) * k_arm, 0.34 * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.25, 0.20 - 0.55 * hit_R, 0.92], [0.0, -0.92, 0.38], p.poleR(0.85, -0.75, -0.20), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [ sd * 0.25, -0.20 + 0.55 * hit_L, 0.92], [0.0, 0.92, 0.38], p.poleL(0.85, -0.75, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.94)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_semaphore_wave(c, clip, cycle: float = 3.8):
    """7. Twin-arm `fb_semaphore_signal_paddles` deck signaling:
    wide sea-legs stance, crisp 4-position geometric semaphore flag-paddle angles across the horizon."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.18 * k_h, p.P0[J["LeftFoot"]][1], 0.02 * k_h])
    R_ft0 = np.array([ sd * 0.18 * k_h, p.P0[J["RightFoot"]][1], 0.02 * k_h])
    T = lambda f: f * cycle
    # [r_ang, l_ang] in radians from horizontal
    keys = [
        (0.0,     [ 0.65, -0.35], ""),
        (T(0.25), [ 1.15,  0.65], "io"),
        (T(0.50), [-0.25,  1.15], "io"),
        (T(0.75), [ 0.85,  0.85], "io"),
        (cycle,   [ 0.65, -0.35], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ra, la = tc._k(keys, t)
        u = float(t) / cycle
        swell = math.sin(2.0 * math.pi * u)
        p.rig.hips = hips0 + np.array([0.025 * swell * k_h, -0.02 * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.15, 1.0], [sd * 0.30, 0.15, 1.0], keep_foot_level=0.90)
        p.turn(loc, "Spine1", mp._Rx(-0.06) @ _Rz(0.04 * swell))
        p.turn(loc, "Head", mp._Rx(-0.08) @ mp._Ry(0.10 * swell))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_dir = np.array([ sd * math.cos(ra) * 0.86, math.sin(ra) * 0.86, 0.22])
        L_dir = np.array([-sd * math.cos(la) * 0.86, math.sin(la) * 0.86, 0.22])
        R_pos = sp2 + R_dir * k_arm
        L_pos = sp2 + L_dir * k_arm
        p.grip_clamped(loc, "Right", R_pos, R_dir, [0.0, 0.0, 1.0], p.poleR(0.85, -0.55, -0.30), max_frac=0.94)
        p.grip_clamped(loc, "Left",  L_pos, -L_dir, [0.0, 0.0, 1.0], p.poleL(0.85, -0.55, -0.30), max_frac=0.94)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_paktong_bellows_pump(c, clip, cycle: float = 2.8):
    """8. Foundry rocker-bellows & crucible tend (`89d` `arkSmelter` paktong smelter crew):
    alternating heavy two-arm rocker-bellows strokes driving air into the paktong (`Cu-Ni-Zn`) hearth."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.17 * k_h, p.P0[J["LeftFoot"]][1],  0.08 * k_h])
    R_ft0 = np.array([ sd * 0.17 * k_h, p.P0[J["RightFoot"]][1], -0.08 * k_h])
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = float(t) / cycle
        a = 2.0 * math.pi * u
        pump = math.sin(2.0 * a)
        dip = 0.5 - 0.5 * math.cos(4.0 * a)
        p.rig.hips = hips0 + np.array([0.0, (-0.05 - 0.045 * dip) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.20, 1.0], [sd * 0.30, 0.20, 1.0], keep_foot_level=0.90)
        p.turn(loc, "Spine", mp._Rx(0.18 + 0.06 * dip) @ _Rz(sd * 0.08 * pump))
        p.turn(loc, "Spine1", mp._Rx(0.10))
        p.turn(loc, "Head", mp._Rx(0.20 - 0.04 * dip))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([ sd * 0.18 * k_arm, (-0.06 + 0.18 * pump) * k_arm, (0.34 - 0.04 * pump) * k_arm])
        L_pos = sp2 + np.array([-sd * 0.18 * k_arm, (-0.06 - 0.18 * pump) * k_arm, (0.34 + 0.04 * pump) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [sd * 1.0, 0.0, 0.0], [0.0, -0.75, 0.66], p.poleR(0.88, -0.70, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [-sd * 1.0, 0.0, 0.0], [0.0, -0.75, 0.66], p.poleL(0.88, -0.70, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def cflit_harpoon_toggle_cast(c, clip, dur: float = 2.1):
    """9. High-shoulder `fb_paktong_toggle_harpoon` throw & braided byssus line-pay (`loop: False`):
    deep rear-shoulder cock -> explosive forward overhand harpoon cast -> brisk two-hand line-pay check."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.16 * k_h, p.P0[J["LeftFoot"]][1],  0.18 * k_h])
    R_ft0 = np.array([ sd * 0.16 * k_h, p.P0[J["RightFoot"]][1], -0.18 * k_h])
    T = lambda f: f * dur
    # [cock_w, cast_w, pay_w]
    keys = [
        (0.0,     [0.0, 0.0, 0.0], ""),
        (T(0.28), [1.0, 0.0, 0.0], "io"),
        (T(0.48), [0.0, 1.0, 0.0], "in"),
        (T(0.74), [0.0, 0.2, 1.0], "io"),
        (dur,     [0.0, 0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ck_w, cs_w, py_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.06 * ck_w - 0.08 * cs_w) * k_h, (-0.10 * ck_w + 0.18 * cs_w) * k_h])
        L_f = L_ft0 + np.array([0.0, 0.0, 0.12 * cs_w * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.32, 0.20, 1.0], [sd * 0.32, 0.15, 1.0], keep_foot_level=0.86)
        yaw = sd * 0.42 * ck_w - sd * 0.36 * cs_w
        pitch = -0.16 * ck_w + 0.26 * cs_w + 0.10 * py_w
        p.turn(loc, "Spine", mp._Ry(yaw * 0.55) @ mp._Rx(pitch * 0.55))
        p.turn(loc, "Spine1", mp._Ry(yaw * 0.45) @ mp._Rx(pitch * 0.45))
        p.turn(loc, "Head", mp._Ry(-yaw * 0.65) @ mp._Rx(-0.12 * cs_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        w_rest = max(0.0, 1.0 - ck_w - cs_w - py_w)
        R_pos = (
            w_rest * (sp2 + np.array([sd * 0.18 * k_arm, 0.02 * k_arm, 0.22 * k_arm]))
            + ck_w * (sp2 + np.array([sd * 0.26 * k_arm, 0.34 * k_arm, -0.18 * k_arm]))
            + cs_w * (sp2 + np.array([sd * 0.08 * k_arm, 0.18 * k_arm,  0.48 * k_arm]))
            + py_w * (sp2 + np.array([sd * 0.12 * k_arm, -0.06 * k_arm, 0.30 * k_arm]))
        )
        L_pos = (
            (1.0 - py_w) * (sp2 + np.array([-sd * 0.12 * k_arm, (0.12 * ck_w - 0.04) * k_arm, (0.36 - 0.10 * cs_w) * k_arm]))
            + py_w * (sp2 + np.array([-sd * 0.06 * k_arm, -0.04 * k_arm, 0.42 * k_arm]))
        )
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.15, 0.98], [-sd * 0.78, -0.62, 0.10], p.poleR(0.92, -0.40, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.82, 0.57], [ sd * 0.75, 0.38, 0.54], p.poleL(0.85, -0.65, -0.15), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95 - 0.45 * cs_w)
        tc._apply_curl(c, loc, curlL, 0.85)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def cflit_trident_thrust_sweep(c, clip, dur: float = 2.0):
    """10. 2H `fb_trench_trident_gaff` thrust & low hook (`loop: False`):
    driving two-handed trident chest impale -> immediate low hooking leg/flank sweep!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.17 * k_h, p.P0[J["LeftFoot"]][1],  0.18 * k_h])
    R_ft0 = np.array([ sd * 0.17 * k_h, p.P0[J["RightFoot"]][1], -0.16 * k_h])
    T = lambda f: f * dur
    # [thrust_w, sweep_w]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.32), [1.0, 0.0], "in"),
        (T(0.64), [0.1, 1.0], "io"),
        (dur,     [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        th_w, sw_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.08 * th_w - 0.14 * sw_w) * k_h, (0.20 * th_w + 0.06 * sw_w) * k_h])
        L_f = L_ft0 + np.array([0.0, 0.0, 0.16 * th_w * k_h])
        _solve_legs_to(p, loc, L_f, R_ft0, [-sd * 0.34, 0.20, 1.0], [sd * 0.34, 0.15, 1.0], keep_foot_level=0.86)
        p.turn(loc, "Spine", mp._Rx(0.16 * th_w + 0.24 * sw_w) @ mp._Ry(-sd * 0.22 * th_w + sd * 0.34 * sw_w))
        p.turn(loc, "Head", mp._Rx(-0.10 * th_w) @ mp._Ry(sd * 0.14 * th_w - sd * 0.20 * sw_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([sd * (0.20 - 0.08 * th_w + 0.06 * sw_w) * k_arm, (-0.06 + 0.08 * th_w - 0.12 * sw_w) * k_arm, (0.14 + 0.24 * th_w) * k_arm])
        L_pos = sp2 + np.array([(-sd * 0.04 + sd * 0.04 * th_w - sd * 0.24 * sw_w) * k_arm, (-0.02 + 0.06 * th_w - 0.22 * sw_w) * k_arm, (0.38 + 0.14 * th_w) * k_arm])
        shaft = L_pos - R_pos
        p.grip_clamped(loc, "Right", R_pos, shaft, [0.0, -1.0, 0.2], p.poleR(0.90, -0.65, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, -shaft, [0.0, -1.0, 0.2], p.poleL(0.85, -0.75, -0.10), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def cflit_deck_roll_parry(c, clip, dur: float = 1.9):
    """11. Sea-legs wide-stance `fb_rayhide_moonpool_buckler` parry & `fb_paktong_flensing_cutlass` riposte (`loop: False`):
    rolling swell stance -> high angled rayhide buckler deflection -> fast paktong cutlass riposte cleave!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.20 * k_h, p.P0[J["LeftFoot"]][1],  0.10 * k_h])
    R_ft0 = np.array([ sd * 0.20 * k_h, p.P0[J["RightFoot"]][1], -0.10 * k_h])
    T = lambda f: f * dur
    # [parry_w, riposte_w]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.30), [1.0, 0.0], "out"),
        (T(0.62), [0.2, 1.0], "in"),
        (dur,     [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        pr_w, rp_w = tc._k(keys, t)
        roll_x = (-0.06 * pr_w + 0.07 * rp_w) * sd
        p.rig.hips = hips0 + np.array([roll_x * k_h, (-0.07 - 0.05 * pr_w) * k_h, (-0.05 * pr_w + 0.14 * rp_w) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.36, 0.20, 1.0], [sd * 0.36, 0.20, 1.0], keep_foot_level=0.88)
        p.turn(loc, "Spine", mp._Ry(sd * 0.24 * pr_w - sd * 0.32 * rp_w) @ _Rz(-roll_x * 1.4))
        p.turn(loc, "Head", mp._Ry(-sd * 0.16 * pr_w + sd * 0.18 * rp_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        # Left hand snaps buckler high across centerline on `parry_w`, then clears wide for `riposte_w`
        L_pos = sp2 + np.array([(-sd * 0.16 + sd * 0.18 * pr_w - sd * 0.12 * rp_w) * k_arm, (0.02 + 0.20 * pr_w - 0.06 * rp_w) * k_arm, (0.28 + 0.14 * pr_w) * k_arm])
        R_pos = sp2 + np.array([( sd * 0.22 + sd * 0.06 * pr_w - sd * 0.26 * rp_w) * k_arm, (-0.04 + 0.24 * pr_w - 0.08 * rp_w) * k_arm, (0.20 - 0.08 * pr_w + 0.28 * rp_w) * k_arm])
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.88, 0.46], [sd * 0.42, 0.40, 0.81], p.poleL(0.88, -0.60, -0.20), max_frac=0.95)
        p.grip_clamped(loc, "Right", R_pos, [-sd * 0.65 * rp_w, 0.88, 0.38], [0.0, -0.38, 0.92], p.poleR(0.92, -0.55, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def cflit_unshackled_chain_hook_pull(c, clip, dur: float = 2.0):
    """12. Boarding gaff `fb_unshackled_chain_hook` hook-and-yank strike (`loop: False`):
    shoot severed-shackle boarding hook forward over target's guard -> wrenching two-shoulder yank backward!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.17 * k_h, p.P0[J["LeftFoot"]][1],  0.16 * k_h])
    R_ft0 = np.array([ sd * 0.17 * k_h, p.P0[J["RightFoot"]][1], -0.18 * k_h])
    T = lambda f: f * dur
    # [hook_reach, yank_back]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.32), [1.0, 0.0], "out"),
        (T(0.64), [0.0, 1.0], "in"),
        (dur,     [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        hk_w, yk_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.06 * hk_w - 0.14 * yk_w) * k_h, (0.16 * hk_w - 0.20 * yk_w) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.32, 0.20, 1.0], [sd * 0.32, 0.20, 1.0], keep_foot_level=0.88)
        lean = 0.26 * hk_w - 0.26 * yk_w
        p.turn(loc, "Spine", mp._Rx(lean * 0.6) @ mp._Ry(-sd * 0.18 * hk_w + sd * 0.28 * yk_w))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.4))
        p.turn(loc, "Head", mp._Rx(-0.10 * lean))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([sd * (0.16 - 0.08 * hk_w + 0.16 * yk_w) * k_arm, (0.04 + 0.18 * hk_w - 0.16 * yk_w) * k_arm, (0.24 + 0.24 * hk_w - 0.22 * yk_w) * k_arm])
        L_pos = sp2 + np.array([(-sd * 0.12 + sd * 0.06 * hk_w - sd * 0.06 * yk_w) * k_arm, (-0.04 + 0.10 * hk_w - 0.12 * yk_w) * k_arm, (0.28 + 0.14 * hk_w - 0.16 * yk_w) * k_arm])
        p.grip_clamped(loc, "Right", R_pos, [0.0, 0.78, 0.62], [-sd * 0.45, -0.56, 0.69], p.poleR(0.92, -0.60, -0.25), max_frac=0.96)
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.85, 0.52], [ sd * 0.65, 0.38, 0.65], p.poleL(0.88, -0.65, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=False)


def sk_byssus_spindle_twist(c, clip, cycle: float = 3.6):
    """13. Shore-Kin golden `sea-byssus` drop-spindle & carding loop:
    Left hand holds high golden sea-byssus tuft at shoulder height while Right hand pinches, flicks, and drops
    `sk_byssus_drop_spindle` to spin & wind shimmering thread."""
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
        drop_w = _sm((u - 0.14) / 0.22) * (1.0 - _sm((u - 0.66) / 0.22))
        twist_orb = 0.035 * math.sin(4.0 * a) * drop_w
        p.rig.hips = hips0 + np.array([0.0, 0.008 * math.sin(a) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.12, 1.0], [sd * 0.24, 0.12, 1.0], keep_foot_level=0.92)
        p.turn(loc, "Spine1", mp._Rx(0.08 * drop_w))
        p.turn(loc, "Head", mp._Rx(0.22 + 0.10 * drop_w) @ mp._Ry(-sd * 0.10))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        L_pos = sp2 + np.array([-sd * 0.14 * k_arm, (0.18 + 0.04 * (1.0 - drop_w)) * k_arm, 0.28 * k_arm])
        R_pos = sp2 + np.array([(sd * 0.10 + twist_orb) * k_arm, (0.12 - 0.34 * drop_w) * k_arm, (0.30 + 0.03 * math.cos(4.0 * a) * drop_w) * k_arm])
        p.grip_clamped(loc, "Left",  L_pos, [0.0, -0.92, 0.38], [sd * 0.72, 0.26, 0.64], p.poleL(0.85, -0.60, -0.15), max_frac=0.95)
        p.grip_clamped(loc, "Right", R_pos, [0.0, -0.96, 0.28], [-sd * 0.78, -0.18, -0.60], p.poleR(0.88, -0.75, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.86)
        tc._apply_curl(c, loc, curlL, 0.78)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


def sk_kauri_peavey_heave(c, clip, cycle: float = 2.8):
    """14. Shore-Kin 2H `sk_kauri_peavey_cant_hook` log-chute lever heave:
    sink low to bite cant-hook under heavy *Agathis* kauri spar -> powerful two-handed upward-rotational heave!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len("Right") / 0.537
    curlR, curlL = mp._curl(c, "Right"), mp._curl(c, "Left")
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0 = np.array([-sd * 0.18 * k_h, p.P0[J["LeftFoot"]][1],  0.14 * k_h])
    R_ft0 = np.array([ sd * 0.18 * k_h, p.P0[J["RightFoot"]][1], -0.14 * k_h])
    T = lambda f: f * cycle
    # [bite_low, heave_up]
    keys = [
        (0.0,     [0.0, 0.0], ""),
        (T(0.28), [1.0, 0.0], "io"),
        (T(0.60), [0.0, 1.0], "in"),
        (T(0.78), [0.0, 0.85], "io"),
        (cycle,   [0.0, 0.0], "io"),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        bt_w, hv_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.18 * bt_w + 0.03 * hv_w) * k_h, (0.10 * bt_w - 0.10 * hv_w) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.34, 0.22, 1.0], [sd * 0.34, 0.22, 1.0], keep_foot_level=0.88)
        lean = 0.38 * bt_w - 0.20 * hv_w
        p.turn(loc, "Spine", mp._Rx(lean * 0.6) @ mp._Ry(-sd * 0.16 * bt_w + sd * 0.22 * hv_w))
        p.turn(loc, "Spine1", mp._Rx(lean * 0.4))
        p.turn(loc, "Head", mp._Rx(0.24 * bt_w - 0.18 * hv_w))
        _, P = p.rig.fk(loc)
        sp2 = P[J["Spine2"]]
        R_pos = sp2 + np.array([sd * (0.18 - 0.06 * hv_w) * k_arm, (-0.22 * bt_w + 0.22 * hv_w) * k_arm, (0.24 + 0.12 * bt_w) * k_arm])
        L_pos = sp2 + np.array([-sd * 0.06 * k_arm, (-0.30 * bt_w + 0.28 * hv_w) * k_arm, (0.40 + 0.08 * bt_w - 0.08 * hv_w) * k_arm])
        shaft = L_pos - R_pos
        p.grip_clamped(loc, "Right", R_pos, shaft, [0.0, -1.0, 0.2], p.poleR(0.90, -0.65, -0.25), max_frac=0.95)
        p.grip_clamped(loc, "Left",  L_pos, -shaft, [0.0, -1.0, 0.2], p.poleL(0.85, -0.75, -0.10), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finalize_clip(p, times, out, hs, loop=True)


FLEETBORN_CLIP_SPECS: List[Tuple[str, str, Callable, Dict[str, Any]]] = [
    (
        "cflit_rib_fold_equalize", "idle", cflit_rib_fold_equalize,
        {
            "key": "cflit_rib_fold_equalize",
            "derive": {"trade": "cflit_rib_fold_equalize", "from": "idle"},
            "label": "Fleet-Born barrel-chest compression & valved-nostril dive prep",
            "group": "life",
            "loop": True,
        },
    ),
    (
        "cflit_moonpool_jackknife_dive", "idle", cflit_moonpool_jackknife_dive,
        {
            "key": "cflit_moonpool_jackknife_dive",
            "derive": {"trade": "cflit_moonpool_jackknife_dive", "from": "idle"},
            "label": "Fleet-Born moon-pool streamlined jackknife dive entry",
            "group": "life",
            "loop": False,
        },
    ),
    (
        "cflit_trench_breaststroke_glide", "idle", cflit_trench_breaststroke_glide,
        {
            "key": "cflit_trench_breaststroke_glide",
            "derive": {"trade": "cflit_trench_breaststroke_glide", "from": "idle"},
            "label": "Fleet-Born 25-min deep-trench streamlined breaststroke glide",
            "group": "life",
            "loop": True,
        },
    ),
    (
        "cflit_vent_coral_pry", "idle", cflit_vent_coral_pry,
        {
            "key": "cflit_vent_coral_pry",
            "derive": {"trade": "cflit_vent_coral_pry", "from": "idle"},
            "label": "Fleet-Born vent-wall frost-coral prying with lantern",
            "group": "work",
            "loop": True,
            "hold": {
                "R": ["fb_abalone_diving_knife", "dagger"],
                "L": ["fb_frost_coral_cage_lantern", "lantern"],
            },
        },
    ),
    (
        "cflit_hydrophone_listen_kneel", "idle", cflit_hydrophone_listen_kneel,
        {
            "key": "cflit_hydrophone_listen_kneel",
            "derive": {"trade": "cflit_hydrophone_listen_kneel", "from": "idle"},
            "label": "Fleet-Born kneeling 260 Hz tsunami-watch hydrophone listen",
            "group": "work",
            "loop": True,
            "hold": {"R": ["fb_hydrophone_ear_horn"]},
        },
    ),
    (
        "cflit_lithophone_duet_strike", "idle", cflit_lithophone_duet_strike,
        {
            "key": "cflit_lithophone_duet_strike",
            "derive": {"trade": "cflit_lithophone_duet_strike", "from": "idle"},
            "label": "Fleet-Born two-hand 7-bar nephrite syzygy lithophone strike",
            "group": "social",
            "loop": True,
            "hold": {
                "R": ["fb_phonolite_lithophone_mallet", "htalei_txalaparta_baton"],
                "L": ["fb_phonolite_lithophone_mallet", "htalei_txalaparta_baton"],
            },
        },
    ),
    (
        "cflit_semaphore_wave", "idle", cflit_semaphore_wave,
        {
            "key": "cflit_semaphore_wave",
            "derive": {"trade": "cflit_semaphore_wave", "from": "idle"},
            "label": "Fleet-Born twin-arm storm-semaphore deck signaling",
            "group": "work",
            "loop": True,
            "hold": {
                "R": ["fb_semaphore_signal_paddles"],
                "L": ["fb_semaphore_signal_paddles"],
            },
        },
    ),
    (
        "cflit_paktong_bellows_pump", "idle", cflit_paktong_bellows_pump,
        {
            "key": "cflit_paktong_bellows_pump",
            "derive": {"trade": "cflit_paktong_bellows_pump", "from": "idle"},
            "label": "Fleet-Born Smelt-Reach rocker-bellows & crucible tend",
            "group": "work",
            "loop": True,
            "fist": ["R", "L"],
        },
    ),
    (
        "cflit_harpoon_toggle_cast", "combat_idle", cflit_harpoon_toggle_cast,
        {
            "key": "cflit_harpoon_toggle_cast",
            "derive": {"trade": "cflit_harpoon_toggle_cast", "from": "combat_idle"},
            "label": "Fleet-Born paktong toggle-harpoon cast & line-pay",
            "group": "ranged",
            "loop": False,
            "hold": {"R": ["fb_paktong_toggle_harpoon", "msh_hueru_toggle_harpoon", "spear"]},
        },
    ),
    (
        "cflit_trident_thrust_sweep", "combat_idle", cflit_trident_thrust_sweep,
        {
            "key": "cflit_trident_thrust_sweep",
            "derive": {"trade": "cflit_trident_thrust_sweep", "from": "combat_idle"},
            "label": "Fleet-Born 2H trench trident thrust & low hook",
            "group": "melee",
            "loop": False,
            "hold": {"R": ["fb_trench_trident_gaff", "spear"]},
            "two_hands": ["fb_trench_trident_gaff", "spear"],
        },
    ),
    (
        "cflit_deck_roll_parry", "combat_idle", cflit_deck_roll_parry,
        {
            "key": "cflit_deck_roll_parry",
            "derive": {"trade": "cflit_deck_roll_parry", "from": "combat_idle"},
            "label": "Fleet-Born sea-legs rayhide buckler parry & cutlass riposte",
            "group": "melee",
            "loop": False,
            "hold": {
                "R": ["fb_paktong_flensing_cutlass", "msh_mariner_boarding_cutlass"],
                "L": ["fb_rayhide_moonpool_buckler", "fb_tortoiseshell_paktong_pavise"],
            },
        },
    ),
    (
        "cflit_unshackled_chain_hook_pull", "combat_idle", cflit_unshackled_chain_hook_pull,
        {
            "key": "cflit_unshackled_chain_hook_pull",
            "derive": {"trade": "cflit_unshackled_chain_hook_pull", "from": "combat_idle"},
            "label": "Unshackled severed-chain boarding gaff hook & yank",
            "group": "melee",
            "loop": False,
            "hold": {"R": ["fb_unshackled_chain_hook"]},
        },
    ),
    (
        "sk_byssus_spindle_twist", "idle", sk_byssus_spindle_twist,
        {
            "key": "sk_byssus_spindle_twist",
            "derive": {"trade": "sk_byssus_spindle_twist", "from": "idle"},
            "label": "Shore-Kin golden sea-byssus drop-spindle & carding loop",
            "group": "work",
            "loop": True,
            "hold": {"R": ["sk_byssus_drop_spindle"]},
        },
    ),
    (
        "sk_kauri_peavey_heave", "combat_idle", sk_kauri_peavey_heave,
        {
            "key": "sk_kauri_peavey_heave",
            "derive": {"trade": "sk_kauri_peavey_heave", "from": "combat_idle"},
            "label": "Shore-Kin 2H Kauri-Chute cant-hook lever heave",
            "group": "work",
            "loop": True,
            "hold": {"R": ["sk_kauri_peavey_cant_hook", "spear"]},
            "two_hands": ["sk_kauri_peavey_cant_hook", "spear"],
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

    new_keys = {spec[0] for spec in FLEETBORN_CLIP_SPECS}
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
    for clip_key, from_key, fn, meta_dict in FLEETBORN_CLIP_SPECS:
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
    new_keys = {spec[0] for spec in FLEETBORN_CLIP_SPECS}
    cj["clips"] = [entry for entry in cj["clips"] if entry["key"] not in new_keys] + [spec[3] for spec in FLEETBORN_CLIP_SPECS]
    CLIPS_JSON.write_text(json.dumps(cj, indent=1) + "\n", encoding="utf-8", newline="\n")
    print(f"  [CLIPS] Updated clips.json ({len(cj['clips'])} total entries; +14 Fleet-Born & Shore-Kin clips)")


# ==============================================================================
# 4. `activities.json` `by_people` Wiring & `combat-links.json` 4 Non-Ferrous Profiles
# ==============================================================================

def update_activities_json() -> None:
    """Wires `cflit_qbon` and `shore_kin` into `godot/data/characters/activities.json` (`by_people` across
    eat, drink, work, guard, pray/worship & pelagic/coastal trades), referencing all 6 Fleet-Born & Shore-Kin
    edibles/drinks (`fb_smoked_pelagic_roe_skewer`, `fb_cured_blubber_kelp_roll`,
    `fb_kelp_bladder_freshwater_flask`, `fb_nacre_shell_lime_broth_cup`, `sk_salted_sill_mullet_cake`,
    `sk_fermented_palm_brine_gourd`)."""
    act_doc = json.loads(ACTIVITIES_JSON.read_text(encoding="utf-8"))
    acts = act_doc["activities"]

    def set_people(act_id: str, people_map: Dict[str, Any]) -> None:
        assert act_id in acts and "alias" not in acts[act_id], f"Activity {act_id} missing or alias"
        bp = acts[act_id].setdefault("by_people", {})
        bp.update(people_map)

    # 1. EAT, CAMP, BANQUET_RECLINE, DRINK, TEA, FETCH_WATER (referencing all 6 pelagic/coastal edibles!)
    set_people("EAT", {
        "cflit_qbon": {
            "prop": {"L": "fb_smoked_pelagic_roe_skewer", "R": "fb_nacre_shell_lime_broth_cup"},
        },
        "shore_kin": {
            "prop": {"L": "sk_salted_sill_mullet_cake", "R": "sk_fermented_palm_brine_gourd"},
        },
    })
    set_people("CAMP", {
        "cflit_qbon": {
            "clips": ["ual_consume"],
            "prop": {"L": "fb_cured_blubber_kelp_roll", "R": "fb_kelp_bladder_freshwater_flask"},
        },
        "shore_kin": {
            "clips": ["ual_consume"],
            "prop": {"L": "sk_salted_sill_mullet_cake", "R": "sk_fermented_palm_brine_gourd"},
        },
    })
    set_people("BANQUET_RECLINE", {
        "cflit_qbon": {
            "clips": ["ual_consume"],
            "prop": {"L": "fb_cured_blubber_kelp_roll", "R": "fb_nacre_shell_lime_broth_cup"},
        },
        "shore_kin": {
            "clips": ["ual_consume"],
            "prop": {"L": "sk_salted_sill_mullet_cake", "R": "sk_fermented_palm_brine_gourd"},
        },
    })
    set_people("DRINK", {
        "cflit_qbon": {
            "clips": ["ual_consume"],
            "prop": {"R": "fb_kelp_bladder_freshwater_flask"},
        },
        "shore_kin": {
            "clips": ["ual_consume"],
            "prop": {"R": "sk_fermented_palm_brine_gourd"},
        },
    })
    set_people("TEA", {
        "cflit_qbon": {
            "clips": ["ual_consume"],
            "prop": {"R": "fb_nacre_shell_lime_broth_cup"},
            "enter": None,
            "exit": None,
        },
        "shore_kin": {
            "clips": ["ual_consume"],
            "prop": {"R": "sk_fermented_palm_brine_gourd"},
            "enter": None,
            "exit": None,
        },
    })
    set_people("FETCH_WATER", {
        "cflit_qbon": {
            "clips": ["ual_carry"],
            "prop": {"R": "fb_kelp_bladder_freshwater_flask"},
        },
    })

    # 2. WORK, CRAFT, PUMP_BELLOWS, TEND_KILN, WEAVE, SPIN_WOOL, LOG, GATHER, FISH, FISH_SHORE, MEND_NETS, REPAIR
    set_people("WORK", {
        "cflit_qbon": {
            "clips": ["cflit_vent_coral_pry", "cflit_paktong_bellows_pump", "cflit_semaphore_wave"],
            "prop": {"R": "fb_abalone_diving_knife", "L": "fb_frost_coral_cage_lantern"},
        },
        "shore_kin": {
            "clips": ["sk_byssus_spindle_twist", "sk_kauri_peavey_heave"],
            "prop": {"R": "sk_byssus_drop_spindle"},
        },
    })
    set_people("CRAFT", {
        "cflit_qbon": {
            "clips": ["cflit_paktong_bellows_pump"],
        },
        "shore_kin": {
            "clips": ["sk_byssus_spindle_twist"],
            "prop": {"R": "sk_byssus_drop_spindle"},
        },
    })
    set_people("PUMP_BELLOWS", {
        "cflit_qbon": {"clips": ["cflit_paktong_bellows_pump"]},
        "shore_kin":  {"clips": ["cflit_paktong_bellows_pump"]},
    })
    set_people("TEND_KILN", {
        "cflit_qbon": {"clips": ["cflit_paktong_bellows_pump"]},
        "shore_kin":  {"clips": ["cflit_paktong_bellows_pump"]},
    })
    set_people("WEAVE", {
        "shore_kin": {"clips": ["sk_byssus_spindle_twist"], "prop": {"R": "sk_byssus_drop_spindle"}},
    })
    set_people("SPIN_WOOL", {
        "shore_kin": {"clips": ["sk_byssus_spindle_twist"], "prop": {"R": "sk_byssus_drop_spindle"}},
    })
    set_people("LOG", {
        "shore_kin": {"clips": ["sk_kauri_peavey_heave"], "prop": {"R": "sk_kauri_peavey_cant_hook"}},
    })
    set_people("GATHER", {
        "cflit_qbon": {
            "clips": ["cflit_vent_coral_pry", "cflit_rib_fold_equalize"],
            "prop": {"R": "fb_abalone_diving_knife", "L": "fb_frost_coral_cage_lantern"},
        },
        "shore_kin": {
            "clips": ["sk_byssus_spindle_twist"],
            "prop": {"R": "sk_byssus_drop_spindle"},
        },
    })
    set_people("FISH", {
        "cflit_qbon": {
            "clips": ["cflit_harpoon_toggle_cast", "cflit_trench_breaststroke_glide"],
            "prop": {"R": "fb_paktong_toggle_harpoon"},
        },
        "shore_kin": {
            "clips": ["cflit_harpoon_toggle_cast"],
            "prop": {"R": "fb_paktong_toggle_harpoon"},
        },
    })
    set_people("FISH_SHORE", {
        "cflit_qbon": {"clips": ["cflit_harpoon_toggle_cast"], "prop": {"R": "fb_paktong_toggle_harpoon"}},
        "shore_kin":  {"clips": ["cflit_harpoon_toggle_cast"], "prop": {"R": "fb_paktong_toggle_harpoon"}},
    })
    set_people("REPAIR", {
        "cflit_qbon": {"clips": ["cflit_paktong_bellows_pump"]},
        "shore_kin":  {"clips": ["battered_chisel_door_lintel"], "prop": {"R": "sk_barnacle_caulking_adze"}},
    })
    set_people("RADIO_WATCH", {
        "cflit_qbon": {"clips": ["cflit_hydrophone_listen_kneel"], "prop": {"R": "fb_hydrophone_ear_horn"}},
        "shore_kin":  {"clips": ["cflit_semaphore_wave"], "prop": {"R": "fb_semaphore_signal_paddles", "L": "fb_semaphore_signal_paddles"}},
    })

    # 3. PRAY (-> WORSHIP), PRIEST, HONOUR, DOUBLE_DARK_RITE, PLAY_TXALAPARTA, GREET
    set_people("WORSHIP", {
        "cflit_qbon": {
            "clips": ["cflit_lithophone_duet_strike", "cflit_rib_fold_equalize"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
        "shore_kin": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
    })
    set_people("PRIEST", {
        "cflit_qbon": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
        "shore_kin": {
            "clips": ["sk_byssus_spindle_twist"],
            "prop": {"R": "sk_byssus_drop_spindle"},
        },
    })
    set_people("HONOUR", {
        "cflit_qbon": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
        "shore_kin": {
            "clips": ["farport_visitor_click_salute"],
        },
    })
    set_people("DOUBLE_DARK_RITE", {
        "cflit_qbon": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
        "shore_kin": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
    })
    set_people("PLAY_TXALAPARTA", {
        "cflit_qbon": {
            "clips": ["cflit_lithophone_duet_strike"],
            "prop": {"R": "fb_phonolite_lithophone_mallet", "L": "fb_phonolite_lithophone_mallet"},
        },
    })
    set_people("GREET", {
        "cflit_qbon": {
            "clips": ["cflit_semaphore_wave", "farport_visitor_click_salute"],
        },
        "shore_kin": {
            "clips": ["farport_visitor_click_salute", "wave"],
        },
    })

    # 4. GUARD, KEEP (<- WATCH), FIGHT
    set_people("GUARD", {
        "cflit_qbon": {
            "clips": ["ual_sword_idle", "combat_idle"],
            "prop": {"R": "fb_paktong_flensing_cutlass", "L": "fb_tortoiseshell_paktong_pavise"},
        },
        "shore_kin": {
            "clips": ["combat_idle"],
            "prop": {"R": "sk_kauri_peavey_cant_hook"},
        },
    })
    set_people("KEEP", {
        "cflit_qbon": {
            "clips": ["cflit_hydrophone_listen_kneel", "cflit_semaphore_wave"],
            "prop": {"R": "fb_hydrophone_ear_horn"},
        },
        "shore_kin": {
            "clips": ["combat_idle"],
            "prop": {"R": "sk_kauri_peavey_cant_hook"},
        },
    })
    set_people("FIGHT", {
        "cflit_qbon": {
            "clips": ["cflit_trident_thrust_sweep", "cflit_deck_roll_parry", "cflit_harpoon_toggle_cast"],
            "prop": {"R": "fb_trench_trident_gaff"},
        },
        "shore_kin": {
            "clips": ["sk_kauri_peavey_heave", "ual_sword_a"],
            "prop": {"R": "sk_kauri_peavey_cant_hook"},
        },
    })

    ACTIVITIES_JSON.write_text(json.dumps(act_doc, indent=1) + "\n", encoding="utf-8", newline="\n")
    print("  [ACTIVITIES] Updated activities.json (`by_people` wired for `cflit_qbon` & `shore_kin` w/ all 6 pelagic/coastal edibles)")


def update_combat_links_json() -> None:
    cl = json.loads(COMBAT_LINKS_JSON.read_text(encoding="utf-8"))

    new_links = [
        {
            "attack": "cflit_harpoon_toggle_cast",
            "clip": "cflit_harpoon_toggle_cast",
            "label": "Fleet-Born Paktong Toggle-Harpoon Cast & Line-Check",
            "short": "Toggle Harpoon",
            "style": "ranged",
            "ranged": True,
            "skill_min": 18,
            "base_dmg": 54,
            "poise_dmg": 42,
            "dmg_type": "pierce",
            "target_zone": "chest",
            "hit_t": 0.96,
            "hit_y": 1.30,
            "dist_m": 3.2,
            "outcomes": {
                "parry": {"clips": ["cflit_deck_roll_parry", "ual_shield_up"], "lead_s": 0.14, "riposte": None, "counter": None},
                "dodge": {"clips": ["ual_roll", "dodge_step"], "lead_s": 0.16, "counter": None},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_hit_chest", "ual_knockback"], "lead_s": 0.03, "followup": None},
            },
        },
        {
            "attack": "cflit_trident_thrust_sweep",
            "clip": "cflit_trident_thrust_sweep",
            "label": "Fleet-Born 2H Paktong & Nephrite Trench-Trident Thrust-Sweep",
            "short": "Trident Sweep",
            "style": "polearm",
            "skill_min": 22,
            "base_dmg": 50,
            "poise_dmg": 44,
            "dmg_type": "pierce",
            "target_zone": "chest",
            "hit_t": 0.66,
            "hit_y": 1.24,
            "dist_m": 1.85,
            "outcomes": {
                "parry": {"clips": ["cflit_deck_roll_parry", "parry_2h", "parry"], "lead_s": 0.14, "riposte": "ual_sword_a", "counter": "ual_sword_a"},
                "dodge": {"clips": ["dodge_back", "dodge_step"], "lead_s": 0.15, "counter": "slash_right"},
                "block": {"clips": ["ual_shield_up", "guard_block_2"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_hit_chest", "ual_knockback"], "lead_s": 0.03, "followup": None},
            },
        },
        {
            "attack": "cflit_unshackled_chain_hook_pull",
            "clip": "cflit_unshackled_chain_hook_pull",
            "label": "Unshackled Paktong Boarding-Gaff Hook & Yank",
            "short": "Chain-Hook Yank",
            "style": "shield",
            "skill_min": 20,
            "base_dmg": 46,
            "poise_dmg": 52,
            "dmg_type": "cut",
            "target_zone": "right_arm",
            "hit_t": 0.68,
            "hit_y": 1.22,
            "dist_m": 1.55,
            "outcomes": {
                "parry": {"clips": ["cflit_deck_roll_parry", "parry"], "lead_s": 0.13, "riposte": "ual_sword_a", "counter": "ual_sword_a"},
                "dodge": {"clips": ["dodge_step", "dodge_back"], "lead_s": 0.15, "counter": "slash_left"},
                "block": {"clips": ["ual_shield_up", "guard_block_1"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_knockback", "ual_hit_chest"], "lead_s": 0.03, "followup": None},
            },
        },
        {
            "attack": "sk_kauri_peavey_heave",
            "clip": "sk_kauri_peavey_heave",
            "label": "Shore-Kin Kauri-Chute Cant-Hook Lever Slam",
            "short": "Peavey Heave",
            "style": "polearm",
            "skill_min": 16,
            "base_dmg": 48,
            "poise_dmg": 48,
            "dmg_type": "blunt",
            "target_zone": "left_leg",
            "hit_t": 1.15,
            "hit_y": 0.92,
            "dist_m": 1.75,
            "outcomes": {
                "parry": {"clips": ["parry_2h", "parry"], "lead_s": 0.14, "riposte": "ual_sword_a", "counter": "ual_sword_a"},
                "dodge": {"clips": ["dodge_back", "ual_roll"], "lead_s": 0.16, "counter": "slash_right"},
                "block": {"clips": ["guard_block_2", "ual_shield_up"], "lead_s": 0.12, "counter": None},
                "hit":   {"clips": ["ual_knockback", "ual_hit_chest"], "lead_s": 0.03, "followup": None},
            },
        },
    ]
    new_link_ids = {lk["attack"] for lk in new_links}
    cl["links"] = [lk for lk in cl["links"] if lk.get("attack") not in new_link_ids] + new_links

    # 4 Required Non-Ferrous Combat Profiles (`0%` iron/steel — 100% paktong, nephrite, ray-hide, tortoiseshell, kauri!)
    new_fighters = [
        {
            "id": "cflit_harpoon_marine",
            "label": "Fleet-Born Paktong Toggle-Harpoon & Ray-Hide Buckler Marine",
            "short": "Harpoon Marine",
            "style": "ranged",
            "idle_clip": "combat_idle",
            "hold": {
                "R": "fb_paktong_toggle_harpoon",
                "L": "fb_rayhide_moonpool_buckler",
            },
            "stats": {
                "melee_atk": 72,
                "melee_def": 70,
                "martial_arts": 54,
                "dodge": 74,
                "toughness": 72,
                "strength": 70,
                "dexterity": 80,
            },
            "people": "cflit_qbon",
            "tier": "fb_harpoon_marine_skirmisher",
            "body": "mpfb_male",
            "skin": "#98715b",
            "hair": "braid01",
            "hair_color": "#1a1820",
            "eye_color": "#3d264a",
            "morph": {"height": 0.04, "muscle": 0.48, "weight": 0.28},
        },
        {
            "id": "cflit_chain_ward_boarder",
            "label": "Fleet-Born Chain-Ward Paktong-Scale & Tortoiseshell Boarder",
            "short": "Ward Boarder",
            "style": "shield",
            "idle_clip": "ual_sword_idle",
            "hold": {
                "R": "fb_paktong_flensing_cutlass",
                "L": "fb_tortoiseshell_paktong_pavise",
            },
            "stats": {
                "melee_atk": 78,
                "melee_def": 82,
                "martial_arts": 56,
                "dodge": 64,
                "toughness": 80,
                "strength": 76,
                "dexterity": 72,
            },
            "people": "cflit_qbon",
            "tier": "fb_boarder_chain_ward",
            "body": "mpfb_male",
            "skin": "#8e6852",
            "hair": "short02",
            "hair_color": "#18161e",
            "eye_color": "#331f42",
            "morph": {"height": 0.06, "muscle": 0.52, "weight": 0.34},
        },
        {
            "id": "cflit_trench_trident",
            "label": "Deep-Ward Paktong & Nephrite Trench-Trident Free-Diver",
            "short": "Trench Trident",
            "style": "polearm",
            "idle_clip": "combat_idle",
            "hold": {
                "R": "fb_trench_trident_gaff",
            },
            "stats": {
                "melee_atk": 76,
                "melee_def": 74,
                "martial_arts": 62,
                "dodge": 78,
                "toughness": 76,
                "strength": 72,
                "dexterity": 82,
            },
            "people": "cflit_qbon",
            "tier": "fb_trench_free_diver",
            "body": "mpfb_female",
            "skin": "#a27860",
            "hair": "bun01",
            "hair_color": "#1c1822",
            "eye_color": "#472d54",
            "morph": {"height": 0.04, "muscle": 0.46, "weight": 0.26},
        },
        {
            "id": "shore_kin_chute_guard",
            "label": "Shore-Kin Kauri-Chute Paktong Peavey Cant-Hook Guard",
            "short": "Chute Guard",
            "style": "polearm",
            "idle_clip": "combat_idle",
            "hold": {
                "R": "sk_kauri_peavey_cant_hook",
            },
            "stats": {
                "melee_atk": 70,
                "melee_def": 68,
                "martial_arts": 48,
                "dodge": 66,
                "toughness": 74,
                "strength": 76,
                "dexterity": 68,
            },
            "people": "shore_kin",
            "tier": "sk_half_diver_harbour_guard",
            "body": "mpfb_male",
            "skin": "#ae8466",
            "hair": "short04",
            "hair_color": "#221c18",
            "eye_color": "#4a3624",
            "morph": {"height": 0.05, "muscle": 0.50, "weight": 0.14},
        },
    ]
    new_fighter_ids = {f["id"] for f in new_fighters}
    cl["fighters"] = [f for f in cl["fighters"] if f.get("id") not in new_fighter_ids] + new_fighters

    COMBAT_LINKS_JSON.write_text(json.dumps(cl, indent=2) + "\n", encoding="utf-8", newline="\n")
    print(f"  [COMBAT] Updated combat-links.json ({len(cl['links'])} links, {len(cl['fighters'])} fighters; +4 non-ferrous Fleet-Born & Shore-Kin profiles)")


def main() -> None:
    print("\n=== Building 14 Procedural Fleet-Born & Shore-Kin Clips + Activities + 4 Non-Ferrous Combat Profiles ===")
    for b in ("male", "female"):
        _update_body_anims_glb(b)
    update_clips_json()
    update_activities_json()
    update_combat_links_json()
    print("  [OK] All 14 procedural clips, activity overrides & 4 non-ferrous fighter profiles compiled cleanly!")


if __name__ == "__main__":
    main()
