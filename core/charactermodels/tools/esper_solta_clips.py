"""Esper, Solta & Catch-Bowl Bands skeletal animation clips (#13-#22, 2026-11-30).

Imported by `core/charactermodels/tools/trade_clips.py` and invoked by `make_pieces.derived_clips`
via `derive: {'trade': <kind>, 'from': <base_clip>}` across `mpfb_male`, `mpfb_female`, and `mpfb_giant`.
"""
import math
import numpy as np

import make_pieces as mp
import trade_clips as tc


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


# ----------------------------------------------------------------------------------------------------
# #13: CAMEL RIDING SEATED ASTRIDE (`camel_ride`, `camel_ride_walk`, `camel_mount`, `camel_dismount`)
# ----------------------------------------------------------------------------------------------------
# Seat contract: `band_people.gd` sets `RIDER_SEAT := 0.48` (matching `sit`'s `hips.y ~ 0.642 m` on
# `mpfb_male`). Keeping `hips.y = 0.642 * k_h` seats the pelvis flush on the shadad saddle while
# spreading thighs & knees wide astride the camel's flanks (`x ~ +-0.34 m`) and placing both hands
# forward on the halter reins.

def _astride_pose(p, loc, hips0, k_h, k_arm, pitch_rad=0.0, sway_x=0.0, look_yaw=0.0, dy=0.0, dz=0.0):
    sd, J = p.sd, p.J
    p.rig.hips = np.array([sway_x, 0.642 * k_h + dy, hips0[2] - 0.04 * k_h + dz], float)
    # Wide astride leg placement flanking the hump saddle (`+-0.35 m` wide, knees forward & out)
    L_ft = [-sd * 0.35 * k_h, 0.14 * k_h + 0.45 * dy, 0.05 * k_h + 0.5 * dz]
    R_ft = [ sd * 0.35 * k_h, 0.14 * k_h + 0.45 * dy, 0.05 * k_h + 0.5 * dz]
    _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.95, 0.15, 1.0], [sd * 0.95, 0.15, 1.0], keep_foot_level=0.75)
    p.turn(loc, 'Spine', mp._Rx(0.05 + pitch_rad * 0.65))
    p.turn(loc, 'Spine1', mp._Rx(0.03 + pitch_rad * 0.35))
    p.turn(loc, 'Head', mp._Ry(look_yaw) @ mp._Rx(-0.04 - pitch_rad * 0.55))
    _, P = p.rig.fk(loc)
    sp2 = P[J['Spine2']]
    rein_y = sp2[1] - 0.16 * k_arm
    rein_z = sp2[2] + 0.34 * k_arm + 0.35 * dz
    p.grip_clamped(loc, 'Right', [ sd * 0.09 * k_arm, rein_y, rein_z], [-sd * 0.85, 0.25, 0.45], [0.0, -0.25, 1.0], p.poleR(0.9, -0.8, -0.2))
    p.grip_clamped(loc, 'Left',  [-sd * 0.09 * k_arm, rein_y, rein_z - 0.02], [-sd * 0.85, -0.25, -0.45], [0.0, -0.25, 1.0], p.poleL(0.9, -0.8, -0.2))


def camel_ride(c, clip, cycle=4.0):
    """Seated astride a camel's shadad hump saddle at rest/halt: wide knees hugging the saddle cushions,
    hands poised forward on the halter rope, gentle breathing and horizon scan."""
    p = tc._Pose(c, clip)
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        look = 0.22 * math.sin(a) * (max(0.0, math.sin(a * 0.5)) ** 2)
        _astride_pose(p, loc, hips0, k_h, k_arm, pitch_rad=0.018 * math.sin(a), look_yaw=look, dy=0.006 * math.sin(a))
        tc._apply_curl(c, loc, curlR, 0.85)
        tc._apply_curl(c, loc, curlL, 0.75)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def camel_ride_walk(c, clip, cycle=1.6):
    """Seated astride a marching camel: rhythmic fore-and-aft pelvic pitch & lateral pacing sway absorbing
    the camel's ipsilateral gait while hands work the halter reins."""
    p = tc._Pose(c, clip)
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        a2 = 2.0 * a
        pitch = 0.075 * math.sin(a2)
        sway = p.sd * 0.024 * math.sin(a)
        dy = 0.022 * math.cos(a2)
        dz = 0.032 * math.sin(a2 - 0.4)
        _astride_pose(p, loc, hips0, k_h, k_arm, pitch_rad=pitch, sway_x=sway, look_yaw=0.05 * math.sin(a), dy=dy, dz=dz)
        tc._apply_curl(c, loc, curlR, 0.90)
        tc._apply_curl(c, loc, curlL, 0.80)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def _mount_transition(c, clip, dismount=False, dur=2.2):
    """One-shot mount (`dismount=False`: standing beside couched camel -> swing leg over -> astride saddle)
    or dismount (`dismount=True`: astride saddle -> swing leg back over -> standing beside camel)."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(dur)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    sm = lambda x: x * x * (3.0 - 2.0 * x)
    for t in times:
        u = float(np.clip(t / dur, 0.0, 1.0))
        if dismount:
            u = 1.0 - u
        # u=0 standing on left side (-sd*0.42), u=0.5 swinging right leg high over pommel/cantle, u=1.0 seated astride
        w_ride = sm(min(1.0, max(0.0, (u - 0.18) / 0.72)))
        swing = math.sin(math.pi * float(np.clip((u - 0.12) / 0.72, 0.0, 1.0))) ** 1.4
        loc_stand = list(p.rig.loc0)
        p.rig.hips = hips0 + np.array([-sd * 0.36 * k_h * (1.0 - w_ride), 0.0, 0.0])

        loc_ride = list(p.rig.loc0)
        _astride_pose(p, loc_ride, hips0, k_h, k_arm, pitch_rad=0.14 * swing)
        hips_ride = p.rig.hips.copy()

        # Blend joint rotations and solve swinging leg + pommel-grip hands cleanly through the arc
        loc = []
        for idx_j in range(len(loc_stand)):
            qa = np.array(mp.glbio.mat_quat(loc_stand[idx_j]))
            qb = np.array(mp.glbio.mat_quat(loc_ride[idx_j]))
            loc.append(mp._qm(mp._slerp(qa, qb, w_ride)))
        p.rig.hips = (1.0 - w_ride) * (hips0 + np.array([-sd * 0.32 * k_h, -0.04 * swing, 0.0])) + w_ride * hips_ride
        p.rig.hips[1] += 0.14 * k_h * swing

        if swing > 0.04:
            # Right leg swings up and across the saddle cantle while left foot pushes off
            R_arc = [sd * (-0.18 + 0.53 * w_ride) * k_h, (0.08 + 0.48 * swing + 0.06 * w_ride) * k_h, (-0.16 * swing + 0.05 * w_ride) * k_h]
            L_arc = [-sd * (0.36 - 0.01 * w_ride) * k_h, (0.08 + 0.06 * w_ride) * k_h, 0.05 * k_h]
            _solve_legs_to(p, loc, L_arc, R_arc, [-sd * 0.8, 0.2, 1.0], [sd * 0.9, 0.4, 0.6], keep_foot_level=0.6)
            _, P = p.rig.fk(loc)
            sp2 = P[J['Spine2']]
            pom = [0.0, sp2[1] - 0.10 * k_arm, sp2[2] + 0.32 * k_arm]
            p.reach_clamped(loc, 'Left',  [pom[0] - sd * 0.08, pom[1], pom[2] + 0.06], p.poleL(0.9, -0.6, -0.2))
            p.reach_clamped(loc, 'Right', [pom[0] + sd * 0.10, pom[1] - 0.02, pom[2] - 0.08], p.poleR(0.9, -0.6, -0.2))
        tc._apply_curl(c, loc, curlR, 0.85 * max(w_ride, swing))
        tc._apply_curl(c, loc, curlL, 0.85 * max(w_ride, swing))
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def camel_mount(c, clip):
    return _mount_transition(c, clip, dismount=False, dur=2.2)


def camel_dismount(c, clip):
    return _mount_transition(c, clip, dismount=True, dur=2.1)


# ----------------------------------------------------------------------------------------------------
# #14: LEAD A CAMEL BY THE HALTER (`walk_lead_camel`)
# ----------------------------------------------------------------------------------------------------
def walk_lead_camel(c, clip):
    """File leader walking ahead of a camel string: right arm extended back & slightly upward holding
    `camel_lead_rope` (with `Socket_LeadEnd` pointing back toward the camel's halter), glancing back periodically."""
    times, rots, hips = clip
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    curlR = mp._curl(c, 'Right')
    out = tc._with_curls(c, rots.keys(), curlR)
    k_arm = p0.arm_len('Right') / 0.537
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd = p.sd
        ph = 2.0 * math.pi * float(times[f]) / dur
        look = max(0.0, math.sin(ph)) ** 2
        p.turn(loc, 'Spine', mp._Ry(sd * 0.10))
        p.turn(loc, 'Head', mp._Ry(sd * 0.48 * look) @ mp._Rx(-0.05 * look))
        _, P = p.rig.fk(loc)
        sh = P[p.J['RightArm']]
        # Hold halter rope behind right hip, +Y of prop pointing back & slightly up toward the tall camel's muzzle!
        T_hand = sh + np.array([sd * 0.13 * k_arm, -0.44 * k_arm, -0.28 * k_arm])
        Y_back = np.array([sd * 0.06, 0.28, -0.96])
        Z_down = np.array([0.0, -0.96, -0.28])
        p.grip_clamped(loc, 'Right', T_hand, Y_back, Z_down, np.array([sd * 0.75, -0.25, 0.90]))
        tc._apply_curl(c, loc, curlR, 0.92)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


# ----------------------------------------------------------------------------------------------------
# #15: LIFT AND LASH A LOAD ONTO A COUCHED CAMEL (`camel_load_lift`, `camel_lash`)
# ----------------------------------------------------------------------------------------------------
def camel_load_lift(c, clip, cycle=3.4):
    """Two-person side-heave onto a couched camel: squat to grasp heavy khurj/tent-roll low in front,
    heave upward to chest/shoulder height onto the hawiya pack saddle, settle load, return."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [hip_drop, lean_rx, hand_y_frac, hand_z_frac, grip_w]
    keys = [
        (0.0,     [0.02,  0.10, 0.86, 0.28, 0.3], ''),
        (T(0.24), [0.26,  0.42, 0.36, 0.38, 1.0], 'io'),
        (T(0.56), [0.00, -0.08, 1.14, 0.44, 1.0], 'io'),
        (T(0.72), [0.02,  0.06, 1.10, 0.48, 0.7], 'io'),
        (cycle,   [0.02,  0.10, 0.86, 0.28, 0.3], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[0] -= sd * 0.05 * k_h
    R_ft0[0] += sd * 0.05 * k_h
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, hy_f, hz_f, gw = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.05 * h_drop * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.35, 0.1, 1.0], [sd * 0.35, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Rx(max(-0.22, 0.32 * lean - 0.12)))
        hy_t = hy_f * k_h
        hz_t = hz_f * k_arm
        for S, sgn in (('Right', sd), ('Left', -sd)):
            p.grip_clamped(loc, S, [sgn * 0.17 * k_arm, hy_t, hz_t], [-sgn * 0.25, 0.20, 0.95], [0.0, 1.0, -0.2],
                           p.poleR(0.85, -0.9, -0.25) if S == 'Right' else p.poleL(0.85, -0.9, -0.25))
        tc._apply_curl(c, loc, curlR, gw)
        tc._apply_curl(c, loc, curlL, gw)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def camel_lash(c, clip, cycle=2.8):
    """Cinching & tying pack-load ropes over a couched camel: reach high to catch lashing rope, haul down
    with full body weight into a diamond hitch, and tie off at chest height."""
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
        (0.0,     [0.00,  0.02, 1.30, 1.08, 0.40], ''),
        (T(0.36), [0.16,  0.22, 0.76, 0.84, 0.28], 'in'),
        (T(0.54), [0.18,  0.24, 0.74, 0.82, 0.27], 'out'),
        (T(0.78), [0.04,  0.08, 0.98, 0.96, 0.36], 'io'),
        (cycle,   [0.00,  0.02, 1.30, 1.08, 0.40], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    R_ft0[2] -= 0.14 * k_h
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, ry_f, ly_f, hz_f = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.06 * h_drop * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.1, 1.0], [sd * 0.3, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.6))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.4))
        p.turn(loc, 'Head', mp._Rx(0.18 * lean - 0.10))
        p.reach_clamped(loc, 'Right', [ sd * 0.08 * k_arm, ry_f * k_h, hz_f * k_arm], p.poleR(0.85, -0.8, -0.3))
        p.reach_clamped(loc, 'Left',  [-sd * 0.07 * k_arm, ly_f * k_h, (hz_f + 0.04) * k_arm], p.poleL(0.85, -0.8, -0.3))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ----------------------------------------------------------------------------------------------------
# #16: STRIKE & PITCH TENTS (`tent_pole_raise`, `tent_cloth_fold`, `tent_peg_hammer`)
# ----------------------------------------------------------------------------------------------------
def tent_pole_raise(c, clip, cycle=3.2):
    """Raising/lowering a tall bayt tent pole: staggered two-handed grip on upright pole in front,
    heaving upward overhead while looking up at the ridge cloth, then resetting grip."""
    p = tc._Pose(c, clip)
    sd, hy = p.sd, p.hy
    k_h = hy / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    keys = [
        (0.0,     [1.15, 0.92, 0.34,  0.08], ''),
        (T(0.45), [1.56, 1.30, 0.40, -0.10], 'io'),
        (T(0.68), [1.52, 1.26, 0.40, -0.08], 'io'),
        (cycle,   [1.15, 0.92, 0.34,  0.08], 'io'),
    ]
    for t in times:
        loc = list(p.rig.loc0)
        ry_f, ly_f, z_f, lean = tc._k(keys, t)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.6))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.4))
        p.turn(loc, 'Head', mp._Rx(-0.34 + 0.4 * lean))
        p.grip_clamped(loc, 'Right', [ sd * 0.04 * k_arm, ry_f * k_h, z_f * k_arm], [0.0, 1.0, 0.08], [-sd * 0.8, 0.0, 0.6], p.poleR(0.9, -0.7, -0.2), max_frac=0.95)
        p.grip_clamped(loc, 'Left',  [-sd * 0.04 * k_arm, ly_f * k_h, z_f * k_arm], [0.0, -1.0, -0.08], [sd * 0.8, 0.0, 0.6], p.poleL(0.9, -0.7, -0.2), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.9)
        tc._apply_curl(c, loc, curlL, 0.9)
        p.rig.quats(loc, out)
    return tc._done(p, times, out)


def tent_cloth_fold(c, clip, cycle=3.0):
    """Stooping to gather heavy black goat-hair saha cloth and fold/roll it inward onto the ground roll."""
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
        (0.0,     [0.24, 0.46, 0.24, 0.38, 0.52], ''),
        (T(0.32), [0.30, 0.54, 0.26, 0.30, 0.56], 'io'),
        (T(0.66), [0.18, 0.36, 0.14, 0.50, 0.34], 'io'),
        (T(0.82), [0.22, 0.42, 0.15, 0.36, 0.36], 'io'),
        (cycle,   [0.24, 0.46, 0.24, 0.38, 0.52], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, x_f, y_f, z_f = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, -0.05 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.1, 1.0], [sd * 0.3, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Rx(0.32))
        p.flat_clamped(loc, 'Right', [ sd * x_f * k_arm, y_f * k_h, z_f * k_arm], p.poleR(0.85, -1.0, -0.25))
        p.flat_clamped(loc, 'Left',  [-sd * x_f * k_arm, y_f * k_h, z_f * k_arm], p.poleL(0.85, -1.0, -0.25))
        tc._apply_curl(c, loc, curlR, 0.72)
        tc._apply_curl(c, loc, curlL, 0.72)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def tent_peg_hammer(c, clip, cycle=2.1):
    """Kneeling on one knee driving a watad tent peg (`tent_peg` in L) with a wooden mallet (`tent_mallet` in R):
    three crisp mallet strikes per cycle."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    # Half-kneeling: right knee down near ground, left foot planted forward
    hips_k = np.array([0.0, 0.52 * k_h, -0.06 * k_h], float)
    L_ft = [-sd * 0.14 * k_h, 0.08 * k_h, 0.30 * k_h]
    R_ft = [ sd * 0.12 * k_h, 0.11 * k_h, -0.34 * k_h]
    peg_pos = np.array([-sd * 0.03 * k_arm, 0.22 * k_h, 0.44 * k_arm], float)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        # 2 rhythmic mallet blows per 2.1 s cycle
        ph = (2.0 * t / cycle) % 1.0
        lift = math.sin(math.pi * min(1.0, ph / 0.62)) if ph < 0.62 else 0.0
        strike = 1.0 - lift
        p.rig.hips = hips_k + np.array([0.0, 0.015 * lift * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 0.25, 0.35, 1.0], [sd * 0.2, -0.5, 1.0], keep_foot_level=0.5)
        p.turn(loc, 'Spine', mp._Rx(0.28 + 0.08 * strike) @ mp._Ry(-sd * 0.08 * lift))
        p.turn(loc, 'Spine1', mp._Rx(0.14 + 0.05 * strike))
        p.turn(loc, 'Head', mp._Rx(0.38))
        # LeftHand holds tent_peg angled 20 deg back (`+Y` pinky-side down into ground, `-Y` thumb-side up!)
        p.grip_clamped(loc, 'Left', peg_pos, [0.0, -0.94, 0.34], [sd * 0.85, 0.18, 0.50], p.poleL(0.85, -0.8, -0.2))
        # RightHand swings tent_mallet head (`y=+0.31` along +Y) onto peg head above LeftHand
        ang = -0.15 + 1.05 * lift
        YR = np.array([-sd * 0.12, math.sin(ang), math.cos(ang)])
        ZR = np.array([0.0, -math.cos(ang), math.sin(ang)])
        head_tgt = peg_pos + np.array([sd * 0.02, 0.13 + 0.30 * lift, -0.02])
        Yn = YR / np.linalg.norm(YR)
        p.grip_clamped(loc, 'Right', head_tgt - Yn * 0.31, Yn, ZR, p.poleR(0.95, -0.6, -0.3))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ----------------------------------------------------------------------------------------------------
# #17: HERD WITH A STICK OR GOAD (`walk_herd_goad` — closes `HERD` gap in `activities.json`)
# ----------------------------------------------------------------------------------------------------
def walk_herd_goad(c, clip):
    """Walking behind flock driving goats/sheep with a herding stick (`goad` in R): right arm sweeps and
    points the goad across the herd while left hand gestures onward."""
    times, rots, hips = clip
    dur = float(times[-1]) or 1.0
    p0 = tc._Pose(c, clip, 0)
    curlR = mp._curl(c, 'Right')
    out = tc._with_curls(c, rots.keys(), curlR)
    k_arm = p0.arm_len('Right') / 0.537
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd = p.sd
        a = 2.0 * math.pi * float(times[f]) / dur
        sw = math.sin(a)
        p.turn(loc, 'Spine', mp._Ry(-sd * 0.10 * sw) @ mp._Rx(0.05))
        p.turn(loc, 'Head', mp._Ry(-sd * 0.26 * sw) @ mp._Rx(0.06))
        _, P = p.rig.fk(loc)
        sh = P[p.J['RightArm']]
        R_pos = sh + np.array([sd * (0.18 + 0.08 * sw) * k_arm, (-0.16 + 0.10 * abs(sw)) * k_arm, (0.28 + 0.06 * math.cos(a)) * k_arm])
        YR = np.array([-sd * 0.32 * sw, 0.52 + 0.16 * sw, 0.80])
        ZR = np.array([0.0, -0.80, 0.58])
        p.grip_clamped(loc, 'Right', R_pos, YR, ZR, p.poleR(0.9, -0.7, -0.3))
        tc._apply_curl(c, loc, curlR, 0.92)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


# ----------------------------------------------------------------------------------------------------
# #18: SOLTA'S SALT RAKERS (`rake_salt`, `shovel_salt`)
# ----------------------------------------------------------------------------------------------------
def rake_salt(c, clip, cycle=2.8):
    """Pushing and pulling a long-handled wooden toothless salt rake (`salt_rake` in R, two_hands):
    leans forward extending the scraper board across the crystalliser pan, then draws the salt ridge back."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.10 * k_h
    R_ft0[2] -= 0.12 * k_h
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        ext = 0.5 * (1.0 - math.cos(a))    # 0 near feet -> 1 extended forward -> 0 drawn back
        p.rig.hips = hips0 + np.array([0.0, -0.05 * ext * k_h, (0.08 * ext - 0.03) * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.25, 0.1, 1.0], [sd * 0.25, 0.1, 1.0], keep_foot_level=0.9)
        lean = 0.18 + 0.22 * ext
        p.turn(loc, 'Spine', mp._Rx(lean * 0.62) @ mp._Ry(-sd * 0.14))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Rx(0.32 + 0.06 * ext))
        # Board at y=-0.89 along prop -Y stays right on the pan floor (y ~ 0.05 m) throughout push & pull!
        board_z = (0.48 + 0.52 * ext) * k_h
        board_p = np.array([sd * 0.04 * k_arm, 0.05 * k_h, board_z], float)
        top_p = np.array([-sd * 0.08 * k_arm, (1.08 - 0.12 * ext) * k_h, (0.14 + 0.22 * ext) * k_h], float)
        u_shaft = (top_p - board_p) / np.linalg.norm(top_p - board_p)
        R_grip = board_p + u_shaft * (0.89 * k_h)
        L_grip = R_grip + u_shaft * (0.38 * k_arm)
        p.grip_clamped(loc, 'Right', R_grip, u_shaft, [0.0, -0.35, 0.94], p.poleR(0.85, -0.9, -0.3))
        p.reach_clamped(loc, 'Left', L_grip, p.poleL(0.85, -0.9, -0.3))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def shovel_salt(c, clip, cycle=3.2):
    """Scraping and shovelling raked salt into a palm-leaf basket (`salt_shovel` in R, two_hands):
    stoops to slide wooden blade into salt heap ahead, lifts load, pivots left, and tips salt into basket."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [h_drop, lean, yaw, blade_x, blade_y, blade_z, dump_roll]
    keys = [
        (0.0,     [0.08, 0.26,  0.05,  0.10, 0.16, 0.36, 0.00], ''),
        (T(0.26), [0.22, 0.44,  0.12,  0.06, 0.06, 0.58, 0.00], 'io'),
        (T(0.52), [0.04, 0.16, -0.18, -0.10, 0.46, 0.42, 0.10], 'io'),
        (T(0.72), [0.06, 0.20, -0.45, -0.30, 0.42, 0.34, 1.15], 'io'),
        (cycle,   [0.08, 0.26,  0.05,  0.10, 0.16, 0.36, 0.00], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, yaw, bx, by, bz, roll = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.1, 1.0], [sd * 0.3, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.65) @ mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.35) @ mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Ry(sd * yaw * 0.45) @ mp._Rx(0.32))
        blade_p = np.array([sd * bx * k_h, by * k_h, bz * k_h], float)
        butt_p = blade_p + np.array([sd * (0.28 + 0.12 * yaw) * k_arm, 0.58 * k_h, -0.48 * k_arm])
        u_sh = (butt_p - blade_p) / np.linalg.norm(butt_p - blade_p)
        R_grip = blade_p + u_sh * (0.48 * k_h)
        L_grip = R_grip + u_sh * (0.40 * k_arm)
        Z0 = np.array([0.0, 0.85, 0.52])
        Zr = mp._axis_rot(u_sh, -sd * roll) @ Z0
        p.grip_clamped(loc, 'Right', R_grip, u_sh, Zr, p.poleR(0.9, -0.8, -0.3))
        p.reach_clamped(loc, 'Left', L_grip, p.poleL(0.9, -0.8, -0.3))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ----------------------------------------------------------------------------------------------------
# #19: CARRY A BASKET ON THE HEAD OR SHOULDER (`walk_head_basket`, `walk_shoulder_basket`)
# ----------------------------------------------------------------------------------------------------
def walk_head_basket(c, clip):
    """Poised upright walk carrying `salt_basket` (or jar/dates) balanced on the crown of the head:
    RightHand steadies the right basket rim (`+X` of grip pointing inward so `salt_basket` centres over Head!)."""
    times, rots, hips = clip
    p0 = tc._Pose(c, clip, 0)
    curlR = mp._curl(c, 'Right', 'wide')
    out = tc._with_curls(c, rots.keys(), curlR)
    J = p0.J
    crown_h = float(c.jpos[J['HeadTop_End']][1] - c.jpos[J['Head']][1]) if 'HeadTop_End' in J else 0.19
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd = p.sd
        # Keep neck & head poised upright under the head-load!
        Rw0, _ = p.rig.fk(loc)
        loc[J['Neck']] = Rw0[J['Spine2']].T @ c.jrot[J['Neck']]
        loc[J['Head']] = c.jrot[J['Neck']].T @ c.jrot[J['Head']]
        _, P = p.rig.fk(loc)
        hd = P[J['Head']]
        rim_pos = [hd[0] + sd * 0.18, hd[1] + crown_h + 0.055, hd[2] + 0.015]
        # Grip frame: +X = [-sd, 0, 0] (inward toward crown!), +Y = [0, 1, 0] (up!), so +Z = X x Y = [0, 0, -sd]!
        # Wait: on RightHand sd=-1 (`-X` is figure right!), let's compute Z = cross(X, Y) explicitly so basis is right-handed!
        Xg = np.array([-sd, 0.0, 0.0])
        Yg = np.array([0.0, 1.0, 0.0])
        Zg = np.cross(Xg, Yg)
        p.grip_clamped(loc, 'Right', rim_pos, Yg, Zg, np.array([sd * 0.95, 0.15, 0.45]), max_frac=0.96)
        tc._apply_curl(c, loc, curlR, 0.65)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


def walk_shoulder_basket(c, clip):
    """Walking with `salt_basket` perched on the right shoulder, RightHand cradling the outer rim."""
    times, rots, hips = clip
    p0 = tc._Pose(c, clip, 0)
    curlR = mp._curl(c, 'Right', 'wide')
    out = tc._with_curls(c, rots.keys(), curlR)
    J = p0.J
    for f in range(len(times)):
        p = tc._Pose(c, clip, f)
        loc = list(p.rig.loc0)
        sd = p.sd
        p.turn(loc, 'Spine', _Rz(sd * 0.05) @ mp._Rx(0.05))
        p.turn(loc, 'Head', _Rz(-sd * 0.06))
        _, P = p.rig.fk(loc)
        sh = P[J['RightArm']]
        # Basket centre is +0.18 along grip +X -> putting grip at sh + [sd*0.24, +0.16, +0.02] with +X=[-sd,0,0]
        # seats the basket cleanly on top of the right deltoid/shoulder (`sh + [sd*0.06, +0.11, +0.02]`) clear of the head!
        rim_pos = [sh[0] + sd * 0.25, sh[1] + 0.165, sh[2] + 0.02]
        Xg = np.array([-sd, 0.0, 0.0])
        Yg = np.array([0.0, 1.0, 0.0])
        Zg = np.cross(Xg, Yg)
        p.grip_clamped(loc, 'Right', rim_pos, Yg, Zg, np.array([sd * 0.95, -0.25, 0.55]), max_frac=0.95)
        tc._apply_curl(c, loc, curlR, 0.72)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


# ----------------------------------------------------------------------------------------------------
# #20: SOLTA'S QUARRY (`quarry_pick_face`, `quarry_wedge_maul` — closes `QUARRY` gap)
# ----------------------------------------------------------------------------------------------------
def quarry_pick_face(c, clip, cycle=1.7):
    """Swinging a pickaxe (`pickaxe` in R, two_hands) at a vertical rock/halite bench face ahead at chest height."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    T = lambda f: f * cycle
    # [yaw, lean, rx, ry, rz, pitch_shaft]
    keys = [
        (0.0,     [ 0.42, -0.06, 0.30, 1.26, -0.04, -0.85], ''),
        (T(0.32), [ 0.52, -0.10, 0.34, 1.38, -0.10, -1.10], 'io'),
        (T(0.50), [-0.18,  0.22, 0.08, 1.04,  0.42,  0.22], 'in'),
        (T(0.62), [-0.20,  0.24, 0.08, 1.02,  0.40,  0.25], 'out'),
        (cycle,   [ 0.42, -0.06, 0.30, 1.26, -0.04, -0.85], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.12 * k_h
    R_ft0[2] -= 0.14 * k_h
    for t in times:
        loc = list(p.rig.loc0)
        yaw, lean, rx, ry, rz, pa = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -0.04 * max(0.0, lean) * k_h, 0.04 * lean * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.1, 1.0], [sd * 0.3, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(sd * yaw * 0.6) @ mp._Rx(lean * 0.6))
        p.turn(loc, 'Spine1', mp._Ry(sd * yaw * 0.4) @ mp._Rx(lean * 0.4))
        p.turn(loc, 'Head', mp._Ry(-sd * yaw * 0.55) @ mp._Rx(0.06))
        R_pos = np.array([sd * rx * k_arm, ry * k_h, rz * k_arm], float)
        YR = np.array([-sd * 0.28, -math.sin(pa), math.cos(pa)])
        ZR = np.array([0.0, -math.cos(pa), -math.sin(pa)])
        Yn = YR / np.linalg.norm(YR)
        p.grip_clamped(loc, 'Right', R_pos, Yn, ZR, p.poleR(0.95, -0.6, -0.3))
        p.reach_clamped(loc, 'Left', R_pos + Yn * (0.24 * k_arm), p.poleL(0.85, -0.8, -0.2))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def quarry_wedge_maul(c, clip, cycle=1.9):
    """Splitting halite/stone with `quarry_wedge` (in L) and `quarry_maul` (in R): stooped over low bench seam,
    LeftHand steadies wedge into seam while RightHand drives rhythmic maul blows onto the wedge poll."""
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
    R_ft0[2] -= 0.12 * k_h
    wedge_p = np.array([-sd * 0.04 * k_arm, 0.62 * k_h, 0.44 * k_arm], float)
    hs = []
    for t in times:
        loc = list(p.rig.loc0)
        ph = (t / cycle) % 1.0
        lift = math.sin(math.pi * min(1.0, ph / 0.58)) if ph < 0.58 else 0.0
        strike = 1.0 - lift
        p.rig.hips = hips0 + np.array([0.0, (-0.14 + 0.04 * lift) * k_h, -0.04 * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.15, 1.0], [sd * 0.3, 0.15, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Rx(0.28 + 0.08 * strike) @ mp._Ry(-sd * 0.12 * lift))
        p.turn(loc, 'Spine1', mp._Rx(0.12 + 0.05 * strike))
        p.turn(loc, 'Head', mp._Rx(0.34))
        # LeftHand holds quarry_wedge angled forward-down (`+Y` bit into rock seam, `-Y` poll upward/back)
        p.grip_clamped(loc, 'Left', wedge_p, [0.0, -0.78, 0.62], [sd * 0.90, 0.25, 0.35], p.poleL(0.85, -0.9, -0.25))
        ang = -0.10 + 1.15 * lift
        YR = np.array([-sd * 0.10, math.sin(ang), math.cos(ang)])
        ZR = np.array([0.0, -math.cos(ang), math.sin(ang)])
        Yn = YR / np.linalg.norm(YR)
        poll_tgt = wedge_p + np.array([sd * 0.02, 0.10 + 0.38 * lift, -0.06])
        p.grip_clamped(loc, 'Right', poll_tgt - Yn * 0.50, Yn, ZR, p.poleR(0.95, -0.6, -0.3))
        tc._apply_curl(c, loc, curlR, 0.95)
        tc._apply_curl(c, loc, curlL, 0.92)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ----------------------------------------------------------------------------------------------------
# #21: TEND GYPSUM KILN (`kiln_feed_brush`, `kiln_rake_ash`)
# ----------------------------------------------------------------------------------------------------
def kiln_feed_brush(c, clip, cycle=3.2):
    """Feeding thorn-brush bundles into Solta's gypsum kilns: lifts brush from right side, pitches it forward
    into the low kiln firebox, and draws back from the heat."""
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
        (0.0,     [0.18,  0.34,  0.26, 0.44, 0.24, 0.9], ''),
        (T(0.32), [0.06,  0.14,  0.14, 0.72, 0.34, 1.0], 'io'),
        (T(0.58), [0.16,  0.32,  0.00, 0.58, 0.54, 0.4], 'in'),
        (T(0.76), [0.02,  0.04,  0.06, 0.92, 0.24, 0.2], 'out'),
        (cycle,   [0.18,  0.34,  0.26, 0.44, 0.24, 0.9], 'io'),
    ]
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    for t in times:
        loc = list(p.rig.loc0)
        h_drop, lean, x_off, y_f, z_f, gw = tc._k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -h_drop * k_h, 0.0])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.1, 1.0], [sd * 0.3, 0.1, 1.0], keep_foot_level=0.9)
        p.turn(loc, 'Spine', mp._Ry(sd * x_off * 0.7) @ mp._Rx(lean * 0.62))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.38))
        p.turn(loc, 'Head', mp._Rx(0.24 * lean + 0.08))
        p.reach_clamped(loc, 'Right', [sd * (x_off + 0.14) * k_arm, y_f * k_h, z_f * k_arm], p.poleR(0.85, -0.9, -0.25))
        p.reach_clamped(loc, 'Left',  [sd * (x_off - 0.14) * k_arm, (y_f + 0.03) * k_h, (z_f + 0.03) * k_arm], p.poleL(0.85, -0.9, -0.25))
        tc._apply_curl(c, loc, curlR, gw)
        tc._apply_curl(c, loc, curlL, gw)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


def kiln_rake_ash(c, clip, cycle=2.6):
    """Raking glowing ash from under a gypsum kiln firebox (`kiln_rake` in R, two_hands): crouched low,
    reaching horizontal rake deep into the ash pit and drawing it back twice."""
    p = tc._Pose(c, clip)
    sd, J = p.sd, p.J
    hips0 = np.array(p.clip[2][0], float)
    k_h = hips0[1] / 0.942
    k_arm = p.arm_len('Right') / 0.537
    curlR, curlL = mp._curl(c, 'Right'), mp._curl(c, 'Left')
    times = tc._loop(cycle)
    out = tc._with_curls(c, p.rig.names, curlR, curlL)
    hs = []
    L_ft0, R_ft0 = p.P0[J['LeftFoot']].copy(), p.P0[J['RightFoot']].copy()
    L_ft0[2] += 0.12 * k_h
    R_ft0[2] -= 0.12 * k_h
    for t in times:
        loc = list(p.rig.loc0)
        a = 2.0 * math.pi * t / cycle
        pull = 0.5 * (1.0 - math.cos(a))
        p.rig.hips = hips0 + np.array([0.0, (-0.16 - 0.04 * (1.0 - pull)) * k_h, -0.05 * pull * k_h])
        _solve_legs_to(p, loc, L_ft0, R_ft0, [-sd * 0.3, 0.15, 1.0], [sd * 0.3, 0.15, 1.0], keep_foot_level=0.9)
        lean = 0.34 - 0.12 * pull
        p.turn(loc, 'Spine', mp._Rx(lean * 0.65) @ mp._Ry(-sd * 0.12))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.35))
        p.turn(loc, 'Head', mp._Rx(0.28))
        hoe_p = np.array([0.0, 0.14 * k_h, (0.98 - 0.42 * pull) * k_h], float)
        butt_p = np.array([-sd * 0.12 * k_arm, 0.78 * k_h, (0.18 - 0.24 * pull) * k_h], float)
        u_sh = (butt_p - hoe_p) / np.linalg.norm(butt_p - hoe_p)
        R_grip = hoe_p + u_sh * (0.90 * k_h)
        L_grip = R_grip + u_sh * (0.38 * k_arm)
        p.grip_clamped(loc, 'Right', R_grip, u_sh, [0.0, -0.92, -0.38], p.poleR(0.85, -0.9, -0.3))
        p.reach_clamped(loc, 'Left', L_grip, p.poleL(0.85, -0.9, -0.3))
        tc._apply_curl(c, loc, curlR, 0.92)
        tc._apply_curl(c, loc, curlL, 0.90)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


# ----------------------------------------------------------------------------------------------------
# #22: SIT CROSS-LEGGED ON A RUG (`sit_crosslegged` — hearth & majlis, grounded at y ~ 0!)
# ----------------------------------------------------------------------------------------------------
def sit_crosslegged(c, clip, cycle=4.4):
    """True grounded cross-legged rug posture (hearth & Esper's diwan/majlis): unlike `sit_floor`
    (`hips.y = 0.605 m` floating 45 cm above the ground!), `hips.y = 0.175 * k_h` seats the buttocks
    directly on the rug (`y ~ 0.02 m`), knees spread wide & low, ankles crossed cleanly in front,
    hands resting on knees with gentle breathing and warm majlis head nods."""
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
        a = 2.0 * math.pi * t / cycle
        p.rig.hips = np.array([0.0, (0.178 + 0.004 * math.sin(a)) * k_h, -0.03 * k_h], float)
        # Wide outward knee poles (`[+-1.0, -0.35, 0.45]`) + crossed ankles in front (`y = 0.075 m`)!
        L_ft = [ sd * 0.07 * k_h, 0.075 * k_h, 0.28 * k_h]
        R_ft = [-sd * 0.07 * k_h, 0.088 * k_h, 0.32 * k_h]
        _solve_legs_to(p, loc, L_ft, R_ft, [-sd * 1.1, -0.35, 0.50], [sd * 1.1, -0.35, 0.50], keep_foot_level=0.35)
        p.turn(loc, 'Spine', mp._Rx(0.06 + 0.015 * math.sin(a)))
        p.turn(loc, 'Spine1', mp._Rx(0.04))
        p.turn(loc, 'Head', mp._Ry(0.14 * math.sin(a)) @ mp._Rx(0.06 - 0.03 * math.cos(a)))
        _, P = p.rig.fk(loc)
        kL, kR = P[J['LeftLeg']], P[J['RightLeg']]
        p.flat_clamped(loc, 'Left',  [kL[0] * 0.88, kL[1] + 0.045 * k_arm, kL[2] * 0.92], p.poleL(0.95, -0.8, -0.3))
        p.flat_clamped(loc, 'Right', [kR[0] * 0.88, kR[1] + 0.045 * k_arm, kR[2] * 0.92], p.poleR(0.95, -0.8, -0.3))
        tc._apply_curl(c, loc, curlR, 0.45)
        tc._apply_curl(c, loc, curlL, 0.45)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return tc._done(p, times, out, hs)


ESPER_SOLTA_KINDS = {
    'camel_ride': camel_ride,
    'camel_ride_walk': camel_ride_walk,
    'camel_mount': camel_mount,
    'camel_dismount': camel_dismount,
    'walk_lead_camel': walk_lead_camel,
    'camel_load_lift': camel_load_lift,
    'camel_lash': camel_lash,
    'tent_pole_raise': tent_pole_raise,
    'tent_cloth_fold': tent_cloth_fold,
    'tent_peg_hammer': tent_peg_hammer,
    'walk_herd_goad': walk_herd_goad,
    'rake_salt': rake_salt,
    'shovel_salt': shovel_salt,
    'walk_head_basket': walk_head_basket,
    'walk_shoulder_basket': walk_shoulder_basket,
    'quarry_pick_face': quarry_pick_face,
    'quarry_wedge_maul': quarry_wedge_maul,
    'kiln_feed_brush': kiln_feed_brush,
    'kiln_rake_ash': kiln_rake_ash,
    'sit_crosslegged': sit_crosslegged,
}
