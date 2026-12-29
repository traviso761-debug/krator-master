"""how few shapes each movement needs by itself, measured where it is worn (not in the pose it was bound in)"""
import sys, pages, numpy as np
from pages import *
sex = sys.argv[1]; c = Cloth(sex); names = sys.argv[2:]
for q in names:
    X = np.load(REC % (sex, q))['X'].astype('f4') / 1e4; A, T, loop, *_ = c.m.rows(q); n = len(X); Y = np.zeros((n, c.N, 6), 'f4'); RR = np.zeros((n, c.N, 3, 3), 'f4')
    for i in range(n):
        P, Q, h = c.row(X[i], (A[i], T[i])); Y[i, :, :3], Y[i, :, 3:] = P, Q * NRM; RR[i] = c.bones(A[i], T[i])[0]
    s = np.linalg.svd(RR[::10].reshape(-1, 3, 3), compute_uv=False)[:, 2]; mean = Y.mean(0); F = (Y - mean).reshape(n, -1); G = F @ F.T; w, V = np.linalg.eigh(G); o = np.argsort(-w); V = V[:, o]; out = []
    for k in (0, 1, 2, 3, 4, 6, 8):
        E = F - V[:, :k] @ (V[:, :k].T @ F); E = E.reshape(n, c.N, 6); e = np.linalg.norm(E[:, :, :3], axis=2); ew = np.linalg.norm(np.einsum('rnab,rnb->rna', RR, E[:, :, :3]), axis=2); en = np.linalg.norm(E[:, :, 3:], axis=2) / NRM
        out.append('%d: %.1f/%.1f mm %.1f deg' % (k, 1000 * np.sqrt((e ** 2).mean()), 1000 * np.sqrt((ew ** 2).mean()), np.degrees(np.sqrt((en ** 2).mean()))))
    print('%-9s rows %3d  thinnest %.2f, under .5: %.1f %%  | ' % (q, n, s.min(), 100 * (s < .5).mean()) + ' | '.join(out), flush=True)
