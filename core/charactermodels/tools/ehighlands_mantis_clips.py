"""Eastern Highlands (Guari of Tiguantin & Hill Talei) + Mantis & Catch-Bowl Stage B3
character animation clips (30 clips, 2026-12-01).

Imported by `core/charactermodels/tools/trade_clips.py` and compiled by `make_pieces.derived_clips`
via `derive: {'trade': <kind>, 'from': <base_clip>}` across `mpfb_male`, `mpfb_female`, and `mpfb_giant`.

Combines cached Meshy `/v1/text-to-motion` + `/v1/animations` whole-body captures (under
`core/charactermodels/donors/anims/ehighlands_mantis_ttm_*.glb`) with exact anatomical body-relative
landmarks (`Spine2` chest, `Hips` pelvis, `RightArm`/`LeftArm` shoulders, `Head` mouth/crown,
two-bone `_solve_legs_to` floor locking, and `p.grip_clamped` hand/wrist solves) so feet never
sink/skate through `y=0` and held props align across Male, Female, and Giant rigs.
"""
import math
import os
import numpy as np

import glbio
import make_pieces as mp
import trade_clips as tc

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ANIMS_DIR = os.path.join(HERE, 'donors', 'anims')
_TTM_CACHE = {}


def _Rz(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]])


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


def _load_ttm_grounded(c, ttm_key, loop=False, trim_end=None, back_s=0.42):
    """Load & retarget a cached Meshy text-to-motion GLB onto canonical skeleton `c`,
    calibrating horizontal origin and vertical foot-sole grounding (`y >= 0`) on every body."""
    ck = (id(c), ttm_key, loop, trim_end, back_s)
    if ck in _TTM_CACHE:
        t0, r0, h0 = _TTM_CACHE[ck]
        return t0.copy(), {k: v.copy() for k, v in r0.items()}, h0.copy()

    glb_path = os.path.join(ANIMS_DIR, f'ehighlands_mantis_ttm_{ttm_key}.glb')
    if not os.path.isfile(glb_path):
        return None
    j_glb, _ = glbio.read_glb(open(glb_path, 'rb').read())
    if not j_glb.get('animations'):
        return None
    anim_name = j_glb['animations'][0]['name']
    times, rots, hips = mp.elbow_limit(c, mp.retarget(glb_path, anim_name, c))

    if trim_end is not None and times[-1] > trim_end:
        keep = times <= trim_end + 1e-6
        if keep.sum() >= 10:
            times = times[keep]
            rots = {k: v[keep] for k, v in rots.items()}
            hips = hips[keep]

    J = c.J
    foot_rest_y = 0.5 * (float(c.jpos[J['LeftFoot']][1]) + float(c.jpos[J['RightFoot']][1]))
    toe_rest_y = 0.5 * (float(c.jpos[J['LeftToeBase']][1]) + float(c.jpos[J['RightToeBase']][1]))
    hips = hips.copy()
    # Center initial (x, z) at figure origin
    hips[:, 0] -= float(hips[0, 0])
    hips[:, 2] -= float(hips[0, 2])

    # Measure raw foot heights and calibrate baseline so planted stance foot sits cleanly at foot_rest_y
    min_fy = np.zeros(len(times), dtype=float)
    min_ty = np.zeros(len(times), dtype=float)
    raw_clip = (times, rots, hips)
    for f in range(len(times)):
        rig = mp._Rig(c, raw_clip, f)
        _, P = rig.fk(rig.loc0)
        min_fy[f] = min(float(P[J['LeftFoot']][1]), float(P[J['RightFoot']][1]))
        min_ty[f] = min(float(P[J['LeftToeBase']][1]), float(P[J['RightToeBase']][1]))

    # Baseline shift: align 15th-percentile planted foot height to foot_rest_y, then hard-floor every frame
    base_shift = foot_rest_y - float(np.percentile(min_fy, 15))
    hips[:, 1] += base_shift
    min_fy += base_shift
    min_ty += base_shift
    for f in range(len(times)):
        under = max(foot_rest_y * 0.88 - min_fy[f], toe_rest_y * 0.70 - min_ty[f], 0.0)
        if under > 0.0:
            hips[f, 1] += under

    if loop:
        # Remove net XZ drift before seamless loop-back wrap so character stays on station
        hips[:, 0] -= np.linspace(0.0, float(hips[-1, 0] - hips[0, 0]), len(times))
        hips[:, 2] -= np.linspace(0.0, float(hips[-1, 2] - hips[0, 2]), len(times))
        times, rots, hips = mp.loop_back((times, rots, hips), back_s)

    _TTM_CACHE[ck] = (times, rots, hips)
    return times.copy(), {k: v.copy() for k, v in rots.items()}, hips.copy()


# ====================================================================================================
# GROUP 1: GUARI RITUAL DUEL & DOUBLE DARK (1..7)
# ====================================================================================================
def guari_duel_guard(c, clip, cycle=2.2):
    """1. Athletic Moche warrior duel crouch: round buckler raised at chest/chin height (+0.32 m forward,
    owl boss facing -X outward), star mace-club poised at right shoulder height ready to strike."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = [-sd * 0.17 * k_h, p.P0[J['LeftFoot']][1],  0.18 * k_h]
    R_ft = [ sd * 0.19 * k_h, p.P0[J['RightFoot']][1], -0.18 * k_h]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        bob = 0.022 * math.sin(2.0 * a)
        weave = 0.028 * math.sin(a)
        p.rig.hips = hips0 + np.array([sd * weave * k_h, (-0.11 + bob) * k_h, 0.02 * math.cos(a) * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.15, 1.0], [sd * 0.40, 0.15, 1.0], keep_foot_level=0.85)
        p.turn(loc, 'Spine', mp._Ry(sd * 0.28) @ mp._Rx(0.14))
        p.turn(loc, 'Spine1', mp._Ry(sd * 0.14) @ mp._Rx(0.08))
        p.turn(loc, 'Head', mp._Ry(-sd * 0.38) @ mp._Rx(-0.08))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # LeftHand holds guari_round_shield (-X boss facing +Z enemy, -Y thumb UP, +Z fingers right across chest)
        L_pos = [-sd * 0.08 * k_arm, sp2[1] + (0.03 + 0.015 * math.sin(a)) * k_arm, sp2[2] + 0.32 * k_arm]
        XL = np.array([0.0, -0.08, -1.0])     # +X palm toward warrior's own chest -> -X shield boss faces +Z enemy!
        YL = np.array([0.0, -1.0, 0.08])      # -Y thumb UP -> +Y pinky DOWN!
        ZL = np.cross(XL, YL)
        p.grip_clamped(loc, 'Left', L_pos, YL, ZL, p.poleL(0.85, -0.75, -0.15))
        # RightHand poises guari_mace_club high beside right shoulder, flanged head (+Y) angled up and back-ready
        R_pos = [sd * 0.28 * k_arm, sp2[1] + (0.14 - 0.018 * math.cos(a)) * k_arm, sp2[2] + 0.06 * k_arm]
        YR = np.array([sd * 0.18, 0.92, -0.34])
        ZR = np.array([-sd * 0.30, 0.32, 0.89])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.95, -0.45, -0.35))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def guari_mace_strike(c, clip):
    """2. Step-in diagonal overhead-to-ribcage Moche mace-club smash (one-shot, Meshy TTM + weapon/shield solve)."""
    ttm = _load_ttm_grounded(c, 'guari_mace_strike', loop=False, trim_end=2.8)
    base = ttm if ttm is not None else clip
    times, rots, hips = base
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, base, 0)
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    out = tc._with_curls(c, rots.keys(), curlR, curlL)
    sm = lambda x: x * x * (3.0 - 2.0 * x)
    for f in range(len(times)):
        p = tc._Pose(c, base, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        u = float(times[f]) / dur
        # Guided mace arc layered over TTM whole-body step-in lunge so club clears skull and smashes diagonally!
        w_wind = sm(min(1.0, u / 0.28)) * (1.0 - sm(min(1.0, max(0.0, (u - 0.34) / 0.14))))
        w_smash = sm(min(1.0, max(0.0, (u - 0.28) / 0.18))) * (1.0 - sm(min(1.0, max(0.0, (u - 0.58) / 0.32))))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # Left shield tucks tight across sternum/ribs during the strike
        L_pos = [-sd * (0.10 + 0.06 * w_smash) * k_arm, sp2[1] - 0.02 * k_arm, sp2[2] + (0.30 - 0.06 * w_smash) * k_arm]
        XL = np.array([sd * 0.25 * w_smash, -0.08, -0.96])
        YL = np.array([0.0, -1.0, 0.08])
        p.grip_clamped(loc, 'Left', L_pos, YL, np.cross(XL, YL), p.poleL(0.85, -0.75, -0.2))
        # Right mace: guard -> high lateral windup clear of head -> diagonal smash across opponent's ribcage -> guard
        R_guard = np.array([sd * 0.26 * k_arm, sp2[1] + 0.12 * k_arm, sp2[2] + 0.10 * k_arm])
        R_wind  = np.array([sd * 0.34 * k_arm, sp2[1] + 0.38 * k_arm, sp2[2] - 0.06 * k_arm])
        R_hit   = np.array([-sd * 0.08 * k_arm, sp2[1] - 0.10 * k_arm, sp2[2] + 0.46 * k_arm])
        R_pos = R_guard * (1.0 - w_wind - w_smash) + R_wind * w_wind + R_hit * w_smash
        YR = (1.0 - w_wind - w_smash) * np.array([sd * 0.15, 0.90, -0.25]) \
             + w_wind * np.array([sd * 0.32, 0.78, -0.52]) \
             + w_smash * np.array([-sd * 0.62, -0.22, 0.75])
        ZR = (1.0 - w_smash) * np.array([0.0, 0.25, 0.96]) + w_smash * np.array([-sd * 0.55, -0.65, -0.52])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.95, -0.4, -0.3), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.96)
        tc._apply_curl(c, loc, curlL, 0.95)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


def guari_shield_block(c, clip):
    """3. Bracing knees and driving Left round buckler across sternum/brow height to deflect blow (one-shot)."""
    ttm = _load_ttm_grounded(c, 'guari_shield_block', loop=False, trim_end=2.4)
    base = ttm if ttm is not None else clip
    times, rots, hips = base
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, base, 0)
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    out = tc._with_curls(c, rots.keys(), curlR, curlL)
    sm = lambda x: x * x * (3.0 - 2.0 * x)
    for f in range(len(times)):
        p = tc._Pose(c, base, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        u = float(times[f]) / dur
        w_blk = sm(min(1.0, u / 0.22)) * (1.0 - sm(min(1.0, max(0.0, (u - 0.58) / 0.35))))
        shook = math.sin(math.pi * float(np.clip((u - 0.22) / 0.18, 0.0, 1.0))) * w_blk
        p.turn(loc, 'Spine', mp._Rx(0.08 * w_blk - 0.06 * shook) @ mp._Ry(-sd * 0.18 * w_blk))
        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        # Drive Left round shield up to sternum/brow height, angled 25 deg upward (-X boss facing up-and-forward!)
        L_guard = np.array([-sd * 0.10 * k_arm, sp2[1] + 0.02 * k_arm, sp2[2] + 0.30 * k_arm])
        L_high  = np.array([ sd * 0.02 * k_arm, 0.5 * (sp2[1] + hd[1]) + 0.04 * k_arm, sp2[2] + (0.36 - 0.04 * shook) * k_arm])
        L_pos = (1.0 - w_blk) * L_guard + w_blk * L_high
        XL = np.array([0.0, -0.42 * w_blk - 0.06, -0.90])   # -X faces +0.42 Y (up) and +0.90 Z (forward)!
        XL /= np.linalg.norm(XL)
        YL = np.array([-sd * 0.18 * w_blk, -0.90, 0.42 * w_blk])
        YL = YL - XL * XL.dot(YL)
        YL /= np.linalg.norm(YL)
        p.grip_clamped(loc, 'Left', L_pos, YL, np.cross(XL, YL), p.poleL(0.85, -0.65, 0.1))
        # Right mace poised low-back at ribs ready to counterstrike
        R_pos = [sd * 0.28 * k_arm, sp2[1] - 0.04 * k_arm, sp2[2] + 0.04 * k_arm]
        p.grip_clamped(loc, 'Right', R_pos, [sd * 0.20, 0.85, 0.48], [0.0, -0.48, 0.88], p.poleR(0.9, -0.6, -0.3))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.96)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


def guari_captive_kneel_bound(c, clip, cycle=4.2):
    """4. Defeated duel captive kneeling on both shins, torso bowed, both wrists bound behind small of back."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    P0 = p.P0
    thigh = float(np.linalg.norm(P0[J['LeftLeg']] - P0[J['LeftUpLeg']]))
    shin = float(np.linalg.norm(P0[J['LeftFoot']] - P0[J['LeftLeg']]))
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hy_k = 0.06 * k_h + thigh * 0.90
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        b = math.sin(a)
        p.rig.hips = np.array([0.0, hy_k + 0.005 * b * k_h, -0.05 * k_h], float)
        _, P = p.rig.fk(loc)
        for S, sgn in (('Left', -sd), ('Right', sd)):
            hip = P[J[S + 'UpLeg']]
            foot = np.array([hip[0] + sgn * 0.02 * k_h, 0.095 * k_h, hip[2] + 0.05 * k_h - shin * 0.94])
            p.rig.reach(loc, J[S + 'UpLeg'], J[S + 'Leg'], J[S + 'Foot'], foot, np.array([sgn * 0.12, -0.45, 1.0]))
        p.turn(loc, 'Spine', mp._Rx(0.14 + 0.02 * b))
        p.turn(loc, 'Spine1', mp._Rx(0.08))
        p.turn(loc, 'Head', mp._Ry(0.16 * math.sin(a * 0.5) * math.cos(a * 0.5)) @ mp._Rx(0.28 - 0.04 * b))
        if 'RightShoulder' in J:
            p.turn(loc, 'RightShoulder', mp._Ry(sd * 0.12))
        if 'LeftShoulder' in J:
            p.turn(loc, 'LeftShoulder', mp._Ry(-sd * 0.12))
        _, P = p.rig.fk(loc)
        sp = P[J['Spine']]
        # Both wrists bound closely together behind the lumbar/sacrum (clear outside back surface!)
        bind_pt = np.array([0.0, sp[1] - 0.05 * k_arm, sp[2] - 0.16 * k_arm])
        p.grip_clamped(loc, 'Right', bind_pt + np.array([ sd * 0.032 * k_arm,  0.010, 0.0]),
                       [-sd * 0.85, -0.45, -0.25], [0.0, -0.85, 0.52], np.array([ sd * 0.85, -0.20, -1.0]))
        p.grip_clamped(loc, 'Left',  bind_pt + np.array([-sd * 0.032 * k_arm, -0.010, -0.012]),
                       [-sd * 0.85,  0.45,  0.25], [0.0, -0.85, 0.52], np.array([-sd * 0.85, -0.20, -1.0]))
        tc._apply_curl(c, loc, curlR, 0.85)
        tc._apply_curl(c, loc, curlL, 0.85)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def double_dark_ramp_procession(c, clip):
    """5. Solemn measured ceremonial ascent walk up the huaca ramp, holding goblet/regalia at solar-plexus height."""
    times0, rots0, hips0 = clip
    # Slow walk cadence 1.45x for solemn ceremonial procession, with forward drift so write_anims records root_speed!
    times = times0 * 1.45
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips0[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    out = tc._with_curls(c, rots0.keys(), curlR, curlL)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        # Upright regal Moche priest-lord posture ascending ramp
        p.turn(loc, 'Spine', mp._Rx(-0.04))
        p.turn(loc, 'Spine1', mp._Rx(-0.03))
        p.turn(loc, 'Head', mp._Rx(-0.06))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # RightHand bears guari_double_dark_goblet upright at solar-plexus height, LeftHand accompanies beside it
        sol = np.array([0.0, sp2[1] - 0.10 * k_arm, sp2[2] + 0.30 * k_arm])
        p.grip_clamped(loc, 'Right', sol + np.array([ sd * 0.045 * k_arm, 0.0, 0.0]),
                       [0.0, 1.0, 0.0], [-sd * 0.70, 0.0, 0.71], p.poleR(0.85, -0.9, -0.2))
        p.grip_clamped(loc, 'Left',  sol + np.array([-sd * 0.085 * k_arm, -0.02 * k_arm, -0.01]),
                       [0.0, -1.0, 0.0], [sd * 0.70, 0.0, 0.71], p.poleL(0.85, -0.9, -0.2))
        tc._apply_curl(c, loc, curlR, 0.75)
        tc._apply_curl(c, loc, curlL, 0.65)
        p.rig.quats(loc, out)
        # Add 1.05 m/s linear forward progression so write_anims strips drift & writes exact root_speed!
        hs.append(hips0[f] + np.array([0.0, 0.0, 1.05 * k_h * float(times[f])]))
    return times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs)


def double_dark_present_offering(c, clip, cycle=4.2):
    """6. Extending both arms forward from chest to eye height presenting offering, then solemn bow."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [ext_w, lift_y, bow_rx]
    keys = [
        (0.0,     [0.0, 0.00,  0.02], ''),
        (T(0.28), [1.0, 0.24, -0.06], 'io'),
        (T(0.56), [0.9, 0.14,  0.34], 'io'),
        (T(0.74), [0.9, 0.14,  0.36], 'io'),
        (cycle,   [0.0, 0.00,  0.02], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ext_w, lift_y, bow = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -0.02 * max(0.0, bow) * k_h, -0.04 * max(0.0, bow) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Rx(bow * 0.58))
        p.turn(loc, 'Spine1', mp._Rx(bow * 0.42))
        p.turn(loc, 'Head', mp._Rx(bow * 0.55 - 0.12 * ext_w * (1.0 - max(0.0, bow))))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        y_off = sp2[1] + (-0.06 + lift_y) * k_arm
        z_off = sp2[2] + (0.28 + 0.18 * ext_w) * k_arm
        p.grip_clamped(loc, 'Right', [ sd * 0.08 * k_arm, y_off, z_off],
                       [0.0, 1.0, 0.0], [-sd * 0.65, 0.0, 0.76], p.poleR(0.85, -0.9, -0.2), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  [-sd * 0.08 * k_arm, y_off, z_off],
                       [0.0, -1.0, 0.0], [sd * 0.65, 0.0, 0.76], p.poleL(0.85, -0.9, -0.2), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.72)
        tc._apply_curl(c, loc, curlL, 0.72)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def double_dark_raise_goblet(c, clip, cycle=4.8):
    """7. Raising guari_double_dark_goblet high overhead in Right hand toward the eclipsed moons / Apu,
    tilting head back, then bringing goblet cleanly to the lips to drink (Meshy TTM + exact goblet/sip solve)."""
    ttm = _load_ttm_grounded(c, 'double_dark_raise_goblet', loop=True, back_s=0.45)
    base = ttm if ttm is not None else clip
    times, rots, hips = base
    dur = float(times[-1]) or cycle
    p0 = tc._Pose(c, base, 0)
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    out = tc._with_curls(c, rots.keys(), curlR, curlL)
    sm = lambda x: x * x * (3.0 - 2.0 * x)
    for f in range(len(times)):
        p = tc._Pose(c, base, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        u = float(times[f]) / dur
        # Phase A (0.12..0.48): high skyward lift toward eclipsed moons + reverent head tilt back
        w_sky = sm(min(1.0, max(0.0, (u - 0.10) / 0.18))) * (1.0 - sm(min(1.0, max(0.0, (u - 0.44) / 0.14))))
        # Phase B (0.54..0.82): bring goblet rim cleanly to mouth/lips to sip sacred wormwick tonic
        w_sip = sm(min(1.0, max(0.0, (u - 0.52) / 0.14))) * (1.0 - sm(min(1.0, max(0.0, (u - 0.78) / 0.14))))
        p.turn(loc, 'Spine1', mp._Rx(-0.12 * w_sky - 0.04 * w_sip))
        p.turn(loc, 'Head', mp._Rx(-0.42 * w_sky - 0.18 * w_sip))
        _, P = p.rig.fk(loc)
        sp2, hd = P[J['Spine2']], P[J['Head']]
        R_chest = np.array([sd * 0.06 * k_arm, sp2[1] - 0.06 * k_arm, sp2[2] + 0.30 * k_arm])
        R_sky   = np.array([sd * 0.10 * k_arm, hd[1] + 0.34 * k_arm,  hd[2] + 0.22 * k_arm])
        R_lips  = np.array([sd * 0.03 * k_arm, hd[1] - 0.08 * k_arm,  hd[2] + 0.22 * k_arm])
        R_pos = R_chest * max(0.0, 1.0 - w_sky - w_sip) + R_sky * w_sky + R_lips * w_sip
        tilt = 0.58 * w_sip
        YR = np.array([0.0, math.cos(tilt), -math.sin(tilt)])
        ZR = np.array([-sd * 0.65, math.sin(tilt) * 0.76, math.cos(tilt) * 0.76])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.7 + 0.5 * w_sky, -0.15), max_frac=0.96)
        # Left hand supports chest or opens in skyward invocation during w_sky
        L_pos = [-sd * (0.09 + 0.12 * w_sky) * k_arm, sp2[1] + (-0.08 + 0.26 * w_sky) * k_arm, sp2[2] + 0.26 * k_arm]
        p.grip_clamped(loc, 'Left', L_pos, [0.0, -1.0, 0.15], [sd * 0.65, 0.1, 0.75], p.poleL(0.85, -0.8, -0.2))
        tc._apply_curl(c, loc, curlR, 0.78)
        tc._apply_curl(c, loc, curlL, 0.55 * (1.0 - w_sky))
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


# ====================================================================================================
# GROUP 2: GUARI NUTARANA KHIPU RUNNERS & HIGHLAND CRAFTS / FIELDS (8..19)
# ====================================================================================================
def khipu_relay_run(c, clip):
    """8. High-altitude forward-leaning mountain runner stride, Left hand securing khipu/pouch at ribs,
    Right arm pumping dynamically."""
    times, rots, hips = clip
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlL = mp._curl(c, 'Left')
    out = tc._with_curls(c, rots.keys(), curlL)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        # High-altitude forward torso lean with level trail-scanning gaze
        p.turn(loc, 'Spine', mp._Rx(0.14))
        p.turn(loc, 'Spine1', mp._Rx(0.08))
        p.turn(loc, 'Head', mp._Rx(-0.18))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # LeftHand secures guari_khipu / runner's pouch snug against left lower ribs
        L_pos = [-sd * 0.13 * k_arm, sp2[1] - 0.14 * k_arm, sp2[2] + 0.21 * k_arm]
        p.grip_clamped(loc, 'Left', L_pos, [0.0, -1.0, 0.15], [sd * 0.85, 0.10, 0.52], p.poleL(0.85, -0.9, -0.35))
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(hips[f] + np.array([0.0, 0.0, 4.80 * k_h * float(times[f])]))
    return times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs)


def khipu_pouch_handover(c, clip, cycle=2.8):
    """9. Runner lunging forward extending Left hand at chest height to pass khipu pouch & clasping forearm."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    keys = [
        (0.0,     [0.00, 0.04], ''),
        (T(0.32), [1.00, 0.26], 'io'),
        (T(0.58), [1.00, 0.28], 'io'),
        (cycle,   [0.00, 0.04], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        w, lean = tc._k(keys, t)
        step_lift = 0.07 * math.sin(math.pi * min(1.0, max(0.0, (t / (0.32 * cycle))))) if t < 0.32 * cycle else (
                    0.07 * math.sin(math.pi * min(1.0, max(0.0, (t - 0.58 * cycle) / (0.42 * cycle)))) if t > 0.58 * cycle else 0.0)
        p.rig.hips = hips0 + np.array([0.0, -0.07 * w * k_h, 0.14 * w * k_h])
        L_ft = L_ft0 + np.array([0.0, step_lift * k_h, 0.24 * w * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft0, [-sd * 0.25, 0.2, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.85)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.6) @ mp._Ry(-sd * 0.14 * w))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.4))
        p.turn(loc, 'Head', mp._Ry(sd * 0.10 * w) @ mp._Rx(-0.12 * w))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # LeftHand extends khipu forward at chest height; RightHand reaches out in relay forearm clasp
        L_pos = [-sd * (0.12 - 0.07 * w) * k_arm, sp2[1] + (-0.12 + 0.10 * w) * k_arm, sp2[2] + (0.22 + 0.28 * w) * k_arm]
        R_pos = [ sd * (0.16 - 0.06 * w) * k_arm, sp2[1] + (-0.18 + 0.22 * w) * k_arm, sp2[2] + (0.16 + 0.30 * w) * k_arm]
        p.grip_clamped(loc, 'Left',  L_pos, [0.0, -1.0, 0.0], [0.0, 0.0, 1.0], p.poleL(0.8, -0.9, -0.2), max_frac=0.95)
        p.grip_clamped(loc, 'Right', R_pos, [-sd * 0.85, 0.35, 0.38], [0.0, -0.25, 0.96], p.poleR(0.8, -0.9, -0.2), max_frac=0.95)
        tc._apply_curl(c, loc, curlL, 0.88)
        tc._apply_curl(c, loc, curlR, 0.40 + 0.50 * w)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def khipu_tie_read(c, clip, cycle=3.8):
    """10. Standing holding guari_khipu main cord taut in Left hand at chest height while Right fingers
    pluck, slide down, and tie pendant cords, head & eyes tracking hands."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # Right fingers scan across 3 pendant cords and slide down 0.24 m reading syllable knots
        cord_x = math.sin(2.0 * math.pi * u)
        slide_dn = 0.5 * (1.0 - math.cos(2.0 * math.pi * 2.0 * u))
        knot_tw = math.sin(2.0 * math.pi * 6.0 * u)
        p.turn(loc, 'Spine', mp._Rx(0.08))
        p.turn(loc, 'Head', mp._Ry(-sd * 0.14 * cord_x) @ mp._Rx(0.32 + 0.14 * slide_dn))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # LeftHand holds guari_khipu main cord taut at chest height (on L with upright=[0,1,0], -Y grip is UP!)
        L_pos = [-sd * 0.11 * k_arm, sp2[1] - 0.02 * k_arm, sp2[2] + 0.32 * k_arm]
        p.grip_clamped(loc, 'Left', L_pos, [0.0, -1.0, 0.0], [sd * 0.86, 0.0, 0.50], p.poleL(0.85, -0.9, -0.2))
        # RightHand plucks along the primary cord and slides down the hanging dyed pendant cords
        R_pos = [
            L_pos[0] + sd * (0.11 + 0.06 * cord_x) * k_arm,
            L_pos[1] - (0.04 + 0.22 * slide_dn) * k_arm,
            L_pos[2] + 0.02 * k_arm,
        ]
        ZR = np.array([-sd * 0.65, 0.25 * knot_tw, 0.72])
        XR = np.array([-sd * 0.55, -0.68, -0.48])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.85, -0.95, -0.25))
        tc._apply_curl(c, loc, curlL, 0.92)
        tc._apply_curl(c, loc, curlR, 0.65 + 0.20 * abs(knot_tw))
        p.rig.quats(loc, out)
    return tc._done(p, times, out)


def weave_backstrap(c, clip, cycle=3.6):
    """11. Seated on low mat (hips.y ~ 0.16 m), legs extended forward, leaning hips/spine slightly back
    to tension the waist-strap while Right hand passes shuttle and both hands pull batten sword to waist."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [rx, lx, z_warp, lean_back]
    keys = [
        (0.0,     [ 0.26, -0.18, 0.44, -0.10], ''),
        (T(0.24), [-0.08, -0.24, 0.44, -0.12], 'io'),
        (T(0.38), [ 0.14, -0.14, 0.24, -0.24], 'in'),   # lean back against backstrap & beat weft tight to waist!
        (T(0.50), [ 0.14, -0.14, 0.42, -0.10], 'out'),
        (T(0.74), [ 0.26,  0.04, 0.44, -0.12], 'io'),
        (T(0.88), [ 0.14, -0.14, 0.24, -0.24], 'in'),
        (cycle,   [ 0.26, -0.18, 0.44, -0.10], 'io'),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        rx, lx, zw, lean_b = tc._k(keys, t)
        p.rig.hips = np.array([0.0, 0.165 * k_h, (0.04 * lean_b) * k_h], float)
        # Legs extended forward on weaving mat with soft natural knee bend
        L_ft = [-sd * 0.11 * k_h, 0.085 * k_h, 0.64 * k_h]
        R_ft = [ sd * 0.11 * k_h, 0.085 * k_h, 0.64 * k_h]
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.18, 0.85, 0.35], [sd * 0.18, 0.85, 0.35], keep_foot_level=0.3)
        p.turn(loc, 'Spine', mp._Rx(lean_b * 0.65))
        p.turn(loc, 'Spine1', mp._Rx(lean_b * 0.35 + 0.08))
        p.turn(loc, 'Head', mp._Rx(0.32 - 0.35 * lean_b))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        wy = sp2[1] - 0.14 * k_arm + 0.18 * (zw - 0.34) * k_arm
        wz = sp2[2] + zw * k_arm
        p.grip_clamped(loc, 'Right', [sd * rx * k_arm, wy, wz], [-sd, 0.0, 0.1], [0.0, -0.25, 0.96], p.poleR(0.9, -0.8, -0.3))
        p.grip_clamped(loc, 'Left',  [sd * lx * k_arm, wy, wz], [-sd, 0.0, -0.1], [0.0, -0.25, 0.96], p.poleL(0.9, -0.8, -0.3))
        tc._apply_curl(c, loc, curlR, 0.78)
        tc._apply_curl(c, loc, curlL, 0.78)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def walk_drop_spin(c, clip):
    """12. Walking steadily while Left hand holds wool distaff at shoulder height and Right hand drafts
    and flicks guari_drop_spindle at hip height."""
    times, rots, hips = clip
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    out = tc._with_curls(c, rots.keys(), curlR, curlL)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        a = 2.0 * math.pi * float(times[f]) / dur
        draft = 0.5 * (1.0 - math.cos(a))    # 0 near distaff -> 1 dropped down beside right hip spinning!
        flick = math.sin(2.0 * a)
        p.turn(loc, 'Head', mp._Rx(0.16) @ mp._Ry(-sd * 0.06))
        _, P = p.rig.fk(loc)
        shL, shR = P[J['LeftArm']], P[J['RightArm']]
        hy_d = float(hips[f, 1])
        # LeftHand holds cushion-wool roving/distaff poised near left shoulder
        L_pos = shL + np.array([-sd * 0.04 * k_arm, 0.04 * k_arm, 0.26 * k_arm])
        p.grip_clamped(loc, 'Left', L_pos, [0.0, -1.0, 0.1], [sd * 0.4, 0.1, 0.91], p.poleL(0.85, -0.9, -0.2))
        # RightHand drafts downward from chest to hip height & flicks pushka spindle upright
        R_hi = np.array([sd * 0.06 * k_arm, shR[1] - 0.10 * k_arm, shR[2] + 0.28 * k_arm])
        R_lo = np.array([sd * 0.20 * k_arm, hy_d - 0.04 * k_arm,   shR[2] + 0.22 * k_arm])
        R_pos = (1.0 - draft) * R_hi + draft * R_lo
        ZR = np.array([-sd * 0.45 + 0.25 * flick, 0.0, 0.88])
        p.grip_clamped(loc, 'Right', R_pos, [0.0, 1.0, 0.0], ZR, p.poleR(0.85, -0.9, -0.2))
        tc._apply_curl(c, loc, curlR, 0.72)
        tc._apply_curl(c, loc, curlL, 0.75)
        p.rig.quats(loc, out)
        hs.append(hips[f] + np.array([0.0, 0.0, 1.45 * k_h * float(times[f])]))
    return times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs)


def gourd_pyrography(c, clip, cycle=3.8):
    """13. Seated cradling gourd in Left hand on lap while Right hand makes fine controlled engraving
    strokes + dips hot needle into glowing charcoal brazier."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right', 'trigger')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 0.0..0.72: fine burning strokes on gourd; 0.72..1.0: dip needle into brazier at right side
        dip = math.sin(math.pi * float(np.clip((u - 0.70) / 0.30, 0.0, 1.0))) ** 1.5
        stroke = math.sin(2.0 * math.pi * 5.0 * u) * (1.0 - dip)
        p.turn(loc, 'Spine', mp._Rx(0.18) @ mp._Ry(sd * 0.12 * dip))
        p.turn(loc, 'Spine1', mp._Rx(0.10))
        p.turn(loc, 'Head', mp._Ry(sd * 0.22 * dip) @ mp._Rx(0.42 - 0.06 * dip))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        gourd = np.array([-sd * 0.04 * k_arm, sp2[1] - 0.24 * k_arm, sp2[2] + 0.32 * k_arm])
        brazier = np.array([sd * 0.28 * k_arm, sp2[1] - 0.30 * k_arm, sp2[2] + 0.34 * k_arm])
        # LeftHand cradles gourd tilted gently up toward eyes
        p.grip_clamped(loc, 'Left', gourd, [-sd * 0.35, -0.88, -0.30], [sd * 0.65, -0.35, 0.67], p.poleL(0.85, -0.95, -0.2))
        R_work = gourd + np.array([sd * (0.09 + 0.018 * stroke) * k_arm, (0.05 + 0.012 * math.cos(10 * u)) * k_arm, 0.02 * k_arm])
        R_pos = (1.0 - dip) * R_work + dip * brazier
        p.grip_clamped(loc, 'Right', R_pos, [-sd * 0.55, -0.65, 0.52], [-sd * 0.30, 0.52, 0.80], p.poleR(0.85, -0.95, -0.2))
        tc._apply_curl(c, loc, curlL, 0.76)
        tc._apply_curl(c, loc, curlR, 0.75)
        p.rig.quats(loc, out)
    return tc._done(p, times, out)


def smelt_blowpipe(c, clip, cycle=3.4):
    """14. Crouched beside Qoripata huayra silver furnace: both hands grip guari_smelting_blowpipe from
    lips angled 28 deg down into the furnace tuyere, rhythmic deep chest inhalation & steady blowing."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = [-sd * 0.16 * k_h, p.P0[J['LeftFoot']][1],  0.10 * k_h]
    R_ft = [ sd * 0.16 * k_h, p.P0[J['RightFoot']][1], -0.06 * k_h]
    pitch_28 = math.radians(28.0)
    u_tube = np.array([0.0, -math.sin(pitch_28), math.cos(pitch_28)], float)  # +Y of blowpipe: 28 deg down & forward!
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # 0.0..0.24: draw mouthpiece 4 cm off lips for deep highland chest inhale; 0.24..1.0: steady blow into tuyere
        inhale = math.sin(math.pi * min(1.0, u / 0.24)) ** 1.4 if u < 0.24 else 0.0
        blow_chest = 0.03 * (1.0 - (u - 0.24) / 0.76) if u >= 0.24 else 0.05 * inhale
        p.rig.hips = np.array([0.0, (0.56 + 0.015 * inhale) * k_h, -0.08 * k_h], float)
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.40, 0.25, 1.0], [sd * 0.40, 0.25, 1.0], keep_foot_level=0.85)
        p.turn(loc, 'Spine', mp._Rx(0.24 - 0.05 * inhale))
        p.turn(loc, 'Spine1', mp._Rx(0.10 - blow_chest))
        p.turn(loc, 'Head', mp._Rx(0.14 - 0.06 * inhale))
        _, P = p.rig.fk(loc)
        hd = P[J['Head']]
        # Mouthpiece is at -0.18 m along blowpipe +Y -> placing RightHand at lips + 0.18 * u_tube puts mouthpiece on lips!
        lips = hd + np.array([0.0, 0.005 * k_arm, (0.145 + 0.040 * inhale) * k_arm])
        R_grip = lips + u_tube * (0.18 * k_arm)
        L_grip = R_grip + u_tube * (0.36 * k_arm)
        p.grip_clamped(loc, 'Right', R_grip, u_tube, [-sd * 0.85, -0.25, -0.45], p.poleR(0.85, -0.9, -0.25))
        p.reach_clamped(loc, 'Left', L_grip, p.poleL(0.85, -0.9, -0.25))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def plaster_paint_frieze(c, clip, cycle=3.8):
    """15. Standing before huaca wall: Left hand holds pigment bowl at waist while Right hand sweeps
    broad plaster/frieze strokes from waist to overhead height (1.10-1.78 m)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [rx, ry_h, rz_a, dip_w]
    keys = [
        (0.0,     [-0.06, 1.04, 0.30, 1.0], ''),    # dip brush into waist pigment bowl
        (T(0.20), [-0.14, 1.14, 0.48, 0.0], 'io'),  # start low stroke on frieze wall
        (T(0.52), [ 0.18, 1.74, 0.46, 0.0], 'io'),  # sweep broad arc up to overhead frieze band
        (T(0.78), [ 0.22, 1.44, 0.48, 0.0], 'io'),  # horizontal detail pass
        (cycle,   [-0.06, 1.04, 0.30, 1.0], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        rx, ry_h, rz_a, dip_w = tc._k(keys, t)
        hi_w = max(0.0, (ry_h - 1.25) / 0.50)
        p.rig.hips = hips0 + np.array([sd * 0.03 * rx * k_h, 0.02 * hi_w * k_h, 0.03 * (1.0 - dip_w) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(-sd * 0.12 * rx) @ mp._Rx(-0.08 * hi_w + 0.06 * dip_w))
        p.turn(loc, 'Head', mp._Ry(-sd * 0.18 * rx) @ mp._Rx(-0.34 * hi_w + 0.24 * dip_w))
        # LeftHand holds lime/cochineal bowl steady in front of waist
        L_pos = [-sd * 0.12 * k_arm, 1.00 * k_h, 0.28 * k_arm]
        XL = np.array([0.0, 1.0, 0.0])
        ZL = np.array([sd * 0.35, 0.0, 0.94])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL, XL), ZL, p.poleL(0.8, -0.9, -0.25))
        R_pos = [sd * rx * k_arm, ry_h * k_h, rz_a * k_arm]
        YR = np.array([0.0, 0.55 + 0.35 * hi_w, 0.75 - 0.25 * dip_w])
        ZR = np.array([0.0, -0.35 * dip_w, 1.0])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.7 + 0.3 * hi_w, -0.2), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.85)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def foot_plough_dig(c, clip, cycle=3.4):
    """16. Andean chakitaqlla foot-ploughing: gripping guari_foot_plough shaft at chest/waist height,
    lifting Left foot onto the lower stirrup peg (y=0.26 m), driving weight down to sink the share,
    then leaning back 25 deg to lever the turf clod up!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [peg_w, sink_d, lever_rad, hip_z]
    # 0.0..0.28: raise Left foot onto takillpu stirrup peg (y=0.26 m)
    # 0.28..0.52: stomp weight down sinking share 0.14 m into terrace turf
    # 0.52..0.82: plant Left foot & lean torso/hips back 25 deg (-0.44 rad) levering clod up!
    keys = [
        (0.0,     [0.0, 0.00,  0.06,  0.00], ''),
        (T(0.25), [1.0, 0.00,  0.10,  0.04], 'io'),
        (T(0.46), [1.0, 0.14,  0.18,  0.08], 'in'),
        (T(0.74), [0.0, 0.06, -0.44, -0.16], 'io'),
        (cycle,   [0.0, 0.00,  0.06,  0.00], 'io'),
    ]
    R_ft0 = p.P0[J['RightFoot']].copy()
    R_ft0[0] += sd * 0.04 * k_h
    R_ft0[2] -= 0.08 * k_h
    L_ft_ground = p.P0[J['LeftFoot']].copy()
    L_ft_ground[2] -= 0.02 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        peg_w, sink_d, tilt_sh, hz = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, (-0.08 * sink_d / 0.14 - 0.05 * max(0.0, -tilt_sh)) * k_h, hz * k_h])
        # Plough pivot near soil entry [0, 0.02, +0.36]; +Y shaft tilts back toward farmer during levering!
        pivot = np.array([0.0, (0.04 - sink_d) * k_h, 0.36 * k_h], float)
        u_sh = np.array([0.0, math.cos(tilt_sh), math.sin(tilt_sh)], float)   # tilt_sh < 0 -> top tilts -Z toward farmer!
        # Left foot-peg stirrup on guari_foot_plough sits ~0.35 m above share tip -> y ~ 0.26 m before sink!
        peg_pt = pivot + u_sh * (0.24 * k_h) + np.array([-sd * 0.10 * k_h, 0.02 * k_h, -0.02 * k_h])
        L_ft = (1.0 - peg_w) * L_ft_ground + peg_w * peg_pt
        _solve_legs_to(p, loc, L_ft, R_ft0, [-sd * 0.28, 0.35, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.80)

        spine_rx = 0.28 * max(0.0, tilt_sh) + 0.62 * min(0.0, tilt_sh)   # leans back ~25 deg when tilt_sh = -0.44!
        p.turn(loc, 'Spine', mp._Rx(spine_rx * 0.60))
        p.turn(loc, 'Spine1', mp._Rx(spine_rx * 0.40))
        p.turn(loc, 'Head', mp._Rx(0.28 - 0.35 * spine_rx))

        # RightHand grips [0,0,0] (~1.02 m above share tip); LeftHand grips upper shaft (+0.38 m along u_sh)
        R_grip = pivot + u_sh * (0.96 * k_h) + np.array([sd * 0.03 * k_arm, 0.0, 0.0])
        L_grip = R_grip + u_sh * (0.38 * k_arm)
        Z_fwd = np.array([0.0, -math.sin(tilt_sh), math.cos(tilt_sh)])
        p.grip_clamped(loc, 'Right', R_grip, u_sh, Z_fwd, p.poleR(0.85, -0.85, -0.25), max_frac=0.95)
        p.reach_clamped(loc, 'Left', L_grip, p.poleL(0.85, -0.85, -0.25), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def stomp_chuno(c, clip, cycle=1.8):
    """17. Barefoot high-knee alternating pressing/treading of freeze-dried chuno roots on drying mat (y=0)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        sL = max(0.0, math.sin(a)) ** 1.3
        sR = max(0.0, -math.sin(a)) ** 1.3
        press = 1.0 - max(sL, sR)
        # Weight shifts cleanly over the pressing foot while opposite knee lifts high & stomps straight down onto mat!
        sway_x = sd * 0.045 * (sL - sR) * k_h
        p.rig.hips = hips0 + np.array([sway_x, (-0.045 * press + 0.015 * max(sL, sR)) * k_h, 0.0])
        L_ft = L_ft0 + np.array([0.0, 0.24 * sL * k_h, 0.07 * sL * k_h])
        R_ft = R_ft0 + np.array([0.0, 0.24 * sR * k_h, 0.07 * sR * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.22, 0.45, 1.0], [sd * 0.22, 0.45, 1.0], keep_foot_level=0.92)
        p.turn(loc, 'Spine', _Rz(-sd * 0.06 * (sL - sR)) @ mp._Rx(0.10 + 0.04 * press))
        p.turn(loc, 'Head', mp._Rx(0.36))
        _, P = p.rig.fk(loc)
        hp = P[J['Hips']]
        # Hands braced akimbo on iliac crests / hips
        p.grip_clamped(loc, 'Right', [ sd * 0.17 * k_arm, hp[1] + 0.05 * k_arm, hp[2] + 0.03 * k_arm],
                       [0.0, -0.25, 0.96], [-sd * 0.35, -0.92, -0.15], np.array([ sd * 1.0, -0.2, -0.35]))
        p.grip_clamped(loc, 'Left',  [-sd * 0.17 * k_arm, hp[1] + 0.05 * k_arm, hp[2] + 0.03 * k_arm],
                       [0.0,  0.25, -0.96], [sd * 0.35, -0.92, -0.15], np.array([-sd * 1.0, -0.2, -0.35]))
        tc._apply_curl(c, loc, curlR, 0.55)
        tc._apply_curl(c, loc, curlL, 0.55)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def walk_tumpline(c, clip):
    """18. Mountain porter leaning torso forward 28 deg, both hands raised to temples/forehead gripping
    the woven tumpline strap bearing a heavy back load."""
    times0, rots0, hips0 = clip
    times = times0 * 1.25
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips0[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    out = tc._with_curls(c, rots0.keys(), curlR, curlL)
    lean_28 = math.radians(28.0)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        p.turn(loc, 'Spine', mp._Rx(lean_28 * 0.58))
        p.turn(loc, 'Spine1', mp._Rx(lean_28 * 0.42))
        p.turn(loc, 'Head', mp._Rx(-lean_28 * 0.52))
        _, P = p.rig.fk(loc)
        hd = P[J['Head']]
        # Both hands raised beside the temples gripping the woven forehead tumpline strap!
        for S, sgn in (('Right', sd), ('Left', -sd)):
            T_tmp = hd + np.array([sgn * 0.115 * k_arm, 0.075 * k_arm, 0.045 * k_arm])
            X_in = np.array([-sgn * 0.92, -0.20, -0.34])
            Z_up = np.array([0.0, 0.86, -0.50])
            pole = np.array([sgn * 0.85, -0.45, 0.65])
            p.grip_clamped(loc, S, T_tmp, np.cross(Z_up, X_in), Z_up, pole, max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.88)
        tc._apply_curl(c, loc, curlL, 0.88)
        p.rig.quats(loc, out)
        hs.append(hips0[f] + np.array([0.0, -0.02 * k_h, 1.25 * k_h * float(times[f])]))
    return times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs)


def lead_llama_string(c, clip):
    """19. Highland stride with Right arm extended back-and-sideways at hip/chest height holding llama
    halter lead rope, glancing back periodically."""
    times, rots, hips = clip
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    k_h = float(np.mean(hips[:, 1])) / 0.942
    k_arm = p0.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right')
    out = tc._with_curls(c, rots.keys(), curlR)
    hs = []
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd, J = p.sd, p.J
        ph = 2.0 * math.pi * float(times[f]) / dur
        look = max(0.0, math.sin(ph)) ** 2
        p.turn(loc, 'Spine', mp._Ry(sd * 0.12))
        p.turn(loc, 'Head', mp._Ry(sd * 0.50 * look) @ mp._Rx(-0.04 * look))
        _, P = p.rig.fk(loc)
        sh = P[J['RightArm']]
        # Llama head sits near chest/shoulder height (~1.15 m): Right arm reaches back & sideways at hip/chest height!
        T_hand = sh + np.array([sd * 0.19 * k_arm, -0.34 * k_arm, -0.26 * k_arm])
        Y_back = np.array([sd * 0.12, 0.12, -0.98])
        Z_down = np.array([0.0, -0.98, -0.14])
        p.grip_clamped(loc, 'Right', T_hand, Y_back, Z_down, np.array([sd * 0.80, -0.30, 0.80]))
        tc._apply_curl(c, loc, curlR, 0.92)
        p.rig.quats(loc, out)
        hs.append(hips[f] + np.array([0.0, 0.0, 1.50 * k_h * float(times[f])]))
    return times, {nm: np.array(v) for nm, v in out.items()}, np.array(hs)


# ====================================================================================================
# GROUP 3: HILL TALEI FORGES, SEERS, SPORTS & FLOCKS (20..27)
# ====================================================================================================
def forge_pump_bellows(c, clip, cycle=2.2):
    """20. Standing beside burdinola bloomery bellows, pumping lever arm smoothly from shoulder height
    (1.42 m) down to waist height (0.92 m) with rhythmic knee bend."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.08 * k_h
    R_ft0[2] -= 0.08 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        down = 0.5 * (1.0 - math.cos(a))    # 0 at top (1.42 m) -> 1 at bottom (0.92 m)
        p.rig.hips = hips0 + np.array([0.0, -0.10 * down * k_h, -0.03 * down * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.15, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.9)
        lean = -0.04 + 0.24 * down
        p.turn(loc, 'Spine', mp._Rx(lean * 0.60))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.40))
        p.turn(loc, 'Head', mp._Rx(0.10 + 0.12 * down - 0.14 * (1.0 - down)))
        y_bar = (1.42 - 0.50 * down) * k_h
        z_bar = (0.36 + 0.06 * math.sin(a)) * k_arm
        p.grip_clamped(loc, 'Right', [ sd * 0.12 * k_arm, y_bar, z_bar], [-sd, 0.0, 0.0], [0.0, -0.25, 0.96], p.poleR(0.85, -0.8, -0.25), max_frac=0.96)
        p.grip_clamped(loc, 'Left',  [-sd * 0.12 * k_arm, y_bar, z_bar], [-sd, 0.0, 0.0], [0.0, -0.25, 0.96], p.poleL(0.85, -0.8, -0.25), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def forge_quench_tongs(c, clip, cycle=4.0):
    """21. Lifting glowing iron bar from anvil height (0.82 m) with two-hand tongs, plunging downward
    into quench trough (0.48 m), holding through steam hiss, then lifting to inspect temper."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [yaw, h_drop, lean, y_h, z_a, pitch_tongs]
    keys = [
        (0.0,     [-0.22, 0.04, 0.18, 0.84, 0.42,  0.15], ''),    # grasp glowing bar on anvil (0.82 m)
        (T(0.22), [ 0.25, 0.18, 0.38, 0.50, 0.40,  0.95], 'in'),  # plunge downward into quench trough (0.48 m)!
        (T(0.50), [ 0.26, 0.19, 0.36, 0.48, 0.39,  1.00], ''),    # hold steady through boiling steam hiss
        (T(0.76), [ 0.04, 0.00, 0.02, 1.24, 0.36, -0.25], 'io'),  # lift to chest/eye height & inspect temper
        (cycle,   [-0.22, 0.04, 0.18, 0.84, 0.42,  0.15], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        yaw, h_drop, lean, y_h, z_a, pt = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.04 * h_drop * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.28, 0.15, 1.0], [sd * 0.28, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.62) @ mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.38) @ mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Ry(sd * yaw * 0.45) @ mp._Rx(0.24 + 0.25 * lean - 0.22 * max(0.0, y_h - 1.0)))
        ca, sa = math.cos(yaw * 0.6), math.sin(yaw * 0.6)
        R_pos = np.array([sd * (-0.28 * sa + 0.04) * k_arm, y_h * k_h, z_a * ca * k_arm], float)
        YT = np.array([-sd * 0.35 * sa, -math.sin(pt), math.cos(pt) * ca])
        Yn = YT / np.linalg.norm(YT)
        ZT = np.array([0.0, -math.cos(pt), -math.sin(pt)])
        p.grip_clamped(loc, 'Right', R_pos, Yn, ZT, p.poleR(0.85, -0.85, -0.25))
        p.reach_clamped(loc, 'Left', R_pos - Yn * (0.12 * k_arm) + np.array([-sd * 0.04 * k_arm, 0.0, 0.0]), p.poleL(0.85, -0.85, -0.25))
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def seer_lituus_sky(c, clip, cycle=4.8):
    """22. Hill Talei Siarak seer holding htalei_bronze_liver in open Left palm at chest height while
    sweeping htalei_seer_lituus in Right hand across the sky dome to mark the 16 houses and pointing
    sharply upward at a lightning strike."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR)
    T = lambda f: f * cycle
    # [rx, ry_off, rz, staff_pitch, head_rx, head_yaw]
    keys = [
        (0.0,     [ 0.14, -0.02, 0.30, 0.35,  0.34,  0.18], ''),    # consult bronze liver in left palm
        (T(0.26), [-0.20,  0.28, 0.36, 0.95, -0.36,  0.28], 'io'),  # sweep lituus left across sky dome
        (T(0.54), [ 0.28,  0.32, 0.36, 1.00, -0.40, -0.28], 'io'),  # sweep lituus right marking 16 houses
        (T(0.72), [ 0.18,  0.44, 0.28, 1.28, -0.52, -0.16], 'out'), # point sharply upward at lightning strike!
        (T(0.84), [ 0.18,  0.43, 0.28, 1.26, -0.50, -0.16], ''),
        (cycle,   [ 0.14, -0.02, 0.30, 0.35,  0.34,  0.18], 'io'),
    ]
    for t in times:
        loc = list(p.rig.loc0)
        rx, ry_o, rz, sp_a, h_rx, h_yaw = tc._k(keys, t)
        sky_w = max(0.0, -h_rx / 0.50)
        p.turn(loc, 'Spine', mp._Ry(sd * h_yaw * 0.35) @ mp._Rx(-0.08 * sky_w + 0.05 * (1.0 - sky_w)))
        p.turn(loc, 'Spine1', mp._Rx(-0.06 * sky_w))
        p.turn(loc, 'Head', mp._Ry(sd * h_yaw) @ mp._Rx(h_rx))
        _, P = p.rig.fk(loc)
        sp2 = P[J['Spine2']]
        # LeftHand open-palm flat (+X straight UP!) bearing htalei_bronze_liver at chest height
        L_pos = [-sd * 0.13 * k_arm, sp2[1] - 0.06 * k_arm, sp2[2] + 0.30 * k_arm]
        XL = np.array([0.0, 1.0, 0.0])
        ZL = np.array([sd * 0.28, 0.0, 0.96])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL, XL), ZL, p.poleL(0.80, -0.95, -0.2))
        # RightHand sweeps htalei_seer_lituus (+Y spiral crook) across sky & points sharply at strike
        R_pos = [sd * rx * k_arm, sp2[1] + ry_o * k_arm, sp2[2] + rz * k_arm]
        YR = np.array([sd * rx * 0.35, math.sin(sp_a), math.cos(sp_a)])
        ZR = np.array([0.0, -math.cos(sp_a), math.sin(sp_a)])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.90, -0.6 + 0.35 * sky_w, -0.2), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.94)
        p.rig.quats(loc, out)
    return tc._done(p, times, out)


def sport_stone_lift(c, clip, cycle=4.8):
    """23. Basque harrijasotzaile rural stone-lifting: deep wide-stance squat to knee height (hips.y ~ 0.50 m),
    clasping heavy stone against thighs/sternum, explosive hip-drive lift to chest height, and rolling onto
    right shoulder (Meshy TTM + exact grounded wide-squat & stone-cradle IK)."""
    ttm = _load_ttm_grounded(c, 'sport_stone_lift', loop=True, back_s=0.48)
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [hips_y_f, spine_rx, stone_x, stone_y_f, stone_z, sh_roll]
    keys = [
        (0.0,     [0.96,  0.10, 0.00, 0.92, 0.28, 0.0], ''),    # set wide stance
        (T(0.22), [0.52,  0.52, 0.00, 0.34, 0.34, 0.0], 'io'),  # deep squat (hips=0.50m) wrapping arms round stone!
        (T(0.42), [0.76,  0.18, 0.00, 0.86, 0.26, 0.0], 'in'),  # lap stone onto thighs/stomach
        (T(0.58), [1.00, -0.22, 0.04, 1.25, 0.22, 0.3], 'out'), # explosive hip-drive hoist to chest height (1.25m)!
        (T(0.74), [0.99, -0.14, 0.18, 1.46, 0.08, 1.0], 'io'),  # roll stone onto right shoulder & proud hold!
        (T(0.86), [0.64,  0.36, 0.04, 0.56, 0.32, 0.0], 'in'),  # controlled lower
        (cycle,   [0.96,  0.10, 0.00, 0.92, 0.28, 0.0], 'io'),
    ]
    # Sample subtle torso/head organic nuance from TTM when present while locking wide sumo feet 100% to y=0!
    L_ft = [-sd * 0.23 * k_h, p.P0[J['LeftFoot']][1],  0.04 * k_h]
    R_ft = [ sd * 0.23 * k_h, p.P0[J['RightFoot']][1], 0.02 * k_h]
    hs = []
    for i_t, t in enumerate(times):
        loc = list(p.rig.loc0)
        hy_f, sp_rx, sx, sy_f, sz, sh_r = tc._k(keys, t)
        ttm_yaw = 0.0
        if ttm is not None:
            tf = min(len(ttm[0]) - 1, int(round((t / cycle) * (len(ttm[0]) - 1))))
            ttm_yaw = 0.06 * math.sin(2.0 * math.pi * tf / max(1, len(ttm[0])))
        p.rig.hips = np.array([sd * 0.03 * sh_r * k_h, hy_f * 0.942 * k_h, (-0.08 * max(0.0, sp_rx) + 0.04 * max(0.0, -sp_rx)) * k_h], float)
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.72, 0.15, 1.0], [sd * 0.72, 0.15, 1.0], keep_foot_level=0.92)
        p.turn(loc, 'Spine', mp._Ry(sd * (-0.16 * sh_r + ttm_yaw)) @ mp._Rx(sp_rx * 0.58))
        p.turn(loc, 'Spine1', _Rz(sd * 0.10 * sh_r) @ mp._Rx(sp_rx * 0.42))
        p.turn(loc, 'Head', mp._Ry(sd * 0.12 * sh_r) @ mp._Rx(-0.35 * sp_rx - 0.10 * sh_r))
        # Both arms bear-hug / cradle the r=0.17m lifting stone from shin -> chest -> right shoulder!
        stone_c = np.array([sd * sx * k_arm, sy_f * k_h, sz * k_arm], float)
        R_pos = stone_c + np.array([ sd * 0.14 * k_arm, (-0.05 + 0.03 * sh_r) * k_arm, 0.08 * k_arm])
        L_pos = stone_c + np.array([-sd * (0.14 - 0.06 * sh_r) * k_arm, (0.02 + 0.04 * sh_r) * k_arm, 0.10 * k_arm])
        XR = np.array([-sd * 0.75, 0.45, -0.48])
        ZR = np.array([-sd * 0.45, 0.25, 0.85])
        XL = np.array([ sd * 0.75, 0.45, -0.48])
        ZL = np.array([ sd * 0.45, 0.25, 0.85])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.95, -0.7, -0.2), max_frac=0.96)
        p.grip_clamped(loc, 'Left',  L_pos, np.cross(ZL, XL), ZL, p.poleL(0.95, -0.7, -0.2), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.65)
        tc._apply_curl(c, loc, curlL, 0.65)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def txalaparta_play(c, clip, cycle=1.6):
    """24. Standing in slight athletic bend before 0.85 m planks, holding vertical makila batons in
    BOTH R and L hands at chest/waist height, crisp alternating polyrhythmic vertical forearm strikes
    (0.22 m vertical travel)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.04 * k_h
    R_ft0[0] += sd * 0.04 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        # Basque ttakun syncopated polyrhythm: 2 crisp R strikes (u=0.12, 0.58) & 2 crisp L strikes (u=0.32, 0.80)
        hitR = max(math.exp(-(((u - 0.12) % 1.0) / 0.065) ** 2), math.exp(-(((u - 0.58) % 1.0) / 0.065) ** 2))
        hitL = max(math.exp(-(((u - 0.32) % 1.0) / 0.065) ** 2), math.exp(-(((u - 0.80) % 1.0) / 0.065) ** 2))
        bounce = 0.018 * (hitR + hitL)
        p.rig.hips = hips0 + np.array([sd * 0.018 * (hitR - hitL) * k_h, (-0.05 - bounce) * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.30, 0.15, 1.0], [sd * 0.30, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(sd * 0.05 * (hitL - hitR)) @ mp._Rx(0.16 + 0.03 * max(hitR, hitL)))
        p.turn(loc, 'Head', mp._Ry(sd * 0.08 * (hitL - hitR)) @ mp._Rx(0.32))
        # Baton +Y (0.43 m long) points downward & slightly forward onto 0.85 m plank!
        # Grip height travels 0.22 m vertically: 1.28 * k_h lifted -> 1.06 * k_h at strike (tip at 0.85 m plank)!
        yR = (1.28 - 0.22 * hitR) * k_h
        yL = (1.28 - 0.22 * hitL) * k_h
        zR = (0.38 + 0.03 * math.sin(2.0 * math.pi * u)) * k_arm
        zL = (0.38 - 0.03 * math.sin(2.0 * math.pi * u)) * k_arm
        # Both R and L batons have striker tip along +Y: inward palms + downward striker angles onto planks!
        XR = np.array([-sd, 0.0, 0.0])
        YR = np.array([0.0, -0.64, 0.77])
        XL = np.array([sd, 0.0, 0.0])
        YL = np.array([0.0, -0.86, 0.51])
        p.grip_clamped(loc, 'Right', [ sd * 0.14 * k_arm, yR, zR], YR, np.cross(XR, YR), p.poleR(0.85, -0.9, -0.25))
        p.grip_clamped(loc, 'Left',  [-sd * 0.14 * k_arm, yL, zL], YL, np.cross(XL, YL), p.poleL(0.85, -0.9, -0.25))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def pelota_wall_strike(c, clip, cycle=2.6):
    """25. Agile Basque pilota side-step split-stance, winding Right arm back and whipping open-palm
    handball strike forward at waist/chest height toward gable wall, tracking rebound."""
    ttm = _load_ttm_grounded(c, 'pelota_wall_strike', loop=True, back_s=0.40)
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlL)
    T = lambda f: f * cycle
    # [step_x, h_drop, yaw, rx, ry_h, rz, follow_w]
    keys = [
        (0.0,     [0.00, 0.08, -0.10,  0.22, 1.02,  0.24, 0.0], ''),    # athletic ready split-stance
        (T(0.28), [0.14, 0.16,  0.68,  0.38, 0.90, -0.24, 0.0], 'io'),  # side-step & deep right-arm windup behind hip!
        (T(0.44), [0.10, 0.12, -0.48,  0.04, 1.16,  0.50, 0.6], 'in'),  # whip open-palm strike forward at chest/waist!
        (T(0.58), [0.06, 0.08, -0.62, -0.22, 1.38,  0.38, 1.0], 'out'), # crisp follow-through across left shoulder
        (T(0.80), [0.02, 0.06, -0.18,  0.16, 1.12,  0.28, 0.2], 'io'),  # track rebound high off gable wall
        (cycle,   [0.00, 0.08, -0.10,  0.22, 1.02,  0.24, 0.0], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.12 * k_h
    R_ft0[2] -= 0.10 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        sx, h_drop, yaw, rx, ry_h, rz, fw = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([sd * sx * k_h, -h_drop * k_h, 0.04 * fw * k_h])
        R_lift = 0.06 * math.sin(math.pi * min(1.0, t / (0.28 * cycle))) if t < 0.28 * cycle else 0.0
        R_ft = R_ft0 + np.array([sd * (0.08 + sx) * k_h, R_lift * k_h, 0.0])
        L_ft = L_ft0 + np.array([-sd * 0.06 * k_h, 0.0, 0.04 * fw * k_h])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.35, 0.15, 1.0], [sd * 0.40, 0.15, 1.0], keep_foot_level=0.88)
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.58) @ mp._Rx(0.14))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.42) @ mp._Rx(0.08))
        p.turn(loc, 'Head', mp._Ry(-sd * yaw * 0.65) @ mp._Rx(-0.18 - 0.14 * fw))
        # Open right palm (+X forward at impact!) whipping pelota ball toward gable wall
        R_pos = [sd * rx * k_arm, ry_h * k_h, rz * k_arm]
        XR = np.array([-sd * 0.35 * yaw, 0.25 * fw, 0.92])
        ZR = np.array([-sd * 0.25, 0.94, -0.22 * fw])
        p.grip_clamped(loc, 'Right', R_pos, np.cross(ZR, XR), ZR, p.poleR(0.95, -0.65, -0.25), max_frac=0.96)
        # Left counterbalance arm
        L_pos = [-sd * (0.22 + 0.10 * max(0.0, yaw)) * k_arm, (1.12 - 0.10 * fw) * k_h, (0.28 - 0.16 * fw) * k_arm]
        p.reach_clamped(loc, 'Left', L_pos, p.poleL(0.85, -0.8, -0.2))
        tc._apply_curl(c, loc, curlL, 0.45)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def banquet_recline_toast(c, clip, cycle=4.8):
    """26. Reclining sideways on Etruscan tomb-banquet kline couch at hips.y ~ 0.48 m propped on Left
    elbow, legs draped lazily along couch, raising drinking vessel in Right hand in a toast and sipping."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right', 'wide'), mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [toast_w, sip_w, head_nod]
    keys = [
        (0.0,     [0.0, 0.0,  0.04], ''),
        (T(0.28), [1.0, 0.0, -0.14], 'io'),   # raise cup forward & up in warm banquet toast!
        (T(0.42), [0.9, 0.0,  0.08], 'io'),   # genial toast nod
        (T(0.66), [0.0, 1.0, -0.12], 'io'),   # bring cup to lips to sip honey-water / milk
        (T(0.80), [0.0, 0.8, -0.10], ''),
        (cycle,   [0.0, 0.0,  0.04], 'io'),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        toast_w, sip_w, nod = tc._k(keys, t)
        breath = 0.005 * math.sin(2.0 * math.pi * t / cycle)
        # Recline pelvis sideways onto left hip at couch height hips.y = 0.48 * k_h, legs draped along +X/-X couch axis!
        p.rig.hips = np.array([-sd * 0.08 * k_h, (0.48 + breath) * k_h, -0.02 * k_h], float)
        # Roll pelvis & curve spine upward so banqueter reclines propped comfortably on Left elbow! (_Rz(+sd * a) tips a
        # joint's top to the figure's LEFT, over the elbow and away from the legs; _Rx(-a) leans it back)
        p.turn(loc, 'Hips', _Rz(sd * 0.74) @ mp._Rx(-0.30) @ mp._Ry(sd * 0.22))
        p.turn(loc, 'Spine', _Rz(-sd * 0.14) @ mp._Rx(-0.04))
        p.turn(loc, 'Spine1', _Rz(-sd * 0.14) @ mp._Rx(0.04))
        p.turn(loc, 'Head', _Rz(-sd * 0.24) @ mp._Ry(sd * 0.18 * (1.0 - sip_w)) @ mp._Rx(nod))
        # Legs draped lazily along the couch toward figure's right (+sd*X) at couch height y ~ 0.46..0.50 m
        L_ft = [sd * 0.56 * k_h, 0.46 * k_h, 0.14 * k_h]
        R_ft = [sd * 0.48 * k_h, 0.50 * k_h, 0.28 * k_h]
        _solve_legs_to(p, loc, L_ft, R_ft, [sd * 0.25, 0.35, 1.0], [sd * 0.35, 0.65, 1.0], keep_foot_level=0.35)
        _, P = p.rig.fk(loc)
        shL, sp2, hd = P[J['LeftArm']], P[J['Spine2']], P[J['Head']]
        # Left elbow propped on kline cushion at y = 0.48 * k_h, Left forearm extending forward on cushion
        L_hand = [shL[0] - sd * 0.12 * k_arm, 0.48 * k_h, shL[2] + 0.26 * k_arm]
        p.flat_clamped(loc, 'Left', L_hand, np.array([0.0, -1.0, -0.85]))
        # Right hand rests near chest -> rises in toast -> comes to mouth to sip!
        R_rest  = sp2 + np.array([sd * 0.14 * k_arm, -0.04 * k_arm, 0.28 * k_arm])
        R_toast = hd  + np.array([sd * 0.24 * k_arm,  0.14 * k_arm, 0.38 * k_arm])
        R_sip   = hd  + np.array([sd * 0.04 * k_arm, -0.07 * k_arm, 0.21 * k_arm])
        R_pos = R_rest * max(0.0, 1.0 - toast_w - sip_w) + R_toast * toast_w + R_sip * sip_w
        tilt = 0.55 * sip_w
        YR = np.array([0.0, math.cos(tilt), -math.sin(tilt)])
        ZR = np.array([-sd * 0.60, math.sin(tilt) * 0.8, math.cos(tilt) * 0.8])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, np.array([sd * 0.90, -0.5, 0.1]), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.78)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def sheep_shear(c, clip, cycle=2.6):
    """27. Half-kneeling / stooped over pinned fleece at y ~ 0.35 m: Left hand holds sheep shoulder/wool
    while Right hand snips rhythmically with htalei_shears."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR = mp._curl(c, 'Right')
    curlL = mp._curl(c, 'Left', 'wide')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft = [-sd * 0.16 * k_h, 0.085 * k_h,  0.26 * k_h]
    R_ft = [ sd * 0.14 * k_h, 0.105 * k_h, -0.32 * k_h]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        snip = 0.5 * (1.0 - math.cos(2.0 * math.pi * 4.0 * u))   # 4 crisp spring-shear snips per cycle
        adv = math.sin(math.pi * u)                               # advance along fleece seam & return
        p.rig.hips = np.array([0.0, (0.54 - 0.015 * snip) * k_h, -0.05 * k_h], float)
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.30, 0.35, 1.0], [sd * 0.25, -0.45, 1.0], keep_foot_level=0.55)
        p.turn(loc, 'Spine', mp._Rx(0.36 + 0.04 * adv) @ mp._Ry(-sd * 0.08 * adv))
        p.turn(loc, 'Spine1', mp._Rx(0.18))
        p.turn(loc, 'Head', mp._Rx(0.38))
        # LeftHand presses sheep shoulder/wool taut at y = 0.36 * k_h
        L_pos = [-sd * 0.08 * k_arm, 0.37 * k_h, (0.38 + 0.04 * adv) * k_arm]
        p.flat_clamped(loc, 'Left', L_pos, p.poleL(0.85, -0.9, -0.25))
        # RightHand snips htalei_shears (+Y blades forward-and-across fleece at y = 0.35 * k_h)
        R_pos = [sd * (0.12 - 0.06 * adv) * k_arm, (0.36 + 0.02 * (1.0 - snip)) * k_h, (0.34 + 0.14 * adv) * k_arm]
        YR = np.array([-sd * 0.35, -0.22, 0.91])
        ZR = np.array([0.0, -0.96, -0.22])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.90, -0.85, -0.25))
        tc._apply_curl(c, loc, curlR, 0.72 + 0.26 * snip)
        tc._apply_curl(c, loc, curlL, 0.55)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ====================================================================================================
# GROUP 4: MANTIS RESIN, DATES & STAGE B3 WELL (28..30)
# ====================================================================================================
def tap_frankincense_bark(c, clip, cycle=3.8):
    """28. Standing before Boswellia trunk: Left hand holds mn_resin_tapper_basket at waist height (0.95 m)
    against bark while Right hand scores upward bark cuts at chest/shoulder height (1.15-1.45 m) with
    mn_mingaf_scoring_knife and scrapes hardened tears into the basket."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [ry_h, rz_a, rx_a, scrape_dn]
    keys = [
        (0.0,     [1.15, 0.44, 0.08, 0.0], ''),    # set chisel low on trunk (1.15 m)
        (T(0.22), [1.44, 0.45, 0.10, 0.0], 'out'), # score 1st upward cut to 1.44 m
        (T(0.36), [1.18, 0.40, 0.14, 0.0], 'io'),  # reset for 2nd score
        (T(0.56), [1.46, 0.45, 0.12, 0.0], 'out'), # score 2nd upward cut to 1.46 m
        (T(0.78), [1.02, 0.42, 0.02, 1.0], 'in'),  # scrape hardened tears downward into basket at 0.95 m!
        (cycle,   [1.15, 0.44, 0.08, 0.0], 'io'),
    ]
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.06 * k_h
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ry_h, rz_a, rx_a, scr = tc._k(keys, t)
        hi_w = max(0.0, (ry_h - 1.15) / 0.30)
        p.rig.hips = hips0 + np.array([0.0, (0.015 * hi_w - 0.03 * scr) * k_h, 0.02 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(-sd * 0.10) @ mp._Rx(0.08 * scr - 0.04 * hi_w))
        p.turn(loc, 'Head', mp._Rx(-0.22 * hi_w + 0.26 * scr + 0.06))
        # LeftHand holds mn_resin_tapper_basket steady against trunk at waist height (bail level, +Z plumb down!)
        L_pos = [-sd * 0.08 * k_arm, 1.08 * k_h, 0.36 * k_arm]
        XL_b = np.array([sd, 0.0, 0.0])
        ZL_b = np.array([0.0, -0.96, 0.28])
        p.grip_clamped(loc, 'Left', L_pos, np.cross(ZL_b, XL_b), ZL_b, p.poleL(0.85, -0.9, -0.25))
        # RightHand scores upward with +Y chisel edge (+Z into bark), then scrapes tears down into basket!
        R_pos = [sd * rx_a * k_arm, ry_h * k_h, rz_a * k_arm]
        YR = (1.0 - scr) * np.array([-sd * 0.15, 0.86, 0.48]) + scr * np.array([-sd * 0.35, 0.65, 0.67])
        ZR = (1.0 - scr) * np.array([0.0, -0.48, 0.88]) + scr * np.array([0.0, -0.75, 0.66])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.85, -0.75, -0.2), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.94)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def climb_date_palm_harvest(c, clip, cycle=3.4):
    """29. Feet braced forward against palm trunk at z + 0.28 m, leaning hips back against kamand
    climbing belt, hitching belt up with Left hand and hacking date bunch at head height with Right hand."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [hitch_w, hack_w, ry_h]
    keys = [
        (0.0,     [0.0, 0.0, 1.32], ''),
        (T(0.24), [1.0, 0.0, 1.38], 'io'),   # hitch kamand belt upward with Left hand + hip thrust!
        (T(0.46), [0.2, 1.0, 1.66], 'out'),  # 1st overhead hack at date bunch stalk (head height)
        (T(0.60), [0.2, 0.2, 1.42], 'in'),
        (T(0.76), [0.2, 1.0, 1.68], 'out'),  # 2nd crisp hack severing heavy date bunch
        (cycle,   [0.0, 0.0, 1.32], 'io'),
    ]
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        hitch_w, hack_w, ry_h = tc._k(keys, t)
        # Hips leaned back at z = -0.18 m suspended in taut kamand belt; feet braced forward against trunk at z = +0.28 m!
        p.rig.hips = np.array([0.0, (0.86 + 0.05 * hitch_w) * k_h, (-0.18 + 0.07 * hitch_w) * k_h], float)
        L_ft = [-sd * 0.13 * k_h, (0.24 + 0.04 * hitch_w) * k_h, 0.28 * k_h]
        R_ft = [ sd * 0.13 * k_h, 0.20 * k_h, 0.28 * k_h]
        # Recline pelvis slightly into belt while chest pitches forward toward palm crown (the pelvis before the legs: they
        # hang from it, so a turn after the solve swings the planted feet off the trunk)
        p.turn(loc, 'Hips', mp._Rx(-0.22 + 0.06 * hitch_w))
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.55, 0.35, 1.0], [sd * 0.55, 0.35, 1.0], keep_foot_level=0.45)
        p.turn(loc, 'Spine', mp._Rx(0.24) @ mp._Ry(-sd * 0.12 * hack_w))
        p.turn(loc, 'Spine1', mp._Rx(0.12))
        p.turn(loc, 'Head', mp._Rx(-0.38 - 0.12 * hack_w))
        # LeftHand grips & hitches kamand climbing belt beside palm trunk
        L_pos = [-sd * 0.16 * k_arm, (1.10 + 0.16 * hitch_w) * k_h, 0.22 * k_arm]
        p.grip_clamped(loc, 'Left', L_pos, [0.0, -0.35, 0.94], [sd * 0.85, 0.45, 0.25], p.poleL(0.85, -0.8, -0.2))
        # RightHand swings sickle / harvesting blade at head/crown height (1.66 m) into date stalk
        R_pos = [sd * (0.22 - 0.18 * hack_w) * k_arm, ry_h * k_h, (0.18 + 0.22 * hack_w) * k_arm]
        YR = (1.0 - hack_w) * np.array([sd * 0.25, 0.90, 0.34]) + hack_w * np.array([-sd * 0.55, 0.45, 0.70])
        ZR = np.array([-sd * 0.35, -0.35, 0.86])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.95, -0.5, -0.25), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.94)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def well_draw_water(c, clip, cycle=4.2):
    """30. Stage B3 well_draw_water (#38): leaning slightly over stone well curb, hauling vertical
    well-rope hand-over-hand from chest height (1.35 m) down to hip height (0.90 m), lifting brimming
    leather bucket over the rim, and pouring into trough / qirba!"""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.08 * k_h
    R_ft0[2] -= 0.08 * k_h
    hs = []
    sm = lambda x: x * x * (3.0 - 2.0 * x)
    for t in times:
        loc = list(p.rig.loc0)
        u = (t / cycle) % 1.0
        if u < 0.60:
            # 0.0..0.60: 2 full alternating hand-over-hand vertical well-rope hauls (1.36 m -> 0.90 m)!
            ph = 2.0 * math.pi * 2.0 * (u / 0.60)
            # Hand rises open on back-half, clamps & pulls rope straight down on front-half
            yR = (1.13 + 0.23 * math.cos(ph)) * k_h
            yL = (1.13 - 0.23 * math.cos(ph)) * k_h
            pullR = max(0.0, math.sin(ph))
            pullL = max(0.0, -math.sin(ph))
            zR = (0.38 - 0.03 * (1.0 - pullR)) * k_arm
            zL = (0.38 - 0.03 * (1.0 - pullL)) * k_arm
            rock = 0.06 * math.sin(2.0 * ph)
            p.rig.hips = hips0 + np.array([0.0, -0.05 * max(pullR, pullL) * k_h, -0.03 * k_h])
            _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.26, 0.15, 1.0], [sd * 0.26, 0.15, 1.0], keep_foot_level=0.9)
            p.turn(loc, 'Spine', mp._Ry(sd * 0.06 * math.cos(ph)) @ mp._Rx(0.20 + rock))
            p.turn(loc, 'Spine1', mp._Rx(0.10))
            p.turn(loc, 'Head', mp._Rx(0.32))
            p.grip_clamped(loc, 'Right', [ sd * 0.04 * k_arm, yR, zR], [0.0, 1.0, 0.05], [-sd * 0.85, 0.0, 0.52], p.poleR(0.85, -0.8, -0.25), max_frac=0.95)
            p.grip_clamped(loc, 'Left',  [-sd * 0.04 * k_arm, yL, zL], [0.0, -1.0, -0.05], [sd * 0.85, 0.0, 0.52], p.poleL(0.85, -0.8, -0.25), max_frac=0.95)
            tc._apply_curl(c, loc, curlR, 0.55 + 0.42 * pullR)
            tc._apply_curl(c, loc, curlL, 0.55 + 0.42 * pullL)
        else:
            # 0.60..1.0: lift brimming leather dalw bucket over well rim & tip sideways to pour into trough/qirba!
            v = (u - 0.60) / 0.40
            pour = sm(min(1.0, v / 0.45)) * (1.0 - sm(min(1.0, max(0.0, (v - 0.68) / 0.32))))
            p.rig.hips = hips0 + np.array([0.0, -0.08 * pour * k_h, 0.0])
            _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.26, 0.15, 1.0], [sd * 0.26, 0.15, 1.0], keep_foot_level=0.9)
            yaw = -0.38 * pour
            lean = 0.20 + 0.12 * pour
            p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.6) @ mp._Rx(lean * 0.6))
            p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.4) @ mp._Rx(lean * 0.4))
            p.turn(loc, 'Head', mp._Ry(sd * yaw * 0.5) @ mp._Rx(0.34))
            bx = -0.22 * pour
            by = 1.04 - 0.22 * pour
            bz = 0.36
            p.grip_clamped(loc, 'Right', [sd * (bx + 0.09) * k_arm, (by + 0.08 * pour) * k_h, bz * k_arm],
                           [-sd * 0.7, -0.7 * pour, 0.5], [0.0, -0.85, 0.52], p.poleR(0.85, -0.85, -0.25))
            p.grip_clamped(loc, 'Left',  [sd * (bx - 0.09) * k_arm, (by - 0.04 * pour) * k_h, (bz + 0.02) * k_arm],
                           [-sd * 0.7,  0.7 * pour, -0.5], [0.0, -0.85, 0.52], p.poleL(0.85, -0.85, -0.25))
            tc._apply_curl(c, loc, curlR, 0.92)
            tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


EHIGHLANDS_MANTIS_KINDS = {
    # Guari Ritual Duel & Double Dark (7)
    'guari_duel_guard': guari_duel_guard,
    'guari_mace_strike': guari_mace_strike,
    'guari_shield_block': guari_shield_block,
    'guari_captive_kneel_bound': guari_captive_kneel_bound,
    'double_dark_ramp_procession': double_dark_ramp_procession,
    'double_dark_present_offering': double_dark_present_offering,
    'double_dark_raise_goblet': double_dark_raise_goblet,
    # Guari Nutarana Knot-Runners & Highland Crafts / Fields (12)
    'khipu_relay_run': khipu_relay_run,
    'khipu_pouch_handover': khipu_pouch_handover,
    'khipu_tie_read': khipu_tie_read,
    'weave_backstrap': weave_backstrap,
    'walk_drop_spin': walk_drop_spin,
    'gourd_pyrography': gourd_pyrography,
    'smelt_blowpipe': smelt_blowpipe,
    'plaster_paint_frieze': plaster_paint_frieze,
    'foot_plough_dig': foot_plough_dig,
    'stomp_chuno': stomp_chuno,
    'walk_tumpline': walk_tumpline,
    'lead_llama_string': lead_llama_string,
    # Hill Talei Forges, Seers, Sports & Flocks (8)
    'forge_pump_bellows': forge_pump_bellows,
    'forge_quench_tongs': forge_quench_tongs,
    'seer_lituus_sky': seer_lituus_sky,
    'sport_stone_lift': sport_stone_lift,
    'txalaparta_play': txalaparta_play,
    'pelota_wall_strike': pelota_wall_strike,
    'banquet_recline_toast': banquet_recline_toast,
    'sheep_shear': sheep_shear,
    # Mantis Resin, Dates & Stage B3 Well (3)
    'tap_frankincense_bark': tap_frankincense_bark,
    'climb_date_palm_harvest': climb_date_palm_harvest,
    'well_draw_water': well_draw_water,
}
