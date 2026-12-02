"""Longsong Monastery §4 — All 24 Zero-Meshy Character & Extraplanar Animation Clips (2026-12-02).

Synthesizes all 24 deterministic character and extraplanar clips across `mpfb_male`, `mpfb_female`,
and `mpfb_giant` using existing local donor animations in `core/charactermodels/donors/anims/`
plus smooth quaternion/IK choreography (`_solve_legs_to`, floor-locked `min_y >= 0`, natural
breathing, spine counter-rotation, and brocade-sleeve/cape-friendly arcs).

Suites:
  1. P0 Cham Dance — 5-Act Choreography (`cham_precession`, `cham_shatter_leap`,
     `cham_eruption_whirl`, `cham_seal_binding`, `cham_vow_bow`)
  2. P0 Extraplanar Combat & Unfreeze (`xp_frozen_strain`, `xp_unfreeze_shatter`,
     `xp_rift_cast`, `xp_melee_rend`, `xp_stagger`)
  3. P1 Order Debate, Chanting & Kora (`monk_debate_clap`, `monk_debate_listen_seated`,
     `monk_chant_seated`, `monk_kora_walk_wheel`)
  4. P1 Drill Ground Martial Forms (`warden_staff_kata`, `warden_spar_pair`)
  5. P1 Radio, Map & Chrono-Workshop (`ops_radio_tune`, `ops_cipher_write`,
     `ops_map_point`, `artisan_clockwork_tinker`)
  6. P2 Caravan & Festival Crowd (`pilgrim_prostrate`, `pilgrim_applaud_watch`,
     `caravan_unload_crate`, `envoy_bow_scroll`)
"""
import math
import os
import numpy as np

import glbio
import make_pieces as mp
import trade_clips as tc

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANIMS_DIR = os.path.join(HERE, 'donors', 'anims')
_DONOR_CACHE = {}


def _load_donor_clip(c, glb_file, anim_name, target_dur=None, tile=1):
    """Load & retarget a local CC0 (`UAL1_Standard.glb` / `UAL2_Standard.glb`) or donor clip onto `c`
    so whole-body clavicle/ribcage/pelvic secondary motion rides underneath our deterministic IK."""
    ck = (id(c), glb_file, anim_name, target_dur, tile)
    if ck in _DONOR_CACHE:
        t0, r0, h0 = _DONOR_CACHE[ck]
        return t0.copy(), {k: v.copy() for k, v in r0.items()}, h0.copy()
    glb_path = os.path.join(ANIMS_DIR, glb_file)
    if not os.path.isfile(glb_path):
        return None
    times, rots, hips = mp.elbow_limit(c, mp.retarget(glb_path, anim_name, c))
    if tile > 1 and len(times) > 2:
        dt_step = float(times[-1])
        ts_list = [times]
        rs_list = {k: [v] for k, v in rots.items()}
        hs_list = [hips]
        for k in range(1, tile):
            ts_list.append(times[1:] + k * dt_step)
            for nm, v in rots.items():
                q_next = v[1:].copy()
                if np.dot(rs_list[nm][-1][-1], q_next[0]) < 0:
                    q_next = -q_next
                rs_list[nm].append(q_next)
            hs_list.append(hips[1:])
        times = np.concatenate(ts_list)
        rots = {nm: np.concatenate(vs, axis=0) for nm, vs in rs_list.items()}
        hips = np.concatenate(hs_list, axis=0)
    if target_dur is not None:
        times, rots, hips = _resample_clip((times, rots, hips), target_dur)
    _DONOR_CACHE[ck] = (times, rots, hips)
    return times.copy(), {k: v.copy() for k, v in rots.items()}, hips.copy()


def _frame_pose(c, donor, fallback_clip, f):
    if donor is not None and f < len(donor[0]):
        return tc._Pose(c, donor, f)
    return tc._Pose(c, fallback_clip, min(f, len(fallback_clip[0]) - 1))


def _Rz(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]])


def _sm(x):
    x = float(np.clip(x, 0.0, 1.0))
    return x * x * (3.0 - 2.0 * x)


def _ortho_basis_yz(Y, Z):
    Yv = np.asarray(Y, float)
    Yv = Yv / max(float(np.linalg.norm(Yv)), 1e-8)
    Zv = np.asarray(Z, float)
    Zv = Zv - Yv * float(np.dot(Yv, Zv))
    if np.linalg.norm(Zv) < 1e-6:
        ref = np.array([0.0, 0.0, 1.0]) if abs(Yv[2]) < 0.9 else np.array([1.0, 0.0, 0.0])
        Zv = ref - Yv * float(np.dot(Yv, ref))
    Zv = Zv / float(np.linalg.norm(Zv))
    Xv = np.cross(Yv, Zv)
    return np.stack([Xv, Yv, Zv], axis=1)


def _ortho_basis_xz(X, Z):
    Xv = np.asarray(X, float)
    Xv = Xv / max(float(np.linalg.norm(Xv)), 1e-8)
    Zv = np.asarray(Z, float)
    Zv = Zv - Xv * float(np.dot(Xv, Zv))
    if np.linalg.norm(Zv) < 1e-6:
        ref = np.array([0.0, 1.0, 0.0]) if abs(Xv[1]) < 0.9 else np.array([0.0, 0.0, 1.0])
        Zv = ref - Xv * float(np.dot(Xv, ref))
    Zv = Zv / float(np.linalg.norm(Zv))
    Yv = np.cross(Zv, Xv)
    return np.stack([Xv, Yv, Zv], axis=1)


def _slerp_yz(Y0, Z0, Y1, Z1, w):
    """Quaternion-slerp two grip frames `(Y0, Z0)` -> `(Y1, Z1)` without ever passing through a 180-deg flip."""
    q0 = np.array(glbio.mat_quat(_ortho_basis_yz(Y0, Z0)), float)
    q1 = np.array(glbio.mat_quat(_ortho_basis_yz(Y1, Z1)), float)
    B = mp._qm(mp._slerp(q0, q1, float(np.clip(w, 0.0, 1.0))))
    return B[:, 1], B[:, 2]


def _slerp_xz(X0, Z0, X1, Z1, w):
    """Quaternion-slerp two palm-normal/finger-dir frames `(X0, Z0)` -> `(X1, Z1)` cleanly."""
    q0 = np.array(glbio.mat_quat(_ortho_basis_xz(X0, Z0)), float)
    q1 = np.array(glbio.mat_quat(_ortho_basis_xz(X1, Z1)), float)
    B = mp._qm(mp._slerp(q0, q1, float(np.clip(w, 0.0, 1.0))))
    return B[:, 1], B[:, 2]


def _turn_hips_world(loc, J, R_world):
    """Turn root `Hips` in figure/world space safely (`parents[Hips] == -1`)."""
    h = J['Hips']
    loc[h] = R_world @ loc[h]


def _solve_legs_to(p, loc, L_foot, R_foot, L_pole, R_pole, keep_foot_level=0.0):
    """Two-bone leg IK from current `loc` hips to `L_foot` and `R_foot` in figure frame."""
    J = p.J
    Rw0, _ = p.rig.fk(loc)
    for S, T, pole in (('Left', L_foot, L_pole), ('Right', R_foot, R_pole)):
        p.rig.reach(loc, J[S + 'UpLeg'], J[S + 'Leg'], J[S + 'Foot'], np.asarray(T, float), np.asarray(pole, float))
        if keep_foot_level > 0.0:
            Rw, _ = p.rig.fk(loc)
            qa = np.array(mp.glbio.mat_quat(loc[J[S + 'Foot']]))
            qb = np.array(mp.glbio.mat_quat(Rw[J[S + 'Leg']].T @ Rw0[J[S + 'Foot']]))
            loc[J[S + 'Foot']] = mp._qm(mp._slerp(qa, qb, keep_foot_level))


def _resample_clip(clip, new_dur):
    """Deterministically resample a donor `(times, rots, hips)` clip onto `0..new_dur` at `mp.FPS`."""
    times0, rots0, hips0 = clip
    dur0 = float(times0[-1]) if len(times0) > 1 and times0[-1] > 1e-6 else 1.0
    times = tc._loop(new_dur)
    u = np.clip(times / new_dur, 0.0, 1.0) * dur0
    idx_f = np.interp(u, times0, np.arange(len(times0), dtype=float))
    lo = np.floor(idx_f).astype(int)
    hi = np.minimum(lo + 1, len(times0) - 1)
    fr = idx_f - lo
    rots = {nm: np.array([mp._slerp(q[a], q[b], float(s)) for a, b, s in zip(lo, hi, fr)]) for nm, q in rots0.items()}
    hips = hips0[lo] * (1.0 - fr)[:, None] + hips0[hi] * fr[:, None]
    return times, rots, hips


def _enforce_floor(c, times, rots, hips, min_foot_frac=0.82, min_toe_frac=0.55):
    """Ensure no foot or toe joint ever sinks below `y >= 0` across Male, Female, and Giant rigs."""
    J = c.J
    foot_rest = 0.5 * (float(c.jpos[J['LeftFoot']][1]) + float(c.jpos[J['RightFoot']][1]))
    toe_rest = 0.5 * (float(c.jpos[J['LeftToeBase']][1]) + float(c.jpos[J['RightToeBase']][1]))
    hips2 = np.array(hips, float).copy()
    clip_tmp = (times, rots, hips2)
    for f in range(len(times)):
        rig = mp._Rig(c, clip_tmp, f)
        _, P = rig.fk(rig.loc0)
        fy = min(float(P[J['LeftFoot']][1]), float(P[J['RightFoot']][1]))
        ty = min(float(P[J['LeftToeBase']][1]), float(P[J['RightToeBase']][1]))
        under = max(foot_rest * min_foot_frac - fy, toe_rest * min_toe_frac - ty, 0.0)
        if under > 0.0:
            hips2[f, 1] += under
    return times, rots, hips2


def _finish_grounded(p, times, out, hs, min_foot_frac=0.82, min_toe_frac=0.55):
    t, r, h = tc._done(p, times, out, hs)
    return _enforce_floor(p.c, t, r, h, min_foot_frac=min_foot_frac, min_toe_frac=min_toe_frac)


def _seated_crosslegged_base(p, loc, k_h, breath_rad=0.0, sway_x=0.0, lean_rx=0.06):
    """Shared grounded cross-legged debate/assembly cushion base (`hips.y = 0.178 * k_h`, `min_y >= 0`)."""
    sd, J = p.sd, p.J
    p.rig.hips = np.array([sway_x * k_h, (0.178 + 0.004 * math.sin(breath_rad)) * k_h, -0.03 * k_h], float)
    L_ft = [ sd * 0.07 * k_h, 0.076 * k_h, 0.28 * k_h]
    R_ft = [-sd * 0.07 * k_h, 0.088 * k_h, 0.32 * k_h]
    _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 1.1, -0.35, 0.50], [sd * 1.1, -0.35, 0.50], keep_foot_level=0.35)
    p.turn(loc, 'Spine', mp._Rx(lean_rx * 0.62))
    p.turn(loc, 'Spine1', mp._Rx(lean_rx * 0.38))


# ====================================================================================================
# 1. P0 CHAM DANCE — 5-ACT CHOREOGRAPHY SUITE (5 looping 6-8 s cycles for ov_monastery_cham.gd)
# ====================================================================================================

def cham_precession(c, clip, cycle=6.8):
    """Act I: Slow stately Tibetan cham step-and-pivot on one foot (alternating right-stance/left-lift
    then left-stance/right-lift), wide sweeping brocade-sleeve arcs at shoulder height, serene head turn."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.03 * k_h
    R_ft0[0] += sd * 0.03 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # Two symmetric stately 3.4 s half-phrases: u in [0, 0.5) pivots on Right foot & lifts Left knee;
        # u in [0.5, 1.0) pivots on Left foot & lifts Right knee.
        side_sgn = 1.0 if u < 0.5 else -1.0
        v = (u * 2.0) % 1.0
        # Smooth bell envelope for single-leg balance & serene pivot
        lift_w = math.sin(math.pi * v) ** 1.6
        piv_yaw = side_sgn * sd * 0.52 * math.sin(math.pi * v) ** 1.3
        shift_x = side_sgn * sd * 0.095 * lift_w
        bob_y = -0.045 * math.sin(math.pi * min(1.0, v * 2.0)) ** 2 + 0.025 * lift_w

        p.rig.hips = hips0 + np.array([shift_x * k_h, bob_y * k_h, 0.03 * lift_w * k_h])
        _turn_hips_world(loc, J, mp._Ry(piv_yaw * 0.65))

        if side_sgn > 0.0:
            # Planted Right foot, serene raised Left cham step-and-poise
            R_ft = R_ft0.copy()
            L_ft = L_ft0 + np.array([sd * 0.04 * lift_w * k_h, 0.22 * lift_w * k_h, 0.16 * math.sin(math.pi * v) * k_h])
            _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.45, 0.35, 1.0], [sd * 0.28, 0.12, 1.0], keep_foot_level=0.80)
        else:
            L_ft = L_ft0.copy()
            R_ft = R_ft0 + np.array([-sd * 0.04 * lift_w * k_h, 0.22 * lift_w * k_h, 0.16 * math.sin(math.pi * v) * k_h])
            _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.28, 0.12, 1.0], [sd * 0.45, 0.35, 1.0], keep_foot_level=0.80)

        # Regal counter-rotated spine + serene head turn
        p.turn(loc, 'Spine', mp._Ry(piv_yaw * 0.22) @ mp._Rx(-0.03 + 0.02 * math.cos(2.0 * math.pi * u)))
        p.turn(loc, 'Spine1', mp._Ry(piv_yaw * 0.18) @ _Rz(-side_sgn * sd * 0.05 * lift_w))
        p.turn(loc, 'Head', mp._Ry(-piv_yaw * 0.55) @ mp._Rx(-0.04))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        sh_y = sp2[1] + 0.08 * k_arm
        # Wide sweeping brocade-sleeve arcs at shoulder height (clearing chest & head generously)
        sweep = math.sin(2.0 * math.pi * u)
        arc_open = 0.5 * (1.0 - math.cos(4.0 * math.pi * u))
        R_pos = np.array([
            sd * (0.34 + 0.11 * arc_open - 0.12 * max(0.0, -sweep)) * k_arm,
            sh_y + (0.04 * sweep + 0.03 * arc_open) * k_arm,
            sp2[2] + (0.24 + 0.14 * (1.0 - arc_open) + 0.08 * max(0.0, -sweep)) * k_arm,
        ])
        L_pos = np.array([
            -sd * (0.34 + 0.11 * arc_open - 0.12 * max(0.0, sweep)) * k_arm,
            sh_y + (-0.04 * sweep + 0.03 * arc_open) * k_arm,
            sp2[2] + (0.24 + 0.14 * (1.0 - arc_open) + 0.08 * max(0.0, sweep)) * k_arm,
        ])
        p.grip_clamped(loc, 'Right', R_pos, [sd * 0.25, 0.94, 0.22], [-sd * 0.35, -0.20, 0.91], p.poleR(0.95, -0.55, -0.35), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, [-sd * 0.25, -0.94, -0.22], [sd * 0.35, -0.20, 0.91], p.poleL(0.95, -0.55, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.68)
        tc._apply_curl(c, loc, curlL, 0.68)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def cham_shatter_leap(c, clip, cycle=6.4):
    """Act II: Martial crouching coil into spinning 360-deg wrathful hop/turn, high knee lift,
    downward phurba/dorje strike & grounded wide landing."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # Phases:
        # 0.00..0.22: martial crouching coil (windup -25 deg, wide stance)
        # 0.22..0.52: spinning 360-deg wrathful hop/turn with high Right knee lift & airborne peak
        # 0.52..0.78: grounded wide wrathful landing + downward phurba/dorje exorcism strike!
        # 0.78..1.00: solemn recovery to guard
        coil_w = _sm(u / 0.16) * (1.0 - _sm((u - 0.20) / 0.08))
        spin_p = _sm((u - 0.20) / 0.34)
        air_w = math.sin(math.pi * float(np.clip((u - 0.22) / 0.28, 0.0, 1.0))) ** 1.3
        land_w = _sm((u - 0.50) / 0.11) * (1.0 - _sm((u - 0.78) / 0.18))
        strike_w = _sm((u - 0.51) / 0.12) * (1.0 - _sm((u - 0.76) / 0.18))

        yaw = 2.0 * math.pi * spin_p - 0.38 * coil_w
        hy_off = -0.20 * coil_w + 0.24 * air_w - 0.22 * land_w
        hz_off = -0.04 * coil_w + 0.10 * strike_w
        p.rig.hips = hips0 + np.array([0.0, hy_off * k_h, hz_off * k_h])
        _turn_hips_world(loc, J, mp._Ry(sd * yaw))

        # Rotating foot targets in world space during spin; wide grounded lunge on landing
        R_yaw = mp._Ry(sd * yaw)
        wide = 0.06 * coil_w + 0.12 * land_w
        L_local = np.array([L_ft0[0] - sd * wide * k_h, L_ft0[1] + 0.14 * air_w * k_h, L_ft0[2] - 0.10 * land_w * k_h])
        # High wrathful right knee/foot chamber during leap, forward stomp on landing
        R_local = np.array([R_ft0[0] + sd * wide * k_h, R_ft0[1] + 0.34 * air_w * k_h, R_ft0[2] + (0.18 * air_w + 0.16 * land_w) * k_h])
        L_ft = R_yaw @ L_local
        R_ft = R_yaw @ R_local
        L_pole = R_yaw @ np.array([-sd * 0.42, 0.20, 1.0])
        R_pole = R_yaw @ np.array([ sd * 0.48, 0.45 * air_w + 0.20, 1.0])
        _solve_legs_to(p, loc, L_ft, R_ft, L_pole, R_pole, keep_foot_level=0.75 * (1.0 - air_w))

        lean = 0.18 * coil_w - 0.12 * air_w + 0.32 * strike_w
        p.turn(loc, 'Spine', mp._Rx(lean * 0.58) @ mp._Ry(-sd * 0.22 * coil_w + sd * 0.18 * strike_w))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.42))
        p.turn(loc, 'Head', mp._Rx(0.22 * strike_w - 0.10 * air_w) @ mp._Ry(-sd * 0.16 * strike_w))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        w_rest = max(0.0, 1.0 - air_w - strike_w)
        w_tot = w_rest + air_w + strike_w
        # Right hand: wide coiled -> raised high beside right temple during spin -> downward phurba stab!
        R_local_off = (
            w_rest * np.array([sd * 0.28 * k_arm, 0.04 * k_arm, 0.22 * k_arm])
            + air_w * np.array([sd * 0.28 * k_arm, 0.28 * k_arm, 0.14 * k_arm])
            + strike_w * np.array([sd * 0.06 * k_arm, -0.18 * k_arm, 0.32 * k_arm])
        ) / w_tot
        # Left hand: wide sleeve flare during spin -> high wrathful damaru/mudra counter-guard during strike!
        L_local_off = (
            w_rest * np.array([-sd * 0.28 * k_arm, 0.04 * k_arm, 0.22 * k_arm])
            + air_w * np.array([-sd * 0.34 * k_arm, 0.12 * k_arm, 0.18 * k_arm])
            + strike_w * np.array([-sd * 0.22 * k_arm, 0.22 * k_arm, 0.20 * k_arm])
        ) / w_tot
        R_pos = sp2 + R_yaw @ R_local_off
        L_pos = sp2 + R_yaw @ L_local_off
        # Reverse-dagger exorcism stab (`-Y` or `+Y` blade plunged vertically downward on strike_w)
        YR_loc, ZR_loc = _slerp_yz([sd * 0.20, 0.92, 0.32], [0.0, -0.32, 0.95], [0.0, -0.92, 0.38], [sd * 0.15, 0.38, 0.91], strike_w)
        YL_loc = np.array([-sd * 0.25, -0.92, 0.28])
        ZL_loc = np.array([sd * 0.30, 0.25, 0.92])
        p.grip_clamped(loc, 'Right', R_pos, R_yaw @ YR_loc, R_yaw @ ZR_loc, R_yaw @ p.poleR(0.95, -0.60, -0.35), max_frac=0.88)
        p.grip_clamped(loc, 'Left',  L_pos, R_yaw @ YL_loc, R_yaw @ ZL_loc, R_yaw @ p.poleL(0.95, -0.65, -0.35), max_frac=0.88)
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.88)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def cham_eruption_whirl(c, clip, cycle=6.4):
    """Act III: Continuous dramatic 360-deg cape-flaring spin step (two flowing 360-deg revolutions
    over 6.4 s) with counter-sweeping brocade arms & rapid damaru clapper-drum wrist shake."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # Two continuous 360-deg turns (4*pi total -> exact periodic wrap at u=1.0) with expressive speed modulation
        yaw = 4.0 * math.pi * u + 0.16 * math.sin(4.0 * math.pi * u)
        R_yaw = mp._Ry(sd * yaw)
        # 4 rhythmic pivot steps per 6.4 s cycle so feet step around the circle without skating
        step_ph = 4.0 * u
        step_i = int(math.floor(step_ph)) % 2
        step_f = step_ph - math.floor(step_ph)
        lift_L = 0.12 * math.sin(math.pi * step_f) if step_i == 0 else 0.0
        lift_R = 0.12 * math.sin(math.pi * step_f) if step_i == 1 else 0.0
        bob = 0.032 * math.sin(2.0 * math.pi * 4.0 * u)

        # Subtle orbital radius (6 cm) enhances centrifugal cape/skirt flare!
        orb = R_yaw @ np.array([0.0, 0.0, 0.055 * k_h])
        p.rig.hips = hips0 + np.array([orb[0], (-0.08 + bob) * k_h, orb[2]])
        _turn_hips_world(loc, J, R_yaw)

        L_ft = R_yaw @ np.array([L_ft0[0] - sd * 0.05 * k_h, L_ft0[1] + lift_L * k_h, L_ft0[2] + 0.06 * math.sin(2.0 * math.pi * 2.0 * u) * k_h])
        R_ft = R_yaw @ np.array([R_ft0[0] + sd * 0.05 * k_h, R_ft0[1] + lift_R * k_h, R_ft0[2] - 0.06 * math.sin(2.0 * math.pi * 2.0 * u) * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, R_yaw @ np.array([-sd * 0.38, 0.2, 1.0]), R_yaw @ np.array([sd * 0.38, 0.2, 1.0]), keep_foot_level=0.75)

        # Spiraling cham upper-body bank & counter-sweep
        wave = math.sin(2.0 * math.pi * 2.0 * u)
        p.turn(loc, 'Spine', R_yaw @ _Rz(sd * 0.11 * wave) @ mp._Rx(0.06) @ R_yaw.T)
        p.turn(loc, 'Spine1', R_yaw @ mp._Ry(-sd * 0.16) @ R_yaw.T)
        p.turn(loc, 'Head', R_yaw @ mp._Ry(sd * 0.24) @ mp._Rx(-0.06) @ R_yaw.T)

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Counter-sweeping wide cape-flaring arms + 6-cycle/rev damaru wrist rattle on LeftHand!
        rattle = 0.42 * math.sin(2.0 * math.pi * 16.0 * u)
        R_off = np.array([sd * 0.42 * k_arm, (0.14 + 0.10 * wave) * k_arm, (0.16 - 0.06 * wave) * k_arm])
        L_off = np.array([-sd * 0.38 * k_arm, (0.16 - 0.08 * wave) * k_arm, (0.22 + 0.06 * wave) * k_arm])
        YR = R_yaw @ np.array([sd * 0.35, 0.88, 0.30])
        ZR = R_yaw @ np.array([-sd * 0.25, -0.30, 0.92])
        YL = R_yaw @ np.array([-sd * 0.20 * math.cos(rattle), -0.94, 0.28 * math.sin(rattle)])
        ZL = R_yaw @ np.array([sd * 0.35 * math.cos(rattle), 0.24, 0.90])
        p.grip_clamped(loc, 'Right', sp2 + R_yaw @ R_off, YR, ZR, R_yaw @ p.poleR(0.95, -0.45, -0.35), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  sp2 + R_yaw @ L_off, YL, ZL, R_yaw @ p.poleL(0.95, -0.45, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.85)
        tc._apply_curl(c, loc, curlL, 0.88)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def cham_seal_binding(c, clip, cycle=7.2):
    """Act IV: Synchronized wide horse-stance, four-direction mudra/wheel-binding inward press
    (Front, Right, Left, Center) & culminating downward seal stamp."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    # Wide grounded horse-stance (`+-0.26 m`)
    L_base = np.array([-sd * 0.25 * k_h, p.P0[J['LeftFoot']][1], 0.02 * k_h], float)
    R_base = np.array([ sd * 0.25 * k_h, p.P0[J['RightFoot']][1], 0.02 * k_h], float)
    T = lambda f: f * cycle
    # [yaw_dir, press_in, stamp_dn, arm_y, r_foot_lift]
    keys = [
        (0.0,     [ 0.00, 0.0, 0.0,  0.04, 0.00], ''),
        (T(0.14), [ 0.00, 1.0, 0.0,  0.02, 0.00], 'io'),   # Dir 1 (East/Front): inward wheel-binding press
        (T(0.24), [ 0.48, 0.2, 0.0,  0.08, 0.00], 'io'),
        (T(0.36), [ 0.48, 1.0, 0.0,  0.02, 0.00], 'io'),   # Dir 2 (South/Right): inward press
        (T(0.46), [-0.48, 0.2, 0.0,  0.08, 0.00], 'io'),
        (T(0.58), [-0.48, 1.0, 0.0,  0.02, 0.00], 'io'),   # Dir 3 (West/Left): inward press
        (T(0.70), [ 0.00, 0.4, 0.0,  0.26, 0.14], 'io'),   # Dir 4 (Gather overhead + raise right heel to stamp!)
        (T(0.80), [ 0.00, 1.0, 1.0, -0.26, 0.00], 'in'),   # Downward mandala seal stamp + horse-stance lock!
        (T(0.90), [ 0.00, 0.9, 0.9, -0.24, 0.00], 'out'),
        (cycle,   [ 0.00, 0.0, 0.0,  0.04, 0.00], 'io'),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        yaw, press, stamp, ay, r_lift = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([sd * 0.03 * yaw * k_h, (-0.15 - 0.09 * stamp + 0.03 * r_lift / 0.14) * k_h, -0.03 * k_h])
        R_ft = R_base + np.array([0.0, r_lift * k_h, 0.03 * stamp * k_h])
        _solve_legs_to(p, loc, L_base, R_ft, [-sd * 0.65, 0.2, 1.0], [sd * 0.65, 0.2, 1.0], keep_foot_level=0.85)

        lean = 0.08 + 0.22 * stamp
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.58) @ mp._Rx(lean * 0.60))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.42) @ mp._Rx(lean * 0.40))
        p.turn(loc, 'Head', mp._Ry(sd * yaw * 0.35) @ mp._Rx(0.20 * stamp))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        R_dir = mp._Ry(sd * yaw * 0.85)
        # Wide wheel gather (`x = +-0.34`) pressing inward (`x = +-0.09`) & stamping downward on `stamp`
        x_span = (0.34 - 0.24 * press) * k_arm
        z_span = (0.26 + 0.14 * press - 0.04 * stamp) * k_arm
        R_pos = sp2 + R_dir @ np.array([ sd * x_span, ay * k_arm, z_span])
        L_pos = sp2 + R_dir @ np.array([-sd * x_span, ay * k_arm, z_span])
        # Palms face inward during 4-direction binding, then turn flat palms-down (`X = [0,-1,0]`) on downward seal stamp!
        XR = R_dir @ ((1.0 - stamp) * np.array([-sd * 0.85, -0.15, 0.50]) + stamp * np.array([0.0, -1.0, 0.0]))
        ZR = R_dir @ ((1.0 - stamp) * np.array([-sd * 0.35, 0.20, 0.91]) + stamp * np.array([-sd * 0.25, 0.0, 0.97]))
        XL = R_dir @ ((1.0 - stamp) * np.array([ sd * 0.85, -0.15, 0.50]) + stamp * np.array([0.0, -1.0, 0.0]))
        ZL = R_dir @ ((1.0 - stamp) * np.array([ sd * 0.35, 0.20, 0.91]) + stamp * np.array([ sd * 0.25, 0.0, 0.97]))
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, R_dir @ p.poleR(0.90, -0.7, -0.25), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, np.cross(ZL, XL), ZL, R_dir @ p.poleL(0.90, -0.7, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.35 + 0.25 * press)
        tc._apply_curl(c, loc, curlL, 0.35 + 0.25 * press)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def cham_vow_bow(c, clip, cycle=7.0):
    """Act V: Solemn slow step, raised overhead anjali mudra descending past brow to heart,
    deep ceremonial waist-bow & serene rise."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    T = lambda f: f * cycle
    # [step_w, mudra_h, mudra_open, bow_rad]
    keys = [
        (0.0,     [0.0, -0.06, 1.0,  0.00], ''),
        (T(0.18), [1.0,  0.04, 0.6,  0.00], 'io'),   # solemn slow forward gather step
        (T(0.36), [1.0,  0.42, 0.0, -0.06], 'io'),   # raised overhead lotus anjali mudra
        (T(0.54), [1.0, -0.02, 0.0,  0.04], 'io'),   # descend past brow & throat to heart center
        (T(0.72), [1.0, -0.04, 0.0,  0.68], 'io'),   # deep ceremonial waist-bow (~39 deg)
        (T(0.82), [1.0, -0.04, 0.0,  0.70], 'io'),
        (cycle,   [0.0, -0.06, 1.0,  0.00], 'io'),   # serene rise & step reset
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        step_w, mh, m_open, bow = tc._k(keys, t)
        u = (t / cycle) % 1.0
        l_lift = 0.065 * math.sin(math.pi * float(np.clip(u / 0.18, 0.0, 1.0))) if u < 0.18 else (
                 0.065 * math.sin(math.pi * float(np.clip((u - 0.82) / 0.18, 0.0, 1.0))) if u > 0.82 else 0.0)
        p.rig.hips = hips0 + np.array([0.0, -0.03 * max(0.0, bow) * k_h, (0.06 * step_w - 0.09 * max(0.0, bow)) * k_h])
        L_ft = L_ft0 + np.array([0.0, l_lift * k_h, 0.12 * step_w * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft0, [-sd * 0.26, 0.15, 1.0], [sd * 0.26, 0.12, 1.0], keep_foot_level=0.90)

        p.turn(loc, 'Spine', mp._Rx(bow * 0.48))
        p.turn(loc, 'Spine1', mp._Rx(bow * 0.32))
        p.turn(loc, 'Spine2', mp._Rx(bow * 0.20))
        p.turn(loc, 'Head', mp._Rx(0.22 * max(0.0, bow) - 0.16 * max(0.0, mh)))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Trunk forward direction so heart mudra moves cleanly with the bowed chest without piercing face/sternum!
        R_bow = mp._Rx(max(0.0, bow) * 0.85)
        x_sep = (0.032 + 0.20 * m_open) * k_arm
        z_fwd = (0.24 + 0.06 * max(0.0, mh / 0.42)) * k_arm
        R_pos = sp2 + R_bow @ np.array([ sd * x_sep, mh * k_arm, z_fwd])
        L_pos = sp2 + R_bow @ np.array([-sd * x_sep, mh * k_arm, z_fwd])
        # Anjali palms pressed inward toward each other (`X_R = [-sd, 0, 0]`, `X_L = [+sd, 0, 0]`), fingertips pointing up!
        XR = R_bow @ np.array([-sd * 0.96, -0.15 * m_open, 0.20])
        ZR = R_bow @ np.array([0.0, 0.92, 0.38])
        XL = R_bow @ np.array([ sd * 0.96, -0.15 * m_open, 0.20])
        ZL = R_bow @ np.array([0.0, 0.92, 0.38])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.85, -0.65 + 0.35 * max(0.0, mh), -0.2), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, np.cross(ZL, XL), ZL, p.poleL(0.85, -0.65 + 0.35 * max(0.0, mh), -0.2), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.18 + 0.25 * m_open)
        tc._apply_curl(c, loc, curlL, 0.18 + 0.25 * m_open)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


# ====================================================================================================
# 2. P0 EXTRAPLANAR COMBAT & UNFREEZE SUITE (5 clips for ov_monastery_vault.gd)
# ====================================================================================================

def xp_frozen_strain(c, clip, cycle=4.0):
    """Looping unnatural temporal-stasis tremor: blends CC0 `UAL2_Standard.glb:Zombie_Idle_Loop`
    clavicle/ribcage contortion with asymmetric levitating posture (`hips.y +0.14 m`, feet suspended
    cleanly above `y >= 0.16 m`) & micro-twitching head/fingers straining against time-freeze."""
    donor = _load_donor_clip(c, 'UAL2_Standard.glb', 'Zombie_Idle_Loop', target_dur=cycle, tile=3)
    base = donor if donor is not None else _resample_clip(clip, cycle)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        # Sharp deterministic multi-harmonic temporal-stasis tremor (periodic at `cycle`)
        trem1 = math.sin(7.0 * a) * (0.5 + 0.5 * math.cos(2.0 * a))
        trem2 = math.sin(11.0 * a + 0.9) * (max(0.0, math.sin(3.0 * a)) ** 2)
        drift = math.sin(a)

        p.rig.hips = hips0 + np.array([
            sd * (0.03 + 0.005 * trem1) * k_h,
            (0.14 + 0.012 * drift + 0.003 * trem2) * k_h,
            (-0.04 + 0.004 * trem1) * k_h,
        ])
        _turn_hips_world(loc, J, mp._Ry(sd * 0.24) @ _Rz(-sd * 0.10))

        # Asymmetric suspended limbs straining in temporal amber (`y >= 0.18 m` well clear of floor)
        L_ft = np.array([-sd * 0.19 * k_h, 0.20 * k_h, -0.10 * k_h])
        R_ft = np.array([ sd * 0.16 * k_h, (0.34 + 0.008 * trem1) * k_h, 0.16 * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.2, 1.0], [sd * 0.55, 0.45, 1.0], keep_foot_level=0.35)

        p.turn(loc, 'Spine', mp._Ry(-sd * 0.28) @ mp._Rx(-0.16 + 0.012 * trem1) @ _Rz(sd * 0.14))
        p.turn(loc, 'Spine1', mp._Rx(-0.12 + 0.010 * trem2) @ mp._Ry(-sd * 0.14))
        # Unnatural micro-twitching head straining against the Procrastinator's stasis field
        p.turn(loc, 'Head', mp._Ry(sd * (0.32 + 0.055 * trem1)) @ mp._Rx(-0.22 + 0.045 * trem2) @ _Rz(-sd * 0.18 + 0.04 * trem1))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Asymmetric contorted claw-hands reaching out against frozen time
        R_pos = sp2 + np.array([ sd * (0.28 + 0.008 * trem2) * k_arm, (0.24 + 0.006 * trem1) * k_arm, (0.30 + 0.008 * drift) * k_arm])
        L_pos = sp2 + np.array([-sd * (0.34 + 0.006 * trem1) * k_arm, (-0.06 + 0.008 * trem2) * k_arm, (0.26 - 0.006 * drift) * k_arm])
        p.grip_clamped(loc, 'Right', R_pos, [sd * 0.35, 0.82, -0.45], [-sd * 0.25, 0.42 + 0.06 * trem1, 0.87], p.poleR(0.95, -0.4, -0.35), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, [-sd * 0.45, -0.82, 0.35], [sd * 0.30, -0.20 + 0.06 * trem2, 0.93], p.poleL(0.95, -0.6, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.55 + 0.22 * abs(trem1))
        tc._apply_curl(c, loc, curlL, 0.62 + 0.20 * abs(trem2))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def xp_unfreeze_shatter(c, clip, dur=2.4):
    """One-shot 2.4 s: blends CC0 `UAL2_Standard.glb:Idle_Shield_Break` violent chest-arch & wide
    claw/arm snap throwing off temporal stasis into a low grounded predatory crouch."""
    donor = _load_donor_clip(c, 'UAL2_Standard.glb', 'Idle_Shield_Break', target_dur=dur)
    base = donor if donor is not None else _resample_clip(clip, dur)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    L_ft0, R_ft0 = p0.P0[J['LeftFoot']].copy(), p0.P0[J['RightFoot']].copy()
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        u = float(np.clip(t / dur, 0.0, 1.0))
        # 0.00..0.18: straining tremor in frozen levitation
        # 0.18..0.44: VIOLENT chest-arch & wide arm/claw snap shattering temporal stasis!
        # 0.44..0.76: drop & coil into wide low predatory crouch
        # 0.76..1.00: predatory breathing hold
        w_froz = 1.0 - _sm((u - 0.14) / 0.14)
        w_shat = _sm((u - 0.15) / 0.12) * (1.0 - _sm((u - 0.42) / 0.16))
        w_pred = _sm((u - 0.40) / 0.24)
        trem = math.sin(52.0 * u) * w_froz
        shudder = math.sin(38.0 * u) * math.exp(-5.0 * max(0.0, u - 0.22)) * w_shat

        hy_off = 0.14 * w_froz + 0.08 * w_shat - 0.24 * w_pred + 0.012 * math.sin(4.0 * math.pi * u) * w_pred
        hz_off = -0.04 * w_froz - 0.06 * w_shat + 0.08 * w_pred
        p.rig.hips = hips0 + np.array([sd * 0.03 * w_froz * k_h, hy_off * k_h, hz_off * k_h])
        _turn_hips_world(loc, J, mp._Ry(sd * (0.24 * w_froz - 0.18 * w_pred)))

        L_froz = np.array([-sd * 0.19 * k_h, 0.20 * k_h, -0.10 * k_h])
        R_froz = np.array([ sd * 0.16 * k_h, 0.34 * k_h,  0.16 * k_h])
        L_pred = np.array([L_ft0[0] - sd * 0.10 * k_h, L_ft0[1], L_ft0[2] + 0.18 * k_h])
        R_pred = np.array([R_ft0[0] + sd * 0.12 * k_h, R_ft0[1], R_ft0[2] - 0.18 * k_h])
        air = max(0.0, 1.0 - _sm((u - 0.34) / 0.16))
        L_ft = air * L_froz + (1.0 - air) * L_pred
        R_ft = air * R_froz + (1.0 - air) * R_pred
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.45, 0.25, 1.0], [sd * 0.50, 0.25, 1.0], keep_foot_level=0.85 * (1.0 - air))

        # Spine snaps from twisted stasis -> violent -34 deg chest-arch -> +30 deg low predatory crouch
        sp_rx = -0.16 * w_froz - 0.56 * w_shat + 0.52 * w_pred
        p.turn(loc, 'Spine', mp._Ry(-sd * 0.28 * w_froz + sd * 0.16 * w_pred) @ mp._Rx(sp_rx * 0.55))
        p.turn(loc, 'Spine1', mp._Rx(sp_rx * 0.45 + 0.04 * shudder))
        p.turn(loc, 'Head', mp._Ry(sd * (0.30 * w_froz + 0.06 * trem - 0.14 * w_pred)) @ mp._Rx(-0.22 * w_froz - 0.52 * w_shat - 0.32 * w_pred))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Arms snap wide & back on `w_shat`, then coil forward-low on `w_pred`
        R_pos = sp2 + (
            w_froz * np.array([ sd * 0.28, 0.24,  0.30])
            + w_shat * np.array([ sd * 0.48, 0.22, -0.14])
            + w_pred * np.array([ sd * 0.32, -0.14, 0.32])
        ) * k_arm
        L_pos = sp2 + (
            w_froz * np.array([-sd * 0.34, -0.06,  0.26])
            + w_shat * np.array([-sd * 0.48,  0.22, -0.14])
            + w_pred * np.array([-sd * 0.28, -0.08,  0.38])
        ) * k_arm
        p.grip_clamped(loc, 'Right', R_pos, [sd * 0.35, 0.80 * (1.0 - w_pred) - 0.25 * w_pred, 0.45],
                       [-sd * 0.20, -0.35 * w_pred + 0.35 * w_shat, 0.90], p.poleR(0.95, -0.45, -0.40), max_frac=0.96)
        p.grip_clamped(loc, 'Left',  L_pos, [-sd * 0.35, -0.80 * (1.0 - w_pred) + 0.25 * w_pred, -0.45],
                       [sd * 0.20, -0.35 * w_pred + 0.35 * w_shat, 0.90], p.poleL(0.95, -0.45, -0.40), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.20 * w_shat + 0.72 * (w_froz + w_pred))
        tc._apply_curl(c, loc, curlL, 0.20 * w_shat + 0.72 * (w_froz + w_pred))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def xp_rift_cast(c, clip, dur=2.6):
    """One-shot 2.6 s: blends CC0 `UAL1_Standard.glb:Spell_Simple_Shoot` with unnatural joint-snapping
    levitation/back-arch telegraph raising both palms to tear open a spatial rift."""
    donor = _load_donor_clip(c, 'UAL1_Standard.glb', 'Spell_Simple_Shoot', target_dur=dur)
    base = donor if donor is not None else _resample_clip(clip, dur)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    L_ft0, R_ft0 = p0.P0[J['LeftFoot']].copy(), p0.P0[J['RightFoot']].copy()
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        # Temper raw CC0 Hit_Knockback pelvis snap slightly so leg IK stays silky-smooth (`< 0.45 rad/frame`)
        q_hip_don = np.array(mp.glbio.mat_quat(loc[J['Hips']]))
        q_hip_rst = np.array(mp.glbio.mat_quat(p0.rig.loc0[J['Hips']]))
        loc[J['Hips']] = mp._qm(mp._slerp(q_hip_don, q_hip_rst, 0.45))
        u = float(np.clip(t / dur, 0.0, 1.0))
        # Quantized-smooth joint-snapping levitation telegraph (0.08..0.46), rift-seam grab (0.46..0.60),
        # violent horizontal tear (0.60..0.82), settle (0.82..1.00)
        lev = _sm((u - 0.06) / 0.34) * (1.0 - _sm((u - 0.78) / 0.20))
        # Add subtle staccato step-harmonics so the ascent feels uncannily non-human without frame-jump spikes
        lev_snap = lev + 0.025 * math.sin(6.0 * math.pi * u) * lev
        arch = _sm((u - 0.10) / 0.30) * (1.0 - _sm((u - 0.56) / 0.14))
        gather = _sm((u - 0.32) / 0.20) * (1.0 - _sm((u - 0.60) / 0.12))
        tear = _sm((u - 0.58) / 0.12) * (1.0 - _sm((u - 0.84) / 0.16))

        p.rig.hips = hips0 + np.array([0.0, 0.24 * lev_snap * k_h, (-0.06 * arch + 0.08 * tear) * k_h])
        L_ft = L_ft0 + np.array([-sd * 0.04 * lev * k_h, 0.18 * lev_snap * k_h, -0.08 * lev * k_h])
        R_ft = R_ft0 + np.array([ sd * 0.05 * lev * k_h, 0.26 * lev_snap * k_h,  0.06 * lev * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.25, 1.0], [sd * 0.35, 0.35, 1.0], keep_foot_level=0.80 * (1.0 - lev))

        sp_rx = -0.44 * arch + 0.26 * tear
        p.turn(loc, 'Spine', mp._Rx(sp_rx * 0.55))
        p.turn(loc, 'Spine1', mp._Rx(sp_rx * 0.45))
        p.turn(loc, 'Head', mp._Rx(-0.38 * arch + 0.14 * tear) @ _Rz(sd * 0.16 * arch))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        # Both palms rise to grip a vertical seam in spacetime (`x = +-0.04`), then wrench it wide (`x = +-0.46`)!
        w_act = min(1.0, gather + tear)
        x_hand = (0.22 * (1.0 - w_act) + 0.045 * gather + 0.46 * tear) * k_arm
        y_hand = sp2[1] * (1.0 - w_act) + (hd[1] + 0.06 * k_arm) * gather + (sp2[1] + 0.14 * k_arm) * tear
        z_hand = sp2[2] + (0.24 + 0.20 * gather + 0.16 * tear) * k_arm
        R_pos = [ sd * x_hand, y_hand, z_hand]
        L_pos = [-sd * x_hand, y_hand, z_hand]
        # Palms face outward as claws hook & rip the spatial rift apart!
        XR = np.array([ sd * (0.40 + 0.55 * tear), 0.10, 0.85 - 0.55 * tear])
        ZR = np.array([0.0, 0.94, -0.34 * arch])
        XL = np.array([-sd * (0.40 + 0.55 * tear), 0.10, 0.85 - 0.55 * tear])
        ZL = np.array([0.0, 0.94, -0.34 * arch])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.95, -0.45, -0.35), max_frac=0.96)
        p.grip_clamped(loc, 'Left',  L_pos, np.cross(ZL, XL), ZL, p.poleL(0.95, -0.45, -0.35), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.30 + 0.55 * tear)
        tc._apply_curl(c, loc, curlL, 0.30 + 0.55 * tear)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def xp_melee_rend(c, clip, dur=1.8):
    """One-shot 1.8 s: lunging cross-body double-claw / appendage rending cleave layered over CC0 `UAL2_Standard.glb:Zombie_Scratch`."""
    donor = _load_donor_clip(c, 'UAL2_Standard.glb', 'Zombie_Scratch', target_dur=dur)
    base = donor if donor is not None else _resample_clip(clip, dur)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    L_ft0, R_ft0 = p0.P0[J['LeftFoot']].copy(), p0.P0[J['RightFoot']].copy()
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        # Blend donor torso 40% with canonical rest & seed arm twist from frame-0 rest so our explicit
        # lunge/cleave yaw doesn't double-rotate on top of Zombie_Scratch's 80-deg twist!
        for _jn in ('Hips', 'Spine', 'Spine1', 'Spine2'):
            if _jn in J:
                qd = np.array(mp.glbio.mat_quat(loc[J[_jn]]))
                qr = np.array(mp.glbio.mat_quat(p0.rig.loc0[J[_jn]]))
                m_bl = mp._qm(mp._slerp(qd, qr, 0.72))
                loc[J[_jn]] = m_bl
                p.rig.loc0[J[_jn]] = m_bl
        for _jn in ('RightShoulder', 'RightArm', 'RightForeArm', 'RightHand', 'LeftShoulder', 'LeftArm', 'LeftForeArm', 'LeftHand'):
            if _jn in J:
                loc[J[_jn]] = p0.rig.loc0[J[_jn]]
                p.rig.loc0[J[_jn]] = p0.rig.loc0[J[_jn]]
        u = float(np.clip(t / dur, 0.0, 1.0))
        wind = _sm(u / 0.28) * (1.0 - _sm((u - 0.34) / 0.16))
        lunge = _sm((u - 0.26) / 0.22) * (1.0 - _sm((u - 0.72) / 0.24))
        cleave = _sm((u - 0.32) / 0.22) * (1.0 - _sm((u - 0.68) / 0.24))

        r_step_lift = 0.09 * math.sin(math.pi * float(np.clip((u - 0.16) / 0.24, 0.0, 1.0))) if 0.16 < u < 0.40 else (
                      0.07 * math.sin(math.pi * float(np.clip((u - 0.72) / 0.24, 0.0, 1.0))) if u > 0.72 else 0.0)
        p.rig.hips = hips0 + np.array([0.0, (-0.10 * wind - 0.18 * lunge) * k_h, (-0.06 * wind + 0.24 * lunge) * k_h])
        R_ft = R_ft0 + np.array([sd * 0.06 * lunge * k_h, r_step_lift * k_h, 0.34 * lunge * k_h])
        L_ft = L_ft0 + np.array([-sd * 0.04 * k_h, 0.0, -0.08 * lunge * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.15, 1.0], [sd * 0.40, 0.25, 1.0], keep_foot_level=0.85)

        yaw = 0.42 * wind - 0.56 * cleave
        lean = -0.10 * wind + 0.36 * lunge
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.58) @ mp._Rx(lean * 0.60))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.42) @ mp._Rx(lean * 0.40))
        p.turn(loc, 'Head', mp._Ry(-sd * yaw * 0.45) @ mp._Rx(-0.18 * lunge))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        R_ch = mp._Ry(sd * yaw * 0.85)
        # Cross-body double-claw rending cleave in chest yaw frame (`z >= 0.28` so arms never fold across shoulder socket!)
        R_guard = np.array([ sd * 0.24, -0.06, 0.28])
        R_wind  = np.array([ sd * 0.32,  0.18, 0.28])
        R_slash = np.array([-sd * 0.04, -0.16, 0.38])
        L_guard = np.array([-sd * 0.24, -0.06, 0.28])
        L_wind  = np.array([-sd * 0.10,  0.14, 0.30])
        L_slash = np.array([-sd * 0.28, -0.14, 0.34])
        w0 = max(0.0, 1.0 - wind - cleave)
        wt = w0 + wind + cleave
        R_pos = sp2 + R_ch @ (((w0 * R_guard + wind * R_wind + cleave * R_slash) / wt) * k_arm)
        L_pos = sp2 + R_ch @ (((w0 * L_guard + wind * L_wind + cleave * L_slash) / wt) * k_arm)
        YR0, ZR0 = _slerp_yz([-sd * 0.35, 0.72, 0.55], [0.0, -0.25, 0.96], [-sd * 0.55, -0.35, 0.65], [-sd * 0.25, -0.30, 0.91], cleave)
        YL0, ZL0 = _slerp_yz([-sd * 0.35, -0.72, -0.55], [0.0, -0.25, 0.96], [-sd * 0.55, -0.25, -0.75], [sd * 0.20, -0.30, 0.92], cleave)
        p.grip_clamped(loc, 'Right', R_pos, R_ch @ YR0, R_ch @ ZR0, R_ch @ p.poleR(0.95, -0.65, -0.35), max_frac=0.88)
        p.grip_clamped(loc, 'Left',  L_pos, R_ch @ YL0, R_ch @ ZL0, R_ch @ p.poleL(0.95, -0.65, -0.35), max_frac=0.88)
        tc._apply_curl(c, loc, curlR, 0.55 + 0.32 * cleave)
        tc._apply_curl(c, loc, curlL, 0.55 + 0.32 * cleave)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def xp_stagger(c, clip, dur=1.6):
    """One-shot 1.6 s: violent phase-recoil stagger with head whip, secondary phase shudder & recovery (CC0 `UAL2_Standard.glb:Hit_Knockback`)."""
    donor = _load_donor_clip(c, 'UAL2_Standard.glb', 'Hit_Knockback', target_dur=dur)
    base = donor if donor is not None else _resample_clip(clip, dur)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    L_ft0, R_ft0 = p0.P0[J['LeftFoot']].copy(), p0.P0[J['RightFoot']].copy()
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        # Temper raw CC0 Hit_Knockback pelvis snap slightly so leg IK stays silky-smooth (`< 0.45 rad/frame`)
        q_hip_don = np.array(mp.glbio.mat_quat(loc[J['Hips']]))
        q_hip_rst = np.array(mp.glbio.mat_quat(p0.rig.loc0[J['Hips']]))
        loc[J['Hips']] = mp._qm(mp._slerp(q_hip_don, q_hip_rst, 0.45))
        u = float(np.clip(t / dur, 0.0, 1.0))
        hit = _sm(u / 0.16) * (1.0 - _sm((u - 0.62) / 0.34))
        whip = _sm(u / 0.12) * math.exp(-3.4 * max(0.0, u - 0.12))
        glitch = math.sin(44.0 * u) * math.exp(-4.5 * max(0.0, u - 0.18)) * hit

        r_back_lift = 0.08 * math.sin(math.pi * float(np.clip(u / 0.28, 0.0, 1.0))) if u < 0.28 else (
                      0.06 * math.sin(math.pi * float(np.clip((u - 0.66) / 0.28, 0.0, 1.0))) if u > 0.66 else 0.0)
        p.rig.hips = hips0 + np.array([sd * (0.05 * hit + 0.015 * glitch) * k_h, -0.10 * hit * k_h, -0.20 * hit * k_h])
        R_ft = R_ft0 + np.array([sd * 0.06 * hit * k_h, r_back_lift * k_h, -0.26 * hit * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft, [-sd * 0.30, 0.15, 1.0], [sd * 0.35, 0.20, 1.0], keep_foot_level=0.85)

        p.turn(loc, 'Spine', mp._Rx(-0.34 * whip + 0.14 * hit) @ mp._Ry(sd * (0.32 * whip + 0.05 * glitch)))
        p.turn(loc, 'Spine1', mp._Rx(-0.24 * whip) @ _Rz(-sd * 0.16 * whip))
        # Violent phase-recoil head whip!
        p.turn(loc, 'Head', mp._Ry(sd * (0.62 * whip + 0.10 * glitch)) @ mp._Rx(-0.48 * whip + 0.18 * hit) @ _Rz(sd * 0.28 * whip))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        R_pos = sp2 + np.array([ sd * (0.24 + 0.20 * whip) * k_arm, (-0.06 + 0.24 * whip) * k_arm, (0.24 - 0.14 * whip) * k_arm])
        L_pos = sp2 + np.array([-sd * (0.24 + 0.18 * whip) * k_arm, (-0.04 + 0.28 * whip) * k_arm, (0.26 + 0.06 * whip) * k_arm])
        p.reach_clamped(loc, 'Right', R_pos, p.poleR(0.95, -0.5, -0.35), max_frac=0.95)
        p.reach_clamped(loc, 'Left',  L_pos, p.poleL(0.95, -0.5, -0.35), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.35 + 0.30 * hit)
        tc._apply_curl(c, loc, curlL, 0.35 + 0.30 * hit)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


# ====================================================================================================
# 3. P1 ORDER DEBATE, CHANTING & KORA LOOPS (4 clips for ov_monastery_affairs.gd)
# ====================================================================================================

def monk_debate_clap(c, clip, cycle=3.4):
    """Iconic Tibetan tsennyi monastic debate: left foot stomp-step forward while right hand swings
    high overhead and claps sharply onto extended left palm (`Dih!`), followed by pointed rebuttal gesture."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR_open = mp._curl(c, 'Right', 'wide')
    curlR_pt = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR_open, curlR_pt, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 0.00..0.24: coil back, lift Left knee & raise Right arm high overhead while extending Left palm
        # 0.24..0.32: SHARP left-foot stomp forward + overhead Right palm claps onto Left palm!
        # 0.32..0.46: Tibetan back-draw slide off left palm
        # 0.46..0.76: emphatic pointed index-finger rebuttal gesture downward toward seated defender
        # 0.76..1.00: step Left foot cleanly back to stance
        w_wind = _sm(u / 0.19) * (1.0 - _sm((u - 0.21) / 0.10))
        w_stomp = _sm((u - 0.20) / 0.11) * (1.0 - _sm((u - 0.78) / 0.18))
        w_clap = _sm((u - 0.22) / 0.11) * (1.0 - _sm((u - 0.36) / 0.10))
        w_draw = _sm((u - 0.35) / 0.10) * (1.0 - _sm((u - 0.48) / 0.10))
        w_point = _sm((u - 0.47) / 0.11) * (1.0 - _sm((u - 0.76) / 0.14))
        emph = math.sin(2.0 * math.pi * 2.0 * max(0.0, (u - 0.48) / 0.28)) * w_point

        # Left knee lifts high before stomp (`0.06..0.29`), plants crisp at `0.29..0.78`, steps back `0.78..0.96`
        l_lift = 0.22 * math.sin(math.pi * float(np.clip((u - 0.04) / 0.25, 0.0, 1.0))) ** 1.3 if u < 0.29 else (
                 0.08 * math.sin(math.pi * float(np.clip((u - 0.78) / 0.18, 0.0, 1.0))) if u > 0.78 else 0.0)
        p.rig.hips = hips0 + np.array([
            0.0,
            (0.02 * w_wind - 0.14 * w_stomp) * k_h,
            (-0.06 * w_wind + 0.18 * w_stomp) * k_h,
        ])
        L_ft = L_ft0 + np.array([-sd * 0.02 * k_h, l_lift * k_h, (-0.04 * w_wind + 0.30 * w_stomp) * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft0, [-sd * 0.30, 0.35, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.85)

        lean = -0.10 * w_wind + 0.34 * w_stomp + 0.05 * emph
        yaw = 0.22 * w_wind - 0.16 * w_clap - 0.12 * w_point
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.60) @ mp._Rx(lean * 0.60))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.40) @ mp._Rx(lean * 0.40))
        p.turn(loc, 'Head', mp._Rx(0.26 * w_stomp + 0.06 * emph - 0.14 * w_wind) @ mp._Ry(-sd * 0.08 * w_point))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        # Left palm extends out upturned (`X_L = [0, 1, 0]`) for the clap, then draws back to hip on rebuttal
        L_clap_pt = np.array([-sd * 0.02 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.40 * k_arm])
        L_rest_pt = np.array([-sd * 0.18 * k_arm, sp2[1] - 0.22 * k_arm, sp2[2] + 0.18 * k_arm])
        w_L_ext = max(w_wind * 0.85, w_clap)
        L_pos = (1.0 - w_L_ext) * L_rest_pt + w_L_ext * L_clap_pt
        XL = np.array([0.0, 1.0, 0.10])
        ZL = np.array([sd * 0.25, -0.10, 0.96])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL, XL), ZL, p.poleL(0.85, -0.85, -0.25), max_frac=0.95)

        # Right hand: rest -> high overhead windup -> sharp slap onto L_clap_pt -> back-draw -> pointed rebuttal!
        R_rest  = np.array([ sd * 0.18 * k_arm, sp2[1] - 0.18 * k_arm, sp2[2] + 0.20 * k_arm])
        R_high  = np.array([ sd * 0.22 * k_arm, hd[1]  + 0.30 * k_arm, hd[2]  + 0.08 * k_arm])
        R_slap  = L_clap_pt + np.array([sd * 0.015 * k_arm, 0.032 * k_arm, 0.0])
        R_pull  = L_clap_pt + np.array([sd * 0.24 * k_arm,  0.08 * k_arm, -0.10 * k_arm])
        R_point = np.array([ sd * 0.06 * k_arm, sp2[1] + (-0.06 - 0.04 * emph) * k_arm, sp2[2] + (0.44 + 0.04 * emph) * k_arm])
        w_r0 = max(0.0, 1.0 - w_wind - w_clap - w_draw - w_point)
        R_pos = w_r0 * R_rest + w_wind * R_high + w_clap * R_slap + w_draw * R_pull + w_point * R_point

        # Smooth quaternion-slerped RightHand frame + smooth finger curl blend (no step discontinuity!)
        YR0, ZR0 = _slerp_xz([0.0, -1.0, 0.0], [-sd * 0.25, 0.0, 0.97], [-sd * 0.55, -0.25, 0.80], [0.0, 0.85, 0.52], w_wind)
        YR, ZR = _slerp_yz(YR0, ZR0, *(_ortho_basis_xz([0.0, -0.94, -0.34], [0.0, -0.34, 0.94])[:, 1:].T), w_point)
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.92, -0.65, -0.30), max_frac=0.95)
        tc._apply_curl(c, loc, curlL, 0.20)
        tc._apply_curl(c, loc, curlR_open, 0.18 * (1.0 - w_point))
        tc._apply_curl(c, loc, curlR_pt, 0.85 * w_point)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def monk_debate_listen_seated(c, clip, cycle=4.6):
    """Cross-legged seated defender posture on debate carpet: attentive lean looking slightly up at
    the standing challenger, rhythmic hand-counted logic gesture & analytical nod."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        a = 2.0 * math.pi * u
        # Attentive forward lean; rhythmic 3-beat logic finger-counting in second half of cycle
        count_w = _sm((u - 0.28) / 0.14) * (1.0 - _sm((u - 0.82) / 0.14))
        beat = math.sin(2.0 * math.pi * 3.0 * u) * count_w
        nod = math.sin(2.0 * math.pi * 2.0 * u)

        _seated_crosslegged_base(p, loc, k_h, breath_rad=a, sway_x=sd * 0.008 * math.sin(a), lean_rx=0.14 + 0.03 * count_w)
        # Gaze tilted gently upward (-0.22 rad) toward the standing challenger, with thoughtful nods
        p.turn(loc, 'Head', mp._Ry(sd * 0.08 * math.sin(a)) @ mp._Rx(-0.22 + 0.07 * nod) @ _Rz(-sd * 0.06 * (1.0 - count_w)))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        kL, kR = P[J['LeftLeg']], P[J['RightLeg']]
        # Left hand rests on left knee or rises palm-up at chest so Right fingers count logic points across it!
        L_knee = np.array([kL[0] * 0.86, kL[1] + 0.05 * k_arm, kL[2] * 0.92])
        L_logic = np.array([-sd * 0.06 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.28 * k_arm])
        L_pos = (1.0 - count_w) * L_knee + count_w * L_logic
        YL, ZL = _slerp_xz([0.0, -1.0, 0.0], [sd * 0.35, 0.0, 0.94], [sd * 0.45, 0.88, 0.15], [sd * 0.25, -0.15, 0.96], count_w)
        p.grip_clamped(loc, 'Left', L_pos, YL, ZL, p.poleL(0.95, -0.85, -0.25))

        R_knee = np.array([kR[0] * 0.86, kR[1] + 0.05 * k_arm, kR[2] * 0.92])
        R_logic = L_logic + np.array([sd * (0.08 + 0.03 * beat) * k_arm, (0.06 + 0.035 * abs(beat)) * k_arm, 0.02 * k_arm])
        R_pos = (1.0 - count_w) * R_knee + count_w * R_logic
        XR = np.array([-sd * 0.55, -0.80, 0.20])
        ZR = np.array([-sd * 0.35, 0.15 * beat, 0.92])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.95, -0.85, -0.25))
        tc._apply_curl(c, loc, curlL, 0.32)
        tc._apply_curl(c, loc, curlR, 0.45 + 0.30 * count_w)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs, min_foot_frac=0.65, min_toe_frac=0.45)


def monk_chant_seated(c, clip, cycle=5.6):
    """Cross-legged Assembly Hall chanting: deep rhythmic overtone-chanting torso sway,
    palms moving serenely between lap dhyana mudra and heart anjali mudra."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        a = 2.0 * math.pi * u
        sway_lat = math.sin(a)
        sway_fwd = math.sin(2.0 * a - 0.5)
        # Transition smoothly from lap dhyana mudra -> heart anjali mudra (0.34..0.78) -> lap dhyana
        anjali_w = _sm((u - 0.28) / 0.16) * (1.0 - _sm((u - 0.76) / 0.16))

        _seated_crosslegged_base(p, loc, k_h, breath_rad=2.0 * a, sway_x=0.014 * sway_lat, lean_rx=0.08 + 0.045 * sway_fwd)
        p.turn(loc, 'Spine', _Rz(0.065 * sway_lat) @ mp._Ry(0.05 * sway_lat))
        p.turn(loc, 'Spine1', _Rz(0.035 * sway_lat))
        p.turn(loc, 'Head', mp._Rx(0.18 + 0.03 * sway_fwd) @ _Rz(-0.04 * sway_lat))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Dhyana mudra: hands cupped palms-up in lap (`y ~ 0.22 * k_h`); Anjali mudra: palms pressed at heart
        lap_y = 0.235 * k_h
        lap_z = 0.26 * k_arm
        hrt_y = sp2[1] - 0.05 * k_arm
        hrt_z = sp2[2] + 0.23 * k_arm
        R_pos = [ sd * (0.025 + 0.012 * anjali_w) * k_arm, (1.0 - anjali_w) * lap_y + anjali_w * (hrt_y + 0.01), (1.0 - anjali_w) * lap_z + anjali_w * hrt_z]
        L_pos = [-sd * (0.025 + 0.012 * anjali_w) * k_arm, (1.0 - anjali_w) * (lap_y - 0.012) + anjali_w * hrt_y, (1.0 - anjali_w) * lap_z + anjali_w * hrt_z]

        YR, ZR = _slerp_xz([0.0, 1.0, 0.15], [-sd * 0.92, 0.0, 0.38], [-sd * 0.96, 0.0, 0.22], [0.0, 0.92, 0.38], anjali_w)
        YL, ZL = _slerp_xz([0.0, 1.0, 0.15], [ sd * 0.92, 0.0, 0.38], [ sd * 0.96, 0.0, 0.22], [0.0, 0.92, 0.38], anjali_w)
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.90, -0.85, -0.25))
        p.grip_clamped(loc, 'Left',  L_pos, YL, ZL, p.poleL(0.90, -0.85, -0.25))
        tc._apply_curl(c, loc, curlR, 0.24)
        tc._apply_curl(c, loc, curlL, 0.24)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs, min_foot_frac=0.65, min_toe_frac=0.45)


def monk_kora_walk_wheel(c, clip):
    """Eyes-lowered -15 deg reverent pilgrim walk (CC0 `UAL1_Standard.glb:Walk_Formal_Loop` tiled 4x
    over 5.00 s = 150 exact 30-FPS frames!) while right wrist spins `xan_hand_mani_wheel` in continuous
    1.6 Hz circles (`8` full revolutions / `5.00 s` = exact `1.600 Hz`, zero loop-seam error!)."""
    donor = _load_donor_clip(c, 'UAL1_Standard.glb', 'Walk_Formal_Loop', target_dur=5.0, tile=4)
    base = donor if donor is not None else _resample_clip(clip, 5.0)
    times, rots0, hips0 = base
    dur = float(times[-1]) or 5.0
    p0 = tc._Pose(c, base, 0)
    k_h = float(np.mean(hips0[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right')
    curlL = mp._curl(c, 'Left', 'wide')
    out = tc._with_curls(c, rots0.keys(), curlR, curlL)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, base, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        # 8 full revolutions per 5.00 s cycle = exact 1.600 Hz with exact integer period at f = len(times)-1!
        w_ang = 2.0 * math.pi * 8.0 * (float(times[f]) / dur)

        # Calm reverent torso + explicit -15 deg lowered gaze (compensating for runtime body posture lift)
        p.turn(loc, 'Spine', mp._Rx(0.06))
        p.turn(loc, 'Spine1', mp._Rx(0.04))
        Rw0, _ = p.rig.fk(loc)
        loc[J['Neck']] = Rw0[J['Spine2']].T @ mp._Rx(math.radians(22.0)) @ c.jrot[J['Neck']]
        Rw1, _ = p.rig.fk(loc)
        loc[J['Head']] = Rw1[J['Neck']].T @ mp._Rx(math.radians(15.0)) @ c.jrot[J['Head']]

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Right wrist traces smooth 1.6 Hz horizontal circles (`r = 3.8 cm`) + 14-deg spindle nutation
        # so `xan_hand_mani_wheel` spins continuously without candy-wrapping the forearm sleeve!
        cx = math.cos(w_ang)
        sz = math.sin(w_ang)
        R_pos = np.array([
            sd * 0.17 * k_arm + 0.038 * cx * k_arm,
            sp2[1] - 0.14 * k_arm + 0.008 * sz * k_arm,
            sp2[2] + 0.28 * k_arm + 0.038 * sz * k_arm,
        ])
        YR = np.array([0.24 * cx, 0.97, 0.24 * sz])
        ZR = np.array([-sd * 0.48 + 0.26 * sz, -0.22 * sz, 0.86 + 0.14 * cx])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.90, -0.25))

        # Left hand poised reverently at solar plexus (carries sutra bundle or counts mala beads)
        L_pos = np.array([-sd * 0.09 * k_arm, sp2[1] - 0.14 * k_arm, sp2[2] + 0.24 * k_arm])
        XL = np.array([0.0, 1.0, 0.15])
        ZL = np.array([sd * 0.72, 0.0, 0.69])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL, XL), ZL, p.poleL(0.85, -0.90, -0.25))

        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.65)
        p.rig.quats(loc, out)
        # Add 1.32 m/s linear forward progression so write_anims strips drift & writes exact root_speed!
        hs.append(hips0[f] + np.array([0.0, 0.0, 1.32 * k_h * float(times[f])]))
    return _enforce_floor(c, times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs))


# ====================================================================================================
# 4. P1 DRILL GROUND LIGHTNING-SPEED MARTIAL FORMS (2 clips for ov_monastery_affairs.gd)
# ====================================================================================================

def warden_staff_kata(c, clip, cycle=5.6):
    """Crisp 4-direction Order polearm/staff form: figure-eight sweep, low block, lunging thrust &
    overhead guard — clean at both 1.0x and 2.0x chrono-speed."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.06 * k_h
    R_ft0[0] += sd * 0.08 * k_h
    L_ft0[2] += 0.12 * k_h
    R_ft0[2] -= 0.12 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 4 crisp martial phases:
        # 0.00..0.28: figure-eight forward sweep (`w_fig`)
        # 0.28..0.50: low diagonal shin-guard block (`w_low`)
        # 0.50..0.74: explosive front-foot lunging thrust (`w_thr`)
        # 0.74..1.00: high horizontal-diagonal overhead guard (`w_hi`) & return
        w_fig = (1.0 - _sm((u - 0.23) / 0.10)) * _sm(u / 0.08 if u < 0.5 else (1.0 - (u - 0.92) / 0.08))
        w_low = _sm((u - 0.25) / 0.10) * (1.0 - _sm((u - 0.47) / 0.10))
        w_thr = _sm((u - 0.49) / 0.10) * (1.0 - _sm((u - 0.71) / 0.10))
        w_hi  = _sm((u - 0.73) / 0.10) * (1.0 - _sm((u - 0.91) / 0.09))
        fig_a = 2.0 * math.pi * min(1.0, u / 0.28) if u < 0.33 else 0.0

        l_lift = 0.07 * math.sin(math.pi * float(np.clip((u - 0.48) / 0.10, 0.0, 1.0))) if 0.48 < u < 0.58 else (
                 0.06 * math.sin(math.pi * float(np.clip((u - 0.70) / 0.10, 0.0, 1.0))) if 0.70 < u < 0.80 else 0.0)
        p.rig.hips = hips0 + np.array([
            0.0,
            (-0.10 - 0.08 * w_low - 0.08 * w_thr + 0.04 * w_hi) * k_h,
            (-0.06 * w_low + 0.22 * w_thr) * k_h,
        ])
        L_ft = L_ft0 + np.array([0.0, l_lift * k_h, 0.28 * w_thr * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft0, [-sd * 0.35, 0.2, 1.0], [sd * 0.35, 0.2, 1.0], keep_foot_level=0.85)

        yaw = 0.26 * math.sin(fig_a) * w_fig + 0.34 * w_low - 0.38 * w_thr + 0.18 * w_hi
        lean = 0.08 + 0.16 * w_low + 0.22 * w_thr - 0.08 * w_hi
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.58) @ mp._Rx(lean * 0.58))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.42) @ mp._Rx(lean * 0.42))
        p.turn(loc, 'Head', mp._Ry(-sd * yaw * 0.65) @ mp._Rx(0.10 * w_low - 0.08 * w_thr))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        # Staff grip (`RightHand`) & shaft unit direction (`u_sh`, along which `LeftHand` grips `+0.40 * k_arm`)
        # kept >= 0.28 m forward of chest/skull so two-hand polearm solve has zero jaw/head intersection!
        R_guard = np.array([sd * 0.14 * k_arm, sp2[1] - 0.08 * k_arm, sp2[2] + 0.30 * k_arm])
        u_guard = np.array([-sd * 0.52, 0.52, 0.68])

        R_fig = np.array([sd * (0.10 + 0.14 * math.sin(fig_a)) * k_arm, sp2[1] + (-0.04 + 0.08 * math.sin(2.0 * fig_a)) * k_arm, sp2[2] + 0.34 * k_arm])
        u_fig = np.array([-sd * 0.62 * math.cos(fig_a), 0.58 * math.sin(2.0 * fig_a) + 0.15, 0.65])

        R_low = np.array([sd * 0.20 * k_arm, sp2[1] - 0.14 * k_arm, sp2[2] + 0.28 * k_arm])
        u_low = np.array([-sd * 0.68, -0.46, 0.57])

        R_thr = np.array([sd * 0.08 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.36 * k_arm])
        u_thr = np.array([-sd * 0.08, 0.06, 0.995])

        R_hi  = np.array([sd * 0.20 * k_arm, hd[1] + 0.20 * k_arm, hd[2] + 0.20 * k_arm])
        u_hi  = np.array([-sd * 0.88, 0.16, 0.44])

        w_g = max(0.0, 1.0 - w_fig - w_low - w_thr - w_hi)
        R_pos = w_g * R_guard + w_fig * R_fig + w_low * R_low + w_thr * R_thr + w_hi * R_hi
        u_sh = w_g * u_guard + w_fig * u_fig + w_low * u_low + w_thr * u_thr + w_hi * u_hi
        u_sh = u_sh / np.linalg.norm(u_sh)
        L_pos = R_pos + u_sh * (0.40 * k_arm)
        # Keep Z reference pointing mostly downward-forward so it stays >= 42 deg away from u_sh across all 4 phases!
        ZR_ref = np.array([-sd * 0.22, -0.94, 0.26])
        p.grip_clamped(loc, 'Right', R_pos, u_sh, ZR_ref, p.poleR(0.92, -0.65, -0.30), max_frac=0.90)
        p.reach_clamped(loc, 'Left', L_pos, p.poleL(0.92, -0.65, -0.30), max_frac=0.90)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def warden_spar_pair(c, clip, cycle=4.4):
    """Rhythmic martial-arts weave, high forearm/palm block, explosive palm-strike &
    pivoting roundhouse kick exchange loop."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.05 * k_h
    L_ft0[2] += 0.16 * k_h
    R_ft0[0] += sd * 0.08 * k_h
    R_ft0[2] -= 0.16 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        a = 2.0 * math.pi * u
        # 0.00..0.24: agile weave
        # 0.24..0.40: high Left block
        # 0.40..0.58: explosive Right open-palm heel strike (`w_palm`)
        # 0.58..0.84: planted Left support + pivoting Right roundhouse kick (`w_kick`)
        # 0.84..1.00: reset weave
        w_blk  = _sm((u - 0.20) / 0.10) * (1.0 - _sm((u - 0.38) / 0.10))
        w_palm = _sm((u - 0.37) / 0.10) * (1.0 - _sm((u - 0.55) / 0.10))
        w_kick = _sm((u - 0.57) / 0.11) * (1.0 - _sm((u - 0.79) / 0.11))
        kick_arc = math.sin(math.pi * float(np.clip((u - 0.58) / 0.26, 0.0, 1.0)))

        weave_x = 0.032 * math.sin(2.0 * a) * (1.0 - w_kick)
        bob_y = 0.022 * math.cos(4.0 * a) * (1.0 - w_kick)
        # Shift weight cleanly over Left support foot (`L_ft0`) during Right roundhouse kick
        p.rig.hips = hips0 + np.array([
            (-sd * 0.12 * w_kick + sd * weave_x) * k_h,
            (-0.11 + bob_y - 0.04 * w_palm + 0.04 * w_kick) * k_h,
            (0.10 * w_palm + 0.06 * w_kick) * k_h,
        ])
        _turn_hips_world(loc, J, mp._Ry(-sd * 0.78 * w_kick) @ _Rz(-sd * 0.26 * w_kick))

        # Right foot sweeps from rear stance up-and-across in a waist/chest-high roundhouse arc!
        R_kick = np.array([
            sd * (0.28 * math.sin(math.pi * float(np.clip((u - 0.58) / 0.26, 0.0, 1.0))) - 0.14 * w_kick) * k_h,
            (0.98 * w_kick + 0.18 * kick_arc * (1.0 - w_kick)) * k_h,
            (0.46 * w_kick) * k_h,
        ])
        R_ft = (1.0 - kick_arc) * R_ft0 + kick_arc * R_kick
        _solve_legs_to(p, loc, L_ft0, R_ft, [-sd * 0.35, 0.20, 1.0], [sd * (0.35 + 0.55 * w_kick), 0.45, 1.0 - 0.4 * w_kick],
                       keep_foot_level=0.85 * (1.0 - kick_arc))

        yaw = 0.24 * w_blk - 0.46 * w_palm + 0.22 * w_kick
        lean = 0.08 - 0.08 * w_blk + 0.20 * w_palm - 0.16 * w_kick
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.58) @ mp._Rx(lean * 0.58))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.42) @ mp._Rx(lean * 0.42))
        p.turn(loc, 'Head', mp._Ry(-sd * yaw * 0.55 + sd * 0.55 * w_kick) @ mp._Rx(-0.08))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        # Left hand: guard -> high forehead/brow block (`w_blk`) -> tucked chamber on palm strike & kick
        L_guard = np.array([-sd * 0.14 * k_arm, sp2[1] + 0.04 * k_arm, sp2[2] + 0.32 * k_arm])
        L_high  = np.array([-sd * 0.10 * k_arm, hd[1]  + 0.04 * k_arm, hd[2]  + 0.30 * k_arm])
        L_pos = (1.0 - w_blk) * L_guard + w_blk * L_high
        YL, ZL = _slerp_xz([0.0, 0.0, 1.0], [0.0, 0.96, -0.20], [0.0, -0.25, 0.96], [sd * 0.45, 0.86, 0.20], w_blk)
        p.grip_clamped(loc, 'Left', L_pos, YL, ZL, p.poleL(0.92, -0.85, -0.15), max_frac=0.92)

        # Right hand: guard -> explosive open-palm heel strike (`X_R = [0, 0, 1]`, fingers `+Z` up!) -> counter-guard during kick
        R_guard = np.array([sd * 0.18 * k_arm, sp2[1] - 0.02 * k_arm, sp2[2] + 0.24 * k_arm])
        R_hit   = np.array([sd * 0.03 * k_arm, sp2[1] + 0.08 * k_arm, sp2[2] + 0.48 * k_arm])
        R_kbal  = np.array([sd * 0.30 * k_arm, sp2[1] + 0.04 * k_arm, sp2[2] + 0.14 * k_arm])
        R_pos = max(0.0, 1.0 - w_palm - w_kick) * R_guard + w_palm * R_hit + w_kick * R_kbal
        XR = np.array([0.0, 0.08, 0.997])
        ZR = np.array([0.0, 0.997, -0.08])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.85, -0.75, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlL, 0.25)
        tc._apply_curl(c, loc, curlR, 0.18 * (1.0 - w_palm) + 0.08 * w_palm)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


# ====================================================================================================
# 5. P1 RADIO ROOM, MAP ROOM & CHRONO-WORKSHOP LOOPS (4 clips for ov_monastery_ops.gd & econ.gd)
# ====================================================================================================

def ops_radio_tune(c, clip, cycle=4.8):
    """At RadioConsole: blends CC0 `UAL2_Standard.glb:Idle_TalkingPhone_Loop` natural listening sway
    with Left hand pressing headphone cup snug to left ear while Right hand fine-tunes vernier dial & taps Morse key."""
    donor = _load_donor_clip(c, 'UAL2_Standard.glb', 'Idle_TalkingPhone_Loop', target_dur=cycle, tile=2)
    base = donor if donor is not None else _resample_clip(clip, cycle)
    p0 = tc._Pose(c, clip, 0)
    sd, J = p0.sd, p0.J
    hips0 = np.array(p0.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = base[0]
    out = tc._with_curls(c, base[1].keys(), curlR, curlL)
    L_ft0, R_ft0 = p0.P0[J['LeftFoot']].copy(), p0.P0[J['RightFoot']].copy()
    hs = []
    for f, t in enumerate(times):
        p = _frame_pose(c, base, clip, f)
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        a = 2.0 * math.pi * u
        # u in [0, 0.48]: fine-tuning upper vernier frequency dial; u in [0.52, 0.96]: tapping lower Morse key
        w_key = _sm((u - 0.44) / 0.10) * (1.0 - _sm((u - 0.92) / 0.08))
        dial_tw = 0.30 * math.sin(2.0 * math.pi * 2.0 * u) * (1.0 - w_key)
        # Coded Morse burst rhythm (`dit-dah-dit .-.`) during `w_key`
        morse_env = math.sin(2.0 * math.pi * 11.0 * u) * (0.55 + 0.45 * math.sin(2.0 * math.pi * 3.0 * u))
        tap_dy = -0.012 * max(0.0, morse_env) * w_key

        p.rig.hips = hips0 + np.array([0.0, 0.005 * math.sin(a) * k_h, 0.02 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)

        p.turn(loc, 'Spine', mp._Rx(0.14 + 0.04 * w_key) @ mp._Ry(-sd * 0.06))
        p.turn(loc, 'Spine1', mp._Rx(0.08))
        # Tilt ear slightly into headphone cup while eyes track dial (high) -> Morse key (low)
        p.turn(loc, 'Head', mp._Ry(sd * 0.06 * (1.0 - w_key)) @ mp._Rx(0.14 + 0.18 * w_key) @ _Rz(sd * 0.10))

        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        M_hd = p.rig.fk(loc)[0][J['Head']] @ c.jrot[J['Head']].T
        # Left hand presses Bakelite headphone cup directly onto left ear (tracked in Head frame!)
        ear_pt = hd + M_hd @ np.array([-sd * 0.115 * k_arm, 0.065 * k_arm, 0.015 * k_arm])
        XL = M_hd @ np.array([sd * 0.96, -0.10, -0.25])     # palm inward against ear cup!
        ZL = M_hd @ np.array([0.0, 0.92, -0.38])
        p.grip_clamped(loc, 'Left', ear_pt, np.cross(ZL, XL), ZL, p.poleL(0.90, -0.55, 0.25), max_frac=0.95)

        # Right hand: vernier dial (`y ~ sp2.y - 0.04`) -> brass Morse key on console shelf (`y ~ sp2.y - 0.28`)
        R_dial = np.array([sd * 0.12 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.38 * k_arm])
        R_morse = np.array([sd * 0.15 * k_arm, sp2[1] + (-0.28 + tap_dy) * k_arm, sp2[2] + 0.36 * k_arm])
        R_pos = (1.0 - w_key) * R_dial + w_key * R_morse
        XR = (1.0 - w_key) * np.array([-sd * 0.65, -0.35, 0.67]) + w_key * np.array([0.0, -1.0, 0.10])
        ZR = (1.0 - w_key) * np.array([0.0, math.sin(dial_tw), math.cos(dial_tw)]) + w_key * np.array([-sd * 0.20, -0.18 + 3.0 * tap_dy, 0.96])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.85, -0.85, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlL, 0.58)
        tc._apply_curl(c, loc, curlR, 0.72)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def ops_cipher_write(c, clip, cycle=5.2):
    """At CipherTriageDesk: Left hand turning cipher wheel / sorting testimony slip, Right hand
    dipping brush/pen, writing cipher glyphs & stamping heavy wax seal."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 0.00..0.22: dip brush in inkwell + Left hand rotates brass cipher wheel
        # 0.22..0.64: write cipher glyphs across slip while Left hand slides/holds slip
        # 0.64..1.00: lift & press wax seal firmly onto dispatch corner!
        w_dip  = _sm(u / 0.09) * (1.0 - _sm((u - 0.18) / 0.07))
        w_seal = _sm((u - 0.64) / 0.10) * (1.0 - _sm((u - 0.92) / 0.08))
        stamp_press = _sm((u - 0.73) / 0.05) * (1.0 - _sm((u - 0.85) / 0.06))
        write_u = float(np.clip((u - 0.22) / 0.40, 0.0, 1.0))
        stroke = math.sin(2.0 * math.pi * 6.0 * write_u) * (1.0 - w_dip) * (1.0 - w_seal)
        wheel_tw = math.sin(2.0 * math.pi * 2.0 * u)

        p.rig.hips = hips0 + np.array([0.0, -0.015 * stamp_press * k_h, 0.02 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)

        p.turn(loc, 'Spine', mp._Rx(0.18 + 0.05 * stamp_press) @ mp._Ry(sd * (0.08 * w_dip - 0.05 * w_seal)))
        p.turn(loc, 'Spine1', mp._Rx(0.10))
        p.turn(loc, 'Head', mp._Ry(sd * (0.14 * w_dip - 0.12 * (1.0 - w_dip - w_seal))) @ mp._Rx(0.38))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        desk_y = sp2[1] - 0.28 * k_arm
        # Left hand turns cipher wheel / sorts testimony slip on left side of desk
        L_pos = np.array([-sd * (0.16 + 0.03 * wheel_tw) * k_arm, desk_y + 0.02 * k_arm, sp2[2] + (0.37 + 0.025 * math.cos(2.0 * math.pi * u)) * k_arm])
        XL = np.array([0.0, -1.0, 0.0])
        ZL = np.array([sd * (0.28 + 0.22 * wheel_tw), -0.10, 0.94])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL, XL), ZL, p.poleL(0.85, -0.95, -0.20))

        # Right hand: inkwell dip -> glyph writing -> vertical wax-seal press (`+Y` upright!)
        R_ink   = np.array([sd * 0.24 * k_arm, desk_y + 0.04 * k_arm, sp2[2] + 0.42 * k_arm])
        R_write = np.array([sd * (0.04 + 0.10 * write_u) * k_arm, desk_y + (0.04 + 0.012 * abs(stroke)) * k_arm, sp2[2] + (0.36 + 0.01 * stroke) * k_arm])
        R_seal  = np.array([sd * 0.08 * k_arm, desk_y + (0.14 - 0.11 * stamp_press) * k_arm, sp2[2] + 0.38 * k_arm])
        R_pos = w_dip * R_ink + w_seal * R_seal + max(0.0, 1.0 - w_dip - w_seal) * R_write

        YR = (1.0 - w_seal) * np.array([0.0, 0.78, -0.62]) + w_seal * np.array([0.0, 1.0, 0.0])
        ZR = (1.0 - w_seal) * np.array([-sd * 0.25, 0.58, 0.78]) + w_seal * np.array([-sd * 0.65, 0.0, 0.76])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.90, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlL, 0.42)
        tc._apply_curl(c, loc, curlR, 0.72 + 0.20 * w_seal)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def ops_map_point(c, clip, cycle=5.8):
    """Leaning forward over the 4.8x2.8 m KratorWorldMapTable: Left hand bracing table rim while
    Right arm sweeps across continent relief and places/adjusts theater pins."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.04 * k_h
    R_ft0[0] += sd * 0.04 * k_h
    T = lambda f: f * cycle
    # [rx, ry_rel, rz, lean_rx, pin_w]
    keys = [
        (0.0,     [-0.16, -0.22, 0.44, 0.30, 0.0], ''),    # West continent relief (Dalab/Voth)
        (T(0.28), [ 0.28, -0.20, 0.48, 0.32, 0.0], 'io'),  # Sweep across Ring Sea to East Rift
        (T(0.46), [ 0.14, -0.26, 0.42, 0.34, 1.0], 'io'),  # Pick theater pin
        (T(0.56), [ 0.04, -0.18, 0.48, 0.34, 0.5], 'io'),  # Arc pin over relief ridges
        (T(0.68), [-0.04, -0.26, 0.52, 0.38, 1.0], 'in'),  # Seat theater pin precisely
        (T(0.84), [ 0.12, -0.16, 0.34, 0.16, 0.0], 'io'),  # Straighten slightly to survey map
        (cycle,   [-0.16, -0.22, 0.44, 0.30, 0.0], 'io'),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        rx, ry_rel, rz, lean, pin_w = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([sd * 0.03 * rx * k_h, -0.03 * lean * k_h, (-0.04 + 0.08 * lean) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.1, 1.0], [sd * 0.28, 0.1, 1.0], keep_foot_level=0.92)

        p.turn(loc, 'Spine', mp._Ry(-sd * 0.18 * rx) @ mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Ry(-sd * 0.42 * rx) @ mp._Rx(0.28 + 0.14 * pin_w))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Left hand braces flat on carved wooden rim of KratorWorldMapTable
        L_pos = np.array([-sd * 0.24 * k_arm, sp2[1] - 0.28 * k_arm, sp2[2] + 0.36 * k_arm])
        p.flat_clamped(loc, 'Left', L_pos, p.poleL(0.85, -0.95, -0.25))

        # Right hand sweeps across relief & pinches/places theater pins
        R_pos = np.array([sd * rx * k_arm, sp2[1] + ry_rel * k_arm, sp2[2] + rz * k_arm])
        XR = np.array([0.0, -0.94, 0.34])
        ZR = np.array([-sd * 0.25 * rx, -0.34 - 0.20 * pin_w, 0.92])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.85, -0.85, -0.20), max_frac=0.96)
        tc._apply_curl(c, loc, curlL, 0.30)
        tc._apply_curl(c, loc, curlR, 0.68 + 0.20 * pin_w)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def artisan_clockwork_tinker(c, clip, cycle=5.0):
    """At ChronoArtisanWorkbench: hunched precision jeweler posture, Left hand steadying
    Mini-Procrastinator casing while Right hand works fine screwdriver/tweezers with loupe-check nod."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 0.00..0.46: fine jeweler screwdriver quarter-turns on escapement bridge
        # 0.46..0.74: precision tweezers hairspring seating + slight casing rotation
        # 0.74..1.00: close ocular loupe-check lean & satisfied nod
        w_twz = _sm((u - 0.44) / 0.08) * (1.0 - _sm((u - 0.72) / 0.08))
        w_loupe = _sm((u - 0.72) / 0.09) * (1.0 - _sm((u - 0.94) / 0.06))
        turn_tw = 0.42 * math.sin(2.0 * math.pi * 6.0 * u) * (1.0 - w_twz) * (1.0 - w_loupe)
        nod = math.sin(2.0 * math.pi * 2.0 * max(0.0, (u - 0.76) / 0.20)) * w_loupe

        p.rig.hips = hips0 + np.array([0.0, -0.02 * k_h, 0.02 * w_loupe * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.92)

        lean = 0.28 + 0.10 * w_loupe
        p.turn(loc, 'Spine', mp._Rx(lean * 0.58))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.42))
        p.turn(loc, 'Head', mp._Rx(0.42 + 0.12 * w_loupe + 0.05 * nod) @ _Rz(-sd * 0.08 * w_loupe))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        casing = np.array([-sd * 0.04 * k_arm, sp2[1] - 0.24 * k_arm, sp2[2] + 0.35 * k_arm])
        # Left hand steadies & subtly rotates Mini-Procrastinator brass casing on jeweler's pad
        ZL = np.array([sd * (0.55 + 0.18 * w_twz), -0.10, 0.80])
        XL = np.array([sd * 0.65, 0.55, -0.52])
        p.grip_clamped(loc, 'Left', casing, np.cross(ZL, XL), ZL, p.poleL(0.85, -0.95, -0.20))

        # Right hand works vertical precision screwdriver (`turn_tw`) -> angled tweezers -> draws aside for loupe check
        R_scr = casing + np.array([sd * 0.07 * k_arm, 0.08 * k_arm, -0.01 * k_arm])
        R_twz = casing + np.array([sd * 0.09 * k_arm, (0.05 - 0.015 * math.sin(20.0 * u)) * k_arm, 0.02 * k_arm])
        R_lpe = casing + np.array([sd * 0.16 * k_arm, 0.03 * k_arm, -0.03 * k_arm])
        R_pos = max(0.0, 1.0 - w_twz - w_loupe) * R_scr + w_twz * R_twz + w_loupe * R_lpe
        YR = np.array([-sd * 0.25, 0.92, -0.30])
        ZR = np.array([-sd * 0.45 + 0.35 * turn_tw, -0.28, 0.84])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.95, -0.20))
        tc._apply_curl(c, loc, curlL, 0.68)
        tc._apply_curl(c, loc, curlR, 0.78)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


# ====================================================================================================
# 6. P2 CARAVAN & FESTIVAL CROWD AMBIENT LOOPS (4 clips for ov_monastery_cham.gd & econ.gd)
# ====================================================================================================

def pilgrim_prostrate(c, clip, cycle=6.2):
    """Full Tibetan 3-point devotional prostration (crown/throat/heart anjali -> kneeling ->
    forehead-to-ground bow with extended palms -> devotional rise), 100% grounded (`min_y >= 0`)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    P0 = p.P0
    thigh = float(np.linalg.norm(P0[J['LeftLeg']] - P0[J['LeftUpLeg']]))
    shin = float(np.linalg.norm(P0[J['LeftFoot']] - P0[J['LeftLeg']]))
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = P0[J['LeftFoot']].copy(), P0[J['RightFoot']].copy()
    hy_kneel = 0.065 * k_h + thigh * 0.90
    hy_bow = 0.32 * k_h
    T = lambda f: f * cycle
    # [kneel_w, bow_w, mudra_y_rel, palms_up_w]
    keys = [
        (0.0,     [0.0, 0.0, -0.04, 0.0], ''),
        (T(0.09), [0.0, 0.0,  0.34, 0.0], 'io'),   # Point 1: Crown anjali (body)
        (T(0.17), [0.0, 0.0,  0.14, 0.0], 'io'),   # Point 2: Throat anjali (speech)
        (T(0.25), [0.0, 0.0, -0.02, 0.0], 'io'),   # Point 3: Heart anjali (mind)
        (T(0.40), [1.0, 0.0, -0.06, 0.0], 'io'),   # Kneel onto courtyard flagstones
        (T(0.54), [1.0, 1.0, -0.20, 0.0], 'io'),   # Forehead-to-ground bow, palms flat ahead
        (T(0.64), [1.0, 1.0, -0.20, 1.0], 'io'),   # Supplicating upturned palms at full prostration
        (T(0.74), [1.0, 0.0, -0.02, 0.0], 'io'),   # Press back to upright kneel, palms at heart
        (cycle,   [0.0, 0.0, -0.04, 0.0], 'io'),   # Smooth devotional rise to standing
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        kn_w, bw_w, my_rel, sup_w = tc._k(keys, t)
        hy = (1.0 - kn_w) * hips0[1] + kn_w * ((1.0 - bw_w) * hy_kneel + bw_w * hy_bow)
        hz = (1.0 - kn_w) * hips0[2] + kn_w * ((-0.04 - 0.14 * bw_w) * k_h)
        p.rig.hips = np.array([0.0, hy, hz], float)

        # Smooth transition from standing feet (`L_ft0`) to kneeling shins (`z - shin*0.92`)
        L_kn = np.array([L_ft0[0] * 0.72, 0.090 * k_h, -shin * 0.88])
        R_kn = np.array([R_ft0[0] * 0.72, 0.090 * k_h, -shin * 0.88])
        L_ft = (1.0 - kn_w) * L_ft0 + kn_w * L_kn
        R_ft = (1.0 - kn_w) * R_ft0 + kn_w * R_kn
        pole_y = 0.15 * (1.0 - kn_w) - 0.45 * kn_w
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.22, pole_y, 1.0], [sd * 0.22, pole_y, 1.0], keep_foot_level=0.85 * (1.0 - kn_w))

        sp_rx = 0.04 * kn_w + 1.08 * bw_w
        p.turn(loc, 'Spine', mp._Rx(sp_rx * 0.52))
        p.turn(loc, 'Spine1', mp._Rx(sp_rx * 0.32))
        p.turn(loc, 'Spine2', mp._Rx(sp_rx * 0.16))
        p.turn(loc, 'Head', mp._Rx(0.18 * bw_w - 0.10 * max(0.0, my_rel)))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Standing/kneeling anjali mudra vs grounded floor palms during `bw_w`!
        R_mudra = np.array([ sd * 0.032 * k_arm, sp2[1] + my_rel * k_arm, sp2[2] + 0.24 * k_arm])
        L_mudra = np.array([-sd * 0.032 * k_arm, sp2[1] + my_rel * k_arm, sp2[2] + 0.24 * k_arm])
        R_floor = np.array([ sd * 0.13 * k_arm, 0.055 * k_h, 0.50 * k_arm])
        L_floor = np.array([-sd * 0.13 * k_arm, 0.055 * k_h, 0.50 * k_arm])
        R_pos = (1.0 - bw_w) * R_mudra + bw_w * R_floor
        L_pos = (1.0 - bw_w) * L_mudra + bw_w * L_floor

        # Quaternion-slerp anjali -> floor palm-down -> supplicating upturned palm without 180-deg flip!
        YR_fl, ZR_fl = _slerp_xz([0.0, -1.0, 0.15], [-sd * 0.15, 0.05, 0.98], [-sd * 0.35, 0.92, 0.15], [-sd * 0.15, -0.15, 0.98], sup_w)
        YL_fl, ZL_fl = _slerp_xz([0.0, -1.0, 0.15], [ sd * 0.15, 0.05, 0.98], [ sd * 0.35, 0.92, 0.15], [ sd * 0.15, -0.15, 0.98], sup_w)
        YR, ZR = _slerp_yz(*(_ortho_basis_xz([-sd * 0.96, 0.0, 0.22], [0.0, 0.92, 0.38])[:, 1:].T), YR_fl, ZR_fl, bw_w)
        YL, ZL = _slerp_yz(*(_ortho_basis_xz([ sd * 0.96, 0.0, 0.22], [0.0, 0.92, 0.38])[:, 1:].T), YL_fl, ZL_fl, bw_w)
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.88, -0.75, -0.25), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, YL, ZL, p.poleL(0.88, -0.75, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.20)
        tc._apply_curl(c, loc, curlL, 0.20)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs, min_foot_frac=0.70, min_toe_frac=0.45)


def pilgrim_applaud_watch(c, clip, cycle=5.4):
    """Festival spectator watching Cham dance: natural weight shift, captivated awe look,
    reverent applause (1.6..3.4 s) & raised khata silk-scarf offering gesture (3.5..5.0 s)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.03 * k_h
    R_ft0[0] += sd * 0.03 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        a = 2.0 * math.pi * u
        w_clap = _sm((u - 0.26) / 0.08) * (1.0 - _sm((u - 0.60) / 0.08))
        w_khata = _sm((u - 0.62) / 0.10) * (1.0 - _sm((u - 0.90) / 0.09))
        # 4 measured reverent claps during `w_clap`
        clap_sep = (0.032 + 0.095 * (0.5 - 0.5 * math.cos(2.0 * math.pi * 4.0 * ((u - 0.28) / 0.34)))) if 0.28 <= u <= 0.62 else 0.14

        sway = 0.036 * math.sin(a)
        p.rig.hips = hips0 + np.array([sd * sway * k_h, 0.010 * math.sin(2.0 * a) * k_h, 0.03 * w_khata * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.26, 0.1, 1.0], [sd * 0.26, 0.1, 1.0], keep_foot_level=0.92)

        p.turn(loc, 'Spine', _Rz(-sd * 0.05 * math.sin(a)) @ mp._Rx(-0.04 + 0.12 * w_khata))
        p.turn(loc, 'Spine1', mp._Rx(-0.03 + 0.08 * w_khata))
        # Awe look tracking leaping dancers across court, bowing gently during raised khata offering
        look_yaw = 0.26 * math.sin(a) * (1.0 - 0.6 * w_khata)
        p.turn(loc, 'Head', mp._Ry(look_yaw) @ mp._Rx(-0.18 * (1.0 - w_khata) + 0.16 * w_khata))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        w_idle = max(0.0, 1.0 - w_clap - w_khata)
        x_h = (w_idle * 0.16 + w_clap * clap_sep + w_khata * 0.15) * k_arm
        y_h = sp2[1] + (w_idle * -0.14 + w_clap * 0.02 + w_khata * 0.16) * k_arm
        z_h = sp2[2] + (w_idle * 0.22 + w_clap * 0.32 + w_khata * 0.42) * k_arm

        # Palms inward on clap, palms upward (`X = [0, 1, 0]`) cradling ceremonial khata scarf on `w_khata`!
        XR = (1.0 - w_khata) * np.array([-sd * 0.94, 0.15, 0.30]) + w_khata * np.array([0.0, 1.0, 0.15])
        ZR = (1.0 - w_khata) * np.array([0.0, 0.85, 0.52]) + w_khata * np.array([0.0, -0.15, 0.99])
        XL = (1.0 - w_khata) * np.array([ sd * 0.94, 0.15, 0.30]) + w_khata * np.array([0.0, 1.0, 0.15])
        ZL = (1.0 - w_khata) * np.array([0.0, 0.85, 0.52]) + w_khata * np.array([0.0, -0.15, 0.99])
        p.grip_clamped(loc, 'Right', [ sd * x_h, y_h, z_h], np.cross(ZR, XR), ZR, p.poleR(0.85, -0.80, -0.20), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  [-sd * x_h, y_h, z_h], np.cross(ZL, XL), ZL, p.poleL(0.85, -0.80, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.22)
        tc._apply_curl(c, loc, curlL, 0.22)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def caravan_unload_crate(c, clip, cycle=4.8):
    """Two-hand bend, lift heavy tribute/sutra chest at waist height, pivot 60 deg (`1.05 rad`)
    with clean non-skating foot steps & set down cleanly."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.05 * k_h
    R_ft0[0] += sd * 0.05 * k_h
    T = lambda f: f * cycle
    # [hip_drop, lean_rx, piv_rad, chest_y, chest_z, grip_w]
    keys = [
        (0.0,     [0.02,  0.08, 0.00, 0.88, 0.28, 0.3], ''),
        (T(0.18), [0.24,  0.42, 0.00, 0.46, 0.40, 1.0], 'io'),  # bend to grasp heavy tribute/sutra chest
        (T(0.38), [0.04, -0.08, 0.00, 0.90, 0.34, 1.0], 'io'),  # lift heavy chest to waist height
        (T(0.60), [0.04, -0.06, 1.05, 0.90, 0.34, 1.0], 'io'),  # pivot 60 deg (1.05 rad) holding chest!
        (T(0.76), [0.20,  0.36, 1.05, 0.54, 0.42, 0.9], 'io'),  # squat & set chest down cleanly on stack
        (T(0.86), [0.04,  0.10, 0.85, 0.82, 0.28, 0.3], 'out'), # release hands & rise
        (cycle,   [0.02,  0.08, 0.00, 0.88, 0.28, 0.3], 'io'),  # pivot back to next crate
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        h_drop, lean, piv, cy, cz, gw = tc._k(keys, t)
        R_piv = mp._Ry(-sd * piv)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, (-0.04 * h_drop) * k_h])
        _turn_hips_world(loc, J, R_piv)

        # Stepping foot lifts during the two 60-deg turns (0.38..0.60 and 0.84..1.00) so feet never skate!
        step1 = float(np.clip((u - 0.38) / 0.22, 0.0, 1.0)) if 0.38 <= u <= 0.60 else -1.0
        step2 = float(np.clip((u - 0.84) / 0.16, 0.0, 1.0)) if u >= 0.84 else -1.0
        r_lift = (0.065 * math.sin(math.pi * min(1.0, step1 * 2.0)) if 0.0 <= step1 <= 0.5 else 0.0) + (
                  0.060 * math.sin(math.pi * min(1.0, step2 * 2.0)) if 0.0 <= step2 <= 0.5 else 0.0)
        l_lift = (0.065 * math.sin(math.pi * min(1.0, (step1 - 0.5) * 2.0)) if step1 > 0.5 else 0.0) + (
                  0.060 * math.sin(math.pi * min(1.0, (step2 - 0.5) * 2.0)) if step2 > 0.5 else 0.0)
        L_ft = R_piv @ np.array([L_ft0[0], L_ft0[1] + l_lift * k_h, L_ft0[2]])
        R_ft = R_piv @ np.array([R_ft0[0], R_ft0[1] + r_lift * k_h, R_ft0[2]])
        _solve_legs_to(p, loc, L_ft, R_ft, R_piv @ np.array([-sd * 0.35, 0.15, 1.0]), R_piv @ np.array([sd * 0.35, 0.15, 1.0]), keep_foot_level=0.85)

        p.turn(loc, 'Spine', R_piv @ mp._Rx(lean * 0.60) @ R_piv.T)
        p.turn(loc, 'Spine1', R_piv @ mp._Rx(lean * 0.40) @ R_piv.T)
        p.turn(loc, 'Head', R_piv @ mp._Rx(max(-0.14, 0.32 * lean + 0.08)) @ R_piv.T)

        # Two-hand side-handle grip on 0.38 m wide sutra/tribute chest in the pivoted frame
        R_pos = R_piv @ np.array([ sd * 0.19 * k_arm, cy * k_h, cz * k_arm])
        L_pos = R_piv @ np.array([-sd * 0.19 * k_arm, cy * k_h, cz * k_arm])
        XR = R_piv @ np.array([-sd * 0.85, 0.52, 0.0])
        ZR = R_piv @ np.array([0.0, -0.15, 0.99])
        XL = R_piv @ np.array([ sd * 0.85, 0.52, 0.0])
        ZL = R_piv @ np.array([0.0, -0.15, 0.99])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, R_piv @ p.poleR(0.88, -0.85, -0.25), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  L_pos, np.cross(ZL, XL), ZL, R_piv @ p.poleL(0.88, -0.85, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, gw)
        tc._apply_curl(c, loc, curlL, gw)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


def envoy_bow_scroll(c, clip, cycle=5.2):
    """Diplomatic envoy presenting rolled charter/scroll in both hands with formal court bow."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    T = lambda f: f * cycle
    # [ext_w, lift_y, bow_rad]
    keys = [
        (0.0,     [0.0, -0.08, 0.00], ''),
        (T(0.24), [1.0,  0.14, -0.04], 'io'),  # present rolled charter forward at eye height
        (T(0.50), [1.0,  0.10,  0.64], 'io'),  # formal court bow (~37 deg) holding scroll level ahead
        (T(0.68), [1.0,  0.10,  0.66], 'io'),
        (cycle,   [0.0, -0.08, 0.00], 'io'),   # dignified courtly rise
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ext_w, lift_y, bow = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -0.025 * max(0.0, bow) * k_h, -0.08 * max(0.0, bow) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.24, 0.1, 1.0], [sd * 0.24, 0.1, 1.0], keep_foot_level=0.92)

        p.turn(loc, 'Spine', mp._Rx(bow * 0.52))
        p.turn(loc, 'Spine1', mp._Rx(bow * 0.32))
        p.turn(loc, 'Spine2', mp._Rx(bow * 0.16))
        p.turn(loc, 'Head', mp._Rx(0.24 * max(0.0, bow) - 0.10 * ext_w * (1.0 - max(0.0, bow))))

        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Both hands cradle the horizontal rolled charter/scroll (`x = +-0.12 * k_arm`, palms up `X = [0, 1, 0]`)
        y_sc = sp2[1] + lift_y * k_arm
        z_sc = sp2[2] + (0.26 + 0.20 * ext_w) * k_arm
        XR = np.array([0.0, 1.0, 0.15])
        ZR = np.array([-sd * 0.20, -0.15, 0.97])
        XL = np.array([0.0, 1.0, 0.15])
        ZL = np.array([ sd * 0.20, -0.15, 0.97])
        p.grip_clamped(loc, 'Right', [ sd * 0.12 * k_arm, y_sc, z_sc], np.cross(ZR, XR), ZR, p.poleR(0.85, -0.85, -0.20), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  [-sd * 0.12 * k_arm, y_sc, z_sc], np.cross(ZL, XL), ZL, p.poleL(0.85, -0.85, -0.20), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.58)
        tc._apply_curl(c, loc, curlL, 0.58)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _finish_grounded(p, times, out, hs)


LONGSONG_MONASTERY_KINDS = {
    # 1. P0 Cham Dance — 5-Act Choreography Suite (5)
    'cham_precession': cham_precession,
    'cham_shatter_leap': cham_shatter_leap,
    'cham_eruption_whirl': cham_eruption_whirl,
    'cham_seal_binding': cham_seal_binding,
    'cham_vow_bow': cham_vow_bow,
    # 2. P0 Extraplanar Combat & Unfreeze Suite (5)
    'xp_frozen_strain': xp_frozen_strain,
    'xp_unfreeze_shatter': xp_unfreeze_shatter,
    'xp_rift_cast': xp_rift_cast,
    'xp_melee_rend': xp_melee_rend,
    'xp_stagger': xp_stagger,
    # 3. P1 Order Debate, Chanting & Kora Loops (4)
    'monk_debate_clap': monk_debate_clap,
    'monk_debate_listen_seated': monk_debate_listen_seated,
    'monk_chant_seated': monk_chant_seated,
    'monk_kora_walk_wheel': monk_kora_walk_wheel,
    # 4. P1 Drill Ground Lightning-Speed Martial Forms (2)
    'warden_staff_kata': warden_staff_kata,
    'warden_spar_pair': warden_spar_pair,
    # 5. P1 Radio Room, Map Room & Chrono-Workshop Loops (4)
    'ops_radio_tune': ops_radio_tune,
    'ops_cipher_write': ops_cipher_write,
    'ops_map_point': ops_map_point,
    'artisan_clockwork_tinker': artisan_clockwork_tinker,
    # 6. P2 Caravan & Festival Crowd Ambient Loops (4)
    'pilgrim_prostrate': pilgrim_prostrate,
    'pilgrim_applaud_watch': pilgrim_applaud_watch,
    'caravan_unload_crate': caravan_unload_crate,
    'envoy_bow_scroll': envoy_bow_scroll,
}
