"""the standing clips there are: how much each moves"""
import env, moves, numpy as np, io, contextlib
from body import *
from scipy.spatial.transform import Rotation as Ro
m = Man('m'); keys = ['idle'] + ['idle_%d' % i for i in (1, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15)] + ['confused', 'dozing', 'mirror', 'ual_talk', 'ual_lantern', 'ual_arms_folded']
yaw = lambda R: np.degrees(np.unwrap(np.radians(Ro.from_matrix(R).as_euler('yxz', degrees=True)[:, 0])))
for k in keys:
    try:
        with contextlib.redirect_stdout(io.StringIO()):
            c = mf.movement(m.c, k)
    except Exception as e:
        print(k, 'no:', repr(e)[:80]); continue
    if k == 'idle': print(type(c), [getattr(x, 'shape', type(x)) for x in c] if isinstance(c, (tuple, list)) else c.keys())
    mf.MOVES['zz_' + k] = (k, 10, 'STAND' if False else mf.MOVES['stand'][2], 'hang'); f = CACHE + 'rows3_m_zz_%s.pkl' % k
    try:
        A, T, loop, *_ = m.rows('zz_' + k)
    except Exception as e:
        print(k, 'no rows:', repr(e)[:90]); continue
    h, s, d = yaw(A[:, 0]), yaw(A[:, 3]), yaw(A[:, 5]); fl, fr = [np.einsum('rab,b->ra', A[:, JX[q + 'Foot']], m.b.j(q + 'Foot')) + T[:, JX[q + 'Foot']] for q in ('Left', 'Right')]
    hp = np.einsum('rab,b->ra', A[:, 0], m.at[0]) + T[:, 0]
    print('%-16s %3d rows  hips yaw %4d (%3d)  chest %4d (%3d)  head %4d (%3d)  hips move %s mm  feet %.2f apart across, %.2f along, slide %d mm' % (k, len(A), h.mean(), np.ptp(h), s.mean(), np.ptp(s), d.mean(), np.ptp(d), np.round(np.ptp(hp, 0) * 1000).astype(int), abs(fl[0] - fr[0])[0], abs(fl[0] - fr[0])[2], 1000 * max(np.ptp(fl, 0).max(), np.ptp(fr, 0).max())), flush=True)
