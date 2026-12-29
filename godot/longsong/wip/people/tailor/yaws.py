import env, moves, numpy as np
from body import *
from scipy.spatial.transform import Rotation as Ro
m = Man('m')
for q in 'stand wait behind folded talk tell agree orate lamp bear sweep stir watch applaud sit pray cross'.split():
    A, T, loop, *_ = m.rows(q); r = mf.move(*mf.movement(m.c, q), q) if False else None
    e = np.degrees(np.unwrap(np.radians(Ro.from_matrix(A[:, 0]).as_euler('yxz', degrees=True)[:, 0]))); s = np.degrees(np.unwrap(np.radians(Ro.from_matrix(A[:, 3]).as_euler('yxz', degrees=True)[:, 0])))
    print('%-8s %3d rows loop %s  hips yaw' % (q, len(A), loop), np.round(e[::max(1, len(e) // 12)]).astype(int), ' chest', np.round(s[::max(1, len(e) // 12)]).astype(int), ' in clip:', np.round(np.degrees(np.unwrap(np.radians(Ro.from_matrix(r[0][:, 0]).as_euler('yxz', degrees=True)[:, 0])))[::max(1, len(e) // 12)]).astype(int) if r is not None else '')
