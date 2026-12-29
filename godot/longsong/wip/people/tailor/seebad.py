import env, moves, numpy as np, look, io, contextlib
from body import Man, JX, mf
from drape import LIN
m = Man('m'); m.t = mf.Tailor(m.b); m.g = mf.Drape(m.t.cage); skin = LIN('#b98560'); ims = []
for n in ('listen', 'watch'):
    with contextlib.redirect_stdout(io.StringIO()):
        A0, T0, k, loop, went, fps = mf.move(m.t, m.g, n)
    A, T, *_ = m.rows(n); L = len(A); e = lambda A, T, q: np.array([A[i][JX[q]] @ m.at[JX[q]] + T[i][JX[q]] for i in range(len(A))])
    for q in ('Left', 'Right'):
        a = e(A0, T0, q + 'Hand'); b = e(A, T, q + 'Hand'); c = e(A0, T0, q + 'ForeArm'); d = e(A, T, q + 'ForeArm'); print(n, q, 'hand moved', np.linalg.norm(a - b, axis=1).max().round(3), 'at', np.linalg.norm(a - b, axis=1).argmax(), 'elbow', np.linalg.norm(c - d, axis=1).max().round(3), 'jump a row before', np.linalg.norm(np.diff(a, axis=0), axis=1).max().round(3), 'after', np.linalg.norm(np.diff(b, axis=0), axis=1).max().round(3))
        # how far the forearm is turned about its own line against the upper arm
        u = lambda A, q: np.einsum('nab,ncb->nac', A[:, JX[q + 'Arm']], A[:, JX[q + 'ForeArm']]); ang = lambda R: np.degrees(np.arccos(np.clip((np.trace(R, axis1=1, axis2=2) - 1) / 2, -1, 1))); w = lambda A, q: np.einsum('nab,ncb->nac', A[:, JX[q + 'ForeArm']], A[:, JX[q + 'Hand']]); print('   elbow angle', ang(u(A0, q)).max().round(), ang(u(A, q)).max().round(), 'wrist', ang(w(A0, q)).max().round(), ang(w(A, q)).max().round())
    r = int(np.linspace(0, L - 1, 7).astype(int)[5])
    for a in (35, -35):
        ims += [look.view([(m.skin(A0[r], T0[r]), m.T, skin)], a, size=(330, 420), mid=(0, .85 if n == 'watch' else .4, 0), span=1.9), look.view([(m.skin(A[r], T[r]), m.T, skin)], a, size=(330, 420), mid=(0, .85 if n == 'watch' else .4, 0), span=1.9)]
print(look.sheet(ims, env.S + '/tailor/out/bad.jpg', 8))
