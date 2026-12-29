from neck import *
from donors import get
for s_, key in (('m', 'm/head_scout_0/0'), ('f', 'f/head_f_scout_0/0')):
    t = ours(s_); nk = Neck(s_, get(key), t); V = t[0]
    print(s_, 'neck joint', nk.y0, nk.z0, 'lo', nk.lo)
    on = np.abs(V[:, 0]) < .012
    o = V[on & (V[:, 2] > nk.z0)]; print(' middle line', np.round(nk.fit, 3), np.round(nk.zc(np.array([nk.lo, nk.lo + .05, nk.lo + .1])), 3)); print(' front of our throat (y, z):', np.round(o[np.argsort(-o[:, 1])][:, 1:], 3).tolist()[:14])
    for y in (nk.lo + .06, nk.lo + .03, nk.lo + .015, nk.lo):
        i = np.argmin(abs(nk.ys - y)); print('  y %.3f  head r:' % nk.ys[i], np.round(nk.RH[i][::6], 3), ' ours:', np.round(nk.RT[i][::6], 3))
