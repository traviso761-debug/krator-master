"""Clips made for the Xanadu sphere's people (2026-12-05, the animation session after xs06): work and carrying the sphere
asks for and no library or earlier made clip covers. data/clips.json derive {'trade': <kind>, 'from': <base clip>}, read by
make_pieces.derived_clips through trade_clips.make. Built like tools/trade_clips.py: a base clip's frame (the idle, the
stool sit or every frame of the walk) re-posed with make_pieces' rig, the hands put by the two-bone arm solve and turned by
their grip frames, the legs solved where the figure braces or bends. Distances are metres in the figure's frame (+y up,
+z forward, the right side _side(c) * x), the floor at y = 0.

- net_haul: hauling a net in over a boat's gunwale, hand over hand, bent over the side, rocking back on each pull. Fitted to the
  Xanadu fishing boat (godot/krator/xa_fishing_boat.gd): the hauler stands on the floor facing the side, the gunwale's
  inner face GUNWALE_Z ahead of the hips and its cap GUNWALE_Y over the floor (0.56 m: the boat's sheer 0.68 over its
  floor 0.12). The net comes up over the cap, so the hands take it just above the cap and draw it up to the chest.
- net_stack: the second hand: takes the hauled net from the hauler at his right and lays it down on the heap before him.
  net_stack_l: the same with the hauler at his left.
- walk_yoke: walking under a shoulder pole (the strongbow_porter_yoke prop), the right hand steadying it before the
  shoulder, the left arm swinging as the walk has it.
- carry_body_shoulder: walking with a body over the right shoulder, both arms round its thighs before the chest.
- guard_spear_rest: a sentry at ease, the spear upright beside the right foot, the right hand on it at the waist.
- count_coins: seated at a table counting coin from a heap into stacks, the left hand keeping the heap, the right sliding
  coin across and tapping each stack.
- mend_net: seated on a stool with a net over the knees, the left hand holding a mesh up, the right passing the netting
  needle through it and drawing the twine tight.
- applaud_stand, laugh_stand, invoke_arms_raised: standing applause (FESTIVAL), a laugh (SOCIALIZE) and an invocation with
  the arms raised (WORSHIP, PRIEST). Hand-keyed: Meshy's animation library has none of the three.
"""
import math

import numpy as np

import make_pieces as mp
from trade_clips import _Pose, _loop, _done, _k


def _Rz(a):
    return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])

GUNWALE_Y = 0.56      # the fishing boat's gunwale cap over its floor
GUNWALE_Z = 0.32      # its inner face ahead of the hauler's hips (the knees braced a hand short of it) (the boat's stand mark puts him there)


def _legs_to(p, loc, feet, pole=(0.0, 0.0, 1.0)):
    """each leg solved so its ankle comes to feet[S] (the knees toward pole, a little out)"""
    J = p.J
    for S in ('Left', 'Right'):
        s = p.sd if S == 'Right' else -p.sd
        pl = np.array(pole, float) + np.array([s * 0.25, 0.0, 0.0])
        p.rig.reach(loc, J[S + 'UpLeg'], J[S + 'Leg'], J[S + 'Foot'], feet[S], pl)
        # the foot kept flat as the idle has it
        Rw, _ = p.rig.fk(loc)
        loc[J[S + 'Foot']] = Rw[p.c.parents[J[S + 'Foot']]].T @ p._foot_rw[S]


def _feet(p):
    J = p.J
    Rw, P = p.rig.fk(list(p.rig.loc0))
    p._foot_rw = {S: Rw[J[S + 'Foot']] for S in ('Left', 'Right')}
    return {S: P[J[S + 'Foot']].copy() for S in ('Left', 'Right')}


def _knuckles(Y, Zwant):
    """a grip's Z (the fingers' way) square to the handle Y, nearest Zwant"""
    Y = np.asarray(Y, float) / np.linalg.norm(Y)
    Z = np.asarray(Zwant, float) - Y * Y.dot(Zwant)
    return Z / np.linalg.norm(Z)


def net_haul(c, clip, cycle=2.0):
    """hand over hand: each hand takes the net just over the gunwale's cap, draws it up and back to the chest as the body
    rocks back off its braced knees (it stays bent over the side: idle_4 already leans back, so a standing pull fell
    20 cm short of the cap), lets it fall inboard beside the hip and goes forward again over the net to the cap; the
    hands half a cycle apart, so the body rocks back twice a cycle"""
    p = _Pose(c, clip)
    sd, J = p.sd, p.J
    feet = _feet(p)
    hips0 = np.array(p.rig.hips, float)
    hy = float(hips0[1])
    k = p.arm_len('Right') / 0.537
    gz = hips0[2] + GUNWALE_Z
    cap = GUNWALE_Y
    # one hand's path over its cycle: [x (outward is its own side), y, z]
    keys = [(0.00, [0.06, cap + 0.08, gz + 0.04], ''),                # taken at the cap
            (0.42, [0.15, hy + 0.08, hips0[2] + 0.14], 'io'),           # drawn up to the chest
            (0.54, [0.27, hy - 0.06, hips0[2] + 0.10], 'io'),           # let go inboard beside the hip
            (0.80, [0.15, cap + 0.30, gz - 0.04], 'io'),                # forward again over the line
            (1.00, [0.06, cap + 0.08, gz + 0.04], 'io')]
    times, out, hs = _loop(cycle), {nm: [] for nm in p.rig.names}, []
    for t in times:
        w = 0.5 + 0.5 * math.cos(4 * math.pi * t / cycle)            # 1 at each catch, 0 between, as each pull ends
        lean = 1.02 + 0.14 * w                                       # bent over the side throughout, rocking back on each pull
        p.rig.hips = hips0 + np.array([0.0, -0.13 * k - 0.03 * w, -0.08 - 0.04 * w])
        loc = list(p.rig.loc0)
        _legs_to(p, loc, feet)
        p.turn(loc, 'Spine', mp._Rx(lean * 0.55))
        p.turn(loc, 'Spine1', mp._Rx(lean * 0.30))
        p.turn(loc, 'Spine2', mp._Rx(lean * 0.15))
        p.turn(loc, 'Head', mp._Rx(-0.25))                               # eyes on the hands, not the floor
        _, P = p.rig.fk(loc)
        for S, ph in (('Right', 0.0), ('Left', 0.5)):
            s = sd if S == 'Right' else -sd
            u = ((t / cycle) + ph) % 1.0
            x, y, z = _k(keys, u)
            T = np.array([s * x, y, z])
            pivot = np.array([s * 0.02, cap + 0.02, gz + 0.05])
            Y = T - pivot                                            # the line runs down from the fist to the cap
            if np.linalg.norm(Y) < 0.05:
                Y = np.array([0.0, 1.0, -0.3])
            Z = _knuckles(Y, [-s * 0.45, -0.35, -0.8])               # fingers over the line, toward the body
            pole = p.poleR(0.55, -1.0, -0.25) if S == 'Right' else p.poleL(0.55, -1.0, -0.25)
            p.grip_clamped(loc, S, T, Y, Z, pole, 0.97)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _done(p, times, out, hs)


def net_stack(c, clip, cycle=2.6, side=1.0):
    """the second hand at the net: turned to the right (side -1: the left) he takes the hauled net from the hauler, turns back and stoops to
    lay it down in folds on the heap before him, then straightens and turns for the next armful"""
    p = _Pose(c, clip)
    sd = p.sd
    feet = _feet(p)
    hips0 = np.array(p.rig.hips, float)
    hy = float(hips0[1])
    k = p.arm_len('Right') / 0.537
    z0 = float(hips0[2])
    T = lambda f: f * cycle
    # [turn, lean, drop, take/lay blend 0..1 (0 the take at the right, 1 the heap ahead), hand spread]
    keys = [(0.00, [0.55, 0.12, 0.00, 0.0, 0.12], ''),
            (T(0.18), [0.55, 0.14, 0.02, 0.0, 0.14], 'io'),          # gathering it
            (T(0.48), [0.00, 0.70, 0.14, 1.0, 0.22], 'io'),          # down onto the heap
            (T(0.62), [-0.04, 0.74, 0.15, 1.0, 0.26], 'io'),         # spread out in a fold
            (T(0.85), [0.40, 0.25, 0.04, 0.2, 0.14], 'io'),
            (cycle, [0.55, 0.12, 0.00, 0.0, 0.12], 'io')]
    take = np.array([side * sd * 0.40, hy + 0.04, z0 + 0.22])
    heap = np.array([0.0, 0.40, z0 + 0.50])
    times, out, hs = _loop(cycle), {nm: [] for nm in p.rig.names}, []
    for t in times:
        turn, lean, drop, b, spread = _k(keys, t)
        p.rig.hips = hips0 + np.array([0.0, -drop * k, -0.06 * lean])
        loc = list(p.rig.loc0)
        _legs_to(p, loc, feet)
        p.turn(loc, 'Spine', mp._Ry(side * sd * turn * 0.45) @ mp._Rx(lean * 0.55))
        p.turn(loc, 'Spine1', mp._Ry(side * sd * turn * 0.35) @ mp._Rx(lean * 0.30))
        p.turn(loc, 'Spine2', mp._Ry(side * sd * turn * 0.20) @ mp._Rx(lean * 0.15))
        p.turn(loc, 'Head', mp._Rx(0.25 - 0.10 * lean))
        mid = take * (1 - b) + heap * b
        for S in ('Right', 'Left'):
            s = sd if S == 'Right' else -sd
            Tg = mid + np.array([s * spread, 0.0, 0.0])
            Y = np.array([-s, 0.0, 0.15])                            # the net's edge across the two fists
            Z = _knuckles(Y, [0.0, -0.6, 0.8])
            pole = p.poleR(1.0, -0.8, -0.3) if S == 'Right' else p.poleL(1.0, -0.8, -0.3)
            p.grip_clamped(loc, S, Tg, Y, Z, pole, 0.96)
        p.rig.quats(loc, out)
        hs.append(p.rig.hips.copy())
    return _done(p, times, out, hs)


def net_stack_l(c, clip, cycle=2.6):
    """net_stack mirrored: the hauler at his left (a net hauled over the other gunwale from the heap's side)"""
    return net_stack(c, clip, cycle, side=-1.0)


def walk_yoke(c, clip):
    """walking under a porter's shoulder pole on the right shoulder: the walk's legs and left arm, the right hand over the
    pole a hand's breadth before the shoulder, the body leaning a little forward and away from the load"""
    times, rots, hips = clip
    out = {nm: [] for nm in rots}
    for f in range(len(times)):
        p = _Pose(c, clip, f)
        sd = p.sd
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(0.07) @ _Rz(sd * 0.03))
        p.turn(loc, 'Head', _Rz(-sd * 0.04))
        _, P = p.rig.fk(loc)
        sh = P[p.J['RightArm']]
        T = sh + np.array([-sd * 0.02, 0.02, 0.28])               # the pole's fore end, the forearm along it
        Y = np.array([0.0, 0.05, 1.0])                               # the pole fore and aft
        Z = _knuckles(Y, [-sd * 1.0, -0.5, 0.0])                     # fingers over it, toward the neck
        if np.cross(Y, Z)[1] > 0:                                    # the palm down on the pole
            Y = -Y
        p.grip_clamped(loc, 'Right', T, Y, Z, np.array([sd * 0.30, -1.0, -0.2]), 0.95)
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


def carry_body_shoulder(c, clip):
    """walking with a body over the right shoulder (a fireman's carry): the walk's legs, both forearms across the carried
    body's thighs before the chest, the body leaning forward under the weight"""
    times, rots, hips = clip
    out = {nm: [] for nm in rots}
    for f in range(len(times)):
        p = _Pose(c, clip, f)
        sd = p.sd
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(0.16) @ _Rz(sd * 0.05))
        p.turn(loc, 'Spine1', mp._Rx(0.06))
        p.turn(loc, 'Head', mp._Rx(-0.12) @ _Rz(-sd * 0.05))
        _, P = p.rig.fk(loc)
        shR, shL = P[p.J['RightArm']], P[p.J['LeftArm']]
        # the carried thighs lie across the front of the right shoulder; the right arm round them, the left hand on them
        p.reach(loc, 'Right', shR + np.array([-sd * 0.12, -0.10, 0.24]), np.array([sd * 0.7, -0.6, 0.4]))
        p.reach(loc, 'Left', shR + np.array([-sd * 0.04, -0.22, 0.30]), np.array([-sd * 0.6, -0.8, 0.0]))
        p.rig.quats(loc, out)
    return times, {nm: np.array(v) for nm, v in out.items()}, hips


def guard_spear_rest(c, clip, cycle=6.0):
    """a sentry at ease with a spear: the shaft upright beside the right foot, the right hand on it at the waist with the
    forearm forward, the left arm at the side; a slow breath and a glance either way. The spear props are gripped 0.68 to
    0.75 m above the butt, so no standing hand grounds one: the butt stands a hand or two clear of the floor"""
    p = _Pose(c, clip)
    sd = p.sd
    feet = _feet(p)
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        a = 2 * math.pi * t / cycle
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(-0.02 + 0.01 * math.sin(a)))
        p.turn(loc, 'Head', mp._Ry(0.22 * math.sin(a)) @ mp._Rx(-0.04))
        _, P = p.rig.fk(loc)
        shR = P[p.J['RightArm']]
        T = np.array([shR[0] + sd * 0.10, shR[1] - 0.44, feet['Right'][2] + 0.16])
        p.grip_clamped(loc, 'Right', T, [0.0, 1.0, 0.0], [-sd * 0.6, 0.0, 0.8], p.poleR(0.4, -1.0, -0.3), 0.95)
        p.rig.quats(loc, out)
    return _done(p, times, out)


def count_coins(c, clip, cycle=3.0):
    """seated at a table counting coin: the heap before the left hand, the right hand drawing a coin from it across to the
    stacks on the right and tapping it down, twice a cycle, the head bowed to the work"""
    p = _Pose(c, clip)
    sd = p.sd
    table = p.chest[1] - 0.24
    z = p.chest[2] + 0.36
    heap = np.array([-sd * 0.10, table + 0.01, z])
    stack = np.array([sd * 0.16, table + 0.01, z - 0.02])
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(0.14))
        p.turn(loc, 'Spine1', mp._Rx(0.06))
        u = (2 * t / cycle) % 1.0
        b = 0.5 - 0.5 * math.cos(math.pi * min(u / 0.6, 1.0)) if u < 0.6 else 1.0 - (u - 0.6) / 0.4
        tap = 0.02 * max(0.0, math.sin(math.pi * (u - 0.55) / 0.12)) if 0.55 < u < 0.67 else 0.0
        tip = heap * (1 - b) + stack * b + np.array([0.0, 0.03 + 0.03 * math.sin(math.pi * b) + tap, 0.0])
        p.turn(loc, 'Head', mp._Rx(0.45) @ mp._Ry(-sd * 0.12 * (b - 0.5)))
        p.flat_clamped(loc, 'Right', tip, p.poleR(0.8, -1.0, -0.1))
        p.flat_clamped(loc, 'Left', heap + np.array([-sd * 0.10, 0.0, 0.02]), p.poleL(0.8, -1.0, -0.1))
        p.rig.quats(loc, out)
    return _done(p, times, out)


def mend_net(c, clip, cycle=2.4):
    """mending a net seated on a stool: the net over the knees, the left hand holding a torn mesh up before the chest, the
    right hand passing the netting needle round through it and drawing the twine out tight to the right"""
    p = _Pose(c, clip)
    sd = p.sd
    lap = p.chest[1] - 0.30
    z0 = p.chest[2]
    mesh = np.array([-sd * 0.06, lap + 0.20, z0 + 0.30])
    T = lambda f: f * cycle
    keys = [(0.0, [0.10, 0.00, 0.02], ''), (T(0.30), [0.02, 0.05, 0.05], 'io'), (T(0.45), [-0.02, -0.02, 0.02], 'io'),
            (T(0.75), [0.26, 0.08, -0.04], 'io'), (cycle, [0.10, 0.00, 0.02], 'io')]
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        loc = list(p.rig.loc0)
        x, y, zz = _k(keys, t)
        p.turn(loc, 'Spine', mp._Rx(0.16))
        p.turn(loc, 'Spine1', mp._Rx(0.06))
        p.turn(loc, 'Head', mp._Rx(0.42))
        R = mesh + np.array([sd * x, y, zz])
        p.grip_clamped(loc, 'Right', R, [-sd * 0.8, 0.2, 0.5], [0.0, -0.5, 1.0], p.poleR(0.9, -1.0, -0.2), 0.95)
        p.grip_clamped(loc, 'Left', mesh + np.array([-sd * 0.06, 0.0, 0.0]), [0.0, 1.0, 0.2], [sd * 0.8, 0.0, 0.6],
                       p.poleL(0.9, -1.0, -0.2), 0.95)
        p.rig.quats(loc, out)
    return _done(p, times, out)


def _palms(p, loc, S, T, X, Z, pole, frac=0.95):
    """hand S at T with its palm facing X and its fingers along Z (the grip frame: X = Y x Z out of the palm)"""
    X = np.asarray(X, float) / np.linalg.norm(X)
    Z = np.asarray(Z, float) - X * X.dot(Z)
    Z = Z / np.linalg.norm(Z)
    p.grip_clamped(loc, S, T, np.cross(Z, X), Z, pole, frac)


def applaud_stand(c, clip, cycle=2.0):
    """standing applause: the hands meeting before the chest five times a cycle, the palms to each other and the fingers
    up and forward, the head up and turning a little to watch, a small lift of the chest on each clap"""
    p = _Pose(c, clip)
    sd = p.sd
    k = p.arm_len('Right') / 0.537
    mid = p.chest + np.array([0.0, -0.05 * k, 0.30 * k])
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        u = (5.0 * t / cycle) % 1.0
        open_ = 0.5 - 0.5 * math.cos(2 * math.pi * u)            # 0 the clap, 1 the hands apart
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine1', mp._Rx(-0.03 - 0.015 * (1 - open_)))
        p.turn(loc, 'Head', mp._Ry(0.12 * math.sin(2 * math.pi * t / cycle)) @ mp._Rx(-0.10))
        w = 0.035 + 0.10 * open_
        for S, s in (('Right', sd), ('Left', -sd)):
            T = mid + np.array([s * w, 0.0, -0.02 * open_])
            _palms(p, loc, S, T, [-s, 0.0, 0.0], [s * 0.15, 0.55, 0.85],
                   p.poleR(0.9, -1.0, -0.4) if S == 'Right' else p.poleL(0.9, -1.0, -0.4))
        p.rig.quats(loc, out)
    return _done(p, times, out)


def laugh_stand(c, clip, cycle=3.2):
    """a standing laugh: the head thrown back and the shoulders shaking, then folding forward over a hand on the belly,
    the shakes going on; the other arm as the idle has it"""
    p = _Pose(c, clip)
    sd = p.sd
    hips = p.P0[p.J['Hips']]
    keys = [(0.0, [0.0], ''), (0.25 * cycle, [-1.0], 'io'), (0.45 * cycle, [-1.0], 'io'), (0.70 * cycle, [1.0], 'io'),
            (0.88 * cycle, [1.0], 'io'), (cycle, [0.0], 'io')]
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        b = float(_k(keys, t)[0])                                  # -1 thrown back, +1 folded forward
        shake = 0.035 * math.sin(2 * math.pi * 8.0 * t / cycle)        # the shoulders' shake, eight to the cycle
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(0.10 * b if b > 0 else 0.04 * b))
        p.turn(loc, 'Spine1', mp._Rx((0.14 * b if b > 0 else 0.12 * b) + shake))
        p.turn(loc, 'Spine2', mp._Rx(0.5 * shake))
        p.turn(loc, 'Head', mp._Rx(0.48 * min(b, 0.0) + 0.12 * max(b, 0.0) - shake))
        _, P = p.rig.fk(loc)
        sp = P[p.J['Spine']]
        T = np.array([sp[0] + sd * 0.04, sp[1] + 0.02, sp[2] + 0.17])
        _palms(p, loc, 'Right', T, [0.0, 0.0, -1.0], [-sd * 0.8, -0.35, 0.0], p.poleR(0.9, -1.0, -0.3))
        p.rig.quats(loc, out)
    return _done(p, times, out)


def invoke_arms_raised(c, clip, cycle=6.0):
    """an invocation: both arms raised up and a little forward and out, the palms to the sky before the face, the head
    lifted, rising a little higher on each breath and swaying from side to side"""
    p = _Pose(c, clip)
    sd = p.sd
    k = p.arm_len('Right') / 0.537
    times, out = _loop(cycle), {nm: [] for nm in p.rig.names}
    for t in times:
        a = 2 * math.pi * t / cycle
        lift = 0.5 - 0.5 * math.cos(a)
        loc = list(p.rig.loc0)
        p.turn(loc, 'Spine', mp._Rx(-0.04 - 0.03 * lift) @ _Rz(0.03 * math.sin(a)))
        p.turn(loc, 'Spine1', mp._Rx(-0.04 - 0.02 * lift))
        p.turn(loc, 'Head', mp._Rx(-0.32 - 0.08 * lift))
        for S, s in (('Right', sd), ('Left', -sd)):
            sh = p.shR if S == 'Right' else p.shL
            T = sh + np.array([s * 0.20 * k, (0.36 + 0.08 * lift) * k, 0.24 * k])
            _palms(p, loc, S, T, [-s * 0.25, 0.55, 0.80], [s * 0.20, 0.80, -0.30],
                   p.poleR(1.0, -0.6, -0.3) if S == 'Right' else p.poleL(1.0, -0.6, -0.3))
        p.rig.quats(loc, out)
    return _done(p, times, out)


XANADU_KINDS = {'applaud_stand': applaud_stand, 'laugh_stand': laugh_stand, 'invoke_arms_raised': invoke_arms_raised,
                'net_haul': net_haul, 'net_stack': net_stack, 'net_stack_l': net_stack_l, 'walk_yoke': walk_yoke,
                'carry_body_shoulder': carry_body_shoulder, 'guard_spear_rest': guard_spear_rest,
                'count_coins': count_coins, 'mend_net': mend_net}
