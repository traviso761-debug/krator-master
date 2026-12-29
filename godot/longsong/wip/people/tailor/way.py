import env, numpy as np, look, sys, pickle, os
from body import Man, JX
from drape import *
"""a movement, step by step, and when a sleeve leaves its arm: python way.py <m|f> <movement> <how|-> <yaw,...> <from> <every> <many>"""
sex, name, how = sys.argv[1], sys.argv[2], None if sys.argv[3] == '-' else sys.argv[3]; yaw = [float(q) for q in sys.argv[4].split(',')]; f0, ev, many = (int(q) for q in sys.argv[5:8])
m = measure(Man(sex)); g = robe(m); skin, col = LIN('#b98560'), np.repeat(np.array(LIN('#d98a1f'))[None], g.n, 0); sl = g.sleeve > .5; R, L = sl & (g.V[:, 0] < 0), sl & (g.V[:, 0] > 0); col[R] = LIN('#8a3324'); col[L] = LIN('#2e5a8a')
if '--mirror' in sys.argv:      # (the same movement by the other hand)
    rows = m.rows; sw = [JX[{'L': 'Right' + n[4:], 'R': 'Left' + n[5:]}[n[0]]] if n[:4] in ('Left', 'Righ') else i for i, n in enumerate(JX)]; Z = np.diag([-1., 1, 1])
    m.rows = lambda n: (lambda r: (Z @ r[0][:, sw] @ Z, r[1][:, sw] * [-1, 1, 1], *r[2:]))(rows(n))
A, T, *_ = m.rows('stand'); d = Drape(m, g, Scene(m)); d.dress((A[0], T[0])); ims = []; k = [0]; st = d.step; off = []
def worn(M):
    """how far the middle of each sleeve's cuff is from the forearm it is on"""
    o = []
    for q, e in (('Left', 1), ('Right', -1)):
        el, wr = m.spot(M, q + 'ForeArm'), m.spot(M, q + 'Hand'); u = wr - el; c = np.flatnonzero((g.V[:, 0] * e > g.L - .10) & sl); p = d.cl.x[c]; t = np.clip(((p - el) @ u) / (u @ u), 0, 1.25); w = p - el - t[:, None] * u
        a = np.arctan2(w @ np.cross(u, [0, 1, .01]) / np.linalg.norm(u), w[:, 1]); o.append(np.histogram(a, 8, (-np.pi, np.pi))[0].astype(bool).sum())      # (cloth on every side of the arm: how many eighths of the round)
    return o
def step(M, *a, **kw):
    st(M, *a, **kw); k[0] += 1; off.append(worn(M))
    if k[0] >= f0 and (k[0] - f0) % ev == 0 and len(ims) < many * len(yaw):
        B = d.now[0][:d.sc.n]; h = m.spot(M, 'Spine2')
        for y in yaw:
            ims.append(look.view([(B, m.seen()[0], skin), (B, m.seen()[1], LIN('#6b2d22')), (d.cl.x, g.T, col)], y, size=(330, 330), mid=(h[0], h[1] - .10, h[2]), span=.80))
d.step = step; d.play(name, how); off = np.array(off); print('cloth round the left cuff, the right cuff (eighths), every 6th step:'); print(' '.join('%d:%d/%d' % (i, *off[i]) for i in range(0, len(off), 6))); print(look.sheet(ims, env.S + '/tailor/out/way.jpg', 6))
