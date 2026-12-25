#!/usr/bin/env python3
"""The made clips' rig turns the root joint as it turns any other (core/charactermodels/tools/make_pieces.py, _Rig.turn).

The root, the Hips, has no parent: its parent's index is -1. Until 2026-12-25 turn() read a joint with it, base.glb's last
(a thumb of the spare arms, hanging upside down), so a turn of the hips threw the whole body over: the date palm's climber
and the banqueter came out head down. Here, on the man's and the woman's committed skeleton.json (no character pieces
needed): a joint's turn moves that joint and what hangs from it, by that turn about its own place, and nothing else, for
every joint; and the two clips, made from the rest pose, have the head over the hips and the feet where they are put. The
turn as it was must fail both. The drawn figure's check, where the pieces are, is godot/tests/character/clip_upright_test.gd.

    python3 tools/tests/test_clip_root_turn.py
"""
import json, os, sys, types
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.join(ROOT, 'core', 'charactermodels', 'tools'))
try:
    import scipy.sparse.csgraph  # noqa: F401
except ImportError:                      # make_pieces takes two names of it for its meshes; the clips use neither
    for m, name in (('scipy', 'sparse'), ('scipy.sparse', 'coo_matrix'), ('scipy.sparse.csgraph', 'dijkstra')):
        sys.modules[m] = types.ModuleType(m)
        setattr(sys.modules[m], name, None)
import make_pieces as mp  # noqa: E402
import trade_clips  # noqa: E402

LAST = 'Right2HandThumb3'                # base.glb's last joint: skeleton.json goes on with the tails' and the paws'
# how high the hips stand in each body's idle, which the clips are made from and scale by (their k_h is that over 0.942)
BODIES = {'mpfb_male': 0.942, 'mpfb_female': 0.806}
# where ehighlands_mantis_clips.py puts the ankles, times k_h (the climber's left one goes from the first to the second)
FEET = {'climb_date_palm_harvest': {'LeftFoot': ((0.13, 0.24, 0.28), (0.13, 0.28, 0.28)), 'RightFoot': ((-0.13, 0.20, 0.28),) * 2},
        'banquet_recline_toast': {'LeftFoot': ((-0.56, 0.46, 0.14),) * 2, 'RightFoot': ((-0.48, 0.50, 0.28),) * 2}}


def load(body):
    """base.glb's joints at rest, as make_pieces.load gives them, and that pose as a clip standing at the idle's height"""
    with open(os.path.join(ROOT, 'core', 'charactermodels', 'data', body, 'skeleton.json'), encoding='utf-8') as f:
        js = json.load(f)['joints']
    js = js[:[j['name'] for j in js].index(LAST) + 1]
    c = types.SimpleNamespace(joints=[j['name'] for j in js], parents=[j['parent'] for j in js], jrot=[], jpos=[])
    c.J = {n: i for i, n in enumerate(c.joints)}
    for j in js:
        R, t, p = mp._qm(j['r']), np.array(j['t'], float), j['parent']
        c.jrot.append(R if p < 0 else c.jrot[p] @ R)
        c.jpos.append(t if p < 0 else c.jpos[p] + c.jrot[p] @ t)
    return c, (np.array([0.0, 1.0]), {j['name']: np.array([j['r']] * 2, float) for j in js}, np.array([[0.0, BODIES[body], 0.0]] * 2))


def wrongly_turned(c, clip):
    """the joints a turn of which does anything but turn them, and what hangs from them, about their own place"""
    rig, R, out = mp._Rig(c, clip), mp._Rx(0.5) @ mp._Ry(0.3), []
    W0, P0 = rig.fk(rig.loc0)
    for j, name in enumerate(c.joints):
        loc = list(rig.loc0)
        rig.turn(loc, j, R)
        W, P = rig.fk(loc)
        hangs = {j}
        for i in rig.order:
            if c.parents[i] in hangs:
                hangs.add(i)
        if not all(np.allclose(W[i], R @ W0[i] if i in hangs else W0[i], atol=1e-6) and
                   np.allclose(P[i], P0[j] + R @ (P0[i] - P0[j]) if i in hangs else P0[i], atol=1e-6) for i in range(rig.n)):
            out.append(name)
    return out


def stance(c, clip, kind):
    """a made clip's lowest head over its hips and its farthest foot from its place, in metres"""
    made = trade_clips.make(c, kind, clip)
    k, head, off = clip[2][0][1] / 0.942, np.inf, 0.0
    for f in range(0, len(made[0]), 3):
        rig = mp._Rig(c, made, f)
        P = rig.fk(rig.loc0)[1]
        head = min(head, P[c.J['Head']][1] - P[c.J['Hips']][1])
        for foot, (a, b) in FEET[kind].items():
            a, ab = k * np.array(a), k * (np.array(b) - a)
            s = np.clip(np.dot(P[c.J[foot]] - a, ab) / max(np.dot(ab, ab), 1e-12), 0, 1)
            off = max(off, float(np.linalg.norm(P[c.J[foot]] - a - s * ab)))
    return head, off


def turn_as_it_was(self, loc, j, R):
    Rw, _ = self.fk(loc)
    loc[j] = Rw[self.c.parents[j]].T @ R @ Rw[j]


def main():
    fails = []

    def check(ok, what):
        print(('ok   ' if ok else 'FAIL ') + what)
        if not ok:
            fails.append(what)

    mp._curl = lambda c, S, style='fist': {}                   # the fingers' curl needs the body builder; nothing here reads it
    turn = mp._Rig.turn
    for body in BODIES:
        c, clip = load(body)
        bad = wrongly_turned(c, clip)
        check(not bad, f'{body}: each of {len(c.joints)} joints turns about its own place, the root too {bad or ""}'.rstrip())
        for kind in FEET:
            head, off = stance(c, clip, kind)
            check(head > 0.35 and off < 0.02, f'{body} {kind}: the head {head:.2f} m over the hips or more, the feet within {off:.3f} m of their places')
        mp._Rig.turn = turn_as_it_was
        try:
            bad = wrongly_turned(c, clip)
            check(bad == ['Hips'], f'{body}: the turn as it was is caught, at {bad}')
            for kind in FEET:
                head, off = stance(c, clip, kind)
                check(head < 0, f'{body} {kind}: with the turn as it was, the head down at {head:.2f} m is caught')
        finally:
            mp._Rig.turn = turn
    print(f'test_clip_root_turn: {len(fails)} failed' if fails else 'test_clip_root_turn: all passed')
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
