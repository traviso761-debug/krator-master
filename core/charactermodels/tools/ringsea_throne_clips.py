"""Clips of the peoples round the Ring Sea and the Throne: the Zeijani's work underground, the Andaru's lance and gag-cake
pot, the Islanders' sword, paddle, kava and conch, Hookfleet's torch and charter, the Ring Sea corsairs' gun, pike and jug.
data/clips.json derive {'trade': <kind>, 'from': 'idle_4'}, read by make_pieces.derived_clips through trade_clips.make.

The fourteen came into clips.json on 2026-12-03 with the clips baked on one machine and no script that makes them, so no
other checkout could bake them. These are written anew (2026-12-26) from their labels, their lengths, what is done in them
in godot/krator/kchar_anim.gd and the shape of the props their people hold; they are not copies of the lost ones.

Places are centimetres on the man (a body's own size scales them) to the figure's right, up and forward: a hand's from the
middle between the shoulders of the figure stood upright, a foot's from under it. Angles are degrees.
"""
import json
import math
import os

import numpy as np

import make_pieces as mp
from trade_clips import _Pose, _apply_curl, _done, _loop, _with_curls

D = math.pi / 180

# The game bends every clip's figure as it is drawn (data/posture.json): the chest 22 to 24 degrees forward, the man's head
# 27 back and the woman's 11 forward, the shoulders 30 down. A clip is drawn upright when it holds its joints the other
# way: degrees forward of the body at rest (man, woman), as idle_4 stands with its own correction there
UPRIGHT = {'Hips': (-12, -2), 'Spine': (22, 15), 'Spine1': (24, 1), 'Spine2': (-15, -22), 'Neck': (29, 6), 'Head': (26, -8)}
SHOULDERS = (25, 5)        # the collarbones, so far up and back
LEAN = {'Hips': 0.35, 'Spine': 0.55, 'Spine1': 0.8, 'Spine2': 1.0, 'Neck': 0.6, 'Head': 0.0}      # each joint's share
TURN = {'Hips': 0.0, 'Spine': 0.33, 'Spine1': 0.67, 'Spine2': 1.0, 'Neck': 0.5, 'Head': 0.0}
MAN, WOMAN = 0.537, 0.443  # their arms' lengths, which tell the two bodies apart
with open(os.path.join(mp.HERE, 'data', 'posture.json'), encoding='utf-8') as _file:
    POSTURE = json.load(_file)['bodies']


def _Rz(a):
    return np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])


def _unit(v):
    v = np.asarray(v, float)
    return v / np.linalg.norm(v)


def _frame(Y, Z):
    """the axes X, Y, Z in columns: Y as it is given, Z as near as it can be"""
    Y = _unit(Y)
    Z = _unit(np.asarray(Z, float) - Y * Y.dot(Z))
    return np.stack([np.cross(Y, Z), Y, Z], 1)


def _part(R, w):
    """the rotation R gone w of the way"""
    q = np.array(mp.glbio.mat_quat(R))                            # (x, y, z, w)
    q = q if q[3] >= 0 else -q
    n = np.linalg.norm(q[:3])
    return np.eye(3) if n < 1e-9 else mp._axis_rot(q[:3] / n, 2 * math.atan2(n, q[3]) * w)


def _flow(keys, loop=False):
    """keys [(time, numbers)] joined into one motion, called with a time: it runs through a key where its numbers go on the
    same way and rests where they turn back or hold, never past a key (Fritsch and Carlson's slopes)"""
    ts = np.array([k[0] for k in keys], float)
    vs = np.array([np.atleast_1d(np.asarray(k[1], float)) for k in keys])
    h = np.diff(ts)
    d = np.diff(vs, axis=0) / h[:, None]

    def slope(a, b, ha, hb):
        same = a * b > 0
        a, b = np.where(same, a, 1.0), np.where(same, b, 1.0)
        return np.where(same, 3 * (ha + hb) / ((2 * hb + ha) / a + (hb + 2 * ha) / b), 0.0)
    m = np.zeros_like(vs)
    for i in range(1, len(ts) - 1):
        m[i] = slope(d[i - 1], d[i], h[i - 1], h[i])
    if loop:
        m[0] = m[-1] = slope(d[-1], d[0], h[-1], h[0])

    def at(t):
        i = int(np.clip(np.searchsorted(ts, t, 'right') - 1, 0, len(ts) - 2))
        u = min(max((t - ts[i]) / h[i], 0.0), 1.0)
        a, b = u * u * (3 - 2 * u), u * (1 - u)
        return vs[i] * (1 - a) + vs[i + 1] * a + h[i] * b * ((1 - u) * m[i] - u * m[i + 1])
    return at


class _Stand(_Pose):
    """a figure stood upright, whatever its base clip does, and posed from there frame by frame"""

    def __init__(self, c, clip, cycle):
        super().__init__(c, clip)
        J, r = self.J, lambda n: c.jpos[c.J[n]]
        self.k = self.arm_len('Right') / MAN
        self.man = min(max((self.arm_len('Right') - WOMAN) / (MAN - WOMAN), 0.0), 1.0)
        leg = np.linalg.norm(r('RightLeg') - r('RightUpLeg')) + np.linalg.norm(r('RightFoot') - r('RightLeg'))
        self.kl = leg / 0.886
        Rw, P = self.rig.fk(self.rig.loc0)
        self.sole, ankle = {}, []
        for S in ('Right', 'Left'):                               # how the base clip lays each foot, turned straight ahead
            j, t = J[S + 'Foot'], J[S + 'ToeBase']
            W = Rw[j] @ c.jrot[j].T
            back = mp._Ry(-math.atan2(W[0, 2], W[2, 2]))
            self.sole[S] = (back @ W, back @ Rw[t] @ c.jrot[t].T, r(S + 'ToeBase') - r(S + 'Foot'))
            ankle.append(float(P[j][1]))
        self.ankle = sum(ankle) / 2
        self.hips = self.ankle + 0.985 * leg + float(r('Hips')[1] - r('RightUpLeg')[1])
        self.times, self.hs, self.last = _loop(cycle), [], {}
        self.post = {n: float(self.by(POSTURE['mpfb_male'][n], POSTURE['mpfb_female'][n])) for n in ('lean', 'pelvis', 'Spine', 'Spine1', 'Spine2', 'drop', 'back')}
        self.curls = {(S, w): mp._curl(c, S, w) for S in ('Right', 'Left') for w in ('fist', 'wide', 'trigger')}
        self.out = _with_curls(c, self.rig.names, *self.curls.values())
        _, P = self.rig.fk(self.stand([0] * 10, ((12, 0, 10), (12, 0, 10))))
        self.mid = 0.5 * (P[J['RightArm']] + P[J['LeftArm']])     # the middle between the shoulders
        self.mid[0] = 0.0

    def by(self, man, woman):
        """a number that is not the same on the two bodies, whatever their size"""
        return woman + (np.asarray(man, float) - woman) * self.man

    def way(self, right, up, forward):
        return np.array([self.sd * right, up, forward], float)

    def at(self, right, up, forward):
        return self.mid + self.way(right, up, forward) * self.k / 100

    def _to(self, loc, name, W):
        """joint `name` turned by W from how it rests, in the figure's space"""
        j = self.J[name]
        up = self.c.parents[j]
        Rw, _ = self.rig.fk(loc)
        loc[j] = W @ self.c.jrot[j] if up < 0 else Rw[up].T @ W @ self.c.jrot[j]

    def stand(self, body, feet):
        """body: the hips' place (right, up, forward) and turn to the right; the chest's lean forward, twist to the right on the
        hips and bend to the right; where the head faces (right, down) and its tilt to the right. feet: the right's and
        the left's (out from the middle, forward, turned out[, heel up[, foot up]]). -> the pose, the arms still the base clip's"""
        sd = self.sd
        right, up, fwd, turn, lean, twist, side, look, down, tilt = body
        self.rig.hips = np.array([0.0, self.hips, 0.0]) + self.way(right, up, fwd) * self.kl / 100
        loc = list(self.rig.loc0)
        for n in ('Hips', 'Spine', 'Spine1', 'Spine2', 'Neck', 'Head'):
            yaw, bend, over = turn + TURN[n] * twist, TURN[n] * side, LEAN[n] * lean
            if n == 'Neck':
                yaw, bend, over = 0.5 * (turn + twist + look), 0.5 * (side + tilt), over + 0.4 * down
            elif n == 'Head':
                yaw, bend, over = look, tilt, down
            self._to(loc, n, mp._Ry(sd * yaw * D) @ _Rz(-sd * bend * D) @ mp._Rx((self.by(*UPRIGHT[n]) + over) * D))
        for S in ('Right', 'Left'):
            self.shoulder(loc, S)
        # the posture pass tips the pelvis forward: turned, one hip joint goes down with it and the other up, and each leg goes along
        _, P = self.rig.fk(loc)
        across = 0.5 * (P[self.J['RightUpLeg']] - P[self.J['LeftUpLeg']])
        sink = float(((mp._Rx(-(self.post['lean'] + self.post['pelvis']) * D) - np.eye(3)) @ across)[1])
        for S, foot in zip(('Right', 'Left'), feet):
            s = sd if S == 'Right' else -sd
            out, ahead, yaw, heel, lift = (tuple(foot) + (0, 0))[:5]
            sole, toes, ball = self.sole[S]
            R = mp._Ry(s * yaw * D)
            flat, tipped = R @ sole, R @ mp._Rx(heel * D) @ sole
            level = self.ankle - (sink if S == 'Right' else -sink)
            T = np.array([s * out * self.kl / 100, level + lift * self.kl / 100, ahead * self.kl / 100])
            T = T + (flat - tipped) @ ball                        # up on the ball of the foot, the toes where they were
            knee = mp._Ry((0.5 * s * (yaw + 6) + 0.5 * sd * turn) * D)
            self._to(loc, S + 'UpLeg', knee)
            self._to(loc, S + 'Leg', knee)
            J = self.J
            self.rig.reach(loc, J[S + 'UpLeg'], J[S + 'Leg'], J[S + 'Foot'], T, knee @ np.array([0.0, 0.0, 1.0]))
            self._to(loc, S + 'Foot', tipped)
            self._to(loc, S + 'ToeBase', R @ toes)
        _, P = self.rig.fk(loc)
        self.now, self.body = 0.5 * (P[self.J['RightArm']] + P[self.J['LeftArm']]), body
        return loc

    def side(self):
        """where the right hand hangs"""
        return self.at(self.by(22, 25), -53, 5)

    def off(self, loc, S, right, up, forward):
        """a place so far from shoulder S where it stands now: a blow's reach goes with the trunk that carries it"""
        return self.rig.fk(loc)[1][self.J[S + 'Arm']] + self.way(right, up, forward) * self.k / 100

    def face(self, right, up, forward):
        """where a hand goes in the clip to be drawn at a place on the face: so far from the head's joint, the way the head looks.
        The posture pass carries the shoulders, and the hands with them, another way than the head"""
        turn, lean, twist, look, down, tilt = (self.body[i] * D for i in (3, 4, 5, 7, 8, 9))
        sd = self.sd
        neck = mp._Ry(sd * 0.5 * (turn + twist + look)) @ mp._Rx(0.6 * lean) @ np.array([0.0, self.by(0.159, 0.135), self.by(0.006, 0.045)])
        head = mp._Ry(sd * look) @ _Rz(-sd * tilt) @ mp._Rx(down)
        return self.now + neck + head @ self.way(right, up, forward) / 100

    def shoulder(self, loc, S, up=0.0, forward=0.0):
        """collarbone S on the chest, raised and brought forward by so much more than it hangs"""
        s = self.sd if S == 'Right' else -self.sd
        Rw, _ = self.rig.fk(loc)
        j = self.J['Spine2']
        chest = Rw[j] @ self.c.jrot[j].T
        self._to(loc, S + 'Shoulder', chest @ mp._Ry(-s * (forward - SHOULDERS[1]) * D) @ _Rz(s * (SHOULDERS[0] + up) * D))

    # How a hand lies at its place, for put(): each of these gives a function of the arm (its side, the forearm's line, the elbow's
    # hinge) that returns the grip frame's Y, the way a handle runs past the thumb (the left's: past the little finger), and
    # its Z, the way the knuckles point

    @staticmethod
    def grasp(Y, Z=None):
        """round a handle that runs along Y, the knuckles toward Z or as near the forearm's line as the handle lets them"""
        return lambda s, line, hinge: (_unit(Y), line if Z is None else Z)

    @staticmethod
    def flat(palm, fingers=None):
        """the palm facing `palm`, the fingers toward `fingers` or in line with the forearm"""
        def how(s, line, hinge):
            Z = _unit(line if fingers is None else fingers)
            return np.cross(Z, _unit(np.asarray(palm, float) - Z * Z.dot(palm))), Z
        return how

    @staticmethod
    def turned(up, tip=0.0):
        """as the forearm turns it: the palm `up` degrees up (less than 0: down) from where the thumb is on top, the thumb's side
        tipped `tip` degrees forward, as a blade runs on from the arm"""
        def how(s, line, hinge):
            X = s * math.cos(up * D) * hinge + math.sin(up * D) * np.cross(hinge, line)
            over = mp._axis_rot(X, -s * tip * D)
            return over @ np.cross(line, X), over @ line
        return how

    @staticmethod
    def mix(a, b, w):
        """the way from a to b, so far as w goes"""
        def how(*arm):
            A, B = (_frame(*h(*arm)) for h in (a, b))
            return (_part(B @ A.T, w) @ A).T[1:]
        return how

    def put(self, loc, S, T, how, elbow=(0.6, -1.0, -0.3), frac=0.97):
        """hand S at T, lying as `how` says, the elbow pointing so far out, up and forward"""
        s, J = self.sd if S == 'Right' else -self.sd, self.J
        up, fore, hand = J[S + 'Arm'], J[S + 'ForeArm'], J[S + 'Hand']
        pole = np.array([s * elbow[0], elbow[1], elbow[2]], float)
        line = _unit(np.asarray(T, float) - self.rig.fk(loc)[1][up])
        hinge = np.cross(pole, line)
        for i in range(8):                                        # the forearm's line settles as the hand turns with it
            Y, Z = how(s, line, _unit(hinge))
            if np.linalg.norm(np.cross(Y, Z)) < 1e-3:
                Z = pole
            self.grip_clamped(loc, S, T, Y, Z, pole, frac)
            _, P = self.rig.fk(loc)
            line = _unit(_unit(P[hand] - P[fore]) + (0.0 if i == 0 else 0.7) * line)
            hinge = np.cross(pole, P[hand] - P[up])
        self._share_turn(loc, S, _unit(hinge))

    def _share_turn(self, loc, S, hinge):
        """a hand turned about the forearm's line turns the whole arm: the upper arm goes half the way to where its elbow's hinge is
        now, the forearm lies halfway between it and the hand, and the hand stays as it is held"""
        c, J = self.c, self.J
        s = self.sd if S == 'Right' else -self.sd
        up, fore, hand = J[S + 'Arm'], J[S + 'ForeArm'], J[S + 'Hand']
        Rw, P = self.rig.fk(loc)
        u, f = _unit(P[fore] - P[up]), _unit(P[hand] - P[fore])
        u0, f0 = _unit(c.jpos[fore] - c.jpos[up]), _unit(c.jpos[hand] - c.jpos[fore])
        rest = _unit(np.cross(u0, f0))                            # the hinge at rest, where the thumb is on top as well

        def off(k, line, name):
            """how far k stands from the hinge about the arm's line, on from where it stood the frame before"""
            a = math.atan2(line.dot(np.cross(hinge, k)), hinge.dot(k))
            was = self.last.get((S, name), 0.0)
            self.last[S, name] = a = was + (a - was + math.pi) % (2 * math.pi) - math.pi
            return a
        H = Rw[hand].copy()
        grip = H @ self.grips[S]
        arm = off(Rw[up] @ c.jrot[up].T @ rest, u, 'arm')
        palm = off(mp.rot_between(grip[:, 2], f) @ grip[:, 0] * s, f, 'palm')
        self.rig.turn(loc, up, mp._axis_rot(u, -0.5 * arm))
        h = mp._axis_rot(f, 0.5 * (0.5 * arm + palm)) @ hinge
        self._to(loc, S + 'ForeArm', _frame(f, h) @ _frame(f0, rest).T)
        loc[hand] = self.rig.fk(loc)[0][fore].T @ H

    def hold(self, loc, S, T, Y, Z=None, **arm):
        self.put(loc, S, T, self.grasp(Y, Z), **arm)

    def lay(self, loc, S, T, palm, fingers=None, **arm):
        self.put(loc, S, T, self.flat(palm, fingers), **arm)

    def grip_now(self, loc, S):
        """where hand S's grip frame has come to: its origin, and its X, Y, Z in columns"""
        Rw, P = self.rig.fk(loc)
        j = self.J[S + 'Hand']
        G = mp.grip_frame(self.c, S)
        return P[j] + Rw[j] @ self.c.jrot[j].T @ (G[:3, 3] - self.c.jpos[j]), Rw[j] @ self.grips[S]

    def over_floor(self, right, high, forward, lean):
        """where a hand goes in the clip to be drawn `high` metres over the floor in a chest leaning so far: the posture pass carries
        the shoulders, and the hands with them, down and forward"""
        return self.way(right * self.k, 0, forward * self.kl) / 100 + np.array(
            [0.0, high + self.by(0.098, 0.057) + 0.0013 * lean, -self.by(0.080, 0.064) + self.by(0.0009, 0.0003) * lean])

    def beside(self, loc, place):
        """where the left hand goes in the clip to be drawn at `place`, a place on what the right one holds. The posture pass bends the
        trunk and drops the shoulders, which comes to 3 to 7 cm between them, and each hand goes with its own shoulder"""
        c, J, post = self.c, self.J, self.post
        Rw, P = self.rig.fk(loc)
        bent = mp._Rx(-post['lean'] * D)
        for n, under in (('Spine', 'Hips'), ('Spine1', 'Spine'), ('Spine2', 'Spine1')):
            j = J[under]
            bent = mp._axis_rot(bent @ (Rw[j] @ c.jrot[j].T)[:, 0], -post[n] * D) @ bent
        apart = np.zeros(3)                                       # from the left shoulder to the right one: drawn, less the clip's
        for S, s in (('Right', 1), ('Left', -1)):
            chest, collar, arm = (P[J[n]] for n in ('Spine2', S + 'Shoulder', S + 'Arm'))
            hang = mp._Ry(-s * post['back'] * D) @ _Rz(s * post['drop'] * D)
            apart += s * (bent @ (collar - chest) + hang @ bent @ (arm - collar) - (arm - chest))
        return place + apart

    def on_knee(self, loc, S, lean, along=0.12):
        """where a palm goes in the clip to be drawn on the knee of leg S, so far up the thigh, in a chest leaning so far"""
        _, P = self.rig.fk(loc)
        knee, hip = P[self.J[S + 'Leg']], P[self.J[S + 'UpLeg']]
        return knee + along * (hip - knee) + self.over_floor(0, 0.135, 0, lean) + np.array([0.0, 0.0, 0.03])

    def close(self, loc, S, w, style='fist'):
        """hand S closed by w (0 open, 1 round a handle)"""
        _apply_curl(self.c, loc, self.curls[(S, style)], w)

    def run(self, body, feet, arms):
        """every frame: the body and feet from their keys (feet may be one stance), then arms(t, loc)"""
        for t in self.times:
            loc = self.stand(body(t), feet(t) if callable(feet) else feet)
            arms(t, loc)
            self.rig.quats(loc, self.out)
            self.hs.append(self.rig.hips.copy())
        return _done(self, self.times, self.out, self.hs)


def zeijani_skylight_mirror_signal(c, clip, cycle=3.6):
    """a hand mirror held up in the light that falls through a skylight, its back to the face: a look up into the shaft, then the
    beam swept across the dark from left to right past the left hand, which shutters it: two short flashes and a long one"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, -12, -4, -6, 0, 0, -26, 0]), (0.45, [0, 0, 0, -12, -2, -8, 0, -4, -8, 0]),
                  (0.9, [-1, 0, 0, -15, 2, -14, 0, -10, 2, 0]), (1.8, [0, -1, 1, -12, 3, -8, 0, 2, 2, 0]),
                  (2.7, [1, 0, 0, -9, 2, -2, 0, 12, 2, 0]), (3.15, [0, 0, 0, -11, -2, -4, 0, 8, -10, 0]),
                  (3.6, [0, 0, 0, -12, -4, -6, 0, 0, -26, 0])], True)
    beam = _flow([(0.0, [0, 44]), (0.45, [-4, 36]), (0.9, [-12, 30]), (2.7, [12, 30]), (3.15, [6, 36]), (3.6, [0, 44])], True)
    shut = _flow([(0.0, 1), (0.85, 1), (0.97, 0), (1.15, 0), (1.27, 1), (1.45, 1), (1.57, 0), (1.75, 0), (1.87, 1), (2.05, 1),
                  (2.17, 0), (2.65, 0), (2.8, 1), (3.6, 1)], True)

    def arms(t, loc):
        yaw, up = beam(t) * D
        n = p.way(math.sin(yaw) * math.cos(up), math.sin(up), math.cos(yaw) * math.cos(up))    # the way the mirror faces
        stem = _unit(p.way(-0.4, 1, 0) - n * n.dot(p.way(-0.4, 1, 0)))
        disc = p.at(3, p.by(7, 3), p.by(28, 33))
        p.hold(loc, 'Right', disc - 0.245 * stem, stem, p.way(-0.9, -0.2, 0.3), elbow=(1.0, -0.2, 0.1))
        w = float(shut(t)[0])
        over = p.beside(loc, disc + 0.085 * n)
        aside = over + p.way(-0.17, -0.13, 0.0) * p.k
        p.lay(loc, 'Left', aside + (over - aside) * w, -n, p.way(1, -0.1, 0.45), elbow=(1.0, -0.2, 0.12))
        p.close(loc, 'Right', 1.0)
        p.close(loc, 'Left', 0.12)
    return p.run(body, ((12, -8, 18), (13, 9, 4)), arms)


def zeijani_canary_dead_air_check(c, clip, cycle=3.8):
    """dead air lies on the floor: the canary's cage is let down to it at the left hand, the right braced on the knee, and swept
    across low from left to right; then up again to the eyes, to see the bird still sits on its perch"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, 0, 4, -4, 0, -14, 16, 0]), (0.95, [-2, -45, -4, 0, 40, -10, 0, -12, 40, 0]),
                  (1.65, [2, -47, -2, 0, 42, 8, 2, 8, 42, 8]), (2.2, [0, -45, -4, 0, 40, -2, 0, -4, 46, -6]),
                  (3.0, [0, 0, 0, 0, -2, -6, 0, -14, 0, 0]), (3.35, [0, 0, 0, 0, -2, -6, 0, -14, 0, 8]),
                  (3.8, [0, 0, 0, 0, 4, -4, 0, -14, 16, 0])], True)
    low = _flow([(0.0, 0), (0.12, 0), (0.95, 1), (2.2, 1), (3.0, 0), (3.8, 0)], True)
    sweep = _flow([(0.0, -18), (0.95, -34), (1.65, -2), (2.2, -16), (3.0, -14), (3.8, -18)], True)
    high = _flow([(0.0, [-16, -30, 36]), (2.2, [-16, -10, 36]), (3.0, [-13, 12, 38]), (3.35, [-13, 12, 38]), (3.8, [-16, -30, 36])], True)
    heel = _flow([(0.0, 0), (0.95, 32), (2.2, 32), (3.0, 0), (3.8, 0)], True)

    def arms(t, loc):
        w, x = float(low(t)[0]), float(sweep(t)[0])
        lean = body(t)[4]
        up = p.at(*high(t))
        T = up + (p.over_floor(x, 0.34, p.by(44, 49), lean) - up) * w
        p.hold(loc, 'Left', T, p.way(-1, 0, -0.25), None, elbow=(0.7, -0.6, -0.5))
        p.close(loc, 'Left', 1.0)
        # the right hand from the side onto the knee and back
        on, side = p.on_knee(loc, 'Right', lean), p.side()
        v = w * w * (3 - 2 * w)
        T = side + (on - side) * v + p.way(0.10, 0.04, 0.0) * 4 * v * (1 - v)
        p.put(loc, 'Right', T, p.mix(p.turned(-10), p.flat(p.way(-0.25, -1, -0.25), p.way(-0.35, -0.6, 0.7)), v), elbow=(0.7, -0.3, -0.8))
        p.close(loc, 'Right', 0.35)
    return p.run(body, lambda t: ((13, 16, 10), (13, -20, 16, float(heel(t)[0]))), arms)


def zeijani_obsidian_atlatl_cast(c, clip, cycle=2.4):
    """a dart thrown from a spear thrower: the left hand pointing at the mark, the lever laid back behind the head, then a step
    and the hips, the shoulder and the wrist one after the other over the top; the arm swings through to the left knee"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -6, -2, 24, 4, 10, 0, 0, 0, 0]), (0.55, [1, -9, -8, 34, -10, 22, 8, 0, -4, 0]),
                  (0.82, [1, -10, -8, 34, -12, 24, 8, 0, -4, 0]), (1.0, [0, -9, 3, 10, 0, 12, 4, 0, 0, 0]),
                  (1.12, [0, -10, 9, -8, 16, -10, -2, 0, 4, 0]), (1.4, [0, -14, 13, -20, 32, -22, -4, -4, 0, 0]),
                  (1.65, [0, -13, 12, -18, 30, -20, -4, -2, 0, 0]), (2.4, [0, -6, -2, 24, 4, 10, 0, 0, 0, 0])])
    hand = _flow([(0.0, [p.by(17, 21), -6, 28]), (0.55, [26, 22, -10]), (0.82, [27, 23, -12]), (0.98, [18, 32, 2]), (1.08, [6, 38, 30]),
                  (1.17, [-6, 14, 52]), (1.4, [-30, -36, 28]), (1.65, [-30, -37, 22]), (2.0, [p.by(4, 9), -28, 38]), (2.4, [p.by(17, 21), -6, 28])])
    wrist = _flow([(0.0, [30, p.by(-5, 3)]), (0.55, [48, -10]), (0.82, [48, -14]), (0.98, [25, -14]), (1.08, [0, 8]), (1.17, [-20, 45]),
                   (1.4, [-50, 40]), (1.65, [-45, 40]), (2.0, [5, 48]), (2.4, [30, p.by(-5, 3)])])
    elbow = _flow([(0.0, [0.7, -0.8, -0.2]), (0.55, [0.6, -0.6, 0.4]), (0.82, [0.6, -0.6, 0.45]), (1.08, [0.5, -0.8, 0.4]),
                   (1.4, [0.8, -0.3, 0.3]), (1.65, [0.8, -0.3, 0.2]), (2.4, [0.7, -0.8, -0.2])])
    aim = _flow([(0.0, [3, 0, 34]), (0.55, [3, 14, 50]), (0.82, [3, 14, 50]), (1.0, [-4, -4, 34]), (1.17, [-5, -30, 13]), (1.4, [-6, -38, -12]),
                 (1.65, [-6, -38, -8]), (2.4, [3, 0, 34])])
    back = _flow([(0.0, [0.7, -0.9, -0.2]), (0.82, [0.7, -0.9, -0.2]), (1.17, [0.5, -0.3, -0.9]), (1.4, [0.4, 0, -1]), (1.65, [0.4, 0, -1]),
                  (2.4, [0.7, -0.9, -0.2])])
    front = _flow([(0.0, [16, 0]), (0.62, [16, 0]), (0.8, [22, 6]), (0.96, [30, 0]), (1.75, [30, 0]), (1.95, [23, 5]),
                   (2.15, [16, 0]), (2.4, [16, 0])])
    heel = _flow([(0.0, 0), (0.85, 0), (1.12, 34), (1.6, 34), (2.1, 0), (2.4, 0)])

    def arms(t, loc):
        p.shoulder(loc, 'Right', 14 * float(np.interp(t, [0, 0.5, 1.1, 1.4], [0, 1, 1, 0])))
        p.put(loc, 'Right', p.off(loc, 'Right', *hand(t)), p.turned(*wrist(t)), elbow(t))
        p.close(loc, 'Right', 1.0)
        p.put(loc, 'Left', p.off(loc, 'Left', *aim(t)), p.turned(float(np.interp(t, [0, 0.55, 0.82, 1.2, 1.7, 2.4], [-35, -55, -55, 0, 0, -35]))), back(t))
        p.close(loc, 'Left', 0.3)
    return p.run(body, lambda t: ((14, -20, 40, float(heel(t)[0])), (12, front(t)[0], 4, 0, front(t)[1])), arms)


def andaru_gag_cake_fume_lob(c, clip, cycle=2.6):
    """a smoking pot of gag-cake thrown underhand: the right hand keeps the ash veil pressed over nose and mouth, the left swings
    the pot back by its bail, steps into it and lobs it high; the fumes are watched before the veil comes down"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, 0, 4, 0, 0, 0, 6, 0]), (0.4, [0, -3, 0, 0, 6, -4, 0, 0, 2, 0]),
                  (0.86, [-2, -12, -6, -22, 20, -22, -4, 0, 0, 0]), (1.1, [-1, -13, 4, -4, 16, -4, 0, 0, 0, 0]),
                  (1.3, [0, -4, 11, 14, -4, 14, 4, 0, -10, 0]), (1.52, [0, -2, 11, 16, -8, 14, 4, 0, -14, 0]),
                  (1.95, [0, -4, 6, 6, 2, 4, 0, 0, -2, -4]), (2.6, [0, 0, 0, 0, 4, 0, 0, 0, 6, 0])])
    out, on = p.by(0, -5), p.by(0, 5)                             # the pot is as wide on the woman, and her arm is shorter
    pot = _flow([(0.0, [-9 + out, -47, 9]), (0.4, [-9 + out, -46, 13]), (0.86, [-11 + out, -37, -35]), (1.08, [-9 + out, -51, -2]), (1.21, [-4, -36, 36]),
                 (1.33, [0, 0, 51]), (1.52, [3, 30, 38]), (1.95, [-11 + out, -10, 38 + on]), (2.25, [-12 + out, -38, 22 + on]), (2.6, [-9 + out, -47, 9])])
    palm = _flow([(0.0, 5), (0.4, 20), (0.86, 45), (1.08, 55), (1.33, 85), (1.52, 85), (1.95, 30), (2.6, 5)])
    veil = _flow([(0.0, 0), (0.05, 0), (0.42, 1), (2.05, 1), (2.6, 0)])
    grip = _flow([(0.0, 1), (1.27, 1), (1.36, 0.1), (1.7, 0.1), (2.2, 0.35), (2.6, 0.35)])
    elbow = _flow([(0.0, [0.4, -0.1, -1]), (0.4, [0.4, -0.2, -1]), (0.86, [0.3, 0.65, -0.75]), (1.08, [0.2, 0, -1]), (1.21, [0.15, -0.7, -0.7]),
                   (1.33, [0.15, -1, 0]), (1.52, [0.15, -0.8, 0.5]), (1.95, [0.3, -0.9, -0.3]), (2.6, [0.4, -0.1, -1])])
    step = _flow([(0.0, [4, 0]), (0.72, [4, 0]), (0.92, [14, 6]), (1.08, [22, 0]), (1.85, [22, 0]), (2.05, [13, 5]), (2.25, [4, 0]), (2.6, [4, 0])])
    heel = _flow([(0.0, 0), (1.05, 0), (1.32, 30), (1.7, 24), (2.1, 0), (2.6, 0)])

    def arms(t, loc):
        p.put(loc, 'Left', p.off(loc, 'Left', *pot(t)), p.turned(float(palm(t)[0])), elbow(t))
        p.close(loc, 'Left', float(grip(t)[0]))
        w = float(veil(t)[0])
        side = p.side()
        T = side + (p.face(2, -1.5, p.by(15.5, 13.5)) - side) * w + p.way(0.06, 0.0, 0.16) * 4 * w * (1 - w)
        p.put(loc, 'Right', T, p.mix(p.turned(-10), p.flat(p.way(-0.1, 0.05, -1), p.way(-0.95, 0.3, 0.1)), w), (0.7 + 0.2 * w, -0.4 - 0.2 * w, -0.8 + 1.1 * w))
        p.close(loc, 'Right', 0.35 - 0.1 * w)
    return p.run(body, lambda t: ((13, step(t)[0], 12, 0, step(t)[1]), (13, -10, 16, float(heel(t)[0]))), arms)


def andaru_beetle_lance_couch(c, clip, cycle=2.8):
    """a chitin lance couched under the right arm behind a guarding left: braced low as in the saddle, two surges with the beast's
    stride, the shock driven home from the back foot and taken in the knees. On a mount the game holds the legs as they sit"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -10, -2, 24, 8, 4, 0, 0, 2, 0]), (0.4, [0, -17, -4, 26, 12, 6, 0, 0, 2, 0]),
                  (0.65, [0, -12, 0, 24, 12, 4, 0, 0, 0, 0]), (0.9, [0, -18, 0, 26, 14, 6, 0, 0, 0, 0]),
                  (1.12, [0, -13, -6, 30, 8, 10, 0, 0, -2, 0]), (1.36, [0, -20, 12, 12, 24, -6, 0, 0, -4, 0]),
                  (1.46, [0, -18, 9, 16, 20, 0, 0, 0, -2, 0]), (1.75, [0, -19, 9, 14, 22, -2, 0, 0, -4, 0]),
                  (2.3, [0, -13, 0, 22, 12, 4, 0, 0, 0, 0]), (2.8, [0, -10, -2, 24, 8, 4, 0, 0, 2, 0])])
    side, home = p.by(22, 24.5), p.by(20, 24)
    hand = _flow([(0.0, [side, -40, 12]), (0.4, [side, -37, 10]), (0.9, [side, -38, 12]), (1.12, [side + 2, -37, 4]), (1.36, [home, -37, 31]),
                  (1.46, [home + 0.5, -36, 27]), (1.75, [home + 0.5, -37, 28]), (2.3, [side, -38, 12]), (2.8, [side, -40, 12])])
    point = _flow([(0.0, [-0.05, 0.12, 1]), (0.4, [-0.08, 0.02, 1]), (1.36, [-0.06, 0.0, 1]), (1.46, [-0.06, 0.05, 1]),
                   (1.75, [-0.06, 0.02, 1]), (2.8, [-0.05, 0.12, 1])])
    guard = _flow([(0.0, [-16, -18, 30]), (0.4, [-10, -9, 34]), (1.12, [-10, -9, 34]), (1.36, [-14, -7, 40]), (1.75, [-14, -8, 40]),
                   (2.8, [-16, -18, 30])])
    heel = _flow([(0.0, 0), (1.12, 0), (1.36, 28), (1.75, 24), (2.2, 0), (2.8, 0)])

    def arms(t, loc):
        p.hold(loc, 'Right', p.at(*hand(t)), p.way(*point(t)), elbow=(0.8, 0.0, -0.65))
        p.put(loc, 'Left', p.at(*guard(t)), p.turned(-20), (0.6, -1.0, 0.0))
        p.close(loc, 'Right', 1.0)
        p.close(loc, 'Left', 1.0)
    return p.run(body, lambda t: ((17, -20, 38, float(heel(t)[0])), (15, 20, 8)), arms)


def islander_tebutebu_shark_sweep(c, clip, cycle=2.5):
    """the shark-tooth sword swung in a figure of eight round a shield held high: down across from over the right shoulder, round past the
    left one with the shield let down out of its way, back down across, and the teeth ripped home with a pull"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -7, 0, 22, 6, 8, 0, 0, 2, 0]), (0.38, [1, -9, -5, 36, -2, 24, 6, 0, 0, 0]),
                  (0.66, [0, -12, 6, 2, 14, -4, 0, 0, 2, 0]), (0.88, [-1, -13, 6, -14, 18, -22, -4, 0, 4, 0]),
                  (1.15, [0, -9, 2, -10, 6, -20, 0, 0, 0, 0]), (1.4, [0, -12, 5, 8, 12, 0, 0, 0, 2, 0]),
                  (1.6, [1, -14, 2, 28, 16, 20, 4, 0, 4, 0]), (1.86, [1, -13, -4, 34, 14, 26, 4, 0, 4, 0]),
                  (2.5, [0, -7, 0, 22, 6, 8, 0, 0, 2, 0])])
    ready = [p.by(6, 11), -20, 38]
    hand = _flow([(0.0, ready), (0.18, [p.by(20, 25), -2, p.by(28, 31)]), (0.38, [26, 18, 2]), (0.53, [20, 24, 30]), (0.67, [-2, -4, 54]), (0.87, [-32, -34, 26]),
                  (1.02, [-37, -7, 26]), (1.18, [-22, 24, 30]), (1.32, [-2, 22, 46]), (1.47, [20, -12, 50]), (1.62, [30, -36, 22]),
                  (1.86, [p.by(16, 23), -36, p.by(6, 10)]), (2.5, ready)])
    wrist = _flow([(0.0, [10, 35]), (0.18, [30, 0]), (0.38, [25, -10]), (0.53, [50, 0]), (0.67, [65, 35]), (0.87, [50, 45]), (1.02, [0, 20]),
                   (1.18, [-50, 0]), (1.32, [-70, 42]), (1.47, [-70, 50]), (1.62, [-45, 45]), (1.86, [-20, 50]), (2.5, [10, 35])])
    elbow = _flow([(0.0, [0.6, -1, -0.3]), (0.38, [1, -0.5, 0.2]), (0.67, [0.8, -0.8, 0]), (0.95, [0.7, -0.5, 0.5]), (1.18, [0.5, -0.8, 0.6]),
                   (1.47, [0.8, -0.8, 0]), (2.5, [0.6, -1, -0.3])])
    ahead = p.by(0, 6)                                            # the shield's rim off the woman's chest
    guard = _flow([(0.0, [-12, -10, 34 + ahead]), (0.38, [-6, -5, 38 + 0.5 * ahead]), (1.5, [-14, -7, 37 + ahead]), (1.86, [-8, -7, 38 + 0.7 * ahead]),
                   (2.15, [-15, -8, 37 + 0.7 * ahead]), (2.5, [-12, -10, 34 + ahead])])
    open_ = _flow([(0.0, 0), (0.38, 0), (0.74, 1), (1.24, 1), (1.55, 0), (2.5, 0)])
    heel = _flow([(0.0, 0), (0.5, 0), (0.8, 26), (1.15, 20), (1.5, 0), (2.5, 0)])

    def arms(t, loc):
        p.put(loc, 'Right', p.off(loc, 'Right', *hand(t)), p.turned(*wrist(t)), elbow(t))
        p.close(loc, 'Right', 1.0)
        # the shield before the face, and down at the left side while the sword goes round it
        w, front = float(open_(t)[0]), p.at(*guard(t))
        T = front + (p.off(loc, 'Left', -18, -24, 6) - front) * w + p.way(-0.05, 0, 0.08) * 4 * w * (1 - w)
        p.put(loc, 'Left', T, p.turned(-5), (1.0 - 0.3 * w, -0.5 - 0.3 * w, 0.1 - 0.5 * w))
        p.close(loc, 'Left', 1.0)
    return p.run(body, lambda t: ((14, -18, 36, float(heel(t)[0])), (14, 15, 8)), arms)


def islander_karakoa_war_paddle_stroke(c, clip, cycle=2.2):
    """a war canoe's stroke on the left side, standing braced: the leaf put in ahead with the left shoulder, driven back by the trunk
    with the top hand pushing and the lower one drawing, lifted out by the hip and swung wide forward again"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -9, 3, 8, 11, 18, -3, -10, 8, 0]), (0.4, [-1, -11, 2, 2, 14, 2, -5, -10, 12, 0]),
                  (0.8, [-1, -9, -3, -8, 6, -18, -5, -10, 8, 0]), (1.1, [-1, -6, -4, -8, 0, -16, -2, -10, 2, 0]),
                  (1.7, [0, -5, -2, 4, 0, 8, 2, -10, 0, 4]), (1.95, [0, -7, 0, 8, 4, 16, 2, -10, 2, 4]), (2.2, [0, -9, 3, 8, 11, 18, -3, -10, 8, 0])], True)
    top = _flow([(0.0, [-12, 6, 42]), (0.4, [-13, 4, 47]), (0.8, [-13, 0, 45]), (1.1, [-10, -6, 38]), (1.45, [-8, -12, 36]), (1.7, [p.by(-10, -6), -10, 37]),
                 (1.95, [p.by(-15, -7), -3, 41]), (2.2, [-12, 6, 42])], True)
    shaft = _flow([(0.0, [-0.25, -0.82, 0.52]), (0.4, [-0.24, -0.97, 0.05]), (0.8, [-0.3, -0.82, -0.5]), (1.1, [-0.62, -0.66, -0.42]),
                   (1.4, [-0.8, -0.56, 0.05]), (1.7, [-0.68, -0.68, 0.18]), (1.95, [-0.32, -0.84, 0.38]), (2.2, [-0.25, -0.82, 0.52])], True)
    elbow = _flow([(0.0, [0.8, 0.1, 0.5]), (0.4, [0.8, 0.1, 0.5]), (0.8, [0.8, 0.0, 0.5]), (1.1, [0.9, 0.0, 0.3]), (1.4, [0.9, 0.0, -0.3]),
                   (1.75, [0.9, 0.2, 0.2]), (1.95, [0.9, 0.4, 0.3]), (2.2, [0.8, 0.1, 0.5])], True)

    def arms(t, loc):
        d = _unit(p.way(*shaft(t)))
        p.hold(loc, 'Right', p.at(*top(t)) + p.way(0, p.by(0, 0.03), 0), d, elbow=elbow(t))
        O, M = p.grip_now(loc, 'Right')
        # not nearer the leaf: the game keeps an empty hand 0.12 m clear of a held blade (_off_hand)
        p.hold(loc, 'Left', p.beside(loc, O + 0.29 * M[:, 1]), M[:, 1], elbow=(0.9, -0.6, -0.4))
        p.close(loc, 'Right', 1.0)
        p.close(loc, 'Left', 1.0)
    return p.run(body, ((15, -16, 26), (14, 16, 6)), arms)


def islander_kava_cup_clap_toast(c, clip, cycle=3.8):
    """the kava rite: two hollow claps (cobo) of the left palm on the hand that has the cup, the cup raised to the brow in both hands
    with the head bowed, drunk off, and lowered with a nod"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, 0, 5, 0, 0, 0, 10, 0]), (0.9, [0, -1, 0, 0, 6, 0, 0, 0, 12, 0]), (1.4, [0, 0, 1, 0, 8, 0, 0, 0, 18, 0]),
                  (1.65, [0, 0, 1, 0, 8, 0, 0, 0, 18, 0]), (2.1, [0, 0, 0, 0, -2, 0, 0, 0, -6, 0]), (2.75, [0, 0, -1, 0, -7, 0, 0, 0, -16, 0]),
                  (3.2, [0, 0, 0, 0, 6, 0, 0, 0, 16, 0]), (3.8, [0, 0, 0, 0, 5, 0, 0, 0, 10, 0])], True)
    brow = _flow([(0.0, 0), (0.9, 0), (1.4, 1), (2.1, 1), (2.75, 0), (3.8, 0)], True)
    gap = _flow([(0.0, 10), (0.2, 18), (0.36, 0), (0.42, 0), (0.58, 14), (0.74, 0), (3.2, 0), (3.5, 4), (3.8, 10)], True)
    sip = _flow([(0.0, 0), (1.65, 0), (2.1, 1), (2.75, 1), (3.2, 0), (3.8, 0)], True)
    knuckles = _flow([(0.0, [-0.4, 0, 0.9]), (0.9, [-0.45, 0, 0.9]), (1.4, [-0.9, 0, 0.4]), (2.75, [-0.9, 0, 0.4]), (3.2, [-0.45, 0, 0.9]),
                      (3.8, [-0.4, 0, 0.9])], True)
    elbow = _flow([(0.0, [0.4, -1, 0.2]), (0.9, [0.4, -1, 0.2]), (1.4, [0.7, -0.6, 0.5]), (2.75, [0.7, -0.5, 0.5]), (3.2, [0.4, -1, 0.2]),
                   (3.8, [0.4, -1, 0.2])], True)

    def arms(t, loc):
        w, b = float(sip(t)[0]), body(t)
        # the cup upright, tipped to the lips as the head goes back
        up = _unit(p.way(0, 1, 0) + p.way(0, 0, -1) * w * (0.35 - 0.02 * min(b[8], 0)))
        fingers = p.way(*knuckles(t))
        Z = _unit(fingers - up * up.dot(fingers))
        rim = np.cross(up, Z) * 0.026 + up * 0.058
        T = p.at(3, -17, 32)
        T = T + (p.face(2, 7, p.by(24, 23)) - T) * float(brow(t)[0])
        T = T + (p.face(0, 1, p.by(18, 16)) - rim - T) * w
        p.hold(loc, 'Right', T, up, Z, elbow=elbow(t))
        O, M = p.grip_now(loc, 'Right')
        # the left palm under the cup's side, square to the right one
        under = O + M[:, 0] * (0.035 + 0.01 * float(gap(t)[0])) - M[:, 1] * 0.05 + M[:, 2] * 0.005
        p.put(loc, 'Left', p.beside(loc, under), p.turned(70), elbow(t))
        p.close(loc, 'Right', 0.75, 'wide')
        p.close(loc, 'Left', 0.3)
    return p.run(body, ((12, -5, 14), (12, 5, 10)), arms)


def islander_conch_pu_blast(c, clip, cycle=3.4):
    """a triton shell sounded: brought up in both hands, a breath drawn deep, then one long call swept over the water from right to left"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, 0, 4, 0, 0, 0, 8, 0]), (0.5, [0, 0, -1, 4, -2, 4, 0, 10, -2, 0]), (0.9, [0, 1, -3, 8, -12, 8, 0, 26, -14, 0]),
                  (1.08, [0, -2, 2, 10, 0, 10, 0, 28, -14, 0]), (2.6, [0, -1, 2, -12, 3, -14, 0, 2, -14, 0]),
                  (2.8, [0, 0, 1, -8, 6, -8, 0, 2, 0, 0]), (3.4, [0, 0, 0, 0, 4, 0, 0, 0, 8, 0])])
    on = p.by(0, 6)
    carry = _flow([(0.0, [10, -34, 26 + on]), (0.55, [8, -6, 28 + on]), (2.75, [2, -4, 30 + on]), (3.4, [10, -34, 26 + on])])
    line = _flow([(0.0, [-0.85, 0.45, 0.25]), (0.6, [-0.2, 0.6, 0.75]), (0.85, [0.3, 0.6, 0.75]), (2.6, [0.1, 0.6, 0.8]), (3.4, [-0.85, 0.45, 0.25])])
    blow = _flow([(0.0, 0), (0.25, 0), (0.78, 1), (2.62, 1), (3.1, 0), (3.4, 0)])

    def arms(t, loc):
        w, b = float(blow(t)[0]), body(t)
        look, rise = b[7] * D, (24 - b[8]) * D
        out = p.way(math.sin(look) * math.cos(rise), math.sin(rise), math.cos(look) * math.cos(rise))
        d = _unit(p.way(*line(t)) * (1 - w) + out * w)
        T = p.at(*carry(t))
        T = T + (p.face(0, 1, p.by(14.5, 12.5)) + 0.155 * d - T) * w
        p.put(loc, 'Right', T, p.mix(p.grasp(d), p.grasp(d, p.way(-0.9, 0.35, -0.1)), w), (0.9 - 0.7 * w, -0.5 - 0.4 * w, -0.2 + 0.7 * w))
        O, M = p.grip_now(loc, 'Right')
        # the left palm under the flare, and at the lips on the shell's left side, the fingers along it
        Y = M[:, 1]
        down = _unit(p.way(0, -1, 0) + Y * Y[1])
        off = _unit((1 - 0.65 * w) * down + 0.95 * w * p.sd * np.cross(down, Y))
        y = 0.16 + (p.by(0.10, 0.05) - 0.16) * w
        p.put(loc, 'Left', p.beside(loc, O + y * Y + (0.055 + 0.2 * y) * off), p.mix(p.flat(-off), p.flat(-off, Y), w), (0.25, -0.9, 0.2 * (1 - w)))
        p.close(loc, 'Right', 0.9)
        p.close(loc, 'Left', 0.2)
    return p.run(body, ((13, -7, 16), (13, 8, 8)), arms)


def hookfleet_salvage_torch_cut(c, clip, cycle=3.4):
    """an oxy-arc torch taken through a hull plate at arm's length: down one side, the left hand held up against the sparks, then
    crouched with that hand braced on the knee along the bottom to the left; off the plate and back up"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [1, -7, 0, 14, 8, 8, 0, 2, 6, -8]), (1.35, [1, -25, -4, 12, 28, 6, 0, 0, 22, -10]),
                  (1.55, [1, -25, -4, 12, 28, 6, 0, 0, 24, -10]), (2.65, [-3, -24, -4, 0, 28, -12, 0, -18, 24, -8]),
                  (3.0, [-1, -14, -4, 8, 14, 0, 0, -6, 12, -4]), (3.4, [1, -7, 0, 14, 8, 8, 0, 2, 6, -8])], True)
    tip = _flow([(0.0, [10, 10, 64]), (0.1, [10, 10, 66]), (1.35, [10, -28, 66]), (1.55, [9, -29, 66]), (2.65, [-20, -29, 64]),
                 (2.8, [-20, -28, 58]), (3.1, [-4, -8, 54]), (3.4, [10, 10, 64])], True)
    low = _flow([(0.0, 0.14), (0.14, 0), (0.34, 0), (1.05, 1), (2.72, 1), (3.4, 0.14)], True)

    def arms(t, loc):
        # the nozzle points at the plate ahead, more to the left the further left the cut has gone
        way = mp._Ry(p.sd * 0.95 * (tip(t)[0] - 10) * D)
        Y, Z = way @ _unit(p.way(-0.35, 0.88, 0.3)), way @ p.way(0, -0.28, 0.95)
        Z = _unit(Z - Y * Y.dot(Z))
        shake = 0.002 * math.sin(2 * math.pi * 14 * t / cycle) * (1.0 if 0.1 < t < 2.65 else 0.0)
        flame = p.at(*tip(t)) + p.way(shake, 0, 0)
        p.hold(loc, 'Right', flame - 0.448 * Y - 0.138 * Z, Y, Z, elbow=(0.9, -0.5, -0.35))
        w = float(low(t)[0])
        up, on = p.face(0, 4, p.by(21, 19)), p.on_knee(loc, 'Left', body(t)[4], 0.16)
        p.put(loc, 'Left', up + (on - up) * w + p.way(-0.16, 0, 0.08) * 4 * w * (1 - w),
              p.mix(p.flat(p.way(0.25, -0.25, 1), p.way(0.75, 0.65, 0)), p.flat(p.way(0.25, -1, -0.25), p.way(0.35, -0.6, 0.7)), w),
              (1.0 - 0.3 * w, -0.6 + 0.3 * w, -0.2 - 0.6 * w))
        p.close(loc, 'Right', 1.0)
        p.close(loc, 'Left', 0.1 + 0.25 * w)
    return p.run(body, ((15, -17, 30), (15, 16, 6)), arms)


def hookfleet_truce_seal_decree(c, clip, cycle=3.6):
    """the fifty-kilometre truce read out: heels together, the right hand on the pommel at its hip, the charter and its brass seal
    lifted high on the open left palm, shown along the whole crowd and brought down to a nod"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, 0, 0, 0, 2, 0, 0, 0, 10, 0]), (0.35, [0, 1, 0, 0, -6, 0, 0, 0, -2, 0]), (1.0, [0, 1, 1, 0, -9, 6, 0, 16, -8, 0]),
                  (1.2, [0, 1, 1, 0, -9, 6, 0, 16, -8, 0]), (2.4, [0, 1, 1, 0, -9, -4, 0, -26, -6, 0]), (2.65, [0, 1, 1, 0, -7, -2, 0, -20, -4, 0]),
                  (3.15, [0, 0, 0, 0, 5, 0, 0, 0, 20, 0]), (3.6, [0, 0, 0, 0, 2, 0, 0, 0, 10, 0])])
    book = _flow([(0.0, [-15, -28, 30]), (0.35, [-15, -22, 32]), (1.0, [-17, 21, 42]), (1.2, [-17, 20, 42]), (1.55, [-18, 25, 41]), (1.8, [-18, 21, 42]),
                  (2.4, [-19, 24, 41]), (2.65, [-18, 20, 42]), (3.15, [-14, -20, 32]), (3.6, [-15, -28, 30])])
    rest = _flow([(0.0, 0), (0.05, 0), (0.42, 1), (3.0, 1), (3.6, 0)])

    def arms(t, loc):
        p.lay(loc, 'Left', p.at(*book(t)), p.way(0, 1, -0.35), p.way(0.2, 0, 1), elbow=(p.by(0.2, 0.4), -1.0, 0.1))   # leant to its reader
        p.close(loc, 'Left', 0.1)
        w = float(rest(t)[0])
        side, on = p.side(), p.at(21, -41, 12)
        T = side + (on - side) * w + p.way(0.04, 0.03, 0.06) * 4 * w * (1 - w)
        p.put(loc, 'Right', T, p.mix(p.turned(-10), p.flat(p.way(-0.45, -0.85, -0.1), p.way(-0.35, -0.25, 0.9)), w), (0.8, -0.4 + 0.4 * w, -0.7 - 0.2 * w))
        p.close(loc, 'Right', 0.35 + 0.2 * w)
    return p.run(body, ((8, -1, 14), (8, 1, 14)), arms)


def pirate_lantaka_swivel_brace_fire(c, clip, cycle=2.7):
    """a bronze swivel gun fired from the hip: heaved up and braced at the right side, the left hand under the barrel, laid on the
    mark from a wide stance; the shot kicks it up and the gunner back a step's weight, and he peers after it through the smoke"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -4, 0, 28, 4, 10, 0, 0, 4, 0]), (0.45, [0, -15, -2, 36, 10, 14, 0, 0, 4, 0]), (0.75, [0, -16, 0, 34, 13, 12, 0, 0, 6, 6]),
                  (1.03, [0, -16, 0, 34, 13, 12, 0, 0, 6, 6]), (1.13, [1, -14, -10, 42, -7, 18, 4, 2, -4, 0]), (1.45, [0, -15, -5, 38, 6, 14, 0, 0, 2, 0]),
                  (1.9, [0, -12, -1, 32, 8, 10, 0, -8, 0, -6]), (2.7, [0, -4, 0, 28, 4, 10, 0, 0, 4, 0])])
    # low at the hip and the elbow back: the game turns the wrist until a gun's stock is clear of the upper arm (_blade_clear)
    gun = _flow([(0.0, [24, -33, 19]), (0.45, [24, -34, 14]), (0.75, [24, -35, 17]), (1.03, [24, -35, 17]), (1.13, [25, -28, 4]), (1.45, [24, -34, 12]),
                 (1.9, [25, -35, 15]), (2.7, [24, -33, 19])])
    elbow = _flow([(0.0, [1, 0, -0.5]), (0.45, [1, -0.3, -0.7]), (1.9, [1, -0.3, -0.7]), (2.7, [1, 0, -0.5])])
    bore = _flow([(0.0, [-0.12, -0.3, 1]), (0.45, [-0.07, 0.06, 1]), (0.6, [-0.08, 0.0, 1]), (0.75, [-0.04, 0.0, 1]), (1.03, [-0.05, 0.0, 1]),
                  (1.13, [-0.02, 0.34, 1]), (1.45, [-0.05, 0.04, 1]), (1.9, [-0.05, -0.05, 1]), (2.7, [-0.12, -0.3, 1])])

    def arms(t, loc):
        Z = _unit(p.way(*bore(t)))
        Y = _unit(p.way(0.12, 1, 0) - Z * Z.dot(p.way(0.12, 1, 0)))
        p.hold(loc, 'Right', p.at(*gun(t)), Y, Z, elbow=elbow(t))
        O, M = p.grip_now(loc, 'Right')
        p.hold(loc, 'Left', p.beside(loc, O + p.by(0.30, 0.24) * M[:, 2] + 0.03 * M[:, 1]), -M[:, 2], elbow=(0.25, -1.0, -0.2))
        p.close(loc, 'Right', 1.0, 'trigger')
        p.close(loc, 'Left', 0.85)
    return p.run(body, ((17, -22, 40), (16, 20, 8)), arms)


def pirate_grapnel_pike_board_pull(c, clip, cycle=2.8):
    """a grapnel pike put over a ship's rail and hauled in: drawn back at the hip, run up and forward through the left hand, twisted so
    the flukes bite, then two heaves with the whole weight behind the hips"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -7, 0, 32, 8, 10, 0, 0, -2, 0]), (0.4, [1, -12, -8, 38, 2, 18, 4, 0, -8, 0]), (0.68, [0, -9, 13, 8, 14, -8, -2, 0, -14, 0]),
                  (0.98, [0, -9, 12, 10, 12, -6, -2, 0, -12, 0]), (1.36, [1, -18, -12, 34, -14, 14, 2, 0, -8, 0]), (1.52, [1, -14, -6, 28, -4, 10, 0, 0, -8, 0]),
                  (1.92, [1, -21, -17, 38, -18, 18, 2, 0, -6, 0]), (2.05, [1, -20, -15, 38, -14, 16, 2, 0, -4, 0]), (2.8, [0, -7, 0, 32, 8, 10, 0, 0, -2, 0])])
    rear = _flow([(0.0, [24, -44, 4]), (0.4, [27, -46, -8]), (0.68, [13, -24, 42]), (0.98, [13, -25, 41]), (1.36, [25, -52, -12]), (1.52, [22, -46, 2]),
                  (1.92, [24, -56, -18]), (2.05, [24, -55, -16]), (2.8, [24, -44, 4])])
    pike = _flow([(0.0, [-0.3, 0.47, 0.83]), (0.4, [-0.3, 0.47, 0.83]), (0.68, [-0.35, 0.57, 0.74]), (1.92, [-0.35, 0.57, 0.74]), (2.8, [-0.3, 0.47, 0.83])])
    apart = _flow([(0.0, 46), (0.4, 48), (0.68, 32), (0.98, 32), (1.36, 42), (1.92, 42), (2.8, 46)])
    roll = _flow([(0.0, 0), (0.72, 0), (0.95, 30), (1.92, 30), (2.3, 0), (2.8, 0)])
    elbow = _flow([(0.0, [0.6, -0.2, -0.8]), (0.4, [0.6, -0.2, -0.8]), (0.68, [0.95, -0.25, -0.25]), (0.98, [0.95, -0.25, -0.25]), (1.36, [0.6, -0.2, -0.75]),
                   (2.8, [0.6, -0.2, -0.8])])
    heel = _flow([(0.0, 0), (0.42, 0), (0.68, 30), (0.98, 28), (1.25, 0), (2.8, 0)])

    def arms(t, loc):
        d = _unit(p.way(*pike(t)))
        twist = mp._axis_rot(d, p.sd * float(roll(t)[0]) * D)
        p.hold(loc, 'Right', p.at(*rear(t)), d, elbow=elbow(t))
        O, M = p.grip_now(loc, 'Right')
        p.hold(loc, 'Right', O, d, twist @ M[:, 2], elbow=elbow(t))
        O, M = p.grip_now(loc, 'Right')
        p.hold(loc, 'Left', p.beside(loc, O + M[:, 1] * 0.01 * float(apart(t)[0]) * p.k), -M[:, 1], elbow=(0.5, -0.9, 0.0))
        p.close(loc, 'Right', 1.0)
        p.close(loc, 'Left', 1.0)
    return p.run(body, lambda t: ((15, -22, 40, float(heel(t)[0])), (15, 22, 8)), arms)


def pirate_grog_jug_raucous_toast(c, clip, cycle=3.4):
    """a stoneware jug flung up to the company, tipped back for a long pull, and the mouth wiped on the left forearm with a laugh"""
    p = _Stand(c, clip, cycle)
    body = _flow([(0.0, [0, -2, 0, 0, 4, 4, 0, 0, 2, 0]), (0.5, [2, 0, 1, 4, -8, 10, 4, 6, -14, 6]), (0.75, [-2, -1, 1, 0, -6, 6, -2, 0, -12, -4]),
                  (1.25, [0, -1, -1, 0, -4, 0, 0, 0, -10, 0]), (1.85, [0, -2, -3, 0, -14, -2, 0, 0, -26, 0]), (2.2, [0, -2, 0, 0, 4, 6, 0, -4, 6, 0]),
                  (2.55, [0, -3, 0, 0, 8, 10, 0, 4, 8, -4]), (2.95, [1, -1, 0, 0, -2, 0, 2, 0, -8, 4]), (3.4, [0, -2, 0, 0, 4, 4, 0, 0, 2, 0])], True)
    jug = _flow([(0.0, [16, -16, 32]), (0.5, [24, 32, 34]), (0.62, [24, 28, 35]), (0.75, [22, 33, 34]), (1.2, [6, 8, 34]), (2.2, [20, -12, 34]),
                 (2.6, [27, -20, 30]), (3.4, [16, -16, 32])], True)
    sip = _flow([(0.0, 0), (0.85, 0), (1.25, 1), (1.88, 1), (2.2, 0), (3.4, 0)], True)
    wipe = _flow([(0.0, 0), (1.92, 0), (2.34, 1), (2.65, 1), (3.05, 0), (3.4, 0)], True)
    fist = _flow([(0.0, [-26, -34, 14]), (0.5, [-34, -18, 20]), (0.75, [-34, -20, 20]), (1.4, [-28, -36, 10]), (2.0, [-27, -34, 16]), (3.4, [-26, -34, 14])], True)

    def arms(t, loc):
        w, b = float(sip(t)[0]), body(t)
        up = _unit(p.way(-0.12, 1, 0.1) * (1 - w) + w * (p.way(0, 0.75, -0.65) + p.way(0, 0, 0.02 * min(b[8] + 10, 0))))
        fingers = p.way(-0.55, 0, 0.85) * (1 - w) + p.way(-0.95, 0, 0.3) * w
        Z = _unit(fingers - up * up.dot(fingers))
        mouth = np.cross(up, Z) * 0.055 + up * 0.134
        T = p.at(*jug(t))
        T = T + (p.face(0, 1, p.by(18, 16)) - mouth - T) * w
        p.hold(loc, 'Right', T, up, Z, elbow=(1.0, -0.7, 0.0))
        p.close(loc, 'Right', 1.0)
        v = float(wipe(t)[0])
        # the forearm drawn across the lips from right to left, the fist past the right cheek
        drag = float(np.interp(t, [2.3, 2.65], [0.0, 1.0]))
        past = p.face(15 - 12 * drag, 1, p.by(19, 17))
        side = p.at(*fist(t))
        p.put(loc, 'Left', side + (past - side) * v + p.way(0, 0, 0.10) * 4 * v * (1 - v), p.turned(-10 - 50 * v), elbow=(1.0, -0.8 + 0.7 * v, -0.4 * (1 - v)))
        p.close(loc, 'Left', 0.9)
    return p.run(body, ((14, -4, 16), (14, 6, 12)), arms)


RINGSEA_THRONE_KINDS = {f.__name__: f for f in (
    zeijani_skylight_mirror_signal, zeijani_canary_dead_air_check, zeijani_obsidian_atlatl_cast, andaru_gag_cake_fume_lob,
    andaru_beetle_lance_couch, islander_tebutebu_shark_sweep, islander_karakoa_war_paddle_stroke, islander_kava_cup_clap_toast,
    islander_conch_pu_blast, hookfleet_salvage_torch_cut, hookfleet_truce_seal_decree, pirate_lantaka_swivel_brace_fire,
    pirate_grapnel_pike_board_pull, pirate_grog_jug_raucous_toast)}
