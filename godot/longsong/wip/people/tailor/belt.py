import env, sys, numpy as np
from body import Man
from drape import *
m = measure(Man('m')); g = robe(m); A, T, *_ = m.rows('stand'); d = Drape(m, g, Scene(m)); c = d.cl
def tell(t):
    X = c.x[d.belt]; q = X - X.mean(0); print('%-10s belt: %d points, width %.3f depth %.3f height %.3f..%.3f, pinned %d' % (t, len(X), np.ptp(X[:, 0]), np.ptp(X[:, 2]), X[:, 1].min(), X[:, 1].max(), (c.w[d.belt] == 0).sum()), 'fold height', getattr(d, 'high', None))
B, N = d.sc.at(*m.tpose(.02)); q = (m.cls == 1) & (np.abs(m.P[:, 1] - g.by) < .05); print('body there: width %.3f depth %.3f' % (np.ptp(B[:d.sc.n][q][:, 0]), np.ptp(B[:d.sc.n][q][:, 2])), 'belt', g.by, 'in the pattern', g.vb)
fx = d.fix; d.fix = lambda i: (tell('before fix'), fx(i), tell('after fix')); st = d.step; ims = []; k = [0]; on = [False]
import look
def step(M, *a, **kw):
    st(M, *a, **kw)
    if d.pins is not None:
        k[0] += 1
        if k[0] in (1, 20, 30, 40, 50, 60, 80, 134):
            for y in (150, 60):
                ims.append(look.view([(d.now[0][:d.sc.n], m.seen()[0], LIN('#b98560')), (c.x, g.T, np.where((np.abs(g.V[:, 0]) > .20) & (np.abs(g.V[:, 0]) < .42) & (g.V[:, 1] < g.pit[1] + .14) & (g.V[:, 1] > g.pit[1] - .05), 1., 0.)[:, None] * (np.array(LIN('#2e5a8a')) - np.array(LIN('#d98a1f'))) + np.array(LIN('#d98a1f')))], y, size=(420, 420), mid=(0, 1.2, 0), span=.9))
d.step = step; d.dress((A[0], T[0])); tell('standing'); look.sheet(ims, env.S + '/tailor/out/belt.jpg', 4)
