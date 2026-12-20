"""Signature clips for the outlaw bands' leaders (core/region/PLAN-BANDIT-OUTFITS-AND-PROPS.md 2.2: "one signature idle or
gesture clip, built procedurally into clips.json", no paid motion). Each is the leader's idle with one gesture of their own
in it: the gesture eases in from the idle's own pose, plays, and eases back to it, so the clip loops on itself and the
crowd can play it as the leader's idle (sim_crowd._pick_idle_clip reads the outfit's `signature_clip`). The arms the
gesture does not use keep the idle's pose, so the weapon in the right hand stays where every other clip of theirs holds it.

Built like tools/xanadu_clips.py (from idle_4's first frame, make_pieces' rig, the two-bone arm solve and the grip frames),
with one addition: the gesture's arm is solved every frame and then blended joint by joint from the idle's rotations
(slerp by the gesture's weight), so a weight of 0 is the idle exactly. Distances are a man's, in metres, in the figure's
frame (+y up, +z forward, the right side sd * x), scaled by the arm's length so they land on every body.

The held props are the leaders' own (godot_native_peoples.json `hold`): a hand that lifts a prop is turned by its grip
frame (Y the prop's axis out of the fist, Z the fingers' way; X = Y x Z out of the palm).

- sig_skein_cutter   BF-04  the turned disc brought up to the chest, turned face-down and pressed to it (the band's oath)
- sig_dry_tongue     BF-05  the cracked waterskin lifted to the ear and shaken, the head cocked to hear what is left
- sig_davo           BF-06  the cracked lens raised to the eye and peered through, the head following it
- sig_zero_nine      BF-07  a sentry machine's scan: the head stepping left, centre, right; two taps on the dead-cell badge
- sig_black_annis    BF-08  the aurochs horn raised high over the head in a boast, shaken twice, the chest out
- sig_shadow_abbot   BF-11  stillness: the head bowed, the breath slow, the head lifting once to look aside and bowing again
- sig_old_woman_crow BF-12  the painted hand raised before her, palm out, held: the rock's warning
- sig_laughs_at_walls BF-12 her son the war leader's laugh: the head thrown back, the shoulders shaking
- sig_interdictor    BF-13  the oracle bone held out on the palm and weighed, the head tilted, reading it
- sig_ostler         BF-14  the goad tapped against the boot, idly, a stablemaster's habit (both his outfits)
- sig_aurel_stele    BF-16  the forged pass held up and out before him, the chin raised, shown round the room
- sig_ashkara        BF-17  the halved finial charm touched to the brow, the head bowed to it
- sig_manua          PF-02  a pilot's look: the left hand shading the eyes, the head sweeping the horizon
- sig_torva          PF-07  the bronze oar planted upright beside the right foot, both hands on the loom, a slow look round
- sig_brann          PF-08  the Lake-Speaker's address: the left hand opening palm-up to the listeners, two nods
"""
import math

import numpy as np

import glbio
import make_pieces as mp
from trade_clips import _Pose, _loop, _done


def _Rz(a):
    return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])


def _ss(x):
    x = min(max(x, 0.0), 1.0)
    return x * x * (3.0 - 2.0 * x)


def _w(t, cycle, a, b, c, d):
    """the gesture's weight: 0 to a, eased up to 1 by b, held to c, eased down to 0 by d (fractions of the cycle)"""
    u = t / cycle
    if u <= a or u >= d:
        return 0.0
    if u < b:
        return _ss((u - a) / (b - a))
    if u <= c:
        return 1.0
    return _ss((d - u) / (d - c))


def _arm_joints(p, S):
    return [p.J[n] for n in (S + 'Shoulder', S + 'Arm', S + 'ForeArm', S + 'Hand') if n in p.J]


def _blend(p, rest, loc, S, w):
    """arm S of loc taken back toward rest's rotations: w 1 keeps loc's, w 0 is rest's (the idle's)"""
    for j in _arm_joints(p, S):
        a = np.array(glbio.mat_quat(rest[j]), float)
        b = np.array(glbio.mat_quat(loc[j]), float)
        loc[j] = mp._qm(mp._slerp(a, b, float(w)))


def _palms(p, loc, S, T, X, Z, pole, frac=0.95):
    """hand S at T with its palm facing X and its fingers along Z"""
    X = np.asarray(X, float) / np.linalg.norm(X)
    Z = np.asarray(Z, float) - X * X.dot(Z)
    Z = Z / np.linalg.norm(Z)
    p.grip_clamped(loc, S, T, np.cross(Z, X), Z, pole, frac)


class _Clip:
    """the frame loop every clip here shares: per frame, the idle's rotations, the body turned by the clip, the gesture's
    arms solved and blended from the idle by their weights"""

    def __init__(self, c, clip, cycle):
        self.p = _Pose(c, clip)
        self.cycle = cycle
        self.k = self.p.arm_len('Right') / 0.537
        self.times = _loop(cycle)
        self.out = {nm: [] for nm in self.p.rig.names}

    def head(self, loc):
        _, P = self.p.rig.fk(loc)
        return P[self.p.J['Head']]

    def run(self, frame):
        """frame(t, loc) poses loc and returns {side: weight} for the arms it solved"""
        p = self.p
        for t in self.times:
            loc = list(p.rig.loc0)
            arms = frame(float(t), loc)
            rest = list(p.rig.loc0)
            for S, w in arms.items():
                _blend(p, rest, loc, S, w)
            p.rig.quats(loc, out=self.out)
        return _done(p, self.times, self.out)


def sig_skein_cutter(c, clip, cycle=7.0):
    """the turned disc (L) brought up before the chest face-up, looked at, turned face-down and pressed to the chest a
    breath, then let down again"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.08, 0.30, 0.78, 0.94)
        turn = _ss((t / cycle - 0.40) / 0.14)                       # 0 face-up, 1 face-down
        press = _ss((t / cycle - 0.52) / 0.10) * (1 - _ss((t / cycle - 0.74) / 0.06))
        p.turn(loc, 'Spine1', mp._Rx(0.04 * w))
        p.turn(loc, 'Head', mp._Rx((0.34 - 0.18 * turn) * w))
        T = p.chest + np.array([s * 0.08 * k, -0.02 * k, (0.30 - 0.14 * press) * k])
        X = np.array([0.0, 1.0 - 2.0 * turn, -0.35 * turn])            # the palm turning from the sky to the chest
        _palms(p, loc, 'Left', T, X, [-s * 0.35, 0.10, 1.0], p.poleL(0.9, -1.0, -0.4))
        return {'Left': w}
    return C.run(frame)


def sig_dry_tongue(c, clip, cycle=6.0):
    """the cracked waterskin (L) lifted beside the ear and shaken, the head cocked to it, listening for what is left"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.26, 0.74, 0.92)
        sh = 0.022 * math.sin(2 * math.pi * 3.5 * t) * _ss((t / cycle - 0.30) / 0.06) * (1 - _ss((t / cycle - 0.66) / 0.06))
        p.turn(loc, 'Head', _Rz(-s * 0.20 * w) @ mp._Rx(0.06 * w))
        T = p.shL + np.array([s * (0.10 + sh) * k, 0.10 * k, 0.12 * k])
        p.grip_clamped(loc, 'Left', T, [0.0, 1.0, 0.15], [-s * 0.7, 0.0, 0.7], p.poleL(1.0, -0.8, -0.2), 0.95)
        return {'Left': w}
    return C.run(frame)


def sig_davo(c, clip, cycle=7.0):
    """the cracked lens (L) raised to the left eye, peered through with small turns of the head, and lowered"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.08, 0.28, 0.76, 0.92)
        look = 0.10 * math.sin(2 * math.pi * (t / cycle - 0.28) / 0.48 * 1.5) * _ss((t / cycle - 0.28) / 0.06)
        p.turn(loc, 'Spine1', mp._Rx(0.05 * w))
        p.turn(loc, 'Head', mp._Ry(look * w) @ mp._Rx(0.06 * w))
        hd = C.head(loc)
        T = hd + np.array([s * 0.04 * k, 0.07 * k, 0.17 * k])
        _palms(p, loc, 'Left', T, [s * 0.2, 0.0, -1.0], [-s * 0.3, 1.0, 0.0], p.poleL(0.9, -1.0, -0.2))
        return {'Left': w}
    return C.run(frame)


def sig_zero_nine(c, clip, cycle=6.0):
    """a sentry machine's scan: the head stepping left, centre, right and back in quick turns with stops between; the
    left hand tapping the dead-cell badge on the chest twice"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd
    steps = [(0.00, 0.0), (0.14, 0.42), (0.36, 0.0), (0.50, -0.42), (0.72, 0.0)]

    def frame(t, loc):
        u = t / cycle
        yaw = 0.0
        for (a, va), (b, vb) in zip(steps, steps[1:] + [(1.0, 0.0)]):
            if a <= u < b:
                yaw = va + (vb - va) * _ss((u - a) / 0.05)            # each turn in a quarter second, then a stop
        p.turn(loc, 'Head', mp._Ry(yaw))
        w = _w(t, cycle, 0.76, 0.82, 0.94, 0.995)
        tap = max(0.0, math.sin(2 * math.pi * (u - 0.82) / 0.06)) if 0.82 < u < 0.94 else 0.0
        T = p.chest + np.array([s * 0.07 * k, 0.05 * k, (0.17 + 0.04 * (1 - tap)) * k])
        _palms(p, loc, 'Left', T, [0.0, 0.0, -1.0], [-s * 0.5, 0.8, 0.0], p.poleL(0.9, -1.0, -0.4))
        return {'Left': w}
    return C.run(frame)


def sig_black_annis(c, clip, cycle=6.0):
    """the aurochs horn (L) raised high over the head in a boast, the chest out and the head up, shaken twice at the top"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.26, 0.70, 0.90)
        u = t / cycle
        shake = 0.035 * math.sin(2 * math.pi * (u - 0.34) / 0.12) if 0.34 < u < 0.58 else 0.0
        p.turn(loc, 'Spine1', mp._Rx(-0.07 * w))
        p.turn(loc, 'Head', mp._Rx(-0.26 * w) @ mp._Ry(-s * 0.10 * w))
        T = p.shL + np.array([s * 0.12 * k, (0.42 + shake) * k, 0.10 * k])
        p.grip_clamped(loc, 'Left', T, [s * 0.15, 1.0, 0.35], [-s * 0.6, 0.0, 0.8], p.poleL(1.0, -0.6, -0.3), 0.95)
        return {'Left': w}
    return C.run(frame)


def sig_shadow_abbot(c, clip, cycle=8.0):
    """stillness: the head bowed and the breath slow and deep; once a cycle the head lifts and turns to look aside, holds,
    and bows again (no arm moves: the sword and the bow stay as the idle holds them)"""
    C = _Clip(c, clip, cycle)
    p = C.p

    def frame(t, loc):
        a = 2 * math.pi * t / cycle
        look = _w(t, cycle, 0.46, 0.58, 0.72, 0.86)
        p.turn(loc, 'Spine1', mp._Rx(0.03 + 0.02 * math.sin(2 * a)))
        p.turn(loc, 'Head', mp._Ry(0.38 * look) @ mp._Rx(0.36 * (1 - look) + 0.02))
        return {}
    return C.run(frame)


def sig_old_woman_crow(c, clip, cycle=7.0):
    """the painted hand (L) raised before her at the shoulder, palm out, and held there, the head up: the painted rock's
    warning; then let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.08, 0.30, 0.74, 0.92)
        p.turn(loc, 'Head', mp._Rx(-0.12 * w))
        T = p.shL + np.array([s * 0.05 * k, 0.04 * k, 0.36 * k])
        _palms(p, loc, 'Left', T, [0.0, 0.05, 1.0], [-s * 0.10, 1.0, 0.0], p.poleL(1.0, -1.0, -0.2), 0.95)
        return {'Left': w}
    return C.run(frame)


def sig_interdictor(c, clip, cycle=8.0):
    """the oracle bone (L) held out on the palm before the chest and weighed (the hand bobbing), the head tilted and
    bowed, reading it; then let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.24, 0.78, 0.94)
        u = t / cycle
        bob = 0.025 * math.sin(2 * math.pi * (u - 0.24) / 0.18) if 0.24 < u < 0.60 else 0.0
        p.turn(loc, 'Spine1', mp._Rx(0.06 * w))
        p.turn(loc, 'Head', _Rz(s * 0.16 * w) @ mp._Rx(0.38 * w))
        T = p.chest + np.array([s * 0.06 * k, (-0.10 + bob) * k, 0.32 * k])
        _palms(p, loc, 'Left', T, [0.0, 1.0, 0.0], [-s * 0.4, 0.0, 1.0], p.poleL(0.9, -1.0, -0.4))
        return {'Left': w}
    return C.run(frame)


def sig_ostler(c, clip, cycle=4.0):
    """the riding goad (R) tapped against the right boot, idly, three times a cycle, the wrist flicking it; the head
    turning slowly as he watches the yard"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    sd = p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.0, 0.12, 0.88, 1.0)
        f = 0.5 - 0.5 * math.cos(2 * math.pi * 3.0 * t / cycle)        # 0 drawn back, 1 the tap
        p.turn(loc, 'Head', mp._Ry(0.18 * math.sin(2 * math.pi * t / cycle) * w))
        T = p.shR + np.array([sd * 0.11 * k, -0.47 * k, 0.12 * k])
        Y = np.array([sd * 0.15, -0.55 - 0.25 * f, 0.80 - 0.90 * f])     # the goad's tip swung back to the boot
        p.grip_clamped(loc, 'Right', T, Y, [-sd * 0.3, -0.6, -0.5], p.poleR(0.5, -1.0, -0.4), 0.95)
        return {'Right': w}
    return C.run(frame)


def sig_aurel_stele(c, clip, cycle=7.0):
    """the forged pass (L) held up and out before him at the chest, face out, the chin raised, the head turning to show
    it round the room; then let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.24, 0.76, 0.92)
        u = t / cycle
        sweep = 0.24 * math.sin(2 * math.pi * (u - 0.24) / 0.52) if 0.24 < u < 0.76 else 0.0
        p.turn(loc, 'Spine1', mp._Rx(-0.05 * w) @ mp._Ry(0.5 * sweep * w))
        p.turn(loc, 'Head', mp._Rx(-0.18 * w) @ mp._Ry(0.5 * sweep * w))
        T = p.shL + np.array([-s * 0.02 * k, -0.06 * k, 0.40 * k])
        _palms(p, loc, 'Left', T, [0.0, 0.35, -1.0], [-s * 0.2, 1.0, 0.0], p.poleL(1.0, -1.0, -0.3), 0.95)
        return {'Left': w}
    return C.run(frame)


def sig_ashkara(c, clip, cycle=7.0):
    """the halved finial charm (L) touched to the brow, the head bowed to it a breath; then let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.10, 0.32, 0.66, 0.86)
        p.turn(loc, 'Spine1', mp._Rx(0.04 * w))
        p.turn(loc, 'Head', mp._Rx(0.22 * w))
        hd = C.head(loc)
        T = hd + np.array([s * 0.01 * k, 0.10 * k, 0.15 * k])
        _palms(p, loc, 'Left', T, [0.0, -0.25, -1.0], [-s * 0.25, 1.0, 0.0], p.poleL(0.9, -1.0, -0.3))
        return {'Left': w}
    return C.run(frame)


def sig_manua(c, clip, cycle=8.0):
    """a pilot's look to the horizon: the left hand raised to shade the eyes, palm down, the head sweeping slowly from one
    side to the other and back; then let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.20, 0.80, 0.94)
        u = t / cycle
        sweep = 0.40 * math.sin(2 * math.pi * (u - 0.20) / 0.60) if 0.20 < u < 0.80 else 0.0
        p.turn(loc, 'Spine1', mp._Ry(0.35 * sweep * w))
        p.turn(loc, 'Head', mp._Ry(0.65 * sweep * w) @ mp._Rx(-0.06 * w))
        hd = C.head(loc)
        T = hd + np.array([s * 0.01 * k, 0.11 * k, 0.15 * k])
        _palms(p, loc, 'Left', T, [0.0, -1.0, -0.15], [-s * 0.85, 0.0, 0.5], p.poleL(1.0, -0.7, -0.3))
        return {'Left': w}
    return C.run(frame)


def sig_torva(c, clip, cycle=7.0):
    """the bronze oar (R) planted upright beside the right foot, the right hand on the loom at the waist and the left over
    it at the chest, a slow look round; the oar is gripped well up its loom, so its blade stands clear of the floor"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    sd = p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.0, 0.16, 0.84, 1.0)
        a = 2 * math.pi * t / cycle
        p.turn(loc, 'Spine', mp._Rx(-0.02 + 0.01 * math.sin(a)))
        p.turn(loc, 'Head', mp._Ry(0.30 * math.sin(a) * w) @ mp._Rx(-0.04 * w))
        x = p.shR[0] + sd * 0.12 * k
        z = p.shR[2] + 0.20 * k
        TR = np.array([x, p.shR[1] - 0.42 * k, z])
        TL = np.array([x, p.shR[1] - 0.16 * k, z])
        p.grip_clamped(loc, 'Right', TR, [0.0, 1.0, 0.0], [-sd * 0.6, 0.0, 0.8], p.poleR(0.4, -1.0, -0.3), 0.95)
        p.grip_clamped(loc, 'Left', TL, [0.0, 1.0, 0.0], [sd * 0.6, 0.0, 0.8], p.poleL(0.8, -1.0, -0.3), 0.95)
        return {'Right': w, 'Left': w}
    return C.run(frame)


def sig_brann(c, clip, cycle=6.0):
    """the Lake-Speaker's address: the left hand opening out palm-up toward the listeners, two slow nods as he makes his
    point, the head turned to them; then the hand let down"""
    C = _Clip(c, clip, cycle)
    p, k = C.p, C.k
    s = -p.sd

    def frame(t, loc):
        w = _w(t, cycle, 0.06, 0.24, 0.72, 0.90)
        u = t / cycle
        nod = 0.10 * max(0.0, math.sin(2 * math.pi * (u - 0.30) / 0.20)) if 0.30 < u < 0.70 else 0.0
        p.turn(loc, 'Spine1', mp._Ry(-s * 0.08 * w))
        p.turn(loc, 'Head', mp._Ry(-s * 0.14 * w) @ mp._Rx(nod))
        T = p.shL + np.array([s * 0.22 * k, -0.22 * k, 0.30 * k])
        _palms(p, loc, 'Left', T, [-s * 0.15, 1.0, 0.0], [s * 0.45, 0.0, 1.0], p.poleL(0.9, -1.0, -0.4))
        return {'Left': w}
    return C.run(frame)


def sig_laughs_at_walls(c, clip, cycle=5.0):
    """the laugh he is named for: the head thrown back, the shoulders shaking, then the chest folding forward a little
    with it; the lance and the painted hand stay as the idle holds them"""
    C = _Clip(c, clip, cycle)
    p = C.p

    def frame(t, loc):
        w = _w(t, cycle, 0.08, 0.22, 0.74, 0.92)
        u = t / cycle
        fold = _ss((u - 0.50) / 0.14) * w
        shake = 0.035 * math.sin(2 * math.pi * 7.0 * t / cycle) * w
        p.turn(loc, 'Spine1', mp._Rx(-0.08 * w + 0.16 * fold + shake))
        p.turn(loc, 'Spine2', mp._Rx(0.5 * shake))
        p.turn(loc, 'Head', mp._Rx(-0.42 * w + 0.36 * fold - shake))
        return {}
    return C.run(frame)


OUTLAW_LEADER_KINDS = {
    'sig_laughs_at_walls': sig_laughs_at_walls,
    'sig_skein_cutter': sig_skein_cutter, 'sig_dry_tongue': sig_dry_tongue, 'sig_davo': sig_davo,
    'sig_zero_nine': sig_zero_nine, 'sig_black_annis': sig_black_annis, 'sig_shadow_abbot': sig_shadow_abbot,
    'sig_old_woman_crow': sig_old_woman_crow, 'sig_interdictor': sig_interdictor, 'sig_ostler': sig_ostler,
    'sig_aurel_stele': sig_aurel_stele, 'sig_ashkara': sig_ashkara, 'sig_manua': sig_manua, 'sig_torva': sig_torva,
    'sig_brann': sig_brann,
}
