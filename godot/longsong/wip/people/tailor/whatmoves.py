import sys, numpy as np
from pages import *
sex = 'f'; c = Cloth(sex); g = c.g
from scipy.spatial.transform import Rotation as Ro
for q in ('stand', 'talk', 'agree'):
    X = np.load(REC % (sex, q))['X'].astype('f4') / 1e4; A, T, loop, *_ = c.m.rows(q); n = len(X); Y = np.zeros((n, c.N, 3), 'f4')
    for i in range(n):
        Y[i] = c.row(X[i], (A[i], T[i]))[0]
    v = np.sqrt(((Y - Y.mean(0)) ** 2).sum(2).mean(0)) * 1000; h = c.m.b.j('Hips') if hasattr(c.m.b, 'j') else 0
    e = Ro.from_matrix(A[:, 0]).as_euler('yxz', degrees=True); hp = np.einsum('rab,b->ra', A[:, 0], c.m.at[0]) + T[:, 0]
    sk = np.zeros(c.N, bool); sk[:g.n] = g.V[:, 1] < g.vb - .02; sl = np.zeros(c.N, bool); sl[:g.n] = g.sleeve > .5; tr = np.zeros(c.N, bool); tr[:g.n] = True; tr &= ~sk & ~sl
    print(q, 'skirt %.1f trunk %.1f sleeves %.1f trims %.1f mm' % tuple(np.sqrt((v[m] ** 2).mean()) for m in (sk, tr, sl, np.arange(c.N) >= g.n)), '| hips turn (yaw, tilt, roll) by', np.round(np.ptp(e, 0), 1), 'move by', np.round(np.ptp(hp, 0) * 1000), 'mm')
    y = g.V[:, 1]
    print('    skirt by height:', ' '.join('%.1f:%.0f' % (a, np.sqrt((v[:g.n][(y > a) & (y < a + .1) & sk[:g.n]] ** 2).mean())) for a in np.arange(.1, 1.0, .1)))
    d = X[1:] - X[:-1]; sp = np.sqrt((d ** 2).sum(2).mean(1)) * 20000; print('    speed of the cloth mm/s: ', np.round(sp[::6]).astype(int), ' first to last', np.round(1000 * np.sqrt(((X[-1] - X[0]) ** 2).sum(1).mean()), 1))
