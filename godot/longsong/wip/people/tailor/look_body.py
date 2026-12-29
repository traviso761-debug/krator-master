import sys, os
sys.path.insert(0, '/tmp/claude-0/s/204396838936/scratchpad/tailor')
import env
import numpy as np
mf = env.mf
for b in ('mpfb_male','mpfb_female'):
    c = mf.canon(b)
    d = 'base_m' if b.endswith('_male') else 'base_f'
    B = mf.Body(c, d)
    print(b, len(B.P), len(B.T), 'y', B.P[:,1].min().round(3), B.P[:,1].max().round(3), 'x', B.P[:,0].min().round(3), B.P[:,0].max().round(3))
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    # weld
    k = np.round(B.P/2e-5).astype('i8'); _, inv = np.unique(k, axis=0, return_inverse=True); inv = inv.ravel(); T = inv[B.T]
    n = inv.max()+1
    A = coo_matrix((np.ones(len(T)*2), (np.r_[T[:,0],T[:,1]], np.r_[T[:,1],T[:,2]])), (n,n))
    q, lab = connected_components(A, directed=False)
    cnt = np.bincount(lab); o = np.argsort(-cnt)[:12]
    P = np.zeros((n,3)); P[inv] = B.P
    for i in o:
        m = lab==i
        print('  ', cnt[i], P[m].min(0).round(2), P[m].max(0).round(2))
