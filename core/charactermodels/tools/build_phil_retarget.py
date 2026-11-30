#!/usr/bin/env python3
"""Build the Mixamo 28-joint retargeted clip pack on donors/phil.glb for HeroGlbFigure.

Preserves phil.glb's exact 30-node hierarchy, 28-joint Armature skin, mesh (including tangents),
and PBR textures, while embedding calibrated animations:
  idle, walk, run, idle_2, idle_3, idle_4, idle_11,
  sit_down, sit, sit_drink, drink, ual_consume, sleep,
  ual_talk, ual_sword_idle, ual_sword_slash

Calibrated for HeroGlbFigure body_scale = 1.045:
  - Standing / locomotion clips: planted feet on y = 0.000 m
  - Seated clips (sit, sit_drink, sit_down end): pelvis bottom on y = 0.46 m (0.4402 m local) & feet on y = 0.000 m
  - Sleep clip: supine horizontal back/heels on mattress y = 0.55 m (0.5263 m local), hands resting on belly & chest
"""
import copy
import json
import math
import os
import shutil
import struct
import sys
import numpy as np

TOOLS_DIR = os.path.dirname(os.path.abspath(__file__))
CHAR_DIR = os.path.dirname(TOOLS_DIR)
REPO_ROOT = os.path.dirname(os.path.dirname(CHAR_DIR))

sys.path.insert(0, TOOLS_DIR)
import glbio
import make_pieces as mp

BODY_SCALE = 1.045
SEAT_WORLD_Y = 0.46
BED_WORLD_Y = 0.55
SEAT_LOCAL_Y = SEAT_WORLD_Y / BODY_SCALE
BED_LOCAL_Y = BED_WORLD_Y / BODY_SCALE


def skin_Matrices(c, clip, f):
    rig = mp._Rig(c, clip, f)
    Rw, P = rig.fk(rig.loc0)
    nj = len(c.joints)
    M = np.empty((nj, 3, 3), dtype=np.float64)
    T = np.empty((nj, 3), dtype=np.float64)
    for k in range(nj):
        mk = Rw[k] @ c.jrot[k].T
        M[k] = mk
        T[k] = P[k] - mk @ c.jpos[k]
    return M, T, Rw, P


def deform_subset(c, idx_sub, M, T):
    V = c.pos[idx_sub]
    jt = c.jt[idx_sub]
    wt = c.wt[idx_sub]
    out = np.zeros_like(V)
    for s in range(4):
        ji = jt[:, s]
        wi = wt[:, s][:, None]
        out += wi * (np.einsum('vij,vj->vi', M[ji], V) + T[ji])
    return out


def phil_hand_axes(c, side):
    """Return hand grip basis (3x3 in hand bone local space) for Phil's 28-joint Mixamo rig.
    Columns are [X_palm_out, Y_thumb_handle, Z_fingers]."""
    h = c.J[side + 'Hand']
    m4 = c.J[side + 'HandMiddle4']
    z_world = c.jpos[m4] - c.jpos[h]
    z_world = z_world / np.linalg.norm(z_world)
    # In Phil's A-pose, LeftHand (+x) palm faces inward (-x, +z -> +col0 of jrot);
    # RightHand (-x) palm faces inward (+x, +z -> -col0 of jrot).
    x_world = c.jrot[h][:, 0].copy() if side == 'Left' else -c.jrot[h][:, 0].copy()
    x_world = x_world - z_world * np.dot(x_world, z_world)
    x_world = x_world / np.linalg.norm(x_world)
    y_world = np.cross(z_world, x_world)
    y_world = y_world / np.linalg.norm(y_world)
    G_world = np.stack([x_world, y_world, z_world], axis=1)
    return c.jrot[h].T @ G_world


def apply_sleep_hands(c, clip):
    """Place hands gently on belly (Right) and lower chest (Left) instead of hovering in the air."""
    times, rots, hips = clip
    J = c.J
    grips = {S: phil_hand_axes(c, S) for S in ('Left', 'Right')}
    front_sp = mp._front(c, 'Spine')
    front_sp1 = mp._front(c, 'Spine1')
    out = {nm: [] for nm in rots}
    dur = max(float(times[-1]), 1e-6)
    for f in range(len(times)):
        rig = mp._Rig(c, clip, f)
        loc = list(rig.loc0)
        # Subtle calm breathing in upper spine
        breath = math.sin(2.0 * math.pi * float(times[f]) / dur)
        rig.turn(loc, J['Spine1'], mp._Rx(-0.018 * breath))
        for side, jname, fdist, z_along in (
            ('Right', 'Spine', front_sp, 0.01),
            ('Left', 'Spine1', front_sp1, -0.01),
        ):
            sx = -1.0 if side == 'Right' else 1.0
            up, fore, hand = J[side + 'Arm'], J[side + 'ForeArm'], J[side + 'Hand']
            Rw, P = rig.fk(loc)
            M = Rw[J[jname]] @ c.jrot[J[jname]].T
            # Out of palm points into the torso (-Z of torso frame)
            X = M @ np.array([0.0, 0.0, -1.0])
            X /= np.linalg.norm(X)
            # Fingers point across the body and slightly toward hips
            Z = M @ np.array([-sx, -0.28, 0.0])
            Z -= X * np.dot(X, Z)
            Z /= np.linalg.norm(Z)
            Y = np.cross(Z, X)
            pt = P[J[jname]] + M @ np.array([sx * 0.045, z_along, fdist + 0.022])
            pole = (P[fore] - P[up]) + M @ np.array([sx * 0.22, -0.05, -0.08])
            rig.reach(loc, up, fore, hand, pt - Z * 0.055, pole)
            rig.hold(loc, hand, grips[side], Y, Z)
        rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips.copy()


def apply_face_sip(c, clip, side, spans, ease, offset_head):
    """Guide hand smoothly toward Phil's mouth during drink / consume spans."""
    times, rots, hips = clip
    J = c.J
    dur = float(times[-1])
    sx = -1.0 if side == 'Right' else 1.0
    up, fore, hand, mid4 = J[side + 'Arm'], J[side + 'ForeArm'], J[side + 'Hand'], J[side + 'HandMiddle4']
    out = {nm: [] for nm in rots}
    for f in range(len(times)):
        t = float(times[f])
        w = mp._spanw(spans, t, ease, dur)
        rig = mp._Rig(c, clip, f)
        loc = list(rig.loc0)
        if w > 1e-4:
            clip_loc = list(loc)
            Rw, P = rig.fk(loc)
            head_rot = Rw[J['Head']] @ c.jrot[J['Head']].T
            mouth_target = P[J['Head']] + head_rot @ np.array(offset_head, dtype=float)
            # Mid-palm offset from wrist
            palm_vec = 0.55 * (P[mid4] - P[hand])
            wrist_target = mouth_target - palm_vec
            pole = np.array([sx * 0.65, -0.85, 0.35], dtype=float)
            hw0 = Rw[hand].copy()
            rig.reach(loc, up, fore, hand, wrist_target, pole)
            Rw2, _ = rig.fk(loc)
            # Keep natural cup/food wrist orientation tilted slightly toward mouth
            loc[hand] = Rw2[fore].T @ hw0
            mp._blend(loc, clip_loc, [up, fore, hand], w * 0.92)
        rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips.copy()


def remove_loop_drift(times, rots, hips):
    hips = hips.copy()
    if len(times) > 1 and times[-1] > 0:
        drift = hips[-1] - hips[0]
        u = (times / times[-1])[:, None]
        hips = hips - u * drift[None, :]
    # Ensure exact loop closure on last frame if minimal seam, or blend last 0.25 s smoothly
    max_ang = 0.0
    for q in rots.values():
        d = min(1.0, abs(float(np.dot(q[0], q[-1]))))
        max_ang = max(max_ang, 2.0 * math.acos(d))
    if max_ang > math.radians(6.0):
        times, rots, hips = mp.loop_back((times, rots, hips), 0.35)
    else:
        # Smooth tiny residual seam across final 6 frames
        k_blend = min(6, len(times) // 4)
        if k_blend >= 2:
            rots = {nm: q.copy() for nm, q in rots.items()}
            for idx in range(k_blend):
                f = len(times) - k_blend + idx
                s = (idx + 1) / float(k_blend)
                s = s * s * (3.0 - 2.0 * s)
                for nm, q in rots.items():
                    q[f] = mp._slerp(q[f], q[0], s)
                hips[f] = hips[f] * (1.0 - s) + hips[0] * s
    return times, rots, hips


def calibrate_standing(c, clip, foot_idx, all_idx, recenter_xz=False):
    times, rots, hips = clip
    hips = hips.copy()
    if recenter_xz:
        hips[:, 0] += c.jpos[c.J['Hips']][0] - hips[0, 0]
        hips[:, 2] += c.jpos[c.J['Hips']][2] - hips[0, 2]
    ymins = []
    for f in range(len(times)):
        M, T, _, _ = skin_Matrices(c, (times, rots, hips), f)
        vf = deform_subset(c, foot_idx, M, T)
        ymins.append(float(vf[:, 1].min()))
    # Shift so lowest stance contact sits flush at y = 0.000 m
    hips[:, 1] -= min(ymins)
    return times, rots, hips


def adjust_seated_legs_to_floor(c, clip, foot_idx, weight_per_frame=None):
    """Pitch thighs slightly so seated feet rest cleanly on y = 0.000 m while pelvis stays at SEAT_LOCAL_Y."""
    times, rots, hips = clip
    J = c.J
    # Measure median foot_ymin on fully seated frames
    seated_frames = [f for f in range(len(times)) if (weight_per_frame is None or weight_per_frame[f] > 0.95)]
    sample = seated_frames[::max(1, len(seated_frames) // 12)]
    f_ymins = []
    thigh_len = 0.42
    for f in sample:
        M, T, _, P = skin_Matrices(c, (times, rots, hips), f)
        vf = deform_subset(c, foot_idx, M, T)
        f_ymins.append(float(vf[:, 1].min()))
        dz = abs(float(P[J['LeftLeg']][2] - P[J['LeftUpLeg']][2]))
        thigh_len = max(0.22, dz)
    foot_err = float(np.min(f_ymins))
    if abs(foot_err) < 0.002:
        return times, rots, hips
    # Positive Rx pitches forward-extending thigh (+Z) downward (-Y): dY ≈ -dz * dtheta
    dtheta = float(np.clip(foot_err / thigh_len, math.radians(-18.0), math.radians(18.0)))
    out = {nm: [] for nm in rots}
    for f in range(len(times)):
        w = 1.0 if weight_per_frame is None else float(weight_per_frame[f])
        rig = mp._Rig(c, (times, rots, hips), f)
        loc = list(rig.loc0)
        if abs(dtheta * w) > 1e-5:
            R_pitch = mp._Rx(dtheta * w)
            R_comp = mp._Rx(-dtheta * w)
            for S in ('Left', 'Right'):
                rig.turn(loc, J[S + 'UpLeg'], R_pitch)
                rig.turn(loc, J[S + 'Foot'], R_comp * 0.5 + np.eye(3) * 0.5 if False else mp._Rx(-0.45 * dtheta * w))
        rig.quats(loc, out)
    # Fine second-pass check on foot_ymin without touching pelvis height: adjust knee/ankle if still slightly below 0
    rots2 = {nm: np.array(v) for nm, v in out.items()}
    f_ymins2 = []
    for f in sample:
        M, T, _, _ = skin_Matrices(c, (times, rots2, hips), f)
        f_ymins2.append(float(deform_subset(c, foot_idx, M, T)[:, 1].min()))
    rem = float(np.min(f_ymins2))
    if abs(rem) > 0.002:
        dtheta2 = float(np.clip((foot_err + rem * 0.85) / thigh_len, math.radians(-20.0), math.radians(20.0)))
        out2 = {nm: [] for nm in rots}
        for f in range(len(times)):
            w = 1.0 if weight_per_frame is None else float(weight_per_frame[f])
            rig = mp._Rig(c, (times, rots, hips), f)
            loc = list(rig.loc0)
            if abs(dtheta2 * w) > 1e-5:
                for S in ('Left', 'Right'):
                    rig.turn(loc, J[S + 'UpLeg'], mp._Rx(dtheta2 * w))
                    rig.turn(loc, J[S + 'Foot'], mp._Rx(-0.45 * dtheta2 * w))
            rig.quats(loc, out2)
        rots2 = {nm: np.array(v) for nm, v in out2.items()}
    return times, rots2, hips


def calibrate_seated(c, clip, pelvis_idx, foot_idx):
    times, rots, hips = clip
    hips = hips.copy()
    # Center horizontal pelvis around (0, -0.06) so Phil sits squarely on chair/bench origin
    hips[:, 0] -= float(np.median(hips[:, 0])) - c.jpos[c.J['Hips']][0]
    hips[:, 2] -= float(np.median(hips[:, 2]))
    pmins = []
    for f in range(0, len(times), max(1, len(times) // 20)):
        M, T, _, _ = skin_Matrices(c, (times, rots, hips), f)
        vp = deform_subset(c, pelvis_idx, M, T)
        pmins.append(float(vp[:, 1].min()))
    hips[:, 1] += SEAT_LOCAL_Y - float(np.median(pmins))
    return adjust_seated_legs_to_floor(c, (times, rots, hips), foot_idx)


def calibrate_sit_down(c, clip, pelvis_idx, foot_idx):
    times, rots, hips = clip
    hips = hips.copy()
    # Frame 0 standing foot error
    M0, T0, _, _ = skin_Matrices(c, (times, rots, hips), 0)
    dy_start = -float(deform_subset(c, foot_idx, M0, T0)[:, 1].min())
    # End frame seated pelvis error
    Mend, Tend, _, _ = skin_Matrices(c, (times, rots, hips), len(times) - 1)
    dy_end = SEAT_LOCAL_Y - float(deform_subset(c, pelvis_idx, Mend, Tend)[:, 1].min())
    # Blend weight following hip descent curve
    h0, h1 = float(hips[0, 1]), float(hips[-1, 1])
    span = h0 - h1 if abs(h0 - h1) > 1e-4 else 1.0
    w = np.clip((h0 - hips[:, 1]) / span, 0.0, 1.0)
    w_smooth = w * w * (3.0 - 2.0 * w)
    hips[:, 1] += dy_start * (1.0 - w_smooth) + dy_end * w_smooth
    times, rots, hips = adjust_seated_legs_to_floor(c, (times, rots, hips), foot_idx, weight_per_frame=w_smooth)
    # Prevent any foot penetration below y = 0 during transition
    for f in range(len(times)):
        M, T, _, _ = skin_Matrices(c, (times, rots, hips), f)
        fmin = float(deform_subset(c, foot_idx, M, T)[:, 1].min())
        if fmin < -0.001:
            hips[f, 1] -= fmin
    return times, rots, hips


def calibrate_sleep(c, clip, all_idx):
    times, rots, hips = clip
    hips = hips.copy()
    M0, T0, _, _ = skin_Matrices(c, (times, rots, hips), 0)
    v0 = deform_subset(c, all_idx, M0, T0)
    # Center body horizontally in X and Z so Phil lies centered on the bed origin
    cx = 0.5 * float(v0[:, 0].min() + v0[:, 0].max())
    cz = 0.5 * float(v0[:, 2].min() + v0[:, 2].max())
    hips[:, 0] -= cx
    hips[:, 2] -= cz
    ymins = []
    for f in range(0, len(times), max(1, len(times) // 16)):
        M, T, _, _ = skin_Matrices(c, (times, rots, hips), f)
        vf = deform_subset(c, all_idx, M, T)
        ymins.append(float(vf[:, 1].min()))
    hips[:, 1] += BED_LOCAL_Y - min(ymins)
    return times, rots, hips


def build():
    phil_src = os.path.join(CHAR_DIR, 'donors', 'phil.glb')
    styv_src = os.path.join(CHAR_DIR, 'donors', 'styv.glb')
    anims_dir = os.path.join(CHAR_DIR, 'donors', 'anims')

    c = mp.load(phil_src)
    pj_orig, pb_orig = glbio.read_glb(open(phil_src, 'rb').read())

    # Vertex subsets for fast, exact calibration
    foot_idx = np.nonzero(c.pos[:, 1] < 0.14)[0]
    pelvis_idx = np.nonzero((c.pos[:, 1] > 0.78) & (c.pos[:, 1] < 0.96) & (np.abs(c.pos[:, 0]) < 0.17))[0]
    all_idx = np.arange(0, len(c.pos), 3)  # dense 6,000-vertex subset across whole body

    # Map canonical joint names back to phil.glb node indices
    skin_joints = pj_orig['skins'][0]['joints']
    node_by_canon = {}
    for nd_idx in skin_joints:
        raw_name = pj_orig['nodes'][nd_idx].get('name', '')
        cname = mp.canon_name(glbio.short(raw_name), False)
        node_by_canon[cname] = nd_idx

    # Clip specifications: (target_key, src_glb, src_anim, kind, loop)
    specs = [
        ('idle', phil_src, 'idle', 'stand_idle_phil', True),
        ('walk', styv_src, 'walk', 'stand', True),
        ('run', styv_src, 'run', 'stand', True),
        ('idle_2', os.path.join(anims_dir, 'idles_0.glb'), 'Idle_03', 'stand', True),
        ('idle_3', os.path.join(anims_dir, 'idles_0.glb'), 'Idle_3', 'stand', True),
        ('idle_4', os.path.join(anims_dir, 'idles_0.glb'), 'Idle_4', 'stand', True),
        ('idle_11', os.path.join(anims_dir, 'idles_1.glb'), 'Idle_11', 'stand', True),
        ('sit_down', os.path.join(anims_dir, 'actions_5.glb'), 'Stand_to_Sit_Transition_M', 'sit_down', False),
        ('sit', os.path.join(anims_dir, 'actions_5.glb'), 'Chair_Sit_Idle_M', 'sit', True),
        ('sit_drink', os.path.join(anims_dir, 'actions_6.glb'), 'Sit_and_Drink', 'sit_drink', True),
        ('drink', os.path.join(anims_dir, 'actions_6.glb'), 'Stand_and_Drink', 'drink', False),
        ('ual_consume', os.path.join(anims_dir, 'UAL2_Standard.glb'), 'Consume', 'consume', False),
        ('sleep', os.path.join(anims_dir, 'actions_6.glb'), 'Sleep_Normally', 'sleep', True),
        ('ual_talk', os.path.join(anims_dir, 'UAL1_Standard.glb'), 'Idle_Talking_Loop', 'stand', True),
        ('ual_sword_idle', os.path.join(anims_dir, 'UAL1_Standard.glb'), 'Sword_Idle', 'stand', True),
        ('ual_sword_slash', os.path.join(anims_dir, 'UAL1_Standard.glb'), 'Sword_Attack', 'stand', False),
    ]

    # Preserve phil.glb's exact static accessors [0..7] and bufferViews [0..10] (mesh + IBMs + 3 JPEG maps)
    j_out = copy.deepcopy(pj_out_base := {
        k: v for k, v in pj_orig.items() if k not in ('accessors', 'bufferViews', 'animations', 'buffers')
    })
    j_out['asset'] = {'version': '2.0', 'generator': 'core/charactermodels/tools/build_phil_retarget.py'}
    base_bvs = copy.deepcopy(pj_orig['bufferViews'][:11])
    base_accs = copy.deepcopy(pj_orig['accessors'][:8])
    static_end = max(bv.get('byteOffset', 0) + bv['byteLength'] for bv in base_bvs)
    static_end_padded = static_end + ((-static_end) % 4)
    blobs = [pb_orig[:static_end] + b'\x00' * (static_end_padded - static_end)]
    cur_offset = static_end_padded

    j_out['bufferViews'] = base_bvs
    j_out['accessors'] = base_accs
    j_out['animations'] = []

    def append_acc(arr, kind, minmax=False):
        nonlocal cur_offset
        arr = np.ascontiguousarray(arr, dtype=np.float32)
        raw = arr.tobytes()
        pad = (-len(raw)) % 4
        bv_idx = len(j_out['bufferViews'])
        j_out['bufferViews'].append({
            'buffer': 0,
            'byteOffset': cur_offset,
            'byteLength': len(raw),
        })
        blobs.append(raw + (b'\x00' * pad if pad else b''))
        cur_offset += len(raw) + pad
        acc = {
            'bufferView': bv_idx,
            'componentType': 5126,
            'count': int(len(arr)),
            'type': kind,
        }
        if minmax:
            flat = arr.reshape(len(arr), -1)
            acc['min'] = [float(x) for x in flat.min(axis=0)]
            acc['max'] = [float(x) for x in flat.max(axis=0)]
        j_out['accessors'].append(acc)
        return len(j_out['accessors']) - 1

    print(f"Building phil.glb retarget pack (body_scale={BODY_SCALE}, seat={SEAT_WORLD_Y}m, bed={BED_WORLD_Y}m):")
    for key, src_glb, src_anim, kind, loop in specs:
        clip = mp.elbow_limit(c, mp.retarget(src_glb, src_anim, c))

        if kind == 'sleep':
            clip = apply_sleep_hands(c, clip)
        elif kind == 'sit_drink':
            clip = apply_face_sip(c, clip, 'Right', [[3.7, 7.3]], 0.4, [0.02, -0.02, 0.14])
        elif kind == 'drink':
            clip = apply_face_sip(c, clip, 'Left', [[2.4, 5.2]], 0.35, [-0.02, -0.02, 0.14])
        elif kind == 'consume':
            clip = apply_face_sip(c, clip, 'Left', [[0.3, 1.1]], 0.22, [-0.015, -0.02, 0.13])

        if loop:
            clip = remove_loop_drift(*clip)

        if kind == 'stand_idle_phil':
            clip = calibrate_standing(c, clip, foot_idx, all_idx, recenter_xz=True)
        elif kind in ('stand', 'drink', 'consume'):
            clip = calibrate_standing(c, clip, foot_idx, all_idx, recenter_xz=False)
        elif kind in ('sit', 'sit_drink'):
            clip = calibrate_seated(c, clip, pelvis_idx, foot_idx)
        elif kind == 'sit_down':
            clip = calibrate_sit_down(c, clip, pelvis_idx, foot_idx)
        elif kind == 'sleep':
            clip = calibrate_sleep(c, clip, all_idx)

        times, rots, hips = clip

        # Verify world-scaled bounds across frames
        sample_f = np.unique(np.linspace(0, len(times) - 1, min(len(times), 16)).astype(int))
        w_fmin, w_pmin, w_amin = [], [], []
        for f in sample_f:
            M, T, _, _ = skin_Matrices(c, clip, f)
            w_fmin.append(float(deform_subset(c, foot_idx, M, T)[:, 1].min()) * BODY_SCALE)
            w_pmin.append(float(deform_subset(c, pelvis_idx, M, T)[:, 1].min()) * BODY_SCALE)
            w_amin.append(float(deform_subset(c, all_idx, M, T)[:, 1].min()) * BODY_SCALE)

        t_acc = append_acc(times, 'SCALAR', minmax=True)
        samplers, channels = [], []
        for cname in c.joints:
            if cname not in rots:
                continue
            q_acc = append_acc(rots[cname], 'VEC4', minmax=False)
            samplers.append({'input': t_acc, 'output': q_acc, 'interpolation': 'LINEAR'})
            channels.append({'sampler': len(samplers) - 1, 'target': {'node': node_by_canon[cname], 'path': 'rotation'}})

        h_acc = append_acc(hips, 'VEC3', minmax=True)
        samplers.append({'input': t_acc, 'output': h_acc, 'interpolation': 'LINEAR'})
        channels.append({'sampler': len(samplers) - 1, 'target': {'node': node_by_canon['Hips'], 'path': 'translation'}})

        j_out['animations'].append({
            'name': key,
            'channels': channels,
            'samplers': samplers,
            'extras': {'loop': loop},
        })
        print(f"  {key:16s} | {times[-1]:5.2f}s ({len(times):3d}f) | loop={str(loop):5s} | "
              f"world foot_y=[{min(w_fmin):+.3f}..{max(w_fmin):+.3f}]m | "
              f"pelvis_y=[{min(w_pmin):+.3f}..{max(w_pmin):+.3f}]m | "
              f"body_min_y=[{min(w_amin):+.3f}..{max(w_amin):+.3f}]m")

    bin_chunk = b''.join(blobs)
    bin_chunk += b'\x00' * ((-len(bin_chunk)) % 4)
    j_out['buffers'] = [{'byteLength': len(bin_chunk)}]
    js_bytes = json.dumps(j_out, separators=(',', ':')).encode('utf-8')
    js_bytes += b' ' * ((-len(js_bytes)) % 4)

    total_len = 12 + 8 + len(js_bytes) + 8 + len(bin_chunk)
    glb_bytes = (
        struct.pack('<III', 0x46546C67, 2, total_len)
        + struct.pack('<II', len(js_bytes), 0x4E4F534A)
        + js_bytes
        + struct.pack('<II', len(bin_chunk), 0x004E4942)
        + bin_chunk
    )

    out_pieces = os.path.join(CHAR_DIR, 'pieces', 'phil.glb')
    out_godot = os.path.join(REPO_ROOT, 'godot', 'data', 'characters', 'phil.glb')
    for p in (out_pieces, out_godot):
        os.makedirs(os.path.dirname(p), exist_ok=True)
        with open(p, 'wb') as fh:
            fh.write(glb_bytes)
    print(f"Wrote {out_pieces} and {out_godot} ({len(glb_bytes) / 1e6:.2f} MB, {len(j_out['animations'])} clips).")


if __name__ == '__main__':
    build()
